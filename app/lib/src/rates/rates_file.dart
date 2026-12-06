// SPDX-License-Identifier: Apache-2.0
/// Where the rates cache lives: `rates_cache.json` in the data folder. In the browser there is
/// no folder, and the cache is kept in memory only.
library;

export 'rates_file_io.dart' if (dart.library.js_interop) 'rates_file_web.dart';
