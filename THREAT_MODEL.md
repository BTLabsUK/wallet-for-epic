# Threat model

What BT Wallet protects, against whom, and where the limits are. The wallet
engine is [LEPIC](https://github.com/BTLabsUK/lepic). Statements about it refer to the version this app
pins (`tools/lepic.rev`). Report anything that breaks a promise below as SECURITY.md describes.

This document describes design limits as of the date of the pinned version. It is not a guarantee.

## What we protect

1. **Funds.** Nobody but the wallet's owner can spend them, and a payment goes to the party the user meant.
2. **The recovery phrase and keys.** They never leave the device unencrypted, except when the user shows or
   copies the phrase.
3. **The payment the user approves is the payment that is made**: amount, fee and recipient.
4. **Updates.** An installed app only installs builds that BT Labs signed.
5. **Privacy**, as far as the Epic Cash protocol allows it: amounts and history stay on the device, and with
   Tor on, network traffic does not reveal the user's IP address.

## Who can do what

### The Epicbox relay

The relay passes slates between wallets. Its protocol is inherited from the reference Epic Cash wallet and
kept unchanged for compatibility:

- Messages are encrypted end to end: static-static ECDH between the two wallet addresses, then
  PBKDF2-SHA512, then ChaCha20-Poly1305. The PBKDF2 step takes an ECDH shared secret as input, not a password.
- There is no forward secrecy. Whoever later learns a wallet's address key can read its past messages.
- The relay cannot read or change a slate. It **can** drop, delay, reorder or redeliver messages: the
  protocol has no sequence numbers. The wallet ignores repeats of the same slate and stage.
- Subscription signatures are not bound to the relay's name or to a time.
- The relay sees which addresses talk to each other, when, and how much data they send. Without Tor it also
  sees the user's IP address.

### The node

The wallet asks a node (the first one in its server list, `node.epiccash.com` by default, or one the user sets) about the chain.

- A lying node **cannot steal funds**: every transaction is built and signed on the device.
- It **can** hide or fake confirmations, hide incoming payments, refuse to post a transaction, and see the
  user's IP address without Tor.
- The wallet checks node answers for plausibility, but does not cross-check a second node or verify headers
  and proof of work. A user who needs that should run their own node.

### The network: Wi-Fi, a router, the ISP

- Epicbox, the node, updates and https sends use TLS (rustls with the web PKI) or Tor. TLS is required for remote nodes and relays. Plain `http://` is allowed only to a node on the local network.
- **Plain `http://` sends.** The app can send to a plain `http://` wallet address, which the reference
  Epic Cash wallet needs. In Mimblewimble the sender's first slate goes to whoever answers, so **anyone on
  the network path can receive that payment instead of the recipient**. Use https://, an onion or Epicbox
  where the recipient has one. While Tor is on, plain `http://` sends to another device are off.
- **Tor.** With Tor on, the wallet's traffic goes through Tor, and names are resolved inside Tor. If Tor is
  wanted but cannot run, the wallet stops, not falls back to the open internet.

### Another app on the same phone

- Android keeps the app's files private. Backups are off (`allowBackup=false`, every domain excluded). No
  services, receivers or providers are exported.
- The onion service's local listener and the optional "Link · HTTP" listener accept slates from anyone who
  can reach them. On the phone, Link · HTTP listens only on networks the user trusts. They cannot take funds: a received slate can only pay *to* the wallet. They can add pending
  "received" entries, which are capped, expire, and are shown apart from receives the user started.
- A copied recovery phrase is marked sensitive (Android 13+) and cleared from the clipboard after a short
  time.

### A thief with the phone

- The wallet is locked by a 6-digit PIN, with waits after wrong PINs. The failure is counted before each try,
  so killing the app does not reset the count.
- The wallet's own password is random (256 bits) and is sealed under the PIN with Argon2id
  (64 MiB, t=3).
- On Android the PIN key and the failure count are sealed by a non-exportable Keystore key (StrongBox
  where the phone has one), so a copy of the app's store taken off the phone cannot be searched for the PIN.
- **Limit.** Code running inside the app on a rooted phone can still ask the Keystore to unseal the key and
  then try every PIN offline. A passphrase instead of the PIN (Settings)
  closes this. Other platforms keep the sealed text in the system's secure storage without that extra layer.
- A wallet made on a phone has no PIN until its first send or until the user sets one. Until then the app
  opens without a check, a random secret in the Keystore or Keychain unlocks the wallet, and showing the
  phrase, setting a PIN and deleting the wallet ask for the phone's screen lock. On a phone without a screen
  lock, showing the phrase asks for a new PIN first, and deleting asks only for its usual confirmation.
- Until the recovery phrase is saved, such a wallet keeps a copy of its PIN in the same storage, so a
  forgotten PIN can be replaced with the phone's screen lock. Saving the phrase deletes the copy.
- **Limit.** The screen lock is checked by the app, not by the Keystore. Whoever can unlock the phone, or run
  code inside the app on a rooted phone, can open a wallet in either state.
- **Screenshots of the recovery phrase are allowed, on purpose**: many people keep their phrase that way.
  Screenshots may sync to cloud photo libraries. Keep the phrase offline if that matters to you. The app hides
  its content in the app switcher (Recents).

### Malware on the computer

- Desktop wallets are protected by a password (at least 8 characters), which seals the seed with Argon2id
  and XChaCha20-Poly1305.
- Malware that runs as the user can capture that password as it is typed, or read the wallet while it is open.
  No software wallet defends against that.
- The wallet database holds amounts, outputs, history and counterparty addresses. On Windows, Android and
  Linux it is encrypted at rest with a key derived from the wallet seed. On macOS and iOS this document makes
  no statement about database encryption. On Linux and macOS the data folder is readable only by its owner.
  On Windows it is restricted to its owner.

### Contacts and pairing

- Slates to a paired contact sent by file or paste travel sealed to that contact's key (HPKE, RFC 9180) and
  signed by the sender (Ed25519, bound to the recipient key). Only that contact can open them, and a party
  that is not the contact is refused (LEPIC RFC 0002).
- **Pairing** compares a short code (SAS with a commitment from the inviter). Skipping the comparison ("Skip") leaves the contact trusted on
  first use. The short code gives limited protection against a man in the middle when pairing runs over relayed
  screenshots (LEPIC RFC 0002, §7.4–7.5). Compare the code over a channel you trust.

### The update channel and BT Labs itself

- Installed apps accept an update only from a manifest signed with Ed25519 (DSSE). The keys are compiled into
  the app in two ranks, and a higher rank can revoke a lower one. Manifests expire, and a persisted serial
  refuses rollbacks.
- The app checks the file's size and SHA-256 again right before installing, and Android also requires the
  same signing certificate as the installed app.
- What this does not cover:
  - Whoever holds the signing keys can ship an update. The rank-2 key is kept offline and is used only to revoke
    rank 1.
  - First-time downloads are not protected by the manifest. Compare the SHA-256 of the file you downloaded
    with the one on the release page.
  - The Windows installer is not yet Authenticode-signed, so Windows SmartScreen warns about it.
  - The builds are not yet reproducible by third parties.

## What we do not try to protect against

- A device whose operating system is compromised while the wallet is unlocked.
- Coercion of the owner.
- Chain-level privacy limits of Mimblewimble and Epic Cash: transaction graph analysis by observers of the
  network that relays transactions.
- Attacks on the Epic Cash node software, the consensus rules or the reference wallet. Report those to those
  projects.
