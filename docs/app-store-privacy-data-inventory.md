# Thimmah App Store privacy data inventory

Prepared from the current Flutter implementation. Re-check whenever dependencies or data flows change.

| Data type | Collected? | Linked to user? | Purpose | Third-party provider | Required/optional | Storage | Retention/deletion |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Email address | Yes when account auth is used | Yes | Account access and reset | Firebase Authentication; Google/Apple may provide it | Required for email auth; provider-dependent for social auth | Firebase Auth and `users/{uid}` | No in-app account deletion flow currently exists |
| Name/profile | Yes when supplied | Yes | Display and profile record | Firebase Auth / Firestore | Optional for provider sign-in; entered at registration | Firebase Auth and `users/{uid}` | No in-app account deletion flow currently exists |
| User identifier | Yes for cloud accounts | Yes | Authorize Firestore access | Firebase Authentication / Firestore | Required for cloud mode | Firebase Auth and Firestore path | No in-app account deletion flow currently exists |
| Financial information | Yes when entered | Yes | Accounts, transactions, bills, subscriptions, budgets, goals | Firestore in cloud mode | Optional feature data | SharedPreferences locally or Firestore | Local data persists until app data removal; cloud deletion is not implemented |
| People and debt records | Yes when entered | Yes | People, debts, payments, reminders | Firestore in cloud mode | Optional feature data | SharedPreferences locally or Firestore | Local data persists until app data removal; cloud deletion is not implemented |
| Reminder data | Yes when created | Device/user context | Local bill and debt reminders | OS notification APIs; Firebase Messaging for remote messages | Optional, permission-based | Device notification scheduler | Controlled by user/device; no account deletion flow |
| FCM token | Potentially when enabled | Installation/user context | Remote notifications | Firebase Cloud Messaging | Optional and platform-dependent | Managed by Firebase Messaging | Provider/device lifecycle; review if backend is added |
| Backup JSON | Yes when exported | Contains user-entered data | User-controlled portability | OS share sheet/file picker | Optional, user initiated | User-selected device/share destination | User must delete exported copies from chosen destinations |
| Analytics/crash data | Not observed | Not applicable | No SDK found | None observed | Not applicable | Not applicable | Not applicable |
| Location/contacts/calendar/photos | Not observed | Not applicable | No permissions or flows found | None observed | Not applicable | Not applicable | Not applicable |