# خطوات العمل

1. استبدل `radwanalmsora` و `retwan.tech@gmail.com` في `PackageContents.xml`، و `radwanalmsora` في `installer/QtyByLayer.wxs`.
2. فك الضغط وارفع المحتويات إلى مستودع GitHub. إن لم يظهر مجلد `.github` فأنشئ الملف `.github/workflows/build.yml` من زر Create new file والصق محتواه.
3. من تبويب Actions افتح آخر تشغيل ونزّل `msi`.
4. ثبّت `QtyByLayer-x64.msi` على كمبيوتر فيه AutoCAD وجرّب الأمر `QTYBYLAYER` ثم الإزالة.
   نسخة x86 مخصصة لويندوز 32 بت فقط.

## قبل الرفع للمتجر: زر الشريط (CUIX)
غير مضمّن، ويُصنع من داخل AutoCAD:

1. اكتب `CUI`، ثم من Transfer أنشئ ملف تخصيص جديدًا باسم `QtyByLayer.cuix`.
2. أنشئ أمرًا بالماكرو `^C^CQTYBYLAYER` وضعه في Ribbon Panel داخل Ribbon Tab.
3. انسخ الملف إلى `QtyByLayer.bundle/Contents/`.
4. أضف داخل `<Components>` في `PackageContents.xml`:

```xml
<ComponentEntry AppName="QtyByLayerUI" AppType="CUIX" ModuleName="./Contents/QtyByLayer.cuix" />
```
