// SPDX-License-Identifier: Apache-2.0
/// `rates_file.dart` in the browser: no folder, so no file.
library;

import 'rates_cache.dart' show RatesFile;

/// No file in the browser: the cache stays in memory.
RatesFile? defaultRatesFile() => null;
