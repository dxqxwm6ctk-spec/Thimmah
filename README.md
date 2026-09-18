# ذمّتي

تطبيق عربي لإدارة الأشخاص والديون والمالية.

## Data and authentication

Supabase Auth owns sign-in and identity. Supabase Postgres stores application
data under the authenticated user's `auth.uid()` and RLS protects every row.
The Flutter app uses only the public Supabase URL and publishable key:

```text
--dart-define=SUPABASE_URL=https://your-project.supabase.co
--dart-define=SUPABASE_PUBLISHABLE_KEY=your-public-publishable-key
```

Apply the existing database schema in `supabase/migrations/` before enabling
cloud data. If Supabase configuration is not provided, the app remains in
guest/local storage mode.

## Notifications

يدعم التطبيق الإشعارات المحلية للتذكيرات.
