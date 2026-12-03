# Firestore synchronization

SQLite remains the durable local copy. In Firebase-configured builds, Firestore
sync is enabled by default for signed-in accounts whose email is verified.
`--dart-define=ENABLE_FIRESTORE_SYNC=false` disables it. Guest journals remain
local unless the user copies them to an account.

## Data and ownership

- Profiles and goals sync to `users/{uid}/profile/current`.
- Supported journal records sync to `users/{uid}/journal/{id}`. This includes
  food, water, weight, exercise, steps, measurements, recipes, plans, groceries
  and fasting records.
- Every local query and write is scoped to the current owner. Journal IDs remain
  stable across devices. The Firestore rules restrict reads to the owner and
  writes to verified accounts.
- Profile photos, local appearance preferences, catalog caches and private
  photo files are not uploaded.

The app requests sync on verified-account startup and after local profile or
journal changes. A debounced retry keeps local writes available while Firestore
is offline. Journal Tools displays sync status and offers a manual retry.

## Conflict handling and limits

Each run pushes up to 40 dirty journal records with revision transactions, then
pulls up to 100 records using a saved server-timestamp/document-ID cursor.
Concurrent journal edits are retained as a separate local record before the
remote version is applied; remote deletions remain authoritative.

Profile sync keeps a local revision checkpoint and merges independent field
changes. When both sides changed the same field differently, the local value
wins and the conflict is counted. Sync may continue in another bounded run
when a page is full.

Account deletion reauthenticates, marks the cloud account as deleting, removes
its journal and profile documents, verifies cleanup, and then removes the marker.
No privileged cleanup server is used.

## Verification and deployment

The local Firestore rules and indexes must be exercised with the Auth and
Firestore emulators before deployment. Configure a Firebase project and
deploy the reviewed rules before expecting remote connectivity. No rules
deployment or live-project connectivity check is implied by this implementation.
