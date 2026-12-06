// SPDX-License-Identifier: Apache-2.0
/// The EPIC price chart, its ranges and the sparkline of the currency picker's top row. One
/// painter for the phone and the desktop; no chart package.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../rates/rates_models.dart';

/// The ranges of the price page, each the server series of its [key].
enum PriceRange {
  d1('1d'),
  d7('7d'),
  d30('30d'),
  y1('1y'),
  all('all');

  const PriceRange(this.key);

  /// The series key in `history/<code>.json`.
  final String key;

  /// Whether a point is a day or more apart, so a time is written as a day and not a clock.
  bool get long => this == y1 || this == all;

  /// The segment's short label ("1D", "All").
  String segment(AppLocalizations l) => switch (this) {
    d1 => l.priceSeg1d,
    d7 => l.priceSeg7d,
    d30 => l.priceSeg30d,
    y1 => l.priceSeg1y,
    all => l.priceSegAll,
  };

  /// The range in words ("24 hours", "All time").
  String words(AppLocalizations l) => switch (this) {
    d1 => l.priceRange24h,
    d7 => l.priceRange7d,
    d30 => l.priceRange30d,
    y1 => l.priceRange1y,
    all => l.priceRangeAll,
  };

  /// [t] under the chart: "2 Dec, 14:37", or "Dec 2025" for the long ranges.
  String axisTime(AppLocalizations l, DateTime t) => long ? localMonthYear(l, t.toLocal()) : '${localDayMonth(l, t.toLocal())}, ${localClock(l, t.toLocal())}';

  /// [t] of a point being read: "2 Dec, 09:15", or "14 Nov 2025" for the long ranges.
  String pointTime(AppLocalizations l, DateTime t) => long ? localDay(l, t.toLocal()) : '${localDayMonth(l, t.toLocal())}, ${localClock(l, t.toLocal())}';
}

/// The time of point [i] of [s].
DateTime seriesTime(HistorySeries s, int i) => DateTime.fromMillisecondsSinceEpoch((s.start + i * s.step) * 1000, isUtc: true);

/// The lowest and highest value of [s], or null with fewer than two values.
({double low, double high})? seriesLowHigh(HistorySeries s) {
  double? low;
  double? high;
  var n = 0;
  for (final v in s.values) {
    if (v == null) continue;
    n++;
    low = low == null ? v : math.min(low, v);
    high = high == null ? v : math.max(high, v);
  }
  return n < 2 ? null : (low: low!, high: high!);
}

/// The change in per cent from the first to the last value of [s]; null with fewer than two
/// values or a first value of zero.
double? seriesChange(HistorySeries s) {
  final first = s.values.firstWhere((v) => v != null, orElse: () => null);
  final last = s.values.lastWhere((v) => v != null, orElse: () => null);
  if (first == null || last == null || first == 0 || seriesLowHigh(s) == null) return null;
  return (last - first) / first * 100;
}

/// The index of the last value of [s] that is not null, or null.
int? seriesLast(HistorySeries s) {
  for (var i = s.values.length - 1; i >= 0; i--) {
    if (s.values[i] != null) return i;
  }
  return null;
}

/// The times of the first and last point of [s], for the labels under the chart; null when it
/// has no points.
({DateTime start, DateTime end})? seriesSpan(HistorySeries s) =>
    s.values.isEmpty ? null : (start: seriesTime(s, 0), end: seriesTime(s, s.values.length - 1));

/// The colours of a [PriceChart], from the phone's or the desktop's tokens.
class PriceChartColors {
  const PriceChartColors({required this.line, required this.grid, required this.cross, required this.surface, required this.tipFill, required this.tipText});

  /// The line, its area (at a low alpha) and the end dot: the text colour at 80 %.
  final Color line;

  /// The three hairlines.
  final Color grid;

  /// The reading's vertical line.
  final Color cross;

  /// The ring around the reading's dot: the ground under the chart.
  final Color surface;

  /// The desktop's floating date label.
  final Color tipFill;
  final Color tipText;
}

/// A price series drawn as a line over its area, three hairlines, a dot at the last point, and
/// a reading of one point: a horizontal drag or a long press on the phone, hover and ← → on the
/// desktop ([desktop]). [onRead] gets the index read, null when the reading ends. With no
/// [series] only the grid is drawn, under [message] if given.
/// Steps the point a [PriceChart] reads from outside it, as ← and → on the chart do: the desktop
/// price dialog takes them wherever its focus is. The chart drawn last holds it.
class PriceChartStepper {
  _PriceChartState? _chart;

  /// Reads the next point [by] one step either way; false while no chart is drawn.
  bool step(int by) {
    final chart = _chart;
    if (chart == null || !chart.mounted) return false;
    chart._set(chart._step(by));
    return true;
  }
}

class PriceChart extends StatefulWidget {
  const PriceChart({
    super.key,
    required this.series,
    required this.colors,
    required this.height,
    required this.semanticsLabel,
    this.onRead,
    this.desktop = false,
    this.tipOf,
    this.message,
    this.focusNode,
    this.stepper,
  });

  final HistorySeries? series;
  final PriceChartColors colors;
  final double height;
  final String semanticsLabel;
  final ValueChanged<int?>? onRead;
  final bool desktop;

  /// The desktop's floating label over the reading: the point's date.
  final String Function(int index)? tipOf;

  /// Centred over the grid when there is nothing to draw ("Loading chart").
  final Widget? message;
  final FocusNode? focusNode;

  /// Steps the point read from outside the chart.
  final PriceChartStepper? stepper;

  @override
  State<PriceChart> createState() => _PriceChartState();
}

class _PriceChartState extends State<PriceChart> {
  int? _read;

  @override
  void initState() {
    super.initState();
    widget.stepper?._chart = this;
  }

  @override
  void didUpdateWidget(PriceChart old) {
    super.didUpdateWidget(old);
    if (old.stepper != widget.stepper) {
      if (old.stepper?._chart == this) old.stepper!._chart = null;
      widget.stepper?._chart = this;
    }
    if (!identical(old.series, widget.series) && _read != null) _set(null);
  }

  @override
  void dispose() {
    if (widget.stepper?._chart == this) widget.stepper!._chart = null;
    super.dispose();
  }

  void _set(int? i) {
    if (i == _read) return;
    setState(() => _read = i);
    widget.onRead?.call(i);
  }

  /// The value nearest to [dx] that is not null.
  int? _at(double dx, double width) {
    final s = widget.series;
    if (s == null || s.values.isEmpty) return null;
    final n = s.values.length;
    final raw = n == 1 ? 0 : (((dx - _ChartPainter.inset) / (width - 2 * _ChartPainter.inset)) * (n - 1)).round().clamp(0, n - 1);
    for (var d = 0; d < n; d++) {
      if (raw - d >= 0 && s.values[raw - d] != null) return raw - d;
      if (raw + d < n && s.values[raw + d] != null) return raw + d;
    }
    return null;
  }

  /// The next value that is not null from the one read, [by] one step either way.
  int? _step(int by) {
    final s = widget.series;
    if (s == null) return null;
    final start = _read ?? seriesLast(s);
    if (start == null) return null;
    if (_read == null) return start;
    for (var i = start + by; i >= 0 && i < s.values.length; i += by) {
      if (s.values[i] != null) return i;
    }
    return _read;
  }

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _set(_step(-1));
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
      _set(_step(1));
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.series;
    final drawn = s != null && seriesLowHigh(s) != null;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final painter = _ChartPainter(series: drawn ? s : null, read: _read, colors: widget.colors);
        Widget chart = SizedBox(
          height: widget.height,
          width: width,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: painter)),
              if (!drawn && widget.message != null) Center(child: widget.message),
              if (drawn && widget.desktop && _read != null && widget.tipOf != null) _tip(painter, width),
            ],
          ),
        );
        if (!drawn) return Semantics(container: true, child: chart);
        chart = Semantics(
          container: true,
          label: widget.semanticsLabel,
          excludeSemantics: true,
          child: chart,
        );
        if (widget.desktop) {
          return Focus(
            focusNode: widget.focusNode,
            onKeyEvent: _key,
            onFocusChange: (on) {
              if (!on) _set(null);
            },
            child: MouseRegion(
              onHover: (e) => _set(_at(e.localPosition.dx, width)),
              onExit: (_) => _set(null),
              child: chart,
            ),
          );
        }
        // Horizontal drags only, so a vertical drag still scrolls the page.
        return RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: {
            HorizontalDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<HorizontalDragGestureRecognizer>(
              HorizontalDragGestureRecognizer.new,
              (r) => r
                ..onStart = ((d) => _set(_at(d.localPosition.dx, width)))
                ..onUpdate = ((d) => _set(_at(d.localPosition.dx, width)))
                ..onEnd = ((_) => _set(null))
                ..onCancel = (() => _set(null)),
            ),
            LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              LongPressGestureRecognizer.new,
              (r) => r
                ..onLongPressStart = ((d) => _set(_at(d.localPosition.dx, width)))
                ..onLongPressMoveUpdate = ((d) => _set(_at(d.localPosition.dx, width)))
                ..onLongPressEnd = ((_) => _set(null))
                ..onLongPressCancel = (() => _set(null)),
            ),
          },
          child: chart,
        );
      },
    );
  }

  Widget _tip(_ChartPainter painter, double width) {
    final i = _read!;
    final x = painter.xOf(i, width);
    const tipWidth = 140.0;
    final left = (x - tipWidth / 2).clamp(0.0, math.max(0.0, width - tipWidth)).toDouble();
    return Positioned(
      left: left,
      width: tipWidth,
      top: -24,
      child: Center(
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(color: widget.colors.tipFill, borderRadius: BorderRadius.circular(4)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(widget.tipOf!(i), maxLines: 1, style: TextStyle(fontSize: 11, color: widget.colors.tipText)),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({required this.series, required this.read, required this.colors});

  final HistorySeries? series;
  final int? read;
  final PriceChartColors colors;

  /// Room at the sides for the end dot and the reading's dot.
  static const double inset = 6;

  double xOf(int i, double width) {
    final n = series?.values.length ?? 0;
    if (n <= 1) return width / 2;
    return inset + i / (n - 1) * (width - 2 * inset);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = colors.grid
      ..strokeWidth = 1;
    for (final f in const [0.25, 0.5, 0.75]) {
      final y = (size.height * f).roundToDouble() + 0.5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final s = series;
    final range = s == null ? null : seriesLowHigh(s);
    if (s == null || range == null) return;
    final span = range.high - range.low;
    final top = range.high + span * 0.08;
    final bottom = range.low - span * 0.08;
    double yOf(double v) => span == 0 ? size.height / 2 : (top - v) / (top - bottom) * size.height;

    // A null breaks the line and its area: nothing is drawn across a gap.
    final runs = <List<Offset>>[];
    List<Offset>? run;
    for (var i = 0; i < s.values.length; i++) {
      final v = s.values[i];
      if (v == null) {
        run = null;
        continue;
      }
      if (run == null) runs.add(run = []);
      run.add(Offset(xOf(i, size.width), yOf(v)));
    }
    final area = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [colors.line.withValues(alpha: colors.line.a * 0.16), colors.line.withValues(alpha: 0)],
      ).createShader(Offset.zero & size);
    final line = Paint()
      ..color = colors.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    for (final r in runs) {
      if (r.length == 1) {
        canvas.drawCircle(r.single, 1, Paint()..color = colors.line);
        continue;
      }
      final path = Path()..addPolygon(r, false);
      final fill = Path.from(path)
        ..lineTo(r.last.dx, size.height)
        ..lineTo(r.first.dx, size.height)
        ..close();
      canvas.drawPath(fill, area);
      canvas.drawPath(path, line);
    }
    final last = seriesLast(s);
    if (last != null) canvas.drawCircle(Offset(xOf(last, size.width), yOf(s.values[last]!)), 3, Paint()..color = colors.line);

    final i = read;
    final v = i == null || i >= s.values.length ? null : s.values[i];
    if (i != null && v != null) {
      final x = xOf(i, size.width);
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()
          ..color = colors.cross
          ..strokeWidth = 1,
      );
      final at = Offset(x, yOf(v));
      canvas.drawCircle(at, 7.5, Paint()..color = colors.surface);
      canvas.drawCircle(at, 4.5, Paint()..color = colors.line);
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) => !identical(old.series, series) || old.read != read || old.colors.line != colors.line || old.colors.grid != colors.grid;
}

/// A small line of [series] without grid or dots: the picker's top row.
class PriceSparkline extends StatelessWidget {
  const PriceSparkline({super.key, required this.series, required this.color, this.size = const Size(64, 24)});

  final HistorySeries series;
  final Color color;
  final Size size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.fromSize(
      size: size,
      child: CustomPaint(painter: _SparkPainter(series, color)),
    ),
  );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.series, this.color);

  final HistorySeries series;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final range = seriesLowHigh(series);
    if (range == null) return;
    final span = range.high - range.low;
    final n = series.values.length;
    const pad = 2.0;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    Path? path;
    for (var i = 0; i < n; i++) {
      final v = series.values[i];
      if (v == null) {
        if (path != null) canvas.drawPath(path, line);
        path = null;
        continue;
      }
      final x = n == 1 ? size.width / 2 : i / (n - 1) * size.width;
      final y = span == 0 ? size.height / 2 : pad + (range.high - v) / span * (size.height - 2 * pad);
      path = path == null ? (Path()..moveTo(x, y)) : (path..lineTo(x, y));
    }
    if (path != null) canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(_SparkPainter old) => !identical(old.series, series) || old.color != color;
}
