# Starter Kit — user app

The end-user app: the customer portal (a platform account, the business
directory, "my businesses", and inside a business its events — root
`docs/29` §6), plus the original workspace login and chat, still reachable
from the entry screen ("Sign in to a workspace").

An event's tabs are the modules the business has on for it, in the server's
order (root `docs/30` §3.3): Plan, Guests, Seating, Menu and Payments today.
A type the app does not know is skipped; a server that sends no `modules`
gets the three tabs of `docs/29`. The Menu tab chooses the menu, saves it as
a draft and sends it to the business; a dish with photos shows the first,
and tapping it opens a swipeable gallery (root `docs/31` §3). With a
per-guest course the Guests tab shows and changes each guest's dish.

The Payments tab (root `docs/31` §4) lists the event's charges and totals
and pays one by **simulation**: no money moves, the person picks the outcome
("Simulate a successful payment" / "Simulate a declined payment"), and the
app never asks for card or bank data. The tab and the pay dialog both say
so.

**Proposals and prospects** (root `docs/32` §5.1, §8). A business where the
person is only `interested` opens too once the platform gives its link a
`portal`: the person is then a *prospect*, and the home shows only what the
CRM lists for them, their proposals (or "Nothing here yet"); anything else
says it is available once they are a client. A proposal shows its lines,
totals, event, payment schedule and terms; "Open the PDF" downloads it with
the portal token and hands it to the platform (`open_filex`: the system's
PDF viewer on a phone, the default application on a desktop, a new tab on
the web). "Accept and sign" asks for the full name (prefilled with the
account's) and the box "I have read and accept this proposal and its
terms", shows the document's SHA-256 and sends it back, so the person signs
exactly what they were shown. When the acceptance makes them a client, the
business's home reads itself again and the list of businesses polls the
platform briefly until its link says `client` (the platform learns it by
webhook). A refusal (`proposal_changed`, `proposal_expired`,
`proposal_closed`, `date_taken`) is said in the app's words, and the
buttons stay busy until the proposal has been read again.

## Backends and `--dart-define`s

| Define | Default | What it is |
|---|---|---|
| `PLATFORM_URL` | `http://localhost:8010` | The platform API (accounts, directory, links, portal tokens). |
| `LOOPBACK_HOST` | empty | Replaces `localhost` / `127.0.0.1` in every URL the app uses — the platform's and the `api_base_url` / logo URLs the platform hands out. **Android emulator: `10.0.2.2`**, because `localhost` there is the emulator itself. A physical device: the computer's LAN address. |
| `PORTAL_TENANT_QUERY` | `true` in debug/profile, `false` in release | Appends `?tenant=<subdomain>` to every CRM portal call, for a local CRM that cannot tell tenants apart by host. |

```bash
flutter run                                              # desktop / iOS simulator / web
flutter run --dart-define=LOOPBACK_HOST=10.0.2.2        # Android emulator
flutter run --dart-define=PLATFORM_URL=https://platform.example.com --dart-define=PORTAL_TENANT_QUERY=false
```

The legacy workspace login still uses `ApiConfig` (`http://localhost:8006/api`).

## Localization

UI copy lives in `lib/l10n/app_{en,pt,es,fr}.arb` (generated into
`lib/l10n/generated/` by `flutter gen-l10n`, which also runs on `flutter pub
get`). The language follows the account's `locale`, or the device until
there is one; the language menu changes it at once (and the account's,
signed in).

Every call to a business's portal carries the app's language in
`Accept-Language` (root `docs/31` §2.3), so what the business wrote (menus,
dishes) comes back in it. The portal screens read what they show again when
the language changes (`ReloadOnLocaleChange`).

## Tests

```bash
flutter test                                             # unit + widget tests, no network
E2E_LIVE=1 flutter test test/live          # against the live stack: CRM `e2e` tenant, platform, Mailpit
```

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
