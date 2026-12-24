/// النسخ من 1.0.7 حفظت الملاحظات الافتراضية بترميز خربان (UTF-8 مقروء
/// كـWindows-1252)، فضلّت مخزّنة هيك على أجهزة المستخدمين.
///
/// مطابقة كاملة لهالنصوص الثلاثة فقط — أي ملاحظة كتبها المستخدم ما بتنلمس.
const _legacyNotes = <String, String>{
  '\u00D8\u00AF\u00D9\u0081\u00D8\u00B9\u00D8\u00A9': 'دفعة',
  '\u00D8\u00AF\u00D9\u0160\u00D9\u2020 \u00D8\u00AC\u00D8\u00AF\u00D9\u0160\u00D8\u00AF': 'دين جديد',
  '\u00D8\u00AA\u00D8\u00B3\u00D9\u02C6\u00D9\u0160\u00D8\u00A9 \u00D8\u00A7\u00D9\u201E\u00D8\u00AD\u00D8\u00B3\u00D8\u00A7\u00D8\u00A8': 'تسوية الحساب',
};

String repairLegacyNote(String note) => _legacyNotes[note] ?? note;
