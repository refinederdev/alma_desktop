# ALMA desktop UI rebuild for travel agents

Rebuild the complete desktop presentation layer from a fresh design system,
grounded in Mobbin screen and flow research. Travel agents need to respond to
inquiries, retain customer context, manage deal ownership and follow up quickly
through WhatsApp messages and calls. The existing UI is excluded from visual
research and design decisions.

Work branch: `design/travel-agent-ui-rebuild`. Started 14 October 2026.

## Current stage

The branch, functional audit and initial Mobbin MCP research are complete.
The research covers 64 screen results and six flows. The aviation dashboard,
original 3D assets, plane animations, semantic tokens, English and Arabic
typography and component set are implemented in an interactive catalog. Production screen replacement,
backend integration and legacy removal are the next stages.

Read [the research findings](research-findings.md), inspect
[the local reference board](research-board.html), or run
[the design system catalog](design-system.md). No existing screen has been
removed yet.

Research must use Mobbin MCP. Public marketing pages do not count as screen
research. Record inspected screen and flow URLs, rather than attributing imagined
patterns to products. See [the research plan](mobbin-research-plan.json).

## Product scope and workflow evidence

The desktop repository is a Flutter application, `alma_desktop`. Its domain and
controller code provide the following capabilities. These are functional
requirements, not visual references.

| Agent task | Existing contract | Rebuild requirement |
| --- | --- | --- |
| Start a shift | Attendance status, check in and check out, daily and weekly totals | Make shift status visible without dominating customer work. |
| Find an inquiry | Paginated open, won and lost deals; contact name, phone, title and notes | Make finding and resuming an inquiry fast. Preserve search and pagination. |
| Reply to a customer | Paginated deal messages, live updates, text and media sending, company locations | Keep conversation, recipient and account context visible while composing. |
| Review customer history | Full contact history with permission checks and source deal metadata | Distinguish the selected deal from messages belonging to earlier deals. |
| Correct a message | Edit and delete with provider and ownership restrictions | Surface available actions and keep failed edits recoverable. |
| Transfer an inquiry | Agent lookup and deal assignment | Show the current owner and confirm successful transfer from the server result. |
| Update a deal | Contact name, title, notes and open, won or lost status | Keep edits close to customer context and preserve server status values. |
| Review payments | Deal total paid and pending payment count | Present available payment context accurately. |
| Call a customer | Account sessions, permission requests, outbound calls, inbound calls, mute and hang up | Support the complete call lifecycle and interruptions across navigation. |
| Review calls | Paginated history with session, direction and status filters | Make missed and failed calls easy to identify and reopen. |
| Review activity | Deal and message statistics, message timeline, attendance aggregates | Use operational information that helps an agent act. |
| Manage account | Email or phone sign-in, profile update, language, theme, logout | Preserve authentication, identity and session behavior. |
| Maintain the desktop app | Server configuration, app update check and install, startup and notifications | Replace supporting screens and all feedback surfaces as part of the same system. |

Sources: `lib/features/main/domain/repositories/main_repository.dart`,
`lib/features/main/domain/entities/deal.dart`,
`lib/features/main/domain/entities/deal_message.dart`,
`lib/features/main/presentation/controllers/`,
`lib/features/calls/domain/`, `lib/features/calls/presentation/controllers/`,
`lib/features/auth/domain/` and `lib/core/config/app_routes.dart`.

Flight search, ticket issuance, structured itineraries, passports, supplier
inventory and payment processing are outside the inspected desktop contracts.
If research suggests these patterns, record them as potential extensions rather
than expose controls that imply those features already work. A won deal must not
be relabeled as an issued ticket without a corresponding domain contract.

## Proposed agent journey

This journey is a working hypothesis to evaluate against Mobbin references and
the application's real capabilities.

1. **Start work.** Sign in, identify the active agency account and check shift
   status. Return to the last relevant workspace when available.
2. **Triage inquiries.** Find a customer by name, phone or deal title. Distinguish
   unread activity, ownership and deal status. Keep list position when opening
   and closing customer context.
3. **Understand the request.** Read the conversation alongside customer details,
   deal notes, owner and payment summary. Access permitted earlier history.
4. **Respond.** Compose text, attach documents or media, share an agency location,
   or call through the correct WhatsApp account. Show sending and failure states.
5. **Advance the inquiry.** Edit notes, update status or transfer ownership.
   Preserve customer context after the action and show its actual result.
6. **Follow up.** Revisit open inquiries and missed calls. Use the available
   timestamps and payment context; introduce due dates only with a real contract.
7. **Finish work.** Review activity, check out and sign out as needed.

## Research and build sequence

### 1 Research Mobbin screens and complete flows

Research desktop and web workspaces first. Inspect mobile travel examples only
for domain vocabulary and transaction clarity. Search across inboxes, CRM lists,
customer details, dense tables, board views, call interfaces, attachments,
notifications, settings and sign-in flows.

For each task family, compare at least two relevant products when results exist,
and inspect the transition plus its success, empty or failure state. Aim for
40 to 60 relevant screens across the eight research groups in the JSON plan;
quality and task relevance take precedence over the count. Confirm candidate
products are present in Mobbin before treating them as references.

Deliver an evidence matrix containing exact Mobbin links, inspected states,
useful interaction principles, patterns to reject, and the ALMA task each
principle supports. Separate observed behavior from interpretation. Finish with
two coherent layout directions and a reasoned selection for agent work.

Completion: each priority task has inspected evidence and a documented design
decision. No findings rely on the current ALMA presentation.

### 2 Define the design system and typography

Build primitive tokens, semantic tokens and component tokens before screens.
Choose a fresh palette after the research. Define canvas, surface, text, border,
focus, selection, primary action and semantic status colors, with light and dark
themes. Never use color alone for deal or call status.

Specify Latin and Arabic typography together, including a readable dense body
style, labels, headings, numeric values, line height, weight and fallback fonts.
Verify font licensing and package the selected font assets. Define spacing,
control sizes, radii, elevation, icon rules, motion and density settings. Use
logical Flutter dimensions rather than scaling the entire interface to a fixed
artboard.

Document desktop breakpoints for 1280 by 720, 1440 by 900 and 1920 by 1080.
Validate increased text size and both writing directions. Mirror layout using
directional APIs while preserving readable phone numbers and mixed-script text.
Measure text and control contrast and specify visible keyboard focus.

Completion: a versioned token source, Flutter theme, typography specimen and
interactive foundation gallery, with no imports from the old theme or widgets.

### 3 Build and verify reusable components

Build buttons, icon actions, text and phone fields, search, select menus, tabs,
filters, badges, avatars, list rows, tables, pagination, split panes, navigation,
dialogs, detail panels, tooltips, notices and loading, empty and error states.
Then build customer summaries, deal rows and cards, message bubbles, a composer,
attachment previews, ownership controls, payment summaries and call controls.

Every interactive component needs default, hover, focus, pressed, disabled and
busy states where applicable. Verify keyboard use, Arabic and English, long
content and text scaling in a gallery. Component APIs accept data and callbacks;
widgets must not perform repository requests directly.

Completion: the gallery demonstrates all required variants and states; relevant
interaction and layout tests pass before screens consume the components.

### 4 Build the new shell and primary customer workflow

Implement a fresh workspace shell, navigation and responsive pane behavior.
Build inquiry list, conversation and customer context as the first complete
workflow. Evaluate whether customer context should be a persistent pane or a
detail panel at smaller desktop widths using the selected research direction.

Connect existing use cases through view models or controller adapters. Preserve
pagination, real-time ordering, selected customer identity, permission handling,
attachment validation and per-customer draft behavior. Any new draft or keyboard
shortcut behavior needs an explicit interaction contract and tests.

Completion: a real agent can find an inquiry, read context, reply, attach a file,
update notes and transfer ownership using the new presentation.

### 5 Rebuild deals calls and operational screens

Implement deals with open, won and lost state, editing and ownership transfer.
Choose list and board presentation according to the research. Rebuild call
history, dialer, permission requests, incoming call, active call and call failure
surfaces. Make the active call visible across workspace navigation.

Rebuild operational overview, shift attendance and notifications using available
data. Include loading, partial failure, stale connection, zero results and retry
states. Any preview fixtures must visibly say they contain sample data.

Completion: core customer work and every call state are covered by the new UI,
with successful and failed operations verified against the existing contracts.

### 6 Rebuild entry account and maintenance flows

Replace startup, sign-in, profile, language and appearance controls, server
configuration, updates, logout and shared feedback surfaces. Audit password
recovery and other route constants: several are declared but their routes are
commented out. Restore a flow only after its complete navigation and API contract
are verified; avoid dead links.

Completion: no route or supporting dialog reachable by an agent renders old UI.

### 7 Remove the legacy presentation and verify the whole app

Retire old views, widgets, theme, style utilities and decorative assets after
their replacement paths work. Extract rendering from controllers rather than
deleting business logic with the UI. The baseline inventory in
[presentation inventory](presentation-inventory.json) tracks the removal scope.

Audit imports and references so no replacement screen consumes old visual
tokens, old widget classes or old markup. Update the application theme and route
entry points to the new system and remove migration scaffolding. Retain domain,
data, repository and service behavior unless a functional correction requires a
separate change.

Verify English and Arabic, light and dark themes, long names, mixed scripts,
empty accounts, network failures, real-time updates, multi-account calling,
permission failures, sign-out during a call, draft retention and repeated
navigation. Review screenshots at the three desktop sizes and increased text
size. Run the existing localization, notification and calling contract tests,
new workflow tests and Flutter analysis, then build macOS and the supported
release platforms available in the environment.

Completion: the entire reachable presentation is new, existing agent capabilities
remain functional, and any integration differences are recorded.

## Research access

Mobbin's [official CLI setup](https://docs.mobbin.com/mcp/clients/codex-cli)
specifies the endpoint and OAuth login. Its
[desktop setup](https://docs.mobbin.com/mcp/clients/codex-app) also supports a
Mobbin connection through ChatGPT. The connection is authenticated and its screen
and flow tools were used for this research.
