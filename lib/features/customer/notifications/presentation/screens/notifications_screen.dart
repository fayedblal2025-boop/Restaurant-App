import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_empty_state.dart';
import '../cubits/notifications_cubit.dart';
import '../../domain/entities/notification_entity.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('التنبيهات والإشعارات', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => context.read<NotificationsCubit>().markAllAsRead(),
            child: const Text('قراءة الكل', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          if (state is NotificationsLoaded) {
            final notifs = state.notifications;
            if (notifs.isEmpty) {
              return const AppEmptyState(
                title: 'صندوق الإشعارات فارغ',
                subtitle: 'سنقوم بإشعارك بأي تحديثات على طلباتك وعروضنا الحصرية هنا',
                icon: Icons.notifications_off_outlined,
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifs.length,
              itemBuilder: (context, index) {
                final notif = notifs[index];
                return FadeInUp(
                  duration: const Duration(milliseconds: 250),
                  child: _notificationCard(context, notif, isDark),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _notificationCard(BuildContext context, AppNotificationEntity notif, bool isDark) {
    Color iconBg;
    Color iconColor;
    IconData icon;

    switch (notif.type) {
      case NotificationType.orderStatus:
        iconBg = AppColors.secondary.withValues(alpha: 0.12);
        iconColor = AppColors.secondary;
        icon = Icons.local_shipping_rounded;
        break;
      case NotificationType.promotion:
        iconBg = AppColors.primary.withValues(alpha: 0.12);
        iconColor = AppColors.primary;
        icon = Icons.local_fire_department_rounded;
        break;
      case NotificationType.wallet:
        iconBg = AppColors.success.withValues(alpha: 0.12);
        iconColor = AppColors.success;
        icon = Icons.account_balance_wallet_rounded;
        break;
      case NotificationType.system:
        iconBg = AppColors.info.withValues(alpha: 0.12);
        iconColor = AppColors.info;
        icon = Icons.info_outline_rounded;
        break;
    }

    return InkWell(
      onTap: () {
        context.read<NotificationsCubit>().markAsRead(notif.id);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notif.isRead
              ? (isDark ? AppColors.cardDark : AppColors.surfaceLight)
              : (isDark ? const Color(0xFF2E2422) : const Color(0xFFFFF7F5)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: notif.isRead
                ? (isDark ? AppColors.borderDark : AppColors.borderLight)
                : AppColors.primary.withValues(alpha: 0.4),
            width: notif.isRead ? 1 : 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: iconBg,
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          notif.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.bold,
                          ),
                        ),
                      ),
                      if (!notif.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notif.body,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${notif.createdAt.hour}:${notif.createdAt.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 10, color: isDark ? AppColors.textHintDark : AppColors.textHintLight),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
