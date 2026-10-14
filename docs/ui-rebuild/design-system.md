# ALMA agent design system

The replacement desktop UI foundation lives in `lib/design_system`. Its aviation
dashboard uses original 3D artwork, plane animations, a cobalt palette and Plus
Jakarta Sans with Noto Sans Arabic. The standalone catalog displays sample data and does not initialize
production repositories, authentication, notifications or calling services.

## Open the interactive catalog

Run from the desktop repository:

```sh
flutter run -d macos -t lib/design_preview.dart
```

Select Dashboard, Inquiries, Deals, Calls or the design library pages
from the catalog navigation. Use the language and appearance controls in the
header to inspect Arabic and English and both themes. Replay takeoff with the
aircraft control, and switch pages to inspect aircraft transitions. The agent preview supports
search, switching inquiries, retaining independent drafts and sending local
sample replies. Calling, transfer and feedback actions are labeled preview
interactions; they do not perform customer operations.

## Test the live macOS release

The production entry point `lib/main.dart` now uses the aviation design system.
Its routes render the new screens in `lib/presentation`: sign-in and account
recovery, connection settings, dashboard, inquiries, deals, calls, notifications,
profile, password changes and updates. Production screens use the existing CRM
repositories, use cases, persisted authentication, Reverb subscriptions, calling
and compliance services. They contain no catalog fixtures.

The original Alma logo is used in the sign-in screen, launch screen and sidebar.
Arabic, English, saved appearance preferences, reduced motion and plane
transitions apply to the live interface. Controllers retain customer drafts and
attachments across navigation; a completed send clears only its own draft.
Media paths resolve against the configured server. Download authentication is
restricted to that server’s origin, including across redirects.

Build the release from the repository:

```sh
flutter build macos --release -t lib/main.dart --build-number=20261014 --no-pub
```

The application bundle is `build/macos/Build/Products/Release/ALMA CRM.app`.
The local test package is copied to `build/test-release/`; it is not published
as an update or installed over an existing application. Sign in with an agency
account and use Connection settings if the agency has a custom server.

The integrated application passes all 33 repository tests and Flutter analysis.
The macOS release builds for Apple Silicon and Intel, and its bundle signature
passes `codesign --verify --deep --strict`. New workflow tests cover repository
data, login validation, failed sends, draft isolation during an in-flight send,
media authentication boundaries and all seven workspace pages in both languages
at 1280 by 720 with 150 percent text scaling.

The standalone catalog remains available through `lib/design_preview.dart`.
Legacy presentation source is no longer routed by the app and remains in the
repository for a separate deletion audit. Live customer operations require
account testing: automated tests use fake repositories and do not send customer
messages, change live deals or place real calls.

## Token source and component API

[`design/agent-tokens.json`](../../design/agent-tokens.json) is the canonical
versioned source. It defines primitive colors, semantic theme aliases, spacing,
dimensions, type sizes, radii, motion and font families. Regenerate Flutter
constants after editing it:

```sh
python3 tool/generate_agent_tokens.py
dart format lib/design_system/foundation/agent_tokens.g.dart
```

`AgentTheme.build` creates a theme for brightness and locale. `AgentPalette`
provides semantic colors through a theme extension. `AgentTypography` supplies
language-aware styles and tabular numerals. New screens should consume these
APIs instead of raw color values or old presentation utilities.

| Component | Implemented behavior |
| --- | --- |
| `AgentButton` | Primary, secondary, quiet and danger actions; busy state blocks submission; visible keyboard focus; reduced-motion feedback. |
| `AgentTextField` | Persistent visible label, accessible field name, hint, validation, helper text, multiline input and caller-owned controller. |
| `AgentStatusBadge` | Explicit label with an icon and semantic color, without duplicate screen-reader content. |
| `AgentNotice` | Task-specific status, explanatory text and optional recovery action; accessible live region. |
| `AgentPanel` | Quiet surface and structural border with directional padding support. |
| `AgentAvatar` | Caller-provided initials, with identity supplied by the adjacent customer label. |
| `AgentInquiryRow` | Keyboard activation, visible focus, selected semantics, customer identity, title, snippet and status. |
| `AgentMessageBubble` | Direction-aware placement, readable message width and timestamp label. |

The remaining component work includes tables, filters, pagination, attachment
previews, selection menus, dialogs, resizable panes and additional catalog examples. The catalog is a reviewable starting point for those components.

## Validation

On 14 October 2026, all 27 repository tests passed and `flutter analyze --no-pub`
reported no issues. The catalog built for macOS in debug mode. The live application also builds in macOS release mode. New tests verify
text and status contrast of at least 4.5:1, control and focus contrast of at least
3:1, keyboard activation, validation retaining entered values, busy submission
blocking, reduced-motion behavior, independent sample drafts and English/Arabic
layout at 1280 by 720, 1440 by 900 and 1920 by 1080 with 150 percent text scaling.

English, Arabic and dark-theme screenshots were rendered using the packaged
fonts and inspected. The capture test also loads Material Icons so its screenshots
represent the icon glyphs used by the native preview. Generated screenshots live
in `build/ui-rebuild-previews/` and are intentionally outside version control.

## Original 3D assets and motion

The built-in imagegen tool produced three matching transparent PNG assets in
`assets/images/aviation/`: `plane-v2.png`, `headset-v2.png` and `luggage-v2.png`.
The final prompts and saved paths are in
[the asset manifest](../../design/aviation-assets.json). The illustrations are
local Flutter assets; decorative images are excluded from screen-reader content.

`TakeoffAircraft` implements a finite entrance and replay. `FlightTransition`
adds a short plane sweep on page navigation while preserving pointer input.
Both mirror for Arabic and respect reduced-motion settings. Summary numbers,
chart bars and hover feedback also animate. A recorded Flutter preview is saved
in `build/ui-rebuild-previews/aviation-motion.gif`.

## Research board

The metadata and canonical Mobbin links are versioned. Full-resolution reference
screenshots remain locally in `docs/ui-rebuild/reference-images/`, excluded from
Git. Image URLs supplied by Mobbin expire after 30 days; the downloaded images
are the local reference source.

Regenerate the HTML board with `python3 tool/build_mobbin_board.py`. Open
`docs/ui-rebuild/research-board.html` locally, or serve that directory to review
the filters and enlarge references. The board is a research artifact and does
not define the finished ALMA UI.
