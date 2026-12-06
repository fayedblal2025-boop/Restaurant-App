import 'package:equatable/equatable.dart';

enum PaymentMethodType {
  cashOnDelivery('cash', 'الدفع عند الاستلام', '💵'),
  creditCard('card', 'بطاقة بنكية / مدى / فيزا', '💳'),
  applePay('apple_pay', 'Apple Pay', '🍏'),
  googlePay('google_pay', 'Google Pay', '📱'),
  internalWallet('wallet', 'المحفظة الداخلية', '👛'),
  fawry('fawry', 'فوري (Fawry)', '⚡'),
  paymob('paymob', 'Paymob / محفظة إلكترونية', '📲'),
  paypal('paypal', 'PayPal', '🌐');

  final String code;
  final String titleAr;
  final String iconEmoji;

  const PaymentMethodType(this.code, this.titleAr, this.iconEmoji);

  static PaymentMethodType fromCode(String code) {
    return PaymentMethodType.values.firstWhere(
      (m) => m.code == code,
      orElse: () => PaymentMethodType.cashOnDelivery,
    );
  }
}

enum PaymentStatus {
  pending('pending', 'قيد المعالجة'),
  completed('completed', 'مكتمل بنجاح'),
  failed('failed', 'فشلت العملية'),
  refunded('refunded', 'مسترجع');

  final String code;
  final String titleAr;

  const PaymentStatus(this.code, this.titleAr);
}

class PaymentEntity extends Equatable {
  final String id;
  final String orderId;
  final double amount;
  final PaymentMethodType method;
  final PaymentStatus status;
  final String? transactionReference;
  final DateTime createdAt;

  const PaymentEntity({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.method,
    required this.status,
    this.transactionReference,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        orderId,
        amount,
        method,
        status,
        transactionReference,
        createdAt,
      ];
}
