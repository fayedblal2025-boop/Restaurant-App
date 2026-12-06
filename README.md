# 🍽️ تطبيق مطاعم متكامل - خطة التنفيذ الشاملة

## ملخص المشروع

بناء تطبيق Flutter متكامل لإدارة المطاعم يضم 3 واجهات رئيسية (عميل، لوحة تحكم مطعم، مندوب توصيل) ضمن تطبيق واحد (Mono-repo) مع تبديل الواجهة حسب دور المستخدم. يعمل على Android + iOS + Web + Windows.

---

## القرارات التقنية المتفق عليها

| القرار | الخيار |
|---|---|
| **البنية** | Clean Architecture (Feature-First) |
| **إدارة الحالة** | Cubit (flutter_bloc) |
| **قاعدة البيانات** | Supabase (Database + Auth + Storage + Realtime) |
| **الشبكات** | Dio مع Interceptors |
| **حقن الاعتماديات** | GetIt + Injectable |
| **التنقل** | GoRouter مع Route Guards |
| **الخرائط** | Google Maps + OpenStreetMap (قابل للتبديل) |
| **الإشعارات** | FCM (Firebase Cloud Messaging) |
| **التحديثات اللحظية** | Supabase Realtime (WebSockets) |
| **تخزين الصور** | Supabase Storage |
| **الأمان** | Flutter Secure Storage |
| **اللغات** | العربية + الإنجليزية (RTL/LTR) |
| **الثيم** | Light/Dark مع تبديل تلقائي حسب النظام |
| **الألوان** | أحمر داكن / برتقالي دافئ |
| **المنصات** | Android + iOS + Web + Windows |
| **نموذج الأعمال** | مطعم واحد أو متعدد (يحدده الأدمن) |
| **اسم التطبيق** | قابل للتعديل من لوحة التحكم بواسطة الأدمن |

---

## الأدوار (5 أدوار)

| الدور | الصلاحيات |
|---|---|
| **Super Admin** | إدارة النظام الكلي، إعدادات التطبيق، إدارة المطاعم، إدارة المستخدمين والأدوار |
| **Restaurant Manager** | إدارة القائمة والمخزون، الطلبات، العروض، التقارير، توجيه المناديب |
| **Kitchen Staff** | عرض الطلبات المقبولة وتحديث حالتها (يُجهّز → جاهز) |
| **Customer** | تصفح القائمة، الطلب، التتبع، الدفع، التقييم، برنامج الولاء |
| **Driver** | استقبال/قبول/رفض الطلبات، التوجيه، تحديث الحالة، سجل الأرباح |

---

## مراحل حالة الطلب (Order Status Flow)

```mermaid
stateDiagram-v2
    [*] --> Pending: العميل يطلب
    Pending --> Accepted: المطعم يقبل
    Pending --> Rejected: المطعم يرفض
    Pending --> Cancelled: العميل يلغي
    Accepted --> Preparing: المطبخ يبدأ التحضير
    Preparing --> Ready: الطلب جاهز
    Ready --> PickedUp: المندوب استلم
    PickedUp --> OnTheWay: المندوب في الطريق
    OnTheWay --> Delivered: تم التسليم
    Rejected --> [*]
    Cancelled --> [*]
    Delivered --> [*]
```

---

## هيكل المجلدات

```
lib/
├── main.dart
├── app.dart
├── config/
│   ├── routes/
│   │   ├── app_router.dart          # GoRouter setup
│   │   └── route_guards.dart        # Auth & role guards
│   ├── themes/
│   │   ├── app_theme.dart           # Light/Dark themes
│   │   └── app_colors.dart          # Color palette
│   ├── constants/
│   │   └── api_constants.dart
│   └── l10n/                        # Localization
│       ├── app_ar.arb
│       └── app_en.arb
├── core/
│   ├── di/
│   │   └── injection.dart           # GetIt + Injectable setup
│   ├── network/
│   │   ├── dio_client.dart          # Dio setup
│   │   ├── api_interceptor.dart     # Token refresh interceptor
│   │   └── network_info.dart
│   ├── error/
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   ├── usecases/
│   │   └── usecase.dart             # Base UseCase
│   ├── utils/
│   │   ├── extensions.dart
│   │   └── validators.dart
│   ├── widgets/                     # Shared widgets
│   │   ├── app_button.dart
│   │   ├── app_text_field.dart
│   │   ├── loading_indicator.dart
│   │   └── error_widget.dart
│   └── services/
│       ├── secure_storage_service.dart
│       ├── notification_service.dart
│       └── location_service.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── auth_remote_datasource.dart
│   │   │   ├── models/
│   │   │   │   └── user_model.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user_entity.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart
│   │   │   └── usecases/
│   │   │       ├── login_usecase.dart
│   │   │       ├── register_usecase.dart
│   │   │       ├── send_otp_usecase.dart
│   │   │       └── logout_usecase.dart
│   │   └── presentation/
│   │       ├── cubits/
│   │       │   ├── auth_cubit.dart
│   │       │   └── auth_state.dart
│   │       ├── screens/
│   │       │   ├── login_screen.dart
│   │       │   ├── register_screen.dart
│   │       │   ├── otp_screen.dart
│   │       │   └── role_selection_screen.dart
│   │       └── widgets/
│   │           └── social_login_buttons.dart
│   ├── customer/
│   │   ├── home/                    # الصفحة الرئيسية للعميل
│   │   ├── menu/                    # القائمة الذكية
│   │   ├── cart/                    # سلة المشتريات
│   │   ├── orders/                  # الطلبات وتتبعها
│   │   ├── tracking/               # تتبع المندوب على الخريطة
│   │   ├── payment/                # الدفع المتعدد
│   │   ├── reviews/                # التقييم والمراجعات
│   │   ├── loyalty/                # برنامج الولاء
│   │   ├── profile/                # الملف الشخصي والعناوين
│   │   └── addresses/              # إدارة العناوين
│   ├── restaurant/
│   │   ├── dashboard/              # لوحة البيانات
│   │   ├── orders_management/      # إدارة الطلبات المباشرة
│   │   ├── menu_management/        # إدارة القائمة والمخزون
│   │   ├── category_management/    # إدارة الفئات
│   │   ├── promotions/             # العروض الترويجية
│   │   ├── reports/                # التقارير والتحليلات
│   │   ├── driver_assignment/      # توجيه المناديب
│   │   └── user_management/        # إدارة المستخدمين والأدوار
│   ├── kitchen/
│   │   └── orders_view/            # عرض الطلبات لموظف المطبخ
│   ├── driver/
│   │   ├── trips/                  # إدارة الرحلات
│   │   ├── navigation/             # التوجيه والخرائط
│   │   ├── status_update/          # تحديث حالة التوصيل
│   │   └── earnings/               # سجل الأرباح
│   └── admin/
│       ├── app_settings/           # إعدادات التطبيق (الاسم، الهوية)
│       ├── restaurant_management/  # إدارة المطاعم (واحد/متعدد)
│       └── system_users/           # إدارة المستخدمين CRUD
└── shared/
    ├── models/
    │   └── pagination_model.dart
    ├── cubits/
    │   ├── locale_cubit.dart       # تبديل اللغة
    │   └── theme_cubit.dart        # تبديل الثيم
    └── enums/
        ├── user_role.dart
        └── order_status.dart
```

---

## قاعدة بيانات Supabase - الجداول الرئيسية

### جداول المستخدمين والأدوار
| الجدول | الوصف |
|---|---|
| `profiles` | بيانات المستخدم (الاسم، الصورة، رقم الهاتف، الدور) |
| `user_roles` | جدول الأدوار المتاحة |
| `addresses` | عناوين المستخدمين (المنزل، العمل، مخصص) |

### جداول المطعم والقائمة
| الجدول | الوصف |
|---|---|
| `restaurants` | بيانات المطعم (الاسم، الموقع، ساعات العمل) |
| `categories` | فئات الوجبات (مقبلات، أطباق رئيسية، مشروبات) مع صور ووصف |
| `menu_items` | الوجبات (الاسم، الوصف، السعر، الصورة، السعرات، الحساسية) |
| `item_options` | خيارات التخصيص (أحجام، إضافات، إزالات) |
| `item_addons` | الإضافات المتاحة لكل وجبة |

### جداول الطلبات
| الجدول | الوصف |
|---|---|
| `orders` | الطلبات (العميل، المطعم، الحالة، المجموع، الملاحظات) |
| `order_items` | عناصر الطلب مع التخصيصات |
| `order_status_history` | سجل تغييرات حالة الطلب |

### جداول الدفع
| الجدول | الوصف |
|---|---|
| `payments` | المدفوعات (الطريقة، المبلغ، الحالة) |
| `wallets` | المحفظة الداخلية |

### جداول التوصيل
| الجدول | الوصف |
|---|---|
| `deliveries` | تعيين التوصيل (المندوب، الطلب، المسافة، العمولة) |
| `driver_locations` | مواقع المناديب اللحظية |
| `driver_earnings` | سجل أرباح المناديب |

### جداول العروض والولاء
| الجدول | الوصف |
|---|---|
| `promotions` | العروض الترويجية (النوع، القيمة، الشروط، الجدولة) |
| `promo_codes` | كوبونات الخصم |
| `loyalty_points` | نقاط الولاء للعملاء |
| `loyalty_transactions` | سجل اكتساب واستبدال النقاط |

### جداول التقييم والتقارير
| الجدول | الوصف |
|---|---|
| `reviews` | تقييمات العملاء (الطعام، التوصيل، التعليق) |
| `app_settings` | إعدادات التطبيق (الاسم، الشعار، الألوان، العمولات) |

---

## الحزم (Dependencies) المطلوبة

```yaml
dependencies:
  # State Management
  flutter_bloc: ^9.x
  equatable: ^2.x
  
  # Dependency Injection
  get_it: ^8.x
  injectable: ^2.x
  
  # Networking
  dio: ^5.x
  
  # Supabase
  supabase_flutter: ^2.x
  
  # Routing
  go_router: ^14.x
  
  # Localization
  flutter_localizations:
    sdk: flutter
  intl: ^0.19.x
  
  # Storage & Security
  flutter_secure_storage: ^9.x
  shared_preferences: ^2.x
  
  # Maps
  google_maps_flutter: ^2.x
  flutter_map: ^7.x         # OpenStreetMap
  geolocator: ^13.x
  geocoding: ^3.x
  
  # Firebase (Notifications)
  firebase_core: ^3.x
  firebase_messaging: ^15.x
  flutter_local_notifications: ^18.x
  
  # UI & Animations
  cached_network_image: ^3.x
  shimmer: ^3.x
  flutter_svg: ^2.x
  lottie: ^3.x
  animate_do: ^3.x
  google_fonts: ^6.x
  
  # Payments
  flutter_stripe: ^11.x     # Stripe + Apple Pay + Google Pay
  
  # Image Picker
  image_picker: ^1.x
  image_cropper: ^8.x
  
  # Utils
  dartz: ^0.10.x            # Functional programming (Either)
  json_annotation: ^4.x
  freezed_annotation: ^2.x
  url_launcher: ^6.x
  connectivity_plus: ^6.x
  permission_handler: ^11.x

dev_dependencies:
  build_runner: ^2.x
  json_serializable: ^6.x
  freezed: ^2.x
  injectable_generator: ^2.x
  flutter_gen_runner: ^5.x   # Asset generation
```

---

## مراحل التنفيذ

### 🔵 المرحلة 1: البنية الأساسية + Auth + القائمة + الطلبات

#### 1.1 البنية الأساسية (Foundation)
- [NEW] إعداد هيكل المجلدات Feature-First
- [NEW] تكوين Supabase (Database + Auth + Storage)
- [NEW] إعداد Dio مع Interceptors
- [NEW] إعداد GetIt + Injectable
- [NEW] إعداد GoRouter مع Route Guards
- [NEW] إعداد نظام الثيمات (Light/Dark) بلوحة أحمر/برتقالي
- [NEW] إعداد التعريب (العربية/الإنجليزية)
- [NEW] إنشاء Core Widgets (Button, TextField, Loading, Error)
- [NEW] إعداد Supabase Schema (إنشاء الجداول + RLS)

#### 1.2 المصادقة (Authentication)
- [NEW] تسجيل الدخول بالبريد الإلكتروني
- [NEW] تسجيل الدخول بـ OTP (رقم الهاتف)
- [NEW] تسجيل الدخول بحسابات التواصل الاجتماعي (Google, Apple)
- [NEW] شاشة التسجيل مع اختيار الدور
- [NEW] شاشة الملف الشخصي
- [NEW] إدارة العناوين المتعددة
- [NEW] Route Guards حسب الأدوار

#### 1.3 إدارة القائمة (Menu Management - Restaurant Panel)
- [NEW] CRUD للفئات (مع صور ووصف ومعلومات الحساسية)
- [NEW] CRUD للوجبات (الاسم، الوصف، السعر، الصورة، السعرات)
- [NEW] خيارات التخصيص (أحجام، إضافات)
- [NEW] خيار "نفذت الكمية"
- [NEW] رفع الصور عبر Supabase Storage

#### 1.4 القائمة الذكية (Customer Menu)
- [NEW] عرض الفئات والوجبات مع صور عالية الجودة
- [NEW] صفحة تفاصيل الوجبة (المكونات، السعرات، الحساسية)
- [NEW] تخصيص الطلب (إضافة/إزالة مكونات، اختيار الحجم)
- [NEW] البحث والفلترة

#### 1.5 سلة المشتريات والطلبات
- [NEW] سلة المشتريات المعززة (الضرائب، رسوم التوصيل)
- [NEW] Upselling (اقتراح أطباق جانبية)
- [NEW] ملاحظات خاصة للمطبخ
- [NEW] إنشاء الطلب
- [NEW] شاشة إدارة الطلبات المباشرة (المطعم)
- [NEW] قبول/رفض الطلبات
- [NEW] تحديث حالة الطلب (7 حالات)
- [NEW] Supabase Realtime لتحديث الحالة لحظياً
- [NEW] واجهة المطبخ (عرض الطلبات المقبولة)

#### 1.6 إدارة المستخدمين (Admin Panel)
- [NEW] CRUD كامل للمستخدمين
- [NEW] تعيين وتعديل الأدوار
- [NEW] إعدادات التطبيق (الاسم، الهوية البصرية)

---

### 🟡 المرحلة 2: الدفع + التتبع + المندوب

#### 2.1 نظام الدفع المتعدد
- [NEW] الدفع عند الاستلام
- [NEW] Stripe (بطاقات الائتمان)
- [NEW] Apple Pay / Google Pay
- [NEW] المحفظة الداخلية
- [NEW] PayPal
- [NEW] بوابات الدفع المصرية (Fawry, Paymob)

#### 2.2 تتبع الطلب والمندوب
- [NEW] تتبع حالة الطلب المباشر للعميل
- [NEW] تتبع موقع المندوب على الخريطة (Google Maps / OSM)
- [NEW] إرسال موقع المندوب كل 10 ثوانٍ عبر Supabase Realtime
- [NEW] الوقت المتوقع للوصول (ETA)

#### 2.3 تطبيق المندوب
- [NEW] استقبال إشعارات الطلبات الجديدة
- [NEW] قبول/رفض الطلبات مع تفاصيل المسافة والأجر
- [NEW] التوجيه من المطعم للعميل (Google Maps / OSM)
- [NEW] أزرار تحديث حالة التوصيل السريعة
- [NEW] سجل الأرباح (يومي/أسبوعي)
- [NEW] حساب العمولة (ثابتة + حسب المسافة)

#### 2.4 الإشعارات
- [NEW] FCM للإشعارات الخلفية
- [NEW] إشعارات داخل التطبيق
- [NEW] إشعارات تحديث حالة الطلب

---

### 🟢 المرحلة 3: الولاء + العروض + التقارير

#### 3.1 برنامج الولاء
- [NEW] نظام النقاط (قابل للتخصيص من لوحة التحكم)
- [NEW] اكتساب النقاط مع كل طلب
- [NEW] استبدال النقاط بخصومات أو وجبات مجانية
- [NEW] عرض رصيد النقاط للعميل

#### 3.2 العروض الترويجية
- [NEW] كوبونات خصم (نسبة مئوية / مبلغ ثابت)
- [NEW] عروض مجدولة بوقت محدد
- [NEW] توصيل مجاني عند حد أدنى
- [NEW] اشتري 1 واحصل على 1 مجاناً (BOGO)
- [NEW] خصم الطلب الأول للعملاء الجدد
- [NEW] تبديل وتفعيل/تعطيل العروض من لوحة التحكم

#### 3.3 التقييم والمراجعات
- [NEW] تقييم جودة الطعام (نجوم)
- [NEW] تقييم سرعة التوصيل
- [NEW] كتابة مراجعات نصية
- [NEW] عرض التقييمات في صفحة المطعم

#### 3.4 التقارير والتحليلات
- [NEW] لوحة بيانات المبيعات اليومية/الأسبوعية/الشهرية
- [NEW] الأصناف الأكثر طلباً
- [NEW] أوقات الذروة
- [NEW] رسوم بيانية تفاعلية (Charts)
- [NEW] تصدير التقارير (PDF/CSV)

---

## خطة التحقق (Verification Plan)

### الاختبارات الآلية
```bash
flutter test                    # Unit & Widget tests
flutter test integration_test   # Integration tests
```

### التحقق اليدوي
- اختبار تدفق التسجيل والمصادقة لكل دور
- اختبار تدفق الطلب الكامل (من القائمة حتى التسليم)
- اختبار التحديثات اللحظية بين الأدوار
- اختبار التطبيق على Android + iOS + Web + Windows
- اختبار RTL/LTR بالعربية والإنجليزية
- اختبار Light/Dark mode

---

> [!IMPORTANT]
> هل تريد البدء بالمرحلة الأولى مباشرة؟ المرحلة الأولى تشمل: البنية الأساسية + المصادقة + إدارة القائمة + الطلبات + إدارة المستخدمين. هذه المرحلة ضخمة وسنبنيها خطوة بخطوة.

> [!NOTE]
> **بوابات الدفع المصرية**: سنستخدم Paymob و Fawry لتغطية جميع طرق الدفع داخل مصر (فوري، فودافون كاش، بطاقات ميزة، إلخ).

> [!WARNING]
> **Google Maps API**: يحتاج إلى API Key مدفوع. لكن هناك حصة مجانية شهرية ($200 credits). سيتم إعداد التبديل لـ OpenStreetMap كبديل مجاني.
