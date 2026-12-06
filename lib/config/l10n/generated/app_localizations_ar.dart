// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'تطبيق المطعم';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get register => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get orContinueWith => 'أو تابع باستخدام';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get sendOtp => 'إرسال رمز التحقق';

  @override
  String get verifyOtp => 'تحقق من الرمز';

  @override
  String otpSentTo(String target) {
    return 'تم إرسال رمز التحقق إلى $target';
  }

  @override
  String get enterOtp => 'أدخل رمز التحقق';

  @override
  String get resendOtp => 'إعادة إرسال الرمز';

  @override
  String get selectRole => 'اختر دورك';

  @override
  String get customer => 'عميل';

  @override
  String get driver => 'مندوب توصيل';

  @override
  String get restaurantManager => 'مدير مطعم';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get systemMode => 'حسب النظام';

  @override
  String get home => 'الرئيسية';

  @override
  String get menu => 'القائمة';

  @override
  String get cart => 'السلة';

  @override
  String get orders => 'الطلبات';

  @override
  String get more => 'المزيد';

  @override
  String get categories => 'الفئات';

  @override
  String get allCategories => 'جميع الفئات';

  @override
  String get addCategory => 'إضافة فئة';

  @override
  String get editCategory => 'تعديل الفئة';

  @override
  String get deleteCategory => 'حذف الفئة';

  @override
  String get categoryName => 'اسم الفئة';

  @override
  String get categoryDescription => 'وصف الفئة';

  @override
  String get categoryImage => 'صورة الفئة';

  @override
  String get menuItems => 'الوجبات';

  @override
  String get addMenuItem => 'إضافة وجبة';

  @override
  String get editMenuItem => 'تعديل الوجبة';

  @override
  String get deleteMenuItem => 'حذف الوجبة';

  @override
  String get itemName => 'اسم الوجبة';

  @override
  String get itemDescription => 'وصف الوجبة';

  @override
  String get itemPrice => 'السعر';

  @override
  String get itemImage => 'صورة الوجبة';

  @override
  String get calories => 'السعرات الحرارية';

  @override
  String get allergyInfo => 'معلومات الحساسية';

  @override
  String get ingredients => 'المكونات';

  @override
  String get outOfStock => 'نفذت الكمية';

  @override
  String get available => 'متاح';

  @override
  String get size => 'الحجم';

  @override
  String get small => 'صغير';

  @override
  String get medium => 'وسط';

  @override
  String get large => 'كبير';

  @override
  String get addons => 'إضافات';

  @override
  String get specialInstructions => 'ملاحظات خاصة';

  @override
  String get customize => 'تخصيص';

  @override
  String get addToCart => 'أضف إلى السلة';

  @override
  String get removeFromCart => 'إزالة من السلة';

  @override
  String get cartEmpty => 'سلة المشتريات فارغة';

  @override
  String get cartSubtotal => 'المجموع الفرعي';

  @override
  String get deliveryFee => 'رسوم التوصيل';

  @override
  String get tax => 'الضريبة';

  @override
  String get total => 'الإجمالي';

  @override
  String get promoCode => 'كود الخصم';

  @override
  String get applyCode => 'تطبيق';

  @override
  String get checkout => 'إتمام الطلب';

  @override
  String get youMightLike => 'قد يعجبك أيضاً';

  @override
  String get placeOrder => 'تأكيد الطلب';

  @override
  String get orderPlaced => 'تم تقديم الطلب بنجاح!';

  @override
  String get orderDetails => 'تفاصيل الطلب';

  @override
  String get orderHistory => 'سجل الطلبات';

  @override
  String orderNumber(String number) {
    return 'طلب #$number';
  }

  @override
  String get orderStatus => 'حالة الطلب';

  @override
  String get statusPending => 'بانتظار الموافقة';

  @override
  String get statusAccepted => 'مقبول';

  @override
  String get statusPreparing => 'يُجهّز';

  @override
  String get statusReady => 'جاهز للاستلام';

  @override
  String get statusPickedUp => 'تم الاستلام';

  @override
  String get statusOnTheWay => 'في الطريق';

  @override
  String get statusDelivered => 'تم التسليم';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get statusRejected => 'مرفوض';

  @override
  String get trackOrder => 'تتبع الطلب';

  @override
  String estimatedTime(String minutes) {
    return 'الوقت المتوقع: $minutes دقيقة';
  }

  @override
  String get driverOnTheWay => 'المندوب في الطريق';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get cashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get creditCard => 'بطاقة ائتمان';

  @override
  String get wallet => 'المحفظة';

  @override
  String get applePay => 'Apple Pay';

  @override
  String get googlePay => 'Google Pay';

  @override
  String get rateOrder => 'قيّم طلبك';

  @override
  String get foodQuality => 'جودة الطعام';

  @override
  String get deliverySpeed => 'سرعة التوصيل';

  @override
  String get writeReview => 'اكتب تقييماً...';

  @override
  String get submitReview => 'إرسال التقييم';

  @override
  String get loyaltyPoints => 'نقاط الولاء';

  @override
  String pointsBalance(String points) {
    return '$points نقطة';
  }

  @override
  String get redeemPoints => 'استبدال النقاط';

  @override
  String get manageOrders => 'إدارة الطلبات';

  @override
  String get newOrders => 'طلبات جديدة';

  @override
  String get activeOrders => 'طلبات نشطة';

  @override
  String get completedOrders => 'طلبات مكتملة';

  @override
  String get acceptOrder => 'قبول الطلب';

  @override
  String get rejectOrder => 'رفض الطلب';

  @override
  String get startPreparing => 'بدء التحضير';

  @override
  String get markReady => 'تحديد كجاهز';

  @override
  String get manageMenu => 'إدارة القائمة';

  @override
  String get promotions => 'العروض';

  @override
  String get addPromotion => 'إضافة عرض';

  @override
  String get reports => 'التقارير';

  @override
  String get analytics => 'التحليلات';

  @override
  String get dailySales => 'المبيعات اليومية';

  @override
  String get topItems => 'الأكثر طلباً';

  @override
  String get peakHours => 'أوقات الذروة';

  @override
  String get users => 'المستخدمون';

  @override
  String get addUser => 'إضافة مستخدم';

  @override
  String get editUser => 'تعديل المستخدم';

  @override
  String get deleteUser => 'حذف المستخدم';

  @override
  String get userRole => 'دور المستخدم';

  @override
  String get superAdmin => 'مدير النظام';

  @override
  String get kitchenStaff => 'موظف المطبخ';

  @override
  String get assignRole => 'تعيين الدور';

  @override
  String get appSettings => 'إعدادات التطبيق';

  @override
  String get brandName => 'اسم العلامة التجارية';

  @override
  String get brandLogo => 'شعار العلامة التجارية';

  @override
  String get deliveryTrips => 'رحلات التوصيل';

  @override
  String get acceptTrip => 'قبول الرحلة';

  @override
  String get rejectTrip => 'رفض الرحلة';

  @override
  String get pickedUpOrder => 'تم استلام الطلب';

  @override
  String get arrivedAtCustomer => 'وصلت للعميل';

  @override
  String get deliveryCompleted => 'تم التسليم';

  @override
  String get earnings => 'الأرباح';

  @override
  String get todayEarnings => 'أرباح اليوم';

  @override
  String get weeklyEarnings => 'الأرباح الأسبوعية';

  @override
  String tripDistance(String distance) {
    return 'المسافة: $distance كم';
  }

  @override
  String tripFee(String fee) {
    return 'الأجر: $fee';
  }

  @override
  String get addresses => 'العناوين';

  @override
  String get addAddress => 'إضافة عنوان';

  @override
  String get editAddress => 'تعديل العنوان';

  @override
  String get homeAddress => 'المنزل';

  @override
  String get workAddress => 'العمل';

  @override
  String get otherAddress => 'آخر';

  @override
  String get search => 'بحث';

  @override
  String get searchMenu => 'ابحث في القائمة...';

  @override
  String get filter => 'تصفية';

  @override
  String get sortBy => 'ترتيب حسب';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get confirm => 'تأكيد';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get ok => 'حسناً';

  @override
  String get close => 'إغلاق';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'نجاح';

  @override
  String get warning => 'تحذير';

  @override
  String get noInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get somethingWentWrong => 'حدث خطأ ما';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get uploadImage => 'رفع صورة';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختر من المعرض';

  @override
  String get currency => 'ج.م';

  @override
  String egp(String amount) {
    return '$amount ج.م';
  }
}
