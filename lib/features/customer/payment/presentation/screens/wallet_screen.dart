import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/core/widgets/app_empty_state.dart';
import 'package:restaurant_app/core/widgets/app_text_field.dart';
import 'package:restaurant_app/core/widgets/loading_indicator.dart';
import '../cubits/wallet_cubit.dart';
import '../cubits/wallet_state.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/entities/wallet_entity.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('المحفظة الإلكترونية', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocBuilder<WalletCubit, WalletState>(
        builder: (context, state) {
          if (state is WalletLoading) {
            return const LoadingIndicator(message: 'جاري تحميل بيانات المحفظة...');
          }

          if (state is WalletLoaded) {
            final wallet = state.wallet;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Main Balance Card ───
                  FadeInDown(
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8E0000), Color(0xFFC62828), Color(0xFFFF6D00)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'الرصيد المتاح حالياً',
                                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.flash_on, color: Colors.amber, size: 14),
                                    SizedBox(width: 4),
                                    Text('دفع فوري', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${wallet.balance.toStringAsFixed(2)} ر.س',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.add_card_rounded, color: AppColors.primary),
                              label: const Text('شحن رصيد المحفظة', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () => _showTopUpDialog(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ─── Perks Banner ───
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.stars_rounded, color: AppColors.secondary, size: 28),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'ادفع بضغطة زر واحدة واحصل على 2% كاش باك فوري على كل طلب!',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ─── Transaction History ───
                  const Text(
                    'سجل العمليات السابقة',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  if (wallet.transactions.isEmpty)
                    const AppEmptyState(
                      title: 'لا توجد حركات سابقة',
                      subtitle: 'ستظهر هنا تفاصيل عمليات الشحن والدفع والكاش باك',
                      icon: Icons.receipt_long_rounded,
                    )
                  else
                    ...wallet.transactions.map((tx) {
                      return FadeInUp(
                        duration: const Duration(milliseconds: 250),
                        child: _transactionCard(tx, isDark),
                      );
                    }),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _transactionCard(WalletTransactionEntity tx, bool isDark) {
    final isCredit = tx.type.isCredit;
    final color = isCredit ? AppColors.success : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(
              isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.description,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 3),
                Text(
                  '${tx.createdAt.year}/${tx.createdAt.month}/${tx.createdAt.day} - ${tx.createdAt.hour}:${tx.createdAt.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isCredit ? "+" : "-"}${tx.amount.toStringAsFixed(2)} ر.س',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showTopUpDialog(BuildContext context) {
    final amountController = TextEditingController(text: '100');
    PaymentMethodType selectedMethod = PaymentMethodType.creditCard;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('شحن رصيد المحفظة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),

                  // Quick Presets
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [50, 100, 200, 500].map((preset) {
                      return ChoiceChip(
                        label: Text('$preset ر.س'),
                        selected: amountController.text == preset.toString(),
                        onSelected: (val) {
                          setModalState(() => amountController.text = preset.toString());
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  AppTextField(
                    controller: amountController,
                    hint: 'المبلغ المطلوب شحنه',
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.payments_outlined,
                  ),
                  const SizedBox(height: 14),

                  const Text('طريقة الدفع للشحن:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),

                  DropdownButtonFormField<PaymentMethodType>(
                    initialValue: selectedMethod,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(
                        value: PaymentMethodType.creditCard,
                        child: Text('💳 بطاقة مدى / ائتمان (Mada / Visa)'),
                      ),
                      DropdownMenuItem(
                        value: PaymentMethodType.applePay,
                        child: Text('🍏 Apple Pay'),
                      ),
                      DropdownMenuItem(
                        value: PaymentMethodType.paymob,
                        child: Text('📲 Paymob / محفظة إلكترونية'),
                      ),
                      DropdownMenuItem(
                        value: PaymentMethodType.fawry,
                        child: Text('⚡ فوري (Fawry)'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedMethod = val);
                      }
                    },
                  ),
                  const SizedBox(height: 20),

                  AppButton(
                    text: 'تأكيد الشحن الفوري 💳',
                    onPressed: () {
                      final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                      if (amount > 0) {
                        context.read<WalletCubit>().topUpBalance(amount, selectedMethod);
                        Navigator.pop(bCtx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تم شحن ${amount.toStringAsFixed(2)} ر.س بنجاح في محفظتك! 🎉'),
                            backgroundColor: AppColors.success,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
