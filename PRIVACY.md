# Privacy

NB Capital Mobile is built so that your financial data never needs to leave your phone. This is the short, binding
statement; the detailed audit is in [docs/audit/privacy.md](docs/audit/privacy.md) (Spanish).

## What the app does not do

* No account, sign-in, licence check or registration of any kind.
* It never asks for your bank username or password, does not connect to banks and cannot move money.
* No telemetry, analytics, crash reporting or usage tracking, including "anonymous" or opt-out variants.
* No advertising and no third-party SDK that reports to anyone.
* No log files: nothing about your money is written to the system log.
* No cloud backup: Android's automatic backup is disabled (`android:allowBackup="false"`).

## Where your data lives

Your records are stored in a single SQLite database inside the app's private storage. They leave the phone only if you
share a backup or a receipt, link your own computer, or turn on the NB Hub Mobile bridge.

## Connections to the internet

Every network connection is built in `lib/core/network/`, and an automated check rejects any HTTP client or socket
anywhere else. These are the only public destinations, and all of them start with a tap:

| Destination | When | What is sent |
|---|---|---|
| `open.er-api.com` | You update exchange rates | The currency code |
| `api.coingecko.com`, `stooq.com` | You update investment prices | The symbol. Never how much you have |
| `api.github.com`, `github.com` | Android only: you tap "Check for updates" | A request for the latest release |

## Your computer

Settings > NB Hub links the phone with NB Capital for desktop by scanning a one-time QR code. Sync runs only while the
app is open, over your local network with a pinned TLS certificate, without a public server or an account. Pairing
credentials are kept in the operating system's secure store, separately from your data and its backups. Unlinking
stops the connection and keeps the data on both devices.

## Reminders, widgets and NB Hub

* **Reminders and widgets** (Android) work on the phone, without internet. Discreet mode is on by default: they show no
  amounts and no names.
* **NB Hub Mobile** sees nothing until you turn it on in Settings. Amounts have their own switch, and account numbers
  are never shared. Only apps signed by NB Digital can read the bridge.

## App lock

You can ask the app to stay locked until Android confirms it is you, with your fingerprint, face or phone passcode.
Android does the check: the app never sees your fingerprint or passcode, only a yes or a no. The lock covers the app and
its preview in recent apps. It does not cover widgets or backups you export.

## Files, camera and photos

Bank statements and invoices are read on the phone. The password of a PDF is used to open it and is not stored. The
camera is used only to read a code or take your profile photo; frames are not stored. From your photos, the app
receives only the ones you choose.

## Other people's data

The Notebook and shared expenses hold names you write. You decide what to write and with whom you share a receipt or a
backup.

## Not financial advice

NB Capital Mobile organises what you write down. Its calculations are estimates, not financial, legal or tax advice.
