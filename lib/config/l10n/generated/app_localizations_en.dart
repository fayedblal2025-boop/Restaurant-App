// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Restaurant App';

  @override
  String get login => 'Login';

  @override
  String get register => 'Register';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get phone => 'Phone Number';

  @override
  String get fullName => 'Full Name';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get orContinueWith => 'Or continue with';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String otpSentTo(String target) {
    return 'OTP sent to $target';
  }

  @override
  String get enterOtp => 'Enter verification code';

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get selectRole => 'Select your role';

  @override
  String get customer => 'Customer';

  @override
  String get driver => 'Delivery Driver';

  @override
  String get restaurantManager => 'Restaurant Manager';

  @override
  String get logout => 'Logout';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get systemMode => 'System Default';

  @override
  String get home => 'Home';

  @override
  String get menu => 'Menu';

  @override
  String get cart => 'Cart';

  @override
  String get orders => 'Orders';

  @override
  String get more => 'More';

  @override
  String get categories => 'Categories';

  @override
  String get allCategories => 'All Categories';

  @override
  String get addCategory => 'Add Category';

  @override
  String get editCategory => 'Edit Category';

  @override
  String get deleteCategory => 'Delete Category';

  @override
  String get categoryName => 'Category Name';

  @override
  String get categoryDescription => 'Category Description';

  @override
  String get categoryImage => 'Category Image';

  @override
  String get menuItems => 'Menu Items';

  @override
  String get addMenuItem => 'Add Menu Item';

  @override
  String get editMenuItem => 'Edit Menu Item';

  @override
  String get deleteMenuItem => 'Delete Menu Item';

  @override
  String get itemName => 'Item Name';

  @override
  String get itemDescription => 'Item Description';

  @override
  String get itemPrice => 'Price';

  @override
  String get itemImage => 'Item Image';

  @override
  String get calories => 'Calories';

  @override
  String get allergyInfo => 'Allergy Information';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get outOfStock => 'Out of Stock';

  @override
  String get available => 'Available';

  @override
  String get size => 'Size';

  @override
  String get small => 'Small';

  @override
  String get medium => 'Medium';

  @override
  String get large => 'Large';

  @override
  String get addons => 'Add-ons';

  @override
  String get specialInstructions => 'Special Instructions';

  @override
  String get customize => 'Customize';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get removeFromCart => 'Remove from Cart';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get deliveryFee => 'Delivery Fee';

  @override
  String get tax => 'Tax';

  @override
  String get total => 'Total';

  @override
  String get promoCode => 'Promo Code';

  @override
  String get applyCode => 'Apply';

  @override
  String get checkout => 'Checkout';

  @override
  String get youMightLike => 'You might also like';

  @override
  String get placeOrder => 'Place Order';

  @override
  String get orderPlaced => 'Order Placed Successfully!';

  @override
  String get orderDetails => 'Order Details';

  @override
  String get orderHistory => 'Order History';

  @override
  String orderNumber(String number) {
    return 'Order #$number';
  }

  @override
  String get orderStatus => 'Order Status';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusPreparing => 'Preparing';

  @override
  String get statusReady => 'Ready for Pickup';

  @override
  String get statusPickedUp => 'Picked Up';

  @override
  String get statusOnTheWay => 'On the Way';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get trackOrder => 'Track Order';

  @override
  String estimatedTime(String minutes) {
    return 'Estimated Time: $minutes min';
  }

  @override
  String get driverOnTheWay => 'Driver is on the way';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get cashOnDelivery => 'Cash on Delivery';

  @override
  String get creditCard => 'Credit Card';

  @override
  String get wallet => 'Wallet';

  @override
  String get applePay => 'Apple Pay';

  @override
  String get googlePay => 'Google Pay';

  @override
  String get rateOrder => 'Rate your order';

  @override
  String get foodQuality => 'Food Quality';

  @override
  String get deliverySpeed => 'Delivery Speed';

  @override
  String get writeReview => 'Write a review...';

  @override
  String get submitReview => 'Submit Review';

  @override
  String get loyaltyPoints => 'Loyalty Points';

  @override
  String pointsBalance(String points) {
    return '$points Points';
  }

  @override
  String get redeemPoints => 'Redeem Points';

  @override
  String get manageOrders => 'Manage Orders';

  @override
  String get newOrders => 'New Orders';

  @override
  String get activeOrders => 'Active Orders';

  @override
  String get completedOrders => 'Completed Orders';

  @override
  String get acceptOrder => 'Accept Order';

  @override
  String get rejectOrder => 'Reject Order';

  @override
  String get startPreparing => 'Start Preparing';

  @override
  String get markReady => 'Mark Ready';

  @override
  String get manageMenu => 'Manage Menu';

  @override
  String get promotions => 'Promotions';

  @override
  String get addPromotion => 'Add Promotion';

  @override
  String get reports => 'Reports';

  @override
  String get analytics => 'Analytics';

  @override
  String get dailySales => 'Daily Sales';

  @override
  String get topItems => 'Top Items';

  @override
  String get peakHours => 'Peak Hours';

  @override
  String get users => 'Users';

  @override
  String get addUser => 'Add User';

  @override
  String get editUser => 'Edit User';

  @override
  String get deleteUser => 'Delete User';

  @override
  String get userRole => 'User Role';

  @override
  String get superAdmin => 'Super Admin';

  @override
  String get kitchenStaff => 'Kitchen Staff';

  @override
  String get assignRole => 'Assign Role';

  @override
  String get appSettings => 'App Settings';

  @override
  String get brandName => 'Brand Name';

  @override
  String get brandLogo => 'Brand Logo';

  @override
  String get deliveryTrips => 'Delivery Trips';

  @override
  String get acceptTrip => 'Accept Trip';

  @override
  String get rejectTrip => 'Reject Trip';

  @override
  String get pickedUpOrder => 'Picked Up Order';

  @override
  String get arrivedAtCustomer => 'Arrived at Customer';

  @override
  String get deliveryCompleted => 'Delivery Completed';

  @override
  String get earnings => 'Earnings';

  @override
  String get todayEarnings => 'Today\'s Earnings';

  @override
  String get weeklyEarnings => 'Weekly Earnings';

  @override
  String tripDistance(String distance) {
    return 'Distance: $distance km';
  }

  @override
  String tripFee(String fee) {
    return 'Fee: $fee';
  }

  @override
  String get addresses => 'Addresses';

  @override
  String get addAddress => 'Add Address';

  @override
  String get editAddress => 'Edit Address';

  @override
  String get homeAddress => 'Home';

  @override
  String get workAddress => 'Work';

  @override
  String get otherAddress => 'Other';

  @override
  String get search => 'Search';

  @override
  String get searchMenu => 'Search menu...';

  @override
  String get filter => 'Filter';

  @override
  String get sortBy => 'Sort By';

  @override
  String get noResults => 'No results found';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get confirm => 'Confirm';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Close';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get warning => 'Warning';

  @override
  String get noInternet => 'No internet connection';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get uploadImage => 'Upload Image';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get currency => 'EGP';

  @override
  String egp(String amount) {
    return '$amount EGP';
  }
}
