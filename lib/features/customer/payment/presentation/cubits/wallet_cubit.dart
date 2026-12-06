import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/payment_entity.dart';
import '../../domain/entities/wallet_entity.dart';
import 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  final SupabaseClient _client;

  WalletCubit({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client,
        super(const WalletInitial()) {
    loadWallet();
  }

  String? get _userId => _client.auth.currentUser?.id;

  // ─── تحميل المحفظة من Supabase ───
  Future<void> loadWallet() async {
    emit(const WalletLoading());

    final userId = _userId;
    if (userId == null) {
      _loadDemoWallet();
      return;
    }

    try {
      // جلب بيانات المحفظة
      final walletRow = await _client
          .from('wallets')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      double balance = 50.0; // الرصيد الافتراضي
      if (walletRow != null) {
        balance = (walletRow['balance'] as num).toDouble();
      }

      // جلب سجل العمليات
      final txRows = await _client
          .from('wallet_transactions')
          .select('*, wallets!inner(user_id)')
          .eq('wallets.user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);

      final transactions = (txRows as List<dynamic>).map((row) {
        return WalletTransactionEntity(
          id: row['id'] as String,
          amount: (row['amount'] as num).toDouble(),
          type: _parseTransactionType(row['type'] as String),
          description: row['description'] as String? ?? '',
          orderId: row['order_id'] as String?,
          createdAt: row['created_at'] != null
              ? DateTime.parse(row['created_at'] as String)
              : DateTime.now(),
        );
      }).toList();

      emit(WalletLoaded(
        wallet: WalletEntity(
          userId: userId,
          balance: balance,
          transactions: transactions,
        ),
      ));
    } catch (e) {
      debugPrint('WalletCubit.loadWallet error: $e');
      _loadDemoWallet();
    }
  }

  // ─── شحن الرصيد ───
  void topUpBalance(double amount, PaymentMethodType viaMethod) async {
    if (state is! WalletLoaded || amount <= 0) return;

    final current = (state as WalletLoaded).wallet;
    final newBalance = current.balance + amount;
    final txId = const Uuid().v4();
    final description = 'شحن رصيد عبر ${viaMethod.titleAr}';

    // تحديث UI فوراً (Optimistic Update)
    final newTx = WalletTransactionEntity(
      id: txId,
      amount: amount,
      type: WalletTransactionType.deposit,
      description: description,
      createdAt: DateTime.now(),
    );
    emit(WalletLoaded(
      wallet: current.copyWith(
        balance: newBalance,
        transactions: [newTx, ...current.transactions],
      ),
    ));

    // حفظ في Supabase
    final userId = _userId;
    if (userId != null) {
      try {
        await _client
            .from('wallets')
            .update({'balance': newBalance, 'updated_at': DateTime.now().toIso8601String()})
            .eq('user_id', userId);

        // جلب wallet_id لإدراج العملية
        final walletRow = await _client
            .from('wallets')
            .select('id')
            .eq('user_id', userId)
            .single();

        await _client.from('wallet_transactions').insert({
          'id': txId,
          'wallet_id': walletRow['id'],
          'amount': amount,
          'type': 'deposit',
          'description': description,
        });
      } catch (e) {
        debugPrint('WalletCubit.topUpBalance error: $e');
      }
    }
  }

  // ─── خصم مبلغ لطلب ───
  bool deductForOrder(double amount, String orderId) {
    if (state is! WalletLoaded) return false;

    final current = (state as WalletLoaded).wallet;
    if (!current.canAfford(amount)) return false;

    final newBalance = current.balance - amount;
    final txId = const Uuid().v4();
    final description = 'دفع قيمة طلب #$orderId';

    final newTx = WalletTransactionEntity(
      id: txId,
      amount: amount,
      type: WalletTransactionType.payment,
      description: description,
      orderId: orderId,
      createdAt: DateTime.now(),
    );

    emit(WalletLoaded(
      wallet: current.copyWith(
        balance: newBalance,
        transactions: [newTx, ...current.transactions],
      ),
    ));

    // حفظ في Supabase
    _persistTransaction(
      txId: txId,
      newBalance: newBalance,
      amount: amount,
      type: 'payment',
      description: description,
      orderId: orderId,
    );

    return true;
  }

  // ─── إضافة كاش باك ───
  void addCashback(double amount, String orderId) {
    if (state is! WalletLoaded || amount <= 0) return;

    final current = (state as WalletLoaded).wallet;
    final newBalance = current.balance + amount;
    final txId = const Uuid().v4();
    final description = 'كاش باك للطلب #$orderId';

    final newTx = WalletTransactionEntity(
      id: txId,
      amount: amount,
      type: WalletTransactionType.cashback,
      description: description,
      orderId: orderId,
      createdAt: DateTime.now(),
    );

    emit(WalletLoaded(
      wallet: current.copyWith(
        balance: newBalance,
        transactions: [newTx, ...current.transactions],
      ),
    ));

    _persistTransaction(
      txId: txId,
      newBalance: newBalance,
      amount: amount,
      type: 'cashback',
      description: description,
      orderId: orderId,
    );
  }

  bool canAfford(double amount) {
    if (state is WalletLoaded) {
      return (state as WalletLoaded).wallet.canAfford(amount);
    }
    return false;
  }

  // ─── Helper: حفظ العملية في Supabase ───
  Future<void> _persistTransaction({
    required String txId,
    required double newBalance,
    required double amount,
    required String type,
    required String description,
    String? orderId,
  }) async {
    final userId = _userId;
    if (userId == null) return;

    try {
      await _client
          .from('wallets')
          .update({'balance': newBalance, 'updated_at': DateTime.now().toIso8601String()})
          .eq('user_id', userId);

      final walletRow = await _client
          .from('wallets')
          .select('id')
          .eq('user_id', userId)
          .single();

      await _client.from('wallet_transactions').insert({
        'id': txId,
        'wallet_id': walletRow['id'],
        'amount': amount,
        'type': type,
        'description': description,
        'order_id': orderId,
      });
    } catch (e) {
      debugPrint('WalletCubit._persistTransaction error: $e');
    }
  }

  // ─── بيانات تجريبية في حال عدم وجود اتصال ───
  void _loadDemoWallet() {
    final initialWallet = WalletEntity(
      userId: 'current-user',
      balance: 175.50,
      transactions: [
        WalletTransactionEntity(
          id: const Uuid().v4(),
          amount: 200.0,
          type: WalletTransactionType.deposit,
          description: 'شحن رصيد المحفظة عبر بطاقة مدى',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        WalletTransactionEntity(
          id: const Uuid().v4(),
          amount: 45.0,
          type: WalletTransactionType.payment,
          description: 'دفع قيمة طلب #1029',
          orderId: '1029',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
        WalletTransactionEntity(
          id: const Uuid().v4(),
          amount: 20.50,
          type: WalletTransactionType.cashback,
          description: 'كاش باك ترويجي - عطلة نهاية الأسبوع',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
    );
    emit(WalletLoaded(wallet: initialWallet));
  }

  WalletTransactionType _parseTransactionType(String type) {
    switch (type) {
      case 'deposit':
        return WalletTransactionType.deposit;
      case 'payment':
        return WalletTransactionType.payment;
      case 'refund':
        return WalletTransactionType.refund;
      case 'cashback':
        return WalletTransactionType.cashback;
      default:
        return WalletTransactionType.deposit;
    }
  }
}
