# Desktop messaging requirements

User requirements recorded on 5 November 2026. Keep these behaviors when changing
the desktop inbox, composer, message actions or backend delivery integration.

- The active inbox contains open deals. Won and lost deals remain accessible
  through Deals and can be viewed without being inserted into the active inbox.
- Enter and keypad Enter send; Shift+Enter inserts a newline at the selection.
  Repeated key events must not send duplicates, and text composition must be
  allowed to finish before sending.
- Keep native text selection, copy and cut. Offer Copy text on message actions.
  Ctrl+V, Cmd+V and the composer paste menu accept clipboard text, images and
  local files. Text replaces the selection; attachments preserve the caption.
- Edits and deletes follow the provider's supported operations. Existing
  Wasender restrictions remain enforced. Cloud `wamid` messages have Copy text;
  do not expose unsupported edit/delete operations as if they will succeed.
  Failed edits retain the correction for retry.
- Show pending, sent, delivered, read and failed states accurately. Delivery
  receipts cannot downgrade a read/delivered message. A newer receipt must not
  discard a successful text edit. HTTP and realtime copies of the same database
  message must produce one bubble.
- New and unread inquiries have a tinted row and a text badge, plus an Unread
  filter. Opening an inquiry clears its local attention marker. A duplicate
  realtime message must not increment the local unread count twice.
- Failed sends retain unsent text/files. In a partially successful batch, show
  each confirmed upload immediately and retry only the remaining files.
- Loading older messages after switching customers must not alter the selected
  customer's conversation. Keep drafts and attachment selections per customer.
- Preserve Arabic/English, both appearance modes, readable phone-number order,
  keyboard navigation and the existing ALMA design tokens.

## Backend pairing

The corresponding changes in `alma-marketing` must ship with the desktop update:

- Cloud delivery statuses use the shared `Message` constants and broadcast
  changes on the conversation channel. The desktop subscribes to the selected
  conversation as well as the agent's inbox channel.
- Upload desktop media to Meta and send the returned media ID. An authenticated
  or otherwise unreachable public storage URL must not prevent a valid image
  from sending. Existing URL-based provider operations remain available.
- Cloud image uploads require JPEG or PNG, at most 5 MB; unsupported uploads
  receive a translated validation error before any provider request.
- A successful Cloud API acknowledgement is Sent, while Delivered and Read
  require their corresponding receipts. Duplicate or late receipts are guarded
  atomically and scoped to their session.
- The web inbox removes closed/reassigned deals during incremental updates,
  including events arriving inside its debounce interval.

Media-ID behavior follows [Meta's media object contract](https://whatsapp.github.io/WhatsApp-Nodejs-SDK/api-reference/types/ImageMediaObject/)
and [Meta's upload endpoint](https://www.postman.com/meta/whatsapp-business-platform/request/q3rsuse/upload-image).

## Verification

Desktop: `flutter test --no-pub`, `flutter analyze --no-pub`, and
`flutter build macos --release --no-pub --build-name=0.1.15 --build-number=20261105`.
Regression coverage is in `test/desktop_messaging_regression_test.dart`;
screenshots under `build/ui-rebuild-previews/inbox-*-fixtures.png` use sample data.

Backend: `ClosedDealInboxTest`, `WhatsAppCloudDeliveryReliabilityTest`,
`WasenderDeliveryReliabilityTest`, `RealtimeAccessControlTest`,
`CloudApiMessageParsingTest` and `TranslationParityTest` pass (40 tests).
The complete backend suite has 210 passing and 21 failing tests. The 21 Cosmetica
failures also reproduce from the unchanged backend commit `101d1d1`: missing
workflow executions and the absent `CosmeticaWorkflowSeeder`. They are separate
from these inbox/media changes.

These checks use fake repositories/providers and do not send customer messages.
A live test account is still required to verify real WhatsApp delivery and
clipboard behavior on each operating system. This change does not publish a
server deployment or desktop update.
