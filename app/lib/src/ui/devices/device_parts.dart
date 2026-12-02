// SPDX-License-Identifier: Apache-2.0
/// The phone's linked devices pieces shared by its screens: the "seen" line, why a link failed,
/// the rename and confirm dialogs, the Epicbox-off line, and the quiet offer to link.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../advanced.dart' show NetworkModeRestricted;
import '../../devices/device_model.dart';
import '../../devices/device_service.dart';
import '../../devices/invite_links_api.dart';
import '../../devices/phone_devices.dart';
import '../../l10n.dart';
import '../../providers.dart';
import '../../settings.dart' show networkModeProvider;
import '../app_dialog.dart';
import '../badge.dart';
import '../inline_button.dart';
import '../theme/tokens.dart';
import 'link_device_screen.dart';
import 'linked_devices_screen.dart' show LinkedDevicesScreen;

/// "seen 2 min ago" for [at], or "not seen yet".
String deviceSeenLine(AppLocalizations l, DateTime? at, DateTime now) {
  if (at == null) return l.devicesNotSeen;
  final d = now.difference(at);
  if (d.inMinutes < 1) return l.devicesSeenNow;
  if (d.inHours < 1) return l.devicesSeenMinutes(d.inMinutes);
  if (d.inDays < 1) return l.devicesSeenHours(d.inHours);
  return l.devicesSeenDays(d.inDays);
}

/// Why a link did not complete, in a sentence ([name]: the other device, when known).
String linkFailureText(AppLocalizations l, LinkFailure f, [String? name]) => switch (f) {
  LinkFailure.invalidCode => l.linkFailInvalid,
  LinkFailure.expired => l.linkFailExpired,
  LinkFailure.notFound => l.linkFailNotFound,
  LinkFailure.ownCode => l.linkFailOwn,
  LinkFailure.otherWallet => l.linkFailOtherWallet,
  LinkFailure.otherWalletCode => l.linkFailOtherWalletCode,
  // The other device stopped: the same line as not reached, with Retry.
  LinkFailure.cancelled => l.linkFailUnreachable,
  LinkFailure.tooMany => l.linkFailTooMany,
  LinkFailure.full => l.linkFailFull(name ?? l.deskDevTheOther),
  LinkFailure.update => l.linkFailUpdate,
  LinkFailure.updateOther => l.linkFailUpdateOther(name ?? l.deskDevTheOther),
  LinkFailure.unreachable => l.linkFailUnreachable,
  LinkFailure.unsupported => l.devicesUnsupported,
};

/// The icon of a device by its kind; a generic one while its kind is not known.
IconData deviceIcon(DeviceKind? kind) => switch (kind) {
  DeviceKind.phone => Icons.smartphone,
  DeviceKind.desktop => Icons.computer_outlined,
  null => Icons.devices_outlined,
};

/// The servers a new link proposes here: the link's set, else this wallet's server and the
/// settings' next link server.
List<String> phoneLinkServers(WidgetRef ref) {
  final config = ref.read(walletConfigProvider);
  final defaults = config == null
      ? const <String>[]
      : defaultLinkServers(ownHost: config.epicboxDomain, ownPort: config.epicboxPort);
  return ref.read(deviceServiceProvider)?.linkServers(defaults) ?? defaults;
}

/// Node only or Kill switch is on: mailboxes are off, so the devices do not sync.
final phoneDevicesOfflineProvider = Provider<bool>((ref) => ref.watch(networkModeProvider).restricted);

/// A name, typed in a dialog; null when cancelled.
Future<String?> askDeviceName(BuildContext context, String initial) =>
    showAppDialog<String>(context, builder: (_) => _NameDialog(initial: initial));

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppDialog(
      title: l.devicesRename,
      icon: Icons.edit_outlined,
      body: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 48,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _done(),
        decoration: InputDecoration(labelText: l.devicesNameLabel, border: const OutlineInputBorder()),
      ),
      actions: [
        DialogButton.secondary(label: l.commonCancel, onPressed: () => Navigator.pop(context)),
        DialogButton.primary(label: l.commonSave, onPressed: _done),
      ],
    );
  }
}

/// A yes/no question whose yes is [action] (and whose no is [cancel], Cancel by default), in
/// the risk tone when [risky]; [icon] is the dialog's glyph (a device by default).
Future<bool> confirmDeviceAction(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  String? cancel,
  bool risky = false,
  IconData? icon,
}) => confirmAppDialog(
  context,
  title: title,
  icon: icon ?? Icons.devices_outlined,
  tone: risky ? DialogTone.risk : DialogTone.neutral,
  description: body,
  cancelLabel: cancel ?? context.l10n.commonCancel,
  confirmLabel: action,
  risk: risky,
);

/// Registers the handler of an incoming device invite (an `epiccash://device-link/…` or
/// `https://…/link#…` link the system opened): Link a device with its confirm step. A link
/// never links by itself.
void registerPhoneDeviceInviteHandler() => registerInviteHandler(InviteKind.deviceLink, _openDeviceInvite);

/// Takes the handler out again (Linked devices turned off): a device link then opens nothing.
void unregisterPhoneDeviceInviteHandler() => unregisterInviteHandler(InviteKind.deviceLink, _openDeviceInvite);

Future<void> _openDeviceInvite(BuildContext context, InviteLink link) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LinkDeviceScreen(code: link.invite, confirm: true)));

/// Opens Link a device, with [code] answered at once when a scan or a paste brought one.
Future<void> openLinkDevice(BuildContext context, WidgetRef ref, {String? code}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LinkDeviceScreen(code: code)));

/// The quiet offer: one line and Link a device, with the Experiment badge. Shown where the
/// problem linking solves shows (the end of a restore, a payment from another device), and only
/// while Linked devices is on (it is unless the user turned it off). With a device linked
/// already, a payment's offer shows only for one the linked device said is none of its own
/// ([thirdInstall]): a third device holds this wallet, and the line says so, with the way to
/// Linked devices.
class LinkDeviceOffer extends ConsumerWidget {
  const LinkDeviceOffer({super.key, required this.text, this.thirdInstall});

  final String text;

  /// For the details of a payment another install made: whether the linked device said it is
  /// none of its payments. Null elsewhere.
  final bool? thirdInstall;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    if (!ref.watch(linkedDevicesOnProvider)) return const SizedBox.shrink();
    final devices = ref.watch(phoneDevices.devices);
    final linked = devices.isNotEmpty;
    // With a device linked, only a payment the linked device disowned shows the offer: the end of
    // a restore, or a payment it has not answered for yet, offers nothing.
    if (linked && thirdInstall != true) return const SizedBox.shrink();
    return Column(
      key: const ValueKey('link-device-offer'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(linked ? l.offerLinkThird(devices.first.name) : text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: t.dim)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            InlineTextButton(
              key: const ValueKey('link-device-offer-button'),
              icon: const Icon(Icons.devices_outlined),
              child: Text(linked ? l.expLinkedDevices : l.devicesLink),
              onPressed: () => linked
                  ? Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LinkedDevicesScreen()))
                  : openLinkDevice(context, ref),
            ),
            EBadge(l.settingsExperimentTag),
          ],
        ),
      ],
    );
  }
}
