// SPDX-License-Identifier: Apache-2.0
/// `rates_file.dart` off the web.
library;

import 'dart:io';

import '../data_folder.dart';
import 'rates_cache.dart' show RatesFile;

/// The cache file's name in the data folder.
const String ratesCacheFileName = 'rates_cache.json';

/// The cache file `rates_cache.json` in the app's data folder.
RatesFile? defaultRatesFile() => const _DataFolderRatesFile();

class _DataFolderRatesFile implements RatesFile {
  const _DataFolderRatesFile();

  Future<File> _file() async => File('${(await appDataDirectory()).path}${Platform.pathSeparator}$ratesCacheFileName');

  @override
  Future<String?> read(int maxBytes) async {
    try {
      final f = await _file();
      if (!await f.exists() || await f.length() > maxBytes) return null;
      return await f.readAsString();
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(String text) async {
    final f = await _file();
    await f.parent.create(recursive: true);
    // Written aside and renamed in: a crash leaves the old file, never half of a new one.
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(text, flush: true);
    await tmp.rename(f.path);
  }
}
