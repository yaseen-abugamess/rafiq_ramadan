# نشر صفحة سياسة الخصوصية على GitHub Pages

النتيجة رابط عام ثابت مثل:
`https://USERNAME.github.io/rafiq-ramadan-privacy/`
تضعه في App Store Connect وفي Google Play Console.

## الطريقة الأسهل: من المتصفح (بدون أوامر)

1. ادخل github.com، ثم اضغط **+** أعلى اليمين، ثم **New repository**.
2. أعطِه اسماً مثل `rafiq-ramadan-privacy`، واختر **Public**، ثم **Create repository**.
3. في صفحة المستودع اضغط **uploading an existing file**.
4. اسحب ملف `docs/privacy-policy.html`.
   - **مهم:** غيّر اسمه قبل الرفع إلى `index.html`، حتى يفتح الرابط مباشرة دون كتابة اسم الملف.
5. اضغط **Commit changes**.
6. افتح **Settings**، ثم **Pages** من القائمة الجانبية:
   - Source: **Deploy from a branch**
   - Branch: **main**، والمجلد **/ (root)**
   - اضغط **Save**
7. انتظر دقيقة أو دقيقتين ثم حدّث الصفحة، وسيظهر الرابط أعلاها:
   `https://USERNAME.github.io/rafiq-ramadan-privacy/`

## الطريقة الثانية: من الطرفية (git)

```bash
mkdir ~/rafiq-ramadan-privacy && cd ~/rafiq-ramadan-privacy
cp ~/Documents/Apps/rafiq_ramadan/docs/privacy-policy.html index.html
git init -b main
git add index.html
git commit -m "Privacy policy"
git remote add origin https://github.com/USERNAME/rafiq-ramadan-privacy.git
git push -u origin main
```

قبل الأمر الأخير يجب أن تكون أنشأت المستودع فارغاً على GitHub (الخطوتان 1 و2 أعلاه). بعد ذلك فعّل Pages من الإعدادات كما في الخطوة 6.

## لماذا مستودع منفصل؟

- كود التطبيق يبقى خاصاً (Private)، وصفحة الخصوصية وحدها عامة.
- GitHub Pages في الحساب المجاني لا يعمل إلا على المستودعات العامة.

## تحديث الصفحة لاحقاً

عدّل `index.html` في المستودع، بالقلم ✏️ من المتصفح أو عبر git push. يتحدّث الرابط خلال دقائق ويبقى كما هو.

## أين تضع الرابط

- **App Store Connect:** App Information ← Privacy Policy URL.
- **Google Play Console:** Policy ← App content ← Privacy policy.
- يمكن استخدام الرابط نفسه كـ Support URL في App Store، لأن الصفحة فيها بريد التواصل.
