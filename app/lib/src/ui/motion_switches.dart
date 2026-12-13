// SPDX-License-Identifier: Apache-2.0
// Switches for the two loops that widget tests turn off in test/flutter_test_config.dart: a loop
// never lets `pumpAndSettle` settle. They live alone in this file so the test config, which every
// test compiles, imports nothing else of the app: a change to a screen then reaches only the
// tests that use it (tools/t affected). Only tests write them.

/// Whether a waiting tile's run travels (`common.dart`). Off in widget tests, where the tile
/// then shows the full current mark, as with reduced motion. The loader's own tests turn it on.
bool txEdgeRunMoves = true;

/// Whether the current marker's ring on Send's tracker pulses (`send_tracker.dart`). Off in
/// widget tests; reduced motion stops it too.
bool sendPulseMoves = true;

/// Whether the network step of a payment's progress animates (`kit/kit_steps.dart`). Off in
/// widget tests; reduced motion stops it too.
bool paymentNetworkMoves = true;

/// Whether a mailbox's ring breathes while it is not tried yet (`server_tile.dart`). Off in
/// widget tests; reduced motion stops it too.
bool mailboxRingPulses = true;

/// Whether the shell's tabs slide (`phone_tab_pager.dart`). Off in widget tests, where a tab is
/// the screen at once and the old one is gone, as with reduced motion. The pager's own tests turn
/// it on.
bool phoneTabsSlide = true;

/// Whether the picture of how a payment is posted plays (`help/posting_picture.dart`). Off in
/// widget tests, where it shows its still frame, as with reduced motion. Its own tests turn it on.
bool postingPictureMoves = true;

/// Whether the hexagon's side travels while the wallet works (`kit/kit_hexagon.dart`), and the
/// quiet wave leaves the mark while a sent payment waits (`first_payment/send_mark.dart`). Off in
/// widget tests.
bool sendHexagonMoves = true;
