import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/payment_capture/domain/captured_payment.dart';
import 'package:thimmah/features/payment_capture/domain/payment_message_parser.dart';

void main() {
  group('parsePaymentMessage', () {
    test('Arabic card purchase with balance afterwards', () {
      final parsed = parsePaymentMessage('تم خصم 25.500 د.أ من بطاقتك ****1234 لدى كارفور بتاريخ 12/11. الرصيد المتاح 310.250 د.أ');
      expect(parsed, isNotNull);
      expect(parsed!.amount, 25.5);
      expect(parsed.currency, 'JOD');
      expect(parsed.direction, PaymentDirection.expense);
      expect(parsed.merchant, 'كارفور');
    });

    test('English debit with currency before amount', () {
      final parsed = parsePaymentMessage('Your card ending 4421 was debited SAR 1,250.00 at JARIR BOOKSTORE on 21-11-2026. Avl bal SAR 3,400.00');
      expect(parsed!.amount, 1250);
      expect(parsed.currency, 'SAR');
      expect(parsed.merchant, 'JARIR BOOKSTORE');
    });

    test('Arabic-Indic digits and bill payment', () {
      final parsed = parsePaymentMessage('تم سداد فاتورة كهرباء بمبلغ ٤٥٫٧٥ دينار عبر eFAWATEERcom');
      expect(parsed!.amount, 45.75);
      expect(parsed.looksLikeBill, isTrue);
      expect(parsed.direction, PaymentDirection.expense);
    });

    test('incoming transfer is income', () {
      final parsed = parsePaymentMessage('حوالة واردة بقيمة 500 JOD إلى حسابك من أحمد علي');
      expect(parsed!.direction, PaymentDirection.income);
      expect(parsed.amount, 500);
    });

    test('Apple Pay text built by the iOS Shortcuts action', () {
      final withCurrency = parsePaymentMessage('Apple Pay purchase amount JOD 12.500 at Starbucks');
      expect(withCurrency!.amount, 12.5);
      expect(withCurrency.currency, 'JOD');
      expect(withCurrency.merchant, 'Starbucks');
      final plain = parsePaymentMessage('Apple Pay purchase amount 7.25 at Zara');
      expect(plain!.amount, 7.25);
      expect(plain.merchant, 'Zara');
      expect(plain.direction, PaymentDirection.expense);
    });

    test('ignores OTP, declined and promos without amount', () {
      expect(parsePaymentMessage('رمز التحقق لعملية الشراء هو 482913 بمبلغ 20 د.أ'), isNull);
      expect(parsePaymentMessage('Transaction of USD 40.00 at AMAZON was declined'), isNull);
      expect(parsePaymentMessage('خصم 30% على كل المشتريات هالأسبوع!'), isNull);
      expect(parsePaymentMessage('مرحبا كيفك؟'), isNull);
    });
  });

  group('matchUnpaidBill', () {
    Bill bill(String id, String name, double amount, {bool paid = false}) =>
        Bill(id: id, name: name, amount: amount, dueDate: DateTime(2026, 11, 20), categoryId: 'c', accountId: 'a', paid: paid);
    CapturedPayment payment(String text, double amount) => CapturedPayment(
      id: 'p', fingerprint: paymentFingerprint(text), rawText: text, receivedAt: DateTime(2026, 11, 18), amount: amount, direction: PaymentDirection.expense, looksLikeBill: true,
    );

    test('matches by amount and skips paid bills', () {
      final bills = [bill('1', 'كهرباء', 45.75, paid: true), bill('2', 'مياه', 45.75), bill('3', 'إنترنت', 30)];
      expect(matchUnpaidBill(payment('سداد فاتورة بمبلغ 45.75 دينار', 45.75), bills)?.id, '2');
    });

    test('matches by name when amount differs', () {
      final bills = [bill('1', 'كهرباء', 40)];
      expect(matchUnpaidBill(payment('تم سداد فاتورة كهرباء بمبلغ 45.75 دينار', 45.75), bills)?.id, '1');
    });

    test('no match when unrelated', () {
      expect(matchUnpaidBill(payment('شراء بمبلغ 12 دينار لدى مطعم', 12), [bill('1', 'كهرباء', 40)]), isNull);
    });
  });
}
