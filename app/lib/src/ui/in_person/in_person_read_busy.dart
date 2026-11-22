// SPDX-License-Identifier: Apache-2.0
/// The wait while a scanned, pasted or linked in-person code or checkout request is read
/// ([Epic1Wallet.inPersonRead]), for the phone and the desktop: one read at a time, and a
/// dialog that says the wallet is working when the read takes a moment.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How long a read runs before its dialog shows: a quick read shows nothing.
const Duration inPersonReadBusyAfter = Duration(milliseconds: 250);

/// Whether a code is being read. A second code is not read meanwhile.
final inPersonReadingProvider = NotifierProvider<InPersonReadingNotifier, bool>(InPersonReadingNotifier.new);

class InPersonReadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool reading) {
    if (ref.mounted) state = reading;
  }
}

/// Awaits [read] with [inPersonReadingProvider] on. When it takes longer than
/// [inPersonReadBusyAfter], [show] opens the platform's dialog around an [InPersonReadBusy]
/// that closes itself when the future it is given completes.
Future<T> readInPersonBusy<T>(
  ProviderContainer container,
  Future<T> Function() read, {
  required void Function(Future<void> done) show,
}) async {
  final reading = container.read(inPersonReadingProvider.notifier)..set(true);
  final done = Completer<void>();
  final timer = Timer(inPersonReadBusyAfter, () => show(done.future));
  try {
    return await read();
  } finally {
    timer.cancel();
    done.complete();
    reading.set(false);
  }
}

/// Holds a dialog open until [done]: no Back, no Esc. It then removes its own route, whatever
/// opened over it.
class InPersonReadBusy extends StatefulWidget {
  const InPersonReadBusy({super.key, required this.done, required this.child});

  final Future<void> done;
  final Widget child;

  @override
  State<InPersonReadBusy> createState() => _InPersonReadBusyState();
}

class _InPersonReadBusyState extends State<InPersonReadBusy> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.done.whenComplete(_close));
  }

  void _close() {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route != null && route.isActive) Navigator.of(context).removeRoute(route);
  }

  @override
  Widget build(BuildContext context) => PopScope(canPop: false, child: widget.child);
}
