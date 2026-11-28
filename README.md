# سباق العراق 🇮🇶

لعبة عربية تعمل دون اتصال، مبنية على Canvas وJavaScript داخل تطبيق Flutter عبر WebView.

## البناء الآلي
من تبويب Actions شغّل Build Iraq Race APK أو ادفع تحديثاً إلى main. ينتج البناء ملف Iraq-Race-APK ضمن Artifacts.

## البناء المحلي
```bash
flutter create --platforms=android --project-name iraq_race .
flutter pub get
flutter analyze
flutter build apk --release
```

الإصدار الأول هو تغليف اللعبة الأصلية؛ يجب اختبار APK على جهاز فعلي قبل اعتماده.