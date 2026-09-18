# Thimmah App Store privacy data inventory

Prepared from the current Flutter implementation. Re-check whenever dependencies or data flows change.

| Data type | Collected? | Linked to user? | Purpose | Third-party provider | Required/optional | Storage | Retention/deletion |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Email address | Yes when account auth is used | Yes | Account access and reset | Supabase Auth | Required for email auth | Supabase Auth and `profiles` | Deletion removes user-owned rows and signs out |
| Name/profile | Yes when supplied | Yes | Display and profile record | Supabase | Optional; entered at registration | Supabase `profiles` | Deleted with the account |
| User identifier | Yes for cloud accounts | Yes | Authorize row access | Supabase Auth / PostgreSQL RLS | Required for cloud mode | Supabase Auth user id and user-owned rows | Deletion removes user-owned rows |
| Financial information | Yes when entered | Yes | Accounts, transactions, bills, subscriptions, budgets, goals | Supabase PostgreSQL | Optional feature data | SharedPreferences locally or normalized Supabase tables | Local data persists until app data removal; cloud deletion requires the documented server flow |
| People and debt records | Yes when entered | Yes | People, debts, payments, reminders | Supabase PostgreSQL | Optional feature data | SharedPreferences locally or normalized Supabase tables | Local data persists until app data removal; cloud deletion requires the documented server flow |
| Reminder data | Yes when created | Device/user context | Local bill and debt reminders | OS notification APIs | Optional, permission-based | Device notification scheduler | Controlled by user/device |
| Backup JSON | Yes when exported | Contains user-entered data | User-controlled portability | OS share sheet/file picker | Optional, user initiated | User-selected device/share destination | User must delete exported copies from chosen destinations |
| Analytics/crash data | Not observed | Not applicable | No SDK found | None observed | Not applicable | Not applicable | Not applicable |
| Location/contacts/calendar/photos | Not observed | Not applicable | No permissions or flows found | None observed | Not applicable | Not applicable | Not applicable |