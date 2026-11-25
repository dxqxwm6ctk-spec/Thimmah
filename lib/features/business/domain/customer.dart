import 'package:material_ui/material_ui.dart';

/// عميل تبيعه المنشأة، أو مورّد تشتري منه — نفس النموذج بحقل [type]
/// يميّز بينهم. مختلف عمداً عن `Person` (الوضع الفردي): هون في رقم
/// ضريبي اختياري لكل سجل، ونوع (عميل/مورّد)، والرصيد يُحسب من مجموع
/// فواتير مفتوحة لا من معاملات بسيطة.
enum CustomerType { customer, vendor }

class Customer {
  Customer({
    required this.id,
    required this.name,
    required this.initials,
    required this.colorValue,
    required this.type,
    this.taxId,
    this.updatedAt,
  });

  final String id;
  String name;
  String initials;
  int colorValue;
  CustomerType type;

  /// الرقم الضريبي الخاص بهذا العميل/المورّد — منفصل عن الرقم الضريبي
  /// الخاص بالمنشأة نفسها (`Company.taxId`).
  String? taxId;

  DateTime? updatedAt;

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'initials': initials,
    'colorValue': colorValue,
    'type': type.name,
    'taxId': taxId,
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: json['id'] as String,
    name: json['name'] as String,
    initials: json['initials'] as String,
    colorValue: json['colorValue'] as int,
    type: CustomerType.values.byName(json['type'] as String? ?? 'customer'),
    taxId: json['taxId'] as String?,
    updatedAt: json['updatedAt'] == null ? null : DateTime.tryParse(json['updatedAt'] as String),
  );
}
