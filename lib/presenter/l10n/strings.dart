import 'package:material_ui/material_ui.dart';

/// Every word the app shows, in Arabic and English.
class S {
  const S(this.ar);

  final bool ar;

  static S of(BuildContext context) => S(Localizations.localeOf(context).languageCode == 'ar');

  String _(String a, String e) => ar ? a : e;

  // Brand & auth
  String get appName => _('بايتوكو', 'Baitoko');
  String get appTagline => _('صوّر الإيصال، وتابع شو انصرف وشو لسا.', 'Snap the receipt, see what came back.');
  String get welcomeBack => _('أهلاً فيك من جديد', 'Welcome back');
  String get signInHint => _('سجّل دخولك لتتابع مصاريف الشغل.', 'Sign in to follow your work expenses.');
  String get email => _('البريد الإلكتروني', 'Email');
  String get password => _('كلمة السر', 'Password');
  String get signIn => _('تسجيل الدخول', 'Sign in');
  String get tryDemo => _('جرّب الحساب التجريبي', 'Use the demo account');
  String get emailRequired => _('اكتب بريدك الإلكتروني', 'Enter your email');
  String get emailInvalid => _('البريد لازم يكون متل example@mail.com', 'Use a format like example@mail.com');
  String get passwordShort => _('كلمة السر ٦ أحرف على الأقل', 'At least 6 characters');
  String get wrongLogin => _('البريد أو كلمة السر غلط', 'Email or password is wrong');
  String get noInternet => _('ما في اتصال بالإنترنت', 'No internet connection');
  String get serverDown => _('السيرفر ما عم يرد هلق، جرّب بعد شوي', 'The server is not answering, try again soon');
  String get unexpected => _('صار شي غلط، جرّب مرة تانية', 'Something went wrong, try again');

  // Home
  String greeting(int hour) => hour < 12
      ? _('صباح الخير', 'Good morning')
      : hour < 18
          ? _('نهارك سعيد', 'Good afternoon')
          : _('مساء الخير', 'Good evening');
  String get thisMonth => _('هذا الشهر', 'This month');
  String get receipts => _('الإيصالات', 'Receipts');
  String get newReceipt => _('إيصال جديد', 'New receipt');
  String get offlineNote => _('عم تشوف آخر نسخة محفوظة، ما في اتصال', 'Showing the last saved copy, you are offline');

  // Overview
  String get totalClaims => _('مجموع المطالبات', 'Total claimed');
  String get paid => _('انصرف', 'Paid');
  String get balance => _('قيد المراجعة', 'In review');
  String get paidShare => _('من المبلغ انصرف', 'already paid');
  String get lastUpdate => _('آخر إيصال', 'Last receipt');
  String get byStatus => _('حالة الإيصالات', 'Receipt status');
  String get monthRhythm => _('إيقاع الشهر', 'Month rhythm');
  String get byCategory => _('وين راحت المصاري', 'Where it went');
  String get latest => _('آخر الإيصالات', 'Latest receipts');
  String get seeAll => _('عرض الكل', 'See all');
  String week(int n) => _('أسبوع $n', 'Week $n');

  // Status
  String status(String s) => switch (s) {
        'accept' => _('مقبول', 'Accepted'),
        'reject' => _('مرفوض', 'Rejected'),
        'prossing' || 'processing' => _('قيد المراجعة', 'In review'),
        _ => s.isEmpty ? _('غير معروف', 'Unknown') : s,
      };
  String get all => _('الكل', 'All');

  // Categories
  String category(String type) => switch (type) {
        'transport' => _('مواصلات', 'Transport'),
        'meals' => _('أكل وقهوة', 'Meals'),
        'supplies' => _('قرطاسية وأدوات', 'Supplies'),
        'lodging' => _('إقامة', 'Lodging'),
        'books' => _('كتب ودورات', 'Learning'),
        'client' => _('ضيافة عملاء', 'Clients'),
        _ => _('أخرى', 'Other'),
      };

  // Receipts
  String get emptyMonth => _('ما في إيصالات بهالشهر', 'No receipts this month');
  String get emptyMonthHint => _('صوّر أول إيصال وبيوصل للمحاسبة فوراً.', 'Snap your first one and it goes straight to accounting.');
  String get emptyFilter => _('ما في إيصالات بهالحالة', 'Nothing with this status');
  String get receipt => _('إيصال', 'Receipt');
  String get today => _('اليوم', 'Today');
  String get yesterday => _('مبارح', 'Yesterday');
  String get swipeDelete => _('حذف', 'Delete');
  String get retry => _('حاول مرة تانية', 'Try again');
  String get loadFailed => _('ما قدرنا نجيب الإيصالات', 'Could not load receipts');

  // Detail
  String get details => _('تفاصيل الإيصال', 'Receipt details');
  String get sentOn => _('تاريخ الإرسال', 'Sent on');
  String get shop => _('المحل', 'Shop');
  String get categoryLabel => _('الفئة', 'Category');
  String get reference => _('رقم الإيصال', 'Reference');
  String get journey => _('مسار الإيصال', 'Receipt journey');
  String get stepSent => _('انبعت', 'Sent');
  String get stepReview => _('عند المحاسبة', 'With accounting');
  String get stepAccepted => _('انقبل وانصرف', 'Accepted and paid');
  String get stepRejected => _('انرفض', 'Rejected');
  String get deleteReceipt => _('حذف الإيصال', 'Delete receipt');
  String get deleteQuestion => _('متأكد بدك تحذف هالإيصال؟', 'Delete this receipt?');
  String get deleteHint => _('رح ينشال من قائمة هالشهر وما بيرجع.', 'It leaves this month\'s list for good.');
  String get cancel => _('إلغاء', 'Cancel');
  String get delete => _('احذف', 'Delete');
  String get deleted => _('انحذف الإيصال', 'Receipt deleted');
  String get deleteFailed => _('ما قدرنا نحذف الإيصال', 'Could not delete the receipt');
  String get pinchHint => _('قرّب بإصبعين لتشوف التفاصيل', 'Pinch to look closer');

  // Capture
  String get placeReceipt => _('حطّ الإيصال جوّا الإطار', 'Fit the receipt inside the frame');
  String get demoCamera => _('كاميرا تجريبية', 'Demo camera');
  String get gallery => _('الصور', 'Photos');
  String get capture => _('التقط', 'Capture');
  String get checkReceipt => _('راجع الإيصال', 'Check the receipt');
  String get amount => _('المبلغ (ين)', 'Amount (yen)');
  String get shopName => _('اسم المحل', 'Shop name');
  String get optional => _('اختياري', 'optional');
  String get retake => _('إعادة', 'Retake');
  String get send => _('ابعت الإيصال', 'Send receipt');
  String get sending => _('عم نبعت الإيصال…', 'Sending the receipt…');
  String get sent => _('وصل الإيصال للمحاسبة', 'The receipt reached accounting');
  String get sentHint => _('رح تشوف حالته بقائمة الإيصالات.', 'You will see its status in your receipts.');
  String get another => _('إيصال تاني', 'Another one');
  String get backHome => _('رجوع للرئيسية', 'Back home');
  String get sendFailed => _('ما وصل الإيصال', 'The receipt did not go through');
  String get noCamera => _('ما في كاميرا متاحة، فينا نكمل بالكاميرا التجريبية.', 'No camera here, using the demo camera.');

  // Profile
  String get profile => _('حسابي', 'My account');
  String get language => _('اللغة', 'Language');
  String get appearance => _('المظهر', 'Appearance');
  String get light => _('فاتح', 'Light');
  String get dark => _('داكن', 'Dark');
  String get auto => _('تلقائي', 'Auto');
  String get server => _('السيرفر', 'Server');
  String get demoServer => _('سيرفر تجريبي داخل التطبيق', 'Built-in demo server');
  String get signOut => _('تسجيل الخروج', 'Sign out');
  String get signOutQuestion => _('بدك تطلع من حسابك؟', 'Sign out of your account?');
  String get signOutHint => _('رح تنمسح النسخة المحفوظة على هالجهاز.', 'The copy saved on this phone is removed.');
  String get receiptsThisMonth => _('إيصال بهالشهر', 'receipts this month');
}

/// Levantine month names, the way people say them in Syria.
const arMonths = [
  'كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', //
  'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول',
];
const enMonths = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];
const arWeekdays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
const enWeekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

extension Fmt on S {
  String month(int m) => (ar ? arMonths : enMonths)[(m - 1) % 12];
  String monthShort(int m) => ar ? arMonths[(m - 1) % 12] : enMonths[(m - 1) % 12].substring(0, 3);
  String weekday(DateTime d) => (ar ? arWeekdays : enWeekdays)[d.weekday - 1];
  String dayTitle(DateTime d, DateTime now) {
    final a = DateTime(d.year, d.month, d.day);
    final b = DateTime(now.year, now.month, now.day);
    final diff = b.difference(a).inDays;
    if (diff == 0) return today;
    if (diff == 1) return yesterday;
    return '${weekday(d)} ${d.day} ${month(d.month)}';
  }
}

/// ¥12,400
String yen(int v) {
  final negative = v < 0;
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '${negative ? '-' : ''}¥$b';
}
