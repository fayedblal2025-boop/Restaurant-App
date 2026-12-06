import 'package:equatable/equatable.dart';

enum WalletTransactionType {
  deposit('deposit', 'شحن رصيد', true),
  payment('payment', 'دفع قيمة طلب', false),
  refund('refund', 'استرجاع مبلغ', true),
  cashback('cashback', 'كاش باك ترويجي', true);

  final String code;
  final String titleAr;
  final bool isCredit;

  const WalletTransactionType(this.code, this.titleAr, this.isCredit);
}

class WalletTransactionEntity extends Equatable {
  final String id;
  final double amount;
  final WalletTransactionType type;
  final String description;
  final String? orderId;
  final DateTime createdAt;

  const WalletTransactionEntity({
    required this.id,
    required this.amount,
    required this.type,
    required this.description,
    this.orderId,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, amount, type, description, orderId, createdAt];
}

class WalletEntity extends Equatable {
  final String userId;
  final double balance;
  final List<WalletTransactionEntity> transactions;

  const WalletEntity({
    required this.userId,
    required this.balance,
    this.transactions = const [],
  });

  bool canAfford(double amount) => balance >= amount;

  WalletEntity copyWith({
    String? userId,
    double? balance,
    List<WalletTransactionEntity>? transactions,
  }) {
    return WalletEntity(
      userId: userId ?? this.userId,
      balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions,
    );
  }

  @override
  List<Object?> get props => [userId, balance, transactions];
}
