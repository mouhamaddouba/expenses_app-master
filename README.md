# Baitoko · المصاريف

صوّر إيصال الشغل، ابعته للمحاسبة، وتابع شو انصرف وشو لسا قيد المراجعة.
Snap a work receipt, send it to accounting, and follow what was paid.

## شو الجديد بهالنسخة (2.0)

- **فلاتر 3.50.4** (Dart 3.14) وكل الحزم على آخر نسخة: `flutter_bloc 9`، `hive_ce`، `http 1.x`، `camera 0.12`، `connectivity_plus 7`، `material_ui`.
- **منصات جديدة** لأندرويد وiOS والويب، مع نفس المعرّف `com.example.expenses_app` ونفس أيقونة التطبيق.
- **تصميم جديد "Washi ledger"**: ورق دافئ، لون البرقوقي من شعار بايتوكو، الزعفراني للمبالغ يلي انصرفت، وختم حبر لكل حالة إيصال. فاتح وداكن، عربي (RTL) وإنكليزي.
- **حركات ناعمة وهادية** من نواة حركة وحدة (`lib/presenter/motion`): منحنى iOS "fluid"، نوابض للّمس، دخول متتابع للعناصر، أرقام بتعدّ، حلقة بتنرسم، Hero للإيصال، شيتات بتطلع بهدوء.
- **ميزات جديدة**: اختيار الشهر (آخر ١٢ شهر)، فلترة حسب الحالة، تجميع حسب اليوم، سحب للحذف، إيقاع الشهر بالأسابيع، وين راحت المصاري حسب الفئة، مسار الإيصال، إدخال المبلغ واسم المحل والفئة قبل الإرسال، اختيار صورة من المعرض، تكبير الإيصال بإصبعين، نسخة محفوظة للقراءة بلا إنترنت.
- **إصلاحات**: رفع الإيصال كان دايماً يرجّع فشل، الشهر كان ثابت على "9"، وبعض الطلبات ما كانت تمر من الـ client المحقون.

## السيرفر

السيرفر الأصلي (`baitoko.com`) ما قدرت أوصله من بيئة البناء، فما بعرف إذا شغال أو واقف. لهيك في سيرفر تجريبي بنفس المسارات ونفس شكل الـ JSON:

| المسار | الطريقة |
|---|---|
| `/auth/login` (form: `email`, `password`) | POST |
| `/test_v0.1/expenses/web/index.php/api/get_employee_receipts_list?userId&month[&year]` | GET |
| `/test_v0.1/expenses/web/index.php/api/delete_receipt?receiptId` | GET |
| `/test_v0.1/expenses/web/index.php/api/add_receipt` (multipart: `amount`, `shopName`, `type`, `img`) | POST |

نفس المحرّك (`lib/data/mock/mock_engine.dart`، Dart صافي) بيشتغل بطريقتين:

1. **جوّا التطبيق** (الافتراضي): `USE_MOCK_API=true`، بيشتغل بلا شبكة.
2. **سيرفر مستقل** في `backend/`:

```bash
cd backend
dart run bin/server.dart                         # على المنفذ 8080
PORT=3001 PUBLIC_URL=http://192.168.1.5:3001 dart run bin/server.dart
```

وبعدها شغّل التطبيق عليه:

```bash
flutter run --dart-define=USE_MOCK_API=false --dart-define=SERVER_URL=http://192.168.1.5:8080
```

أو على السيرفرات الأصلية:

```bash
flutter run --dart-define=USE_MOCK_API=false
```

(فيك تحدد `AUTH_BASE_URL` و`API_BASE_URL` كل وحدة لحالها.)

**حساب تجريبي:** `demo@baitoko.app` / `12345678` (أو زر "جرّب الحساب التجريبي" بشاشة الدخول).

## التشغيل والاختبار

```bash
flutter pub get
flutter run
flutter analyze
flutter test                              # اختبارات المحرّك ورحلة كاملة بالتطبيق
flutter test tool/screenshots_test.dart   # صور الشاشات في build/screenshots
cd backend && dart test                   # اختبارات السيرفر المستقل
```

## البنية

```
lib/
  core/        config, network, settings
  data/        api client, models, data sources, repositories, mock/ (engine + in-app client)
  domain/      entities, repositories, use cases
  presenter/   blocs, pages, widgets, theme, motion, l10n
backend/       standalone dart:io server using the same engine
tool/          screenshot renderer
```

## ما تجرّب لسا

- ما انجرّب على جهاز حقيقي ولا انبنى APK أو iOS (البيئة ما فيها Android/iOS SDK). انبنى للويب بس.
- الكاميرا الحقيقية ما انجربت؛ بالاختبارات والويب في كاميرا تجريبية بتولّد إيصال.
- السيرفر الأصلي ما انجرب لأنه محجوب عن بيئة البناء.
