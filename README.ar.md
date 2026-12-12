<div dir="rtl" align="right">

<p align="center"><img src="assets/brand/product.svg" alt="Crucible" width="64" height="64"></p>

# Crucible

**تنسيق بناء محلي حتمي لمشاريع متعددة اللغات، دون استبدال سلاسل الأدوات.**

[![Java](https://img.shields.io/badge/JAVA-25-ffb86b?style=for-the-badge&logo=openjdk&logoColor=0b0d10&labelColor=1b1f27)](https://openjdk.org/)
[![Maven](https://img.shields.io/badge/BUILD-MAVEN-c71a36?style=for-the-badge&logo=apachemaven&logoColor=0b0d10&labelColor=1b1f27)](https://maven.apache.org/)
[![CI](https://github.com/Sifr-Dev/Crucible/actions/workflows/ci.yml/badge.svg)](https://github.com/Sifr-Dev/Crucible/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=1b1f27)](LICENSE)

[English](README.md) · **العربية**

## ما هي

Crucible أداة سطر أوامر بجافا 25 لمستودعات تبني فعلًا بسلاسل أدوات حقيقية
وتريد أن يكون ترتيب البناء وعرض التوازي وقرارات التخزين في إعلان واحد. يعلن
الهدف وصفته ودليل عمله ومدخلاته ومخرجاته وقائمة بيئته المسموح بها ومهلة تنفيذه
واعتمادياته. تبصم Crucible هذا الإعلان، وتجدول الأهداف المستقلة بالتوازي،
وتستدعي المترجمات وأدوات البناء المثبَّتة، ولا تستعيد إلا المخرجات الناجحة التي
ما زالت بصمتها مطابقة.

هي موجهة إلى المشاريع متعددة اللغات التي صار فيها `Makefile` أو كومة من
سكربتات الصدفة الوصف الوحيد للبناء. يبقى الرسم صريحًا، وتبقى الأدوات هي التي
يستخدمها المشروع أصلًا، والتشغيل الثاني قرار مخزن لا تخمين.

توجد مهايئات لـ cmake وninja وcargo وzig وgo وgradle وmaven وdotnet وuv
وnode وdart و`argv` الحر. تحققت عشرة من أصل أحد عشر مهايئة أدوات من طرف إلى
طرف مقابل سلسلة الأدوات الحقيقية، بناء بارد ثم إصابة مخزن دافئة. الاستثناء هو
Gradle: المهايئة تستدعي `gradle` من `PATH`، والمشروع الذي يثبّت إصدار غلاف
يُعبَّر عنه بشكل أفضل بهدف `exec` يشغّل `./gradlew`.

المتطلبات: JDK 25 أو أحدث. وللبناء من المصدر يلزم Maven 3.10 أو أحدث.

## البدء السريع

في المثال داخل `examples/exec` هدفان. `generate` يكتب `generated.txt` من
`input.txt`، و`verify` يعتمد على `generate` ويقارن المخرج بـ`expected.txt`.

<div dir="ltr" align="left">

```sh
git clone https://github.com/Sifr-Dev/Crucible.git
cd Crucible
mvn -q verify

bin/sifr-crucible plan examples/exec/crucible.json
bin/sifr-crucible run  examples/exec/crucible.json
bin/sifr-crucible run  examples/exec/crucible.json
```

</div>

يطبع `plan` الأمر المحلول لكل هدف:

<div dir="ltr" align="left">

```text
generate [exec] /bin/sh -c printf 'generated from declared input\n' > generated.txt -> [generated.txt]
verify [exec] /bin/sh -c cmp generated.txt expected.txt -> []
```

</div>

التشغيل الأول ينفّذ الهدفين:

<div dir="ltr" align="left">

```text
generate SUCCEEDED
verify SUCCEEDED
```

</div>

والتشغيل الثاني يستعيدهما من المخزن المحلي:

<div dir="ltr" align="left">

```text
generate CACHE_HIT restored verified outputs
verify CACHE_HIT restored verified outputs
```

</div>

يُكتب المخزن في `examples/exec/.crucible/cache`. ولفحص بصمة هدف:

<div dir="ltr" align="left">

```sh
bin/sifr-crucible why examples/exec/crucible.json
```

</div>

الأوامر هي `plan` و`run` و`graph` و`why`. يحد `--jobs N` التوازي، والافتراضي
`min(cores, 8)`. بلا أسماء أهداف تُختار كل الأهداف. مع أسماء، يُختار كل هدف
مطلوب وكل اعتمادياته المتعدية بترتيب الخطة العام.

## كيف تقرر

- **الخطة.** تُرتَّب الأهداف طوبولوجيًا بقائمة جاهزة معجمية. أي دورة تفشل قبل
  تنفيذ أي شيء.
- **البصمة.** يغطي هاش الهدف الوصفة المحلولة، ومحتوى كل مدخل معلن، وقيم متغيرات
  البيئة المسموح بها والمطلوبة من المهايئة، والبصمات المتعدية لاعتمادياته. لا
  تدخل أوقات تعديل الملفات.
- **المخزن.** لا تكون الإصابة إلا عند مطابقة البصمة وبقاء كل كتلة مخزنة مطابقة
  لـSHA-256 الخاصة بها. تعيد الاستعادة البايتات وبتات صلاحيات POSIX. الأهداف
  الفاشلة والمنتهية بالمهلة لا تُخزَّن.
- **الاحتواء.** الهدف الذي يتعذر بدؤه يفشل وحده، ويُتخطى معتمدوه، وتستمر
  الأهداف المستقلة.

العقد الكامل، بما يخرج عنه عمدًا، في
[docs/ar/DETERMINISM.md](docs/ar/DETERMINISM.md).

## ما لا تفعله

لا تستبدل Crucible مترجمًا ولا مدير حزم ولا نظام بناء. لا تشغّل مخزنًا بعيدًا
أو مشتركًا، ولا توزّع التنفيذ بين الأجهزة، ولا تعزل عملية في صندوق رمل، ولا
تعزل مجموعة عمليات، ولا تستنتج رسم اعتماديات مغلقًا لسلسلة الأدوات، ولا تجعل
سلسلة أدوات قابلة للإعادة عبر الأجهزة. لا تثبّت إصدارات سلاسل الأدوات ولا
تتحقق من أن المترجم ينتج المخرج نفسه مرتين.

## التوثيق

| المستند | المحتوى |
|---|---|
| [البنية](docs/ar/ARCHITECTURE.md) | المسار، والمكوّنات، والجدولة، ونموذج العمليات، وتخطيط المخزن |
| [عقد الحتمية](docs/ar/DETERMINISM.md) | ما تغطيه البصمة، وما تستبعده، وما يُضمن |
| [التحقق](docs/ar/VERIFICATION.md) | مجموعة الاختبارات، وأدلة سطر الأوامر، ومصفوفة المهايئات على هذا الجهاز |
| [القياسات](docs/ar/BENCHMARKS.md) | أرقام الجدولة والمخزن المقاسة على هذا الجهاز |
| [الحدود](docs/ar/LIMITS.md) | حدود التنفيذ والمخزن والحتمية والمنصة والأمان |

النسخة الإنجليزية: [README.md](README.md)، والتوثيق الإنجليزي في
[docs](docs).

## الإصدارات

الإصدار الحالي هو 0.2.0. تحمل إصدارات GitHub الجار المحزوم وأرشيف المشغّل
و`SHA256SUMS`؛ وأصول 0.2.0 هي `sifr-crucible-0.2.0.jar` و
`sifr-crucible-0.2.0.tar.gz`، وكلاهما مبني من الوسم بحزمة
`dev.sifr.crucible.Main`. أصول v0.1.0 نُشرت قبل إعادة التسمية وتحتفظ بأسماء
`sifr-forge-0.1.0` وبحزمة `dev.sifr.forge`. البناء من المصدر ينتج
`target/sifr-crucible.jar` بحزمة `dev.sifr.crucible.Main`، ويشغله
`bin/sifr-crucible`. اضبط `CRUCIBLE_JAR` لاستخدام جار من موضع آخر.

سجل التغييرات: [CHANGELOG.md](CHANGELOG.md).

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="assets/brand/lockup-horizontal-light.svg"><img src="assets/brand/lockup-horizontal-dark.svg" alt="Sifr" width="240"></picture><br><sub><a href="https://sifr.is-a.dev/p/crucible/">Crucible</a> · part of <a href="https://sifr.is-a.dev">Sifr</a> · <a href="assets/brand/README.md">Brand assets</a></sub></p>

## الترخيص

MIT، حقوق النشر 2026 Mohamed Salahy. انظر [LICENSE](LICENSE).

</div>
