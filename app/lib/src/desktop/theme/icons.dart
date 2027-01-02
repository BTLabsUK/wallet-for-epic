// SPDX-License-Identifier: Apache-2.0
import 'package:material_ui/material_ui.dart';
import '../../ui/method_icons.dart';

export '../../ui/method_icons.dart';
import '../../ui/status_icons.dart';

/// The desktop icon set: one outlined Material symbol per meaning, named as the Electron
/// wallet's sprite names them (`src/components/modern/ui/icons.js`), so a screen never picks
/// a glyph ad hoc. Sizes come from `Ctl.iconSm`/`icon`/`iconLg`.
abstract final class EIcons {
  static const home = Icons.home_outlined;
  static const activity = Icons.format_list_bulleted;
  static const send = Icons.north_east;
  static const receive = Icons.south_west;
  static const contacts = Icons.people_outline;
  static const settings = Icons.settings_outlined;

  // Invoices: a request this wallet sends, an invoice it pays; pairing trust (one drawing
  // with the phone's).
  static const request = Icons.request_quote_outlined;
  static const invoice = Icons.receipt_long_outlined;
  static const trusted = EpicGlyphs.verified;
  static const paired = EpicGlyphs.paired;
  static const keysChanged = EpicGlyphs.keysChanged;
  static const sealed = EpicGlyphs.sealed;
  static const prototype = Icons.science_outlined;
  static const lock = Icons.lock_outline;
  static const lockOpen = Icons.lock_open_outlined;
  // Touch ID and Windows Hello alike: no finger, since Hello also takes a face or the PIN.
  static const biometric = Icons.verified_user_outlined;
  static const swap = Icons.swap_horiz;
  static const eye = Icons.visibility_outlined;
  static const eyeOff = Icons.visibility_off_outlined;
  static const copy = Icons.content_copy_outlined;
  static const check = Icons.check;
  static const close = Icons.close;
  static const chevronRight = Icons.chevron_right;
  static const chevronDown = Icons.expand_more;
  static const chevronLeft = Icons.chevron_left;
  static const unfoldMore = Icons.unfold_more;
  static const unfoldLess = Icons.unfold_less;
  static const arrowLeft = Icons.arrow_back;
  static const arrowUp = Icons.arrow_upward;
  static const arrowDown = Icons.arrow_downward;
  static const search = Icons.search;
  static const file = MethodIcons.file;
  static const fileUp = Icons.upload_file_outlined;
  static const fileDown = Icons.file_download_outlined;
  static const qr = MethodIcons.qr;
  static const server = EpicGlyphs.node;
  static const node = EpicGlyphs.node;
  static const antenna = Icons.cell_tower;
  // One glyph per receive/send method, shared with the phone.
  static const epicbox = MethodIcons.epicbox;
  static const mailboxes = EpicGlyphs.mailboxes;
  static const http = MethodIcons.http;
  static const tor = MethodIcons.tor;
  static const link = MethodIcons.link;
  static const refresh = Icons.refresh;
  static const info = Icons.info_outline;
  static const alert = Icons.warning_amber_outlined;
  static const error = Icons.error_outline;
  static const plus = Icons.add;
  static const external = Icons.open_in_new;
  static const shield = Icons.shield_outlined;
  // Network & privacy: the phone's hub glyph for the same page (settingsSectionIcon).
  static const network = Icons.hub_outlined;
  static const key = Icons.key_outlined;
  static const cancel = Icons.block;
  static const clock = Icons.schedule;
  static const calendar = Icons.calendar_today_outlined;
  static const folder = Icons.folder_outlined;
  static const folderOpen = Icons.folder_open_outlined;
  static const translate = Icons.translate;
  static const palette = Icons.palette_outlined;
  static const help = Icons.help_outline;
  static const offline = Icons.wifi_off_outlined;
  static const scan = Icons.manage_search;
  static const user = Icons.person_outline;
  static const userPlus = Icons.person_add_alt_outlined;
  static const dots = Icons.more_horiz;
  static const pencil = Icons.edit_outlined;
  static const trash = Icons.delete_outline;
  static const web = Icons.public;
  static const keyboard = Icons.keyboard_outlined;
  static const words = Icons.abc;
  static const automatic = Icons.bolt;
  static const chat = Icons.forum_outlined;
  static const wallet = Icons.account_balance_wallet_outlined;
  static const devices = Icons.devices_outlined;
  static const computer = Icons.computer_outlined;
  static const phone = Icons.smartphone_outlined;
  static const coins = Icons.toll_outlined;
  static const split = Icons.call_split;
  static const merge = Icons.merge;
  static const sync = Icons.sync;
  static const logout = Icons.logout;
  static const backup = Icons.backup_outlined;
  static const proof = Icons.verified_outlined;
  static const filter = Icons.filter_list;
  static const bell = Icons.notifications_none;
  static const upload = Icons.upload;
  static const download = Icons.download;
  static const table = Icons.table_chart_outlined;
  static const archive = Icons.inventory_2_outlined;
  static const history = Icons.history;
  static const star = Icons.star;
  static const starOutline = Icons.star_outline;
  static const themeSystem = Icons.brightness_auto_outlined;
  static const moon = Icons.dark_mode_outlined;
  static const sun = Icons.light_mode_outlined;
  static const tune = Icons.tune;
  static const paste = Icons.content_paste;
  static const note = Icons.sticky_note_2_outlined;
  static const restart = Icons.restart_alt;
  static const monitor = Icons.monitor_outlined;
  static const book = Icons.menu_book_outlined;
  static const lanOff = Icons.portable_wifi_off;
  static const sand = Icons.hourglass_empty;
  static const log = Icons.receipt_long_outlined;
  static const github = Icons.code;
  static const bug = Icons.bug_report_outlined;
  static const stop = Icons.stop_circle_outlined;
  static const okCircle = Icons.check_circle_outline;
  static const closeCircle = Icons.cancel_outlined;
  static const minusCircle = Icons.remove_circle_outline;
  static const camera = Icons.photo_camera_outlined;
}
