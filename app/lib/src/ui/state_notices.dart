// SPDX-License-Identifier: Apache-2.0
/// The notices that stand while a state of the wallet holds (the node or the Epicbox
/// server not answering, no mailbox reached, Tor not up yet), the same on the phone and the desktop: raised into Home's slot
/// ([noticeProvider]) once per spell, tagged, and cleared when the state ends. Closed, one waits
/// for the next spell. The spells live here, not in the screen raising them, so a screen
/// opened again does not bring a closed notice back.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notices.dart';

/// The tag of the node's notice: not answering, or no node in the list.
const String nodeDownNoticeTag = 'node-down';

/// The tag of the Epicbox server's notice: not answering, or blocked by this network.
const String epicboxDownNoticeTag = 'epicbox-down';

/// The tag of the notice while Tor only waits for Tor.
const String waitingForTorNoticeTag = 'waiting-for-tor';

/// The spells up now: per tag, the words its notice was raised with.
final stateNoticeSpellsProvider = NotifierProvider<StateNoticeSpells, Map<String, String>>(StateNoticeSpells.new);

class StateNoticeSpells extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  /// Follows the state of [tag]: [words] while it holds, null once it ended. [raise] shows the
  /// notice with [tag]; it runs at the start of a spell, and again when the words change while
  /// the notice is still up (the node's address, say).
  void follow(String tag, String? words, void Function() raise) {
    final notices = ref.read(noticeProvider.notifier);
    final was = state[tag];
    if (words == null) {
      if (was == null) return;
      state = {...state}..remove(tag);
      notices.dismissTag(tag);
      return;
    }
    if (was == words) return;
    final up = ref.read(noticeProvider).tagged(tag) != null;
    state = {...state, tag: words};
    // Closed in this spell: it waits for the next.
    if (was != null && !up) return;
    raise();
  }

  /// Ends the spell of [tag] without closing its notice: the next [follow] with words raises it
  /// again (the press that closed it did not end the state).
  void forget(String tag) {
    if (state.containsKey(tag)) state = {...state}..remove(tag);
  }
}
