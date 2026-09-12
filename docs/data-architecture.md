# بنية بيانات ذمّتي

## Firestore

```
users/{uid}
├── (المستند)                  uid, displayName, email
│
├── people/{personId}          name, initials, colorValue, updatedAt
│   └── transactions/{txId}    note, amount, date, direction, kind,
│                              dueDate, reminderAt, reminderEnabled, updatedAt
│
└── finance/
    ├── meta                   accounts[], categories[], budgets[], goals[],
    │                          schemaVersion, updatedAt
    └── records/
        ├── transactions/{id}
        ├── bills/{id}
        └── subscriptions/{id}
```

**ما في بنية قديمة.** `users/{uid}/data/finance` انحذف من الكود ومن القواعد
(clean break بقرار صريح) — ما في fallback ولا dual-read ولا طبقة توافق.

## قواعد الكتابة

| العملية | الكتابات |
|---|---|
| إضافة/تعديل شخص | مستند واحد |
| إضافة/تعديل/حذف معاملة | مستند واحد |
| حساب/تصنيف/ميزانية/هدف | `finance/meta` فقط |
| معاملة مالية/فاتورة/اشتراك | مستند واحد |

الكتابة الكاملة (`savePeople` / `save`) **لاستعادة النسخة الاحتياطية فقط**.

## التزامن

- **أشخاص مختلفون** → مستندات منفصلة، لا تعارض.
- **تعديل معاملة** → تزامن تفاؤلي: `runTransaction` مع شرط `updatedAt`.
  عند التعارض تُرمى `ConcurrentModificationConflict` ولا يُكتب شيء.
- **سجل قديم بلا `updatedAt`** → يمرّ بلا شرط (`expectedUpdatedAt == null`).

## التخزين المحلي

SharedPreferences (نص JSON). كافٍ للحجم الحالي: عملية واحدة بلا تزامن
بين أجهزة. يُعاد النظر فيه إن ظهر تلعثم فعلي عند آلاف السجلات.

## النسخ الاحتياطي

`backupVersion: 2`، ويقرأ الإصدار ١ أيضاً. يُرفض أي ملف من إصدار أحدث،
ويُتحقق من كامل المحتوى (معرّفات فريدة، مبالغ موجبة) **قبل** أي كتابة.
