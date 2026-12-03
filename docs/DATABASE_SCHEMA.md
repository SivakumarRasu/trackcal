# SQLite schema
Version 1 creates preferences(key TEXT PRIMARY KEY, value TEXT NOT NULL). The device-scoped appearance key supports system, light and dark. Missing or unknown values resolve to system. The native file is nutritrack.sqlite in the application support directory.

## Version 2
The additive migration creates journal_profiles(owner TEXT PRIMARY KEY, fields TEXT NOT NULL, step INTEGER, complete BOOLEAN). The JSON object stores profile preferences and targets as form values, including measurement units. The domain model validates and converts measurements for calculations. Completed onboarding steps are checkpointed in one upsert. Editing a completed profile writes only after final confirmation. The reserved guest owner and account/{Firebase UID} keys are disjoint. Copying a guest profile inserts only into an empty account slot in one transaction. Version 1 appearance rows remain intact.

## Planned tracking migrations
| Tables | Keys and query patterns |
|---|---|
| local_users, profiles, goals, goal_history | Stable owner UUID; account UID mapping unique when present. Goal revisions carry effective local dates. |
| foods, food_aliases, servings, favorites, search_history, food_cache | Index normalized name, alias and barcode. Store source, license, nullable nutrients per 100 g and food-specific gram equivalents. Scope custom foods by owner. |
| meal_categories, diary_entries | Index owner, local date and category. Persist name, portion, nutrients, source and estimated flag as immutable snapshots on log. |
| water_logs, exercise_logs, weight_logs, measurements, progress_photos | UUID, owner, explicit local date, UTC event time and canonical units. Photos reference private local paths. |
| recipes, recipe_ingredients, saved_meals, saved_meal_items, meal_plans, meal_plan_items, grocery_lists, grocery_items | Foreign keys to parent and owner. Use transactions for multi-row operations. |
| fasting_sessions, notification_preferences, ai_usage_logs, ai_conversations, ai_messages | Isolate optional data by owner. Keep private conversation content local. |
| sync_queue, sync_metadata | Unique owner/type/record ID, operation, base revision, attempt count and next retry time. Store per-collection cursors. |

Add tables only when their feature lands. Enable and test foreign-key enforcement before introducing relations. Each synchronized record requires stable IDs, UTC change metadata and tombstones. Additive migrations must retain all existing settings. Test upgrade paths against saved previous-version databases before release.

## Version 3
journal_records uses (owner, id) as the primary key and an owner/kind/day index. Each row holds validated record data, a local date, deletion and dirty flags, and a cloud revision. Diary records include nutrient snapshots. Data from prior phases is preserved. The optional sync cursor and barcode cache use preference rows scoped by owner or barcode respectively.
