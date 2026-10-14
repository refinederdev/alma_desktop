# Mobbin research and ALMA design direction

ALMA's new desktop UI opens with an aviation dashboard: a custom 3D aircraft,
cobalt actions, a midnight-blue sidebar, clear operational summaries and animated
flight paths. The dashboard leads into inquiries, deals and calls. The inquiry
workspace keeps the selected conversation and customer context together so
agents can act on what the overview shows.

Mobbin MCP research on 14 October 2026 covered 64 individual screen results and
six flows containing 21 additional screenshots. All 85 screenshots are saved
locally at their provided full-resolution image URLs. Findings describe visible
screens and transitions, rather than live product usability measurements.
[The result index](research-results.json) preserves the exact returned metadata.

## Screen evidence and decisions

[KAYAK's overview](https://mobbin.com/screens/38c39e03-cc27-43c1-b13f-fc3a856da8d2)
places illustration beside the main action, while
[Navan's trips screen](https://mobbin.com/screens/348c420b-e9da-49b7-a35f-daec25a759ce)
gives travel imagery a prominent place in its content list.
[hilos](https://mobbin.com/screens/f9ecbab2-b89c-47d9-9411-40f679555408)
combines an illustrated welcome area, summaries and work lists. ALMA uses that
relationship between expressive artwork and useful work, with original 3D
assets generated for this project. Flight animation is authored in Flutter;
these static references do not establish animation behavior.

| Task | Observed references | Decision for ALMA |
| --- | --- | --- |
| Keep conversation context | [Intercom](https://mobbin.com/screens/8fb596cd-1ad3-4a18-9e02-9cbbe52a2d4e) shows inquiry navigation, conversation, composer and an assignee/details pane. [Featurebase](https://mobbin.com/screens/f985d16d-1b69-4cfc-8c6c-c3b74183ca83) also places assignment and customer information beside messages. | Keep customer details beside the conversation on larger screens. Consolidate global navigation to preserve reading width. |
| Open details without losing a list | [Plain](https://mobbin.com/screens/db1a5cad-1e3d-428f-ab61-35ca043e0dbc) shows a conversation panel beside its work list. [HubSpot](https://mobbin.com/screens/6739614d-ffc5-4073-87bd-21de2cbeb640) shows deal details beside the retained table. | Use a detail panel below the context breakpoint. Preserve selected inquiry and list position. |
| Find and scan inquiries | [Apollo](https://mobbin.com/screens/4d75cae9-c1ce-4e1c-bbce-636424625f80) places search and filters above a table with stage and owner columns. [folk](https://mobbin.com/screens/dde08162-754a-469f-b4f6-901e4420e223) uses compact rows and aligned contact columns. | Provide deliberate row density, short status labels, owner context and stable filters. Avoid spreading a single inquiry across separate decorative cards. |
| Search across a workspace | [Gumloop](https://mobbin.com/screens/97f3400e-39b6-469b-b208-addb2d51e850) groups search results by resource type. [Juicebox](https://mobbin.com/screens/84169c57-5cd6-4495-bb71-93d37266f4c4) includes visible keyboard hints in its command dialog. | Design grouped search and visible shortcuts as a later component. Only include searchable resources backed by ALMA contracts. Keyboard behavior needs implementation tests. |
| Read travel details | [TravelPerk](https://mobbin.com/screens/6de40dce-e1bc-4ceb-bb93-1896b8264831) separates dated itinerary items from the total. [Navan](https://mobbin.com/screens/1150156b-0222-4b2d-9962-3e4c9e81cd5a) distinguishes segment time, layover and booking summary. | Make inquiry titles, notes and available financial context easy to scan. Introduce structured itineraries only with a corresponding domain contract. |
| Read financial status | [Stripe](https://mobbin.com/screens/f576b06e-b290-4864-a0be-2d753324fd1d) pairs status words with symbols and color. [Deel](https://mobbin.com/screens/86a99ed6-787f-4a21-89e3-741c5162723d) shows readable amounts and overdue labels alongside dates. | Use tabular numerals and labels for total paid and pending payments. Keep payment processing outside this UI until supported. |
| Identify missed calls | [WhatsApp call history](https://mobbin.com/screens/bf9976bc-0cd1-4a50-914d-9b1209115787) distinguishes missed calls with both text and color. [WhatsApp conversation](https://mobbin.com/screens/3e57b633-da02-4ad5-9ffe-98990878cffc) includes a missed-call item with a callback label in the message stream. | Make missed-call status explicit. Associate calls with the customer and selected account. Add conversation call events only if the actual message/event contract supports them. |
| Control an active call | [Telegram](https://mobbin.com/screens/cddafed7-88a6-4122-be08-3959b3629313) shows elapsed time, an explicit muted state and a distinct end-call control. [Delphi](https://mobbin.com/screens/1dc157f3-7617-4ad0-b680-d957327cfc23) centers participant identity and separates mute from hang up. | Retain participant, account, timer and mute state in a persistent call surface. Keep hang up visually distinct from routine actions. |
| Set language and appearance | [Mistral AI](https://mobbin.com/screens/61f52035-354a-47e8-8e16-1f259650bb17) groups language and theme under preferences. [Sentry](https://mobbin.com/screens/890b184a-c629-481a-b975-df0e4749e450) pairs setting labels and descriptions with controls. | Give language and appearance predictable locations. Arabic typography and layout are part of the foundation. |
| Recover from connection failure | [Steep](https://mobbin.com/screens/c70f80de-5c92-4044-b3b5-b44b819647b9) places connection failure and retry beside the relevant form. [Zoom](https://mobbin.com/screens/d49906e1-327c-4fa7-8159-cdbb1a573ce7) explains the interruption and offers retry or leave. | Put actionable failure feedback near the affected task, preserve drafts and keep retry distinct from abandoning work. Replace low-level connection messages with instructions an agent can use. |
| Read notifications | [Asana](https://mobbin.com/screens/8551be3e-e992-4933-bde7-64f6a2c6c3c8) groups activity by time and marks unread items. [Meetup](https://mobbin.com/screens/f73ef774-f449-42d0-a86b-519cfc981700) uses time groups, unread markers and a mark-all-read action. | Group agent notifications by time. Keep read state and the action destination explicit. |
| Recover sign-in | [Tana](https://mobbin.com/screens/b27499c8-03d4-4894-a25d-4d7f5c6630b6) puts a credential error beside retained form fields. [Cloudflare](https://mobbin.com/screens/b9278f30-6fbc-443f-8379-6bfd0012dc9a) presents specific retry guidance inside the sign-in form. | Keep errors near the form and preserve safe entered values. Offer only supported authentication and recovery methods. |

## Flow evidence

Both [Front assignment sequences](https://mobbin.com/flows/349bfcd8-375a-406a-a39a-92342a3249b5)
and [the second Front sequence](https://mobbin.com/flows/c1ddd320-cd59-40e8-8d91-70cdd93fc42f)
show ownership in the conversation header, a searchable teammate selector and a
visible assignment result. ALMA should keep transfer close to customer context.
The final owner must follow the server response; permission errors and failed
transfer need their own states.

[Plain's attachment sequence](https://mobbin.com/flows/8b1fe24d-8d6f-408f-ad82-a9a8fbfecb5d)
shows a named file with size and a removal action inside the draft.
[Zendesk's sequence](https://mobbin.com/flows/3f70d88f-8c7b-4bad-85db-8e1c208686db)
also makes the selected filename and size visible before submission. ALMA's
composer should show what will be sent and support removing a selected file.

[Intercom's send sequence](https://mobbin.com/flows/27b1d962-dee6-4cbb-ba51-f3d667477e9d)
keeps the composer in a stable area while the new outgoing message appears in
the conversation. [GoDaddy's reply sequence](https://mobbin.com/flows/5fec3819-96c1-44e2-9ecb-465953bcaf77)
shows the draft, an attachment preview and the resulting sent content. ALMA
should clear a draft only after successful submission, prevent duplicate
submission while busy, and retain the draft after a failure.

## Patterns excluded from the direction

The initial calls query returned several meeting-note and task screens.
[Productboard](https://mobbin.com/screens/8deb8a82-6126-4283-a1ba-314b49f7b392)
is a customer-feedback detail screen, and
[Unify](https://mobbin.com/screens/8c875cb9-3095-4047-afce-c0e89038dfa9) is a
follow-up task panel. Neither establishes an active-call control pattern.
The more specific call search supplied the active-call evidence above.

[Zoho CRM's screen](https://mobbin.com/screens/f308bf7c-ceff-4018-9a19-68a8a6fc6073)
shows a long navigation hierarchy plus a persistent filter column. That
information density would consume too much space in ALMA's conversation flow.
[Retool's result](https://mobbin.com/screens/e06cf175-5a06-4564-9de4-c142ff1f52d3)
contains builder controls and a configuration warning, so it is excluded as a
finished operational UI reference.

Travel checkout purchase controls, consumer upsells, meeting video controls,
AI copilots and unrelated product navigation are excluded from the implementation
scope. The existing ALMA UI has not supplied any visual decisions.

## Dashboard and inquiry layouts

The dashboard uses an illustrated header, four operational summaries, a recent
inquiry queue, message activity and shift status. Values use fields ALMA already
exposes: open and won deal counts, sent messages, reply rate, message history and
attendance. The standalone preview visibly identifies sample data.

**Inquiry workspace.** One navigation column, a persistent inquiry
list, a flexible conversation area and customer details on larger screens.
This is the selected inquiry layout because an agent repeatedly moves between inquiries
while reading, replying and checking ownership.

```text
Navigation    Inquiries        Conversation           Customer
200           312              Flexible               296
                               Stable reply area
```

**Direction B: task list with a conversation panel.** A larger work list and a
conversation panel opening beside it, following the list/detail relationship in
[Plain](https://mobbin.com/screens/db1a5cad-1e3d-428f-ab61-35ca043e0dbc).
This remains useful for deals and activity views. For repeated conversation work,
it gives less space to concurrent customer context.

```text
Navigation    Work list                      Conversation panel
200           Flexible                       Opens on selection
```

Below 1320 logical pixels, customer details move to an accessible panel so the
conversation remains readable. At 1680 and above, pane widths may grow while
message text stays within 560 pixels. Arabic mirrors the arrangement and uses
directional alignment; phone numbers and numeric identifiers retain their
natural reading direction.

## Foundation choices

The palette is an original ALMA proposal informed by the research's separation
of action, content and status. It is not copied from a reference product.

| Role | Light theme |
| --- | --- |
| Canvas | `#F7F9FD` |
| Surface | `#FFFFFF` |
| Primary text | `#182239` |
| Secondary text | `#53617B` |
| Primary action | `#315EFF` |
| Structural border | `#E1E7F1` |

Control borders use a stronger color than structural dividers. Status tones have
separate foreground/background pairs. The dark theme preserves the same
semantic roles. Text and status pairs target at least 4.5:1 contrast; essential
control boundaries and focus indicators target at least 3:1.

English uses Plus Jakarta Sans and Arabic uses Noto Sans Arabic, with local variable
font assets and their SIL Open Font Licenses. A 15-pixel body style, 14-pixel
labels, 16-pixel list titles, 20-pixel section headings and 28-pixel page headings
form the type scale. Arabic receives additional line height; both languages
respect operating-system text scaling. Numerical values use tabular figures.

Spacing follows a four-pixel base. Standard actions are at least 44 pixels high.
Control, panel and dialog radii are distinct. The aircraft takes off over 1600
milliseconds, navigation uses a 560-millisecond aircraft sweep, and metric and
chart entrances settle within 1100 milliseconds. Hover feedback is brief.
The aircraft and route mirror in Arabic. Reduced-motion mode settles the
illustration immediately, omits the navigation sweep and disables replay.

## Build status and next implementation work

The canonical [token source](../../design/agent-tokens.json), generated Flutter
constants, semantic palettes, themes and typography are implemented. The
standalone catalog includes the aviation dashboard, sample deals and calls,
action buttons, labeled fields, status badges,
notices, surfaces, avatars, inquiry rows and message bubbles. Its inquiry preview
supports local search, selection, per-inquiry drafts and sample replies. Sample
call controls can be inspected without placing a customer call. The 3D source
assets and final prompt set are recorded in
[the asset manifest](../../design/aviation-assets.json).

Next, complete tables, filtering, pagination, attachment previews, selection
menus, transfer dialogs, resizable panes, notifications and call controls before
connecting the production screens. The complete migration sequence remains in
[the rebuild roadmap](README.md). The catalog remains a foundation preview. The live application now routes through the new travel desk presentation and existing CRM contracts; see the production build instructions in [the design-system document](design-system.md). Legacy source deletion remains a separate audit.
