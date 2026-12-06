// SPDX-License-Identifier: Apache-2.0
/// The small picture of a currency in the pickers and the price page: its flag, its coin or, with
/// no picture, its code on a tile. One widget for the phone and the desktop.
library;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../desktop/theme/tokens.dart' show DeskColors;
import '../rates/rates_models.dart';
import 'theme/tokens.dart';

/// Flag files (`assets/flags/<name>.svg`) the catalogue's `flag` may name that do not exist, so
/// the code tile shows: a union currency never borrows a member's flag.
const Set<String> _noFlagFiles = {'xx', ''};

/// The asset of [c]'s picture, or null for a code tile: `assets/coins/<code>.svg` for a crypto
/// (the catalogue's flag is `crypto-<code>`), `assets/flags/<flag>.svg` for a fiat currency.
String? currencyMarkAsset(Currency c) {
  final flag = c.flag;
  if (flag != null && flag.startsWith('crypto-')) return 'assets/coins/${flag.substring(7)}.svg';
  if (c.kind == CurrencyKind.crypto) return 'assets/coins/${c.code}.svg';
  if (c.kind != CurrencyKind.fiat || flag == null || _noFlagFiles.contains(flag)) return null;
  return 'assets/flags/$flag.svg';
}

/// A currency's picture in a box [width] wide and three quarters of that tall, so rows align
/// whatever the content: a 4:3 flag with a hairline, a round coin, or the code on a tile. It is
/// decoration: the row's label carries the name and the code, so semantics are left out.
class CurrencyMark extends StatelessWidget {
  const CurrencyMark({super.key, required this.currency, this.width = 28});

  final Currency currency;
  final double width;

  @override
  Widget build(BuildContext context) {
    final desk = Theme.of(context).extension<DeskColors>();
    final t = desk == null ? context.tokens : null;
    final line = desk?.line ?? t!.line;
    final fill = desk?.s2 ?? t!.fill;
    final dim = desk?.dim ?? t!.dim;
    final mono = desk == null ? t!.monoFamily : 'JetBrainsMonoNL';
    final height = width * 3 / 4;
    final radius = BorderRadius.circular(width / 7);
    final asset = currencyMarkAsset(currency);
    // Keyed by its asset: a list row reused for another currency builds a fresh picture instead
    // of swapping the asset under the old one (a ZWG row once showed the Gambia flag on a phone).

    Widget tile() => DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: Border.all(color: line, width: 0.5),
      ),
      child: Center(
        child: Text(
          currency.code.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.clip,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: mono,
            fontSize: width * 0.32,
            fontWeight: FontWeight.w600,
            color: dim,
            height: 1,
          ),
        ),
      ),
    );

    final Widget child;
    if (asset == null) {
      child = tile();
    } else if (asset.startsWith('assets/coins/')) {
      child = Center(
        child: SizedBox(
          width: height,
          height: height,
          child: ClipOval(
            child: SvgPicture.asset(asset, key: ValueKey(asset), fit: BoxFit.cover, errorBuilder: (_, _, _) => tile()),
          ),
        ),
      );
    } else {
      child = Opacity(
        opacity: 0.9,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: line, width: 0.5),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: SvgPicture.asset(asset, key: ValueKey(asset), fit: BoxFit.cover, errorBuilder: (_, _, _) => tile()),
          ),
        ),
      );
    }
    return ExcludeSemantics(child: SizedBox(width: width, height: height, child: child));
  }
}
