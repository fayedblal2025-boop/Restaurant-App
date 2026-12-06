import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';

class AddressItem {
  final String id;
  final String title;
  final String addressLine;
  final IconData icon;
  final bool isDefault;

  const AddressItem({
    required this.id,
    required this.title,
    required this.addressLine,
    required this.icon,
    this.isDefault = false,
  });
}

/// شاشة إدارة عناوين التوصيل للعميل (Delivery Addresses)
class CustomerAddressesScreen extends StatefulWidget {
  const CustomerAddressesScreen({super.key});

  @override
  State<CustomerAddressesScreen> createState() => _CustomerAddressesScreenState();
}

class _CustomerAddressesScreenState extends State<CustomerAddressesScreen> {
  final List<AddressItem> _addresses = [
    const AddressItem(
      id: 'addr-1',
      title: 'المنزل 🏠',
      addressLine: 'حي النرجس، شارع أنس بن مالك، الرياض',
      icon: Icons.home_rounded,
      isDefault: true,
    ),
    const AddressItem(
      id: 'addr-2',
      title: 'مقر العمل 🏢',
      addressLine: 'طريق الملك فهد، برج الفيصلية، الطابق 14، الرياض',
      icon: Icons.work_rounded,
    ),
    const AddressItem(
      id: 'addr-3',
      title: 'الاستراحة 🌴',
      addressLine: 'حي المونسية، شارع الشيخ حسن بن حسين، الرياض',
      icon: Icons.weekend_rounded,
    ),
  ];

  void _showAddAddressDialog() {
    final titleCtrl = TextEditingController();
    final addressCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          top: 24,
          left: 20,
          right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'إضافة عنوان توصيل جديد 📍',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(
                labelText: 'اسم العنوان (مثال: بيت العائلة)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addressCtrl,
              decoration: InputDecoration(
                labelText: 'تفاصيل العنوان والشارع',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              text: 'حفظ العنوان',
              onPressed: () {
                if (titleCtrl.text.isNotEmpty && addressCtrl.text.isNotEmpty) {
                  setState(() {
                    _addresses.add(
                      AddressItem(
                        id: DateTime.now().toIso8601String(),
                        title: titleCtrl.text.trim(),
                        addressLine: addressCtrl.text.trim(),
                        icon: Icons.location_on_rounded,
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تمت إضافة العنوان الجديد بنجاح ✅'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('عناوين التوصيل', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount: _addresses.length,
        itemBuilder: (context, index) {
          final addr = _addresses[index];
          return FadeInUp(
            duration: Duration(milliseconds: 300 + (index * 100)),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : AppColors.cardLight,
                borderRadius: BorderRadius.circular(16),
                border: addr.isDefault
                    ? Border.all(color: AppColors.primary, width: 1.5)
                    : Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: addr.isDefault
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      addr.icon,
                      color: addr.isDefault ? AppColors.primary : Colors.grey.shade700,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              addr.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            if (addr.isDefault) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'الافتراضي',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          addr.addressLine,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.grey, size: 20),
                    onPressed: () {
                      setState(() {
                        _addresses.removeAt(index);
                      });
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: AppButton(
            text: 'إضافة عنوان جديد 📍',
            icon: Icons.add_location_alt_rounded,
            onPressed: _showAddAddressDialog,
          ),
        ),
      ),
    );
  }
}
