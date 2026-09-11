import 'package:flutter/material.dart';

class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.title, required this.subtitle, required this.child, this.actions = const []});
  final String title;
  final String subtitle;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)), Text(subtitle, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800))])),
            ...actions,
          ]),
        ),
        Expanded(child: child),
      ]);
}

String formatMoney(double value, {bool signed = false, bool hide = false}) {
  if (hide) return '••••';
  final prefix = signed && value > 0 ? '+' : '';
  return '$prefix${value.toStringAsFixed(2)} د.أ';
}

String formatDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';

const _months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
