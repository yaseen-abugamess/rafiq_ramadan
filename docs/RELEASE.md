# خطوات النشر — رفيق رمضان

## قبل النشر
- [ ] مراجعة نصوص الأدعية والأذكار ومصادرها مع مختص شرعي.
- [ ] رفع `docs/privacy-policy.html` على رابط عام (GitHub Pages).
- [ ] تجربة التطبيق على جهاز Android وجهاز iPhone حقيقيين: التلاوة في الخلفية، التحميل، التذكيرات، الويدجت.
- [ ] رفع رقم الإصدار في `pubspec.yaml` (`version: 1.0.0+1`) مع كل رفع جديد للمتجر.

## Google Play

### ١. إنشاء مفتاح التوقيع (مرة واحدة)
احتفظ بالملف وكلمة المرور في مكان آمن؛ فقدانه يمنع تحديث التطبيق لاحقاً.

```bash
keytool -genkey -v -keystore ~/rafiq-ramadan-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### ٢. إنشاء `android/key.properties` (لا يُرفع إلى git)
```
storePassword=<كلمة مرور المخزن>
keyPassword=<كلمة مرور المفتاح>
keyAlias=upload
storeFile=/Users/mac/rafiq-ramadan-upload.jks
```
بدون هذا الملف يُوقَّع إصدار release بمفتاح debug، وهو لا يُقبل في المتجر.

### ٣. البناء
```bash
flutter build appbundle --release
```
الملف الناتج: `build/app/outputs/bundle/release/app-release.aab`

### ٤. Play Console
- إنشاء التطبيق، ورفع الـ aab على مسار الاختبار الداخلي أولاً.
- تعبئة Data safety وتصنيف المحتوى وتصريح Foreground service من `docs/STORE_LISTING.md`.
- رابط سياسة الخصوصية.

## App Store

### ١. Xcode
- فتح `ios/Runner.xcworkspace`، واختيار الفريق (Team) في Signing & Capabilities.
- إضافة Widget Extension وApp Group كما في خطوات الويدجت (`ios/RamadanWidget/RamadanWidget.swift`).

### ٢. البناء والرفع
```bash
flutter build ipa --release
```
ثم رفع `build/ios/ipa/*.ipa` عبر تطبيق Transporter أو من Xcode ← Organizer.

### ٣. App Store Connect
- App Privacy: «Data Not Collected».
- رابط سياسة الخصوصية، والنصوص واللقطات من `docs/STORE_LISTING.md`.
- ملاحظة للمراجع: «التطبيق مجاني وغير ربحي، كل البيانات تبقى على الجهاز، والصوت من everyayah.com».
