// SPDX-License-Identifier: Apache-2.0
/// Which Epic chain the wallet talks to, on its own so settings code can name it without the
/// wallet's data types (`models.dart` exports it).
library;

/// Which Epic chain the wallet talks to. Selects consensus parameters and default ports.
enum Chain { mainnet, floonet, usernet }
