<div dir="rtl" align="right">

# Crucible

**تنسيق بناء محلي حتمي لمشاريع متعددة اللغات، دون استبدال سلاسل الأدوات.**

<img src="assets/negative-mark.svg" alt="Negative" width="64" height="64">

[English](README.md) | **العربية**

## نظرة عامة

Crucible أداة سطر أوامر بجافا 25 تنفّذ مخطط أهداف معلنًا وتستدعي المترجمات
وأدوات البناء الحقيقية المثبَّتة. يعلن كل هدف وصفته ودليل عمله ومدخلاته
ومخرجاته وقائمة بيئته المسموح بها ومهلة تنفيذه واعتمادياته. تبصم Crucible هذا
الإعلان، وتجدول الأهداف المستقلة بالتوازي، ولا تستعيد إلا المخرجات الناجحة
التي ما زالت بصمتها مطابقة.

الأسماء البرمجية: الاسم **Crucible**، والمستودع `Sifr-Dev/Crucible`، والحزمة
`dev.sifr.crucible`، ومعرّف قطعة Maven هو `dev.sifr:sifr-crucible`، والجار
`target/sifr-crucible.jar`، والمشغّل `bin/sifr-crucible`. الاسم السابق Forge
أُزيل بالكامل دون أسماء توافق، بما في ذلك `.forge/cache` القديم.

## القدرات الحالية

- **ملفات بيان JSON صارمة بالإصدار 1** بأهداف محددة الأنواع، وأدلة عمل نسبية،
  ومدخلات ومخرجات معلنة، واعتماديات، وقوائم بيئة مسموح بها، و`argv` صريح،
  ومهلات.
  الإثبات: `src/main/java/dev/sifr/crucible/ManifestParser.java`،
  `src/main/java/dev/sifr/crucible/Manifest.java`.
- **تخطيط DAG معجمي وكشف صريح للدورات.**
  الإثبات: `src/main/java/dev/sifr/crucible/Dag.java`،
  `CrucibleTest.deterministicDagAndCycleDetection`.
- **بصمات أهداف معنونة بالمحتوى ومفصولة النطاق** تغطي الوصفة ومحتويات الملفات
  والبيئة والاعتماديات المتعدية. لا تؤثر أوقات تعديل الملفات في البصمة.
  الإثبات: `src/main/java/dev/sifr/crucible/FingerprintCalculator.java`،
  `CrucibleTest.inputContentChangesTransitiveFingerprintButMtimeDoesNot`.
- **تنفيذ عمليات حقيقية مع التقاط مخرجات محدود وإنهاء بالمهلة.** تُقتل
  العمليات الابنة عند المقاطعة.
  الإثبات: `src/main/java/dev/sifr/crucible/ProcessExecutor.java`،
  `CrucibleTest.interruptedExecutionTerminatesChildProcess`.
- **جدولة متوازية محدودة** (`--jobs N`، الافتراضي `min(cores, 8)`) مع تقارير
  بترتيب الخطة الحتمي. الفشل يتخطى المعتمدين المتعدين فقط.
  الإثبات: `src/main/java/dev/sifr/crucible/CrucibleRunner.java`،
  `CrucibleTest.parallelExecutionPreservesDependenciesAndOrder`،
  `CrucibleTest.parallelFailureSkipsTransitiveDependentsAndNeverCaches`.
- **تخزين مؤقت محلي للمخرجات الناجحة فقط مع استعادة متحقَّق منها.** لا تُخزَّن
  الأهداف الفاشلة أو المنتهية بالمهلة؛ تُرفض إدخالات المخزن التالفة بدل
  الوثوق بها؛ وتبقى بتات صلاحية التنفيذ بعد الاستعادة.
  الإثبات: `src/main/java/dev/sifr/crucible/LocalCache.java`،
  `CrucibleTest.realExecutionPublishesAndRestoresOnlySuccessfulOutputs`،
  `CrucibleTest.corruptCacheIsReportedRatherThanTrusted`،
  `CrucibleTest.cacheRestorePreservesExecutablePermission`.
- **أوامر `plan` و`run` و`graph` و`why`** للفحص.
  الإثبات: `src/main/java/dev/sifr/crucible/Main.java`.
- **مهايئات لـ cmake وninja وcargo وzig وgo وgradle وmaven وdotnet وuv
  وnode وdart و`argv` الحر.** تحققت عشرة من أصل أحد عشر مهايئة أدوات من طرف
  إلى طرف مقابل سلسلة الأدوات الحقيقية (بناء بارد ثم إصابة مخزن دافئة)؛ وتبقى
  مهايئة Gradle غير متحققة لأن Gradle الموزّع يختلف عن غلاف المشروع.
  الإثبات: `src/main/java/dev/sifr/crucible/Adapters.java`،
  `docs/ENGINEERING.md`، `examples/`.

## التثبيت والتهيئة

المتطلبات: JDK 25 أو أحدث، وMaven 3.10 أو أحدث، وأي سلاسل أدوات تعلنها
ملفات بيانك (لا تُثبّتها Crucible ولا تديرها).

<div dir="ltr" align="left">

```sh
git clone https://github.com/Sifr-Dev/Crucible.git
cd Crucible
JAVA_HOME=/usr/lib/jvm/java-25-openjdk mvn clean verify
```

</div>

ينتج البناء `target/sifr-crucible.jar`، ويشغّله `bin/sifr-crucible`:

<div dir="ltr" align="left">

```sh
./bin/sifr-crucible plan examples/exec/crucible.json
```

</div>

يحدد المشغّل الجار عبر:

| المتغير | الافتراضي | المعنى |
|---|---|---|
| `CRUCIBLE_HOME` | دليل المستودع المحتوي على `bin/` | جذر التثبيت |
| `CRUCIBLE_JAR` | `$CRUCIBLE_HOME/target/sifr-crucible.jar` | مسار الجار الصريح |
| `JAVA_HOME` | `java` من `PATH` | إذا ضُبط، يُستخدم `$JAVA_HOME/bin/java` |

لا يوجد مثبّت أو حزمة نظامية. للتثبيت على مضيف آخر انسخ الجار والمشغّل، أو
اضبط `CRUCIBLE_JAR` على مسار الجار. إذا لم يوجد الجار يطبع المشغّل
`Crucible jar not found` ويخرج بالرمز `2`.

## البدء السريع

<div dir="ltr" align="left">

```sh
bin/sifr-crucible plan examples/exec/crucible.json
bin/sifr-crucible run  examples/exec/crucible.json
bin/sifr-crucible run  examples/exec/crucible.json   # CACHE_HIT
bin/sifr-crucible why  examples/exec/crucible.json
```

</div>

يحتوي المثال على هدفين: `generate` يكتب `generated.txt` من `input.txt`،
و`verify` يقارن `generated.txt` بـ`expected.txt` ويعتمد على `generate`.
التشغيل الثاني يطبع `CACHE_HIT restored verified outputs` لكلا الهدفين.

## الاستخدام

الصيغة:

<div dir="ltr" align="left">

```text
usage: sifr-crucible plan|run|graph|why MANIFEST [TARGET ...] [--jobs N]
```

</div>

| الأمر | ما يفعله | ينفّذ عمليات؟ |
|---|---|---|
| `plan` | يطبع لكل هدف مختار: المعرّف، المهايئة، `argv` النهائي، والمخرجات | لا |
| `graph` | يطبع كل هدف واعتمادياته المباشرة | لا |
| `why` | يطبع البصمة، وبصمة شجرة المدخلات، وبصمات الاعتماديات | لا |
| `run` | يخطط وينفّذ ويخزّن ويستعيد بحسب البصمة | نعم |

بلا أسماء أهداف تُختار كل الأهداف. مع أسماء أهداف تُضمّن تلك الأهداف وكل
اعتمادياتها المتعدية، بترتيب طوبولوجي عام. `--jobs N` يقبل الصيغتين
`--jobs 4` و`--jobs=4`، ويجب أن يكون عددًا صحيحًا موجبًا.

معنى حالات `run`:

| الحالة | المعنى |
|---|---|
| `SUCCEEDED` | نُفّذ الأمر بنجاح ولم يكن هناك إصابة مخزن؛ تُنشر مخرجاته |
| `CACHE_HIT` | بصمة مطابقة وإدخال سليم؛ استُعيدت المخرجات المتحقَّق منها |
| `FAILED` | فشل الأمر، أو تعذّر بدؤه، أو فشل فحص سلامة المخزن |
| `TIMEOUT` | تجاوز المهلة؛ قُتلت العملية وأبناؤها |
| `SKIPPED` | لم يُنفَّذ لأن اعتمادية فشلت أو تخطّت |

رمز خروج `run` هو `0` إذا لم توجد حالة `FAILED` أو `TIMEOUT` أو `SKIPPED`،
و`1` بخلاف ذلك. أخطاء البيان أو الوسائط تطبع `sifr-crucible: ...` على
`stderr` وتخرج بالرمز `2`. `help` بلا بيان يطبع الاستخدام ويخرج بـ`0`.

### مثال بيان

<div dir="ltr" align="left">

```json
{
  "version": 1,
  "targets": [
    {
      "id": "generate",
      "adapter": "exec",
      "argv": ["/bin/sh", "-c", "printf 'generated from declared input\\n' > generated.txt"],
      "inputs": ["input.txt"],
      "outputs": ["generated.txt"]
    },
    {
      "id": "verify",
      "adapter": "exec",
      "argv": ["/bin/sh", "-c", "cmp generated.txt expected.txt"],
      "dependsOn": ["generate"],
      "inputs": ["generated.txt", "expected.txt"],
      "outputs": [],
      "timeout": "30s",
      "envAllowlist": ["LANG"]
    }
  ]
}
```

</div>

`verify` هنا بلا مخرجات معلنة: إصابة مخزنه تعني `CACHE_HIT` دون استعادة أي
ملف، ولن يُعاد تنفيذه ما دامت بصمته مطابقة. هذا مقصود لأن مدخلاته المعلنة
تحدد فعله بالكامل.

## البنية والتنفيذ

<div dir="ltr" align="left">

```text
src/main/java/dev/sifr/crucible
  Main.java                 CLI: plan, run, graph, why
  ManifestParser.java       strict version-1 JSON validation
  Manifest.java / Target.java  declared build model
  Dag.java                   topological planning and cycle detection
  FingerprintCalculator.java content/environment/recipe hashing
  CrucibleRunner.java        ready-set scheduling and failure propagation
  ProcessExecutor.java       ProcessBuilder, output drains, timeouts
  LocalCache.java            verified success-only output cache
  Adapters.java              toolchain-specific argv construction
  Command.java / Json.java / Hashing.java / ShellDisplay.java
bin/sifr-crucible            launcher around the packaged jar
bench/                       adapter matrix and scheduling benchmark scripts
docs/decisions               recorded design decisions
examples/                    executable manifests
```

</div>

### مسار التنفيذ

1. يُقرأ البيان ويُتحقق منه بصرامة (حقول معروفة فقط، إصدار `1`، هدف واحد على
   الأقل، معرّفات فريدة).
2. يُبنى ترتيب طوبولوجي معجمي من الاعتماديات؛ أي دورة تفشل بكشف الأهداف
   المشاركة فيها.
3. لكل هدف تُحسب البصمة، ثم يُبحث في المخزن المحلي. الإصابة تُستعاد وتُبلَّغ
   `CACHE_HIT`؛ الإدخال التالف يفشل الهدف بدل إعادة بنائه صامتًا.
4. خلاف ذلك يُنفَّذ `argv` النهائي عبر `ProcessBuilder` في دليل العمل المعلن.
5. عند النجاح تُنشر المخرجات المعلنة في المخزن، ثم يُبلَّغ `SUCCEEDED`.

### الجدولة

تعتمد الجدولة على درجة الدخول: يصبح الهدف مؤهلًا بعد نجاح كل اعتمادياته،
وتُؤخذ الأهداف المؤهلة بترتيب معرّف معجمي. تُطبع النتائج بترتيب الخطة لا
بترتيب الإنجاز، لذا يعطي عدد العمال نفسه تسلسل سجل نفسه. كل عامل خيط نظام
أساسي لأن العمل هو إشراف على عمليات وتفريغ قنوات محجوب، لا عمل معالجة مركزية.
التوازي محدود بعدد العمال لا بالخيوط الافتراضية، كي لا يفرّخ رسم واسع مئات
المترجمات. فشل هدف يتخطى معتمديه المتعدين فقط؛ الأهداف المستقلة الأخرى
تستمر. لا يوجد إعادة محاولة: هذا احتواء لا إعادة.

### البصمة

البصمة Merkle DAG بنطاق `sifr-crucible.target.v1` وتغطي:

- معرّف الهدف، والمهايئة، ودليل العمل؛
- `argv` النهائي بعد توسيع المهايئة؛
- المخرجات المعلنة والمهلة؛
- شجرة المدخلات: مسار كل ملف وحجمه وSHA-256 لمحتواه، ومحتوى الدلائل
  المتداخلة؛
- قيم متغيرات البيئة المدرجة (المسموح بها والمطلوبة من المهايئة والقيم
  الصريحة)؛
- بصمات الاعتماديات المتعدية.

أوقات التعديل لا تدخل البصمة؛ تغيير المحتوى يدخلها وينتشر إلى المعتمدين.
لأن قيم البيئة تدخل البصمة، فالمخزن محلي على الجهاز.

## الإعدادات ومرجع الواجهة

### حقول البيان

البيان كائن JSON بالحقول الجذرية `version` و`targets` فقط؛ أي حقل آخر خطأ.

| الحقل | إلزامي | النوع/القيد |
|---|---|---|
| `version` | نعم | العدد `1` حصرًا |
| `targets` | نعم | مصفوفة غير فارغة من كائنات الأهداف |

حقول الهدف المسموحة: `id` و`adapter` و`argv` و`cwd` و`dependsOn` و`inputs`
و`outputs` و`timeout` و`env` و`envAllowlist`.

| الحقل | إلزامي | الافتراضي | القيود |
|---|---|---|---|
| `id` | نعم | — | `[A-Za-z0-9][A-Za-z0-9._-]{0,127}` وفريد |
| `adapter` | نعم | — | إحدى المهايئات أدناه |
| `argv` | نعم | — | مصفوفة نصوص غير فارغة، بلا NUL |
| `cwd` | لا | `.` | نسبي داخل المشروع، بلا `..` ولا مسار مطلق |
| `dependsOn` | لا | `[]` | معرّفات موجودة، بلا تكرار، بلا دورات |
| `inputs` | لا | `[]` | مسارات نسبية داخل المشروع؛ تُرفض الروابط الرمزية |
| `outputs` | لا | `[]` | مسارات نسبية فريدة داخل المشروع |
| `timeout` | لا | `600s` (10 دقائق) | نص ينتهي بـ`s`، أكبر من الصفر ولا يتجاوز يومًا واحدًا |
| `env` | لا | `{}` | أسماء متغيرات صحيحة وقيم نصية |
| `envAllowlist` | لا | `["PATH"]` | أسماء متغيرات صحيحة تُمرَّر من الأب |

المسارات كلها تُحل نسبةً إلى دليل البيان، وتُطبَّع. المسار المطلق أو الخارج
عن المشروع يُرفض. رابط رمزي في مدخلات معلنة يُرفض صراحةً. إدخال معلن غير
موجود يفشل الهدف قبل تشغيل أي عملية.

### المهايئات

يتضمن `argv` وسائط الأداة، لا اسم الملف التنفيذي. تُبنى الأوامر كالتالي:

| المهايئة | الأمر النهائي |
|---|---|
| `exec` | `argv` كما هو |
| `maven` | `mvn` + `argv` |
| `cargo` | `cargo build` + `argv` |
| `go` | `go build` + `argv` |
| `cmake` | `cmake` + `argv` |
| `ninja` | `ninja` + `argv` |
| `zig` | `zig` + `argv` |
| `gradle` | `gradle` + `argv` |
| `dotnet` | `dotnet` + `argv` |
| `uv` | `uv` + `argv` |
| `node` | `node` + `argv` |
| `dart` | `dart` + `argv` |

لا تحاكي المهايئة محرك البناء الأساسي؛ هي بناء أمر فقط. لذلك يجب إعلان
إعداد CMake وملفات القفل والمدخلات الأصلية بنفسك.

### البيئة

تُمسح بيئة العملية الابنة وتُعاد بناؤها من:

1. `PATH` دائمًا؛
2. المتغيرات التي تحتاجها سلاسل الأدوات: `HOME` و`XDG_CACHE_HOME`
   و`XDG_CONFIG_HOME` و`TMPDIR` لكل المهايئات عدا `exec`؛
3. `envAllowlist` من بيئة الأب؛
4. `env` الصريحة (لها الأولوية).

كل ما ينتج يدخل البصمة. لا يتسرّب شيء آخر من الأب. هذا حد بيئي لا صندوق رمل
أمني: العملية الابنة تحتفظ بصلاحيات المستخدم على نظام الملفات والشبكة.

### المخزن المحلي

- الموقع: `.crucible/cache` داخل دليل البيان (جذر المشروع).
- `blobs/`: محتوى معنون بـSHA-256، مشترك بين أي مخرجين متطابقين بايتيًا.
- `<fingerprint>.properties`: بصمة الهدف، وعلامة `format=2`، وهاش كل مخرج،
  ووضع صلاحياته (`mode.<output>` أو `n/a` حيث لا تدعم POSIX).
- الإصابة تتطلب أن يوجد الإدخال، وأن تطابق البصمة، وأن يطابق محتوى كل blob
  هاشه. الإدخال الذي لا يحمل `format=2` يُعدّ فشل إصابة (miss) ويعاد بناؤه.
- لا تُنشر إلا المخرجات الناجحة. الفشل والمهلة لا يُخزَّنان.
- الاستعادة تعيد بايتات الملف وبتات صلاحيات POSIX المسجلة؛ لا تعيد الملكية
  ولا الأوقات ولا السمات الموسعة ولا الروابط الرمزية.
- إصابة هدف بلا مخرجات معلنة تطبع `CACHE_HIT` دون استعادة شيء.
- لا توجد سياسة انتهاء صلاحية. لحذف المخزن بأمان (بعد إيقاف أي تشغيل) احذف
  دليل `.crucible` داخل المشروع؛ سيُعاد البناء من جديد.

### المهلة والمخرجات

تُلتقط مخرجات `stdout` و`stderr` حتى 1 MiB لكل منهما. عند تجاوز المهلة تُقتل
العملية وأبناؤها قسرًا، ثم تُنتظر خمس ثوانٍ قبل الإبلاغ عن `TIMEOUT`؛ تُعرض
مخرجات `stderr` الملتقطة كتفصيل. عند مقاطعة العامل تُقتل العملية الابنة
ويُعاد رفع الاستثناء بدل تحويله إلى فشل هدف.

## استكشاف الأخطاء

**`sifr-crucible: manifest ...: unknown field 'x'`**
التحقق صارم. أزل الحقل غير المعروف أو استخدم حقلًا موثقًا. لا تُضاف حقول
تعليقات أو امتدادات.

**`manifest.version must be the number 1`**
استخدم العدد `1` لا النص `"1"`.

**`target ...: timeout must be seconds with an 's' suffix`**
الصيغة ثوانٍ مع لاحقة صغيرة، مثل `"30s"`، لا `"30"` ولا `"PT30S"`.

**`dependency cycle detected involving: ...`**
راجع `dependsOn` واكسر الدورة. الأهداف المذكورة هي الباقية بدرجة دخول موجبة.

**`unknown target 'x'`**
اسم الهدف المطلوب غير موجود في البيان. تحقق من `id` حرفيًا.

**هدف يظهر `FAILED` بلا مخرجات واضحة**
غالبًا تعذّر بدء الملف التنفيذي (غير مثبَّت أو خارج `PATH`)، أو أن إدخالًا
معلنًا مفقود، أو أن مخرجًا معلنًا لم يُنشأ بعد نجاح الأمر. رسالة التفصيل
تحتوي سبب البدء أو المخرج المفقود. الأهداف المعتمدة تظهر `SKIPPED`.

**`cache integrity check failed`**
blob مفقود أو محتواه لا يطابق هاشه، أو إدخال ناقص. احذف `.crucible/cache`
أو الإدخال المعني وأعد التشغيل؛ لا تُعدَّل الإدخالات يدويًا.

**لا إصابة مخزن مع أن الأمر لم يتغيّر**
تحقق من: تغيّر محتوى أي مدخل، أو تغيّر مسار أو قيمة متغير بيئة، أو اختلاف
`argv` بعد توسيع المهايئة، أو اختلاف دليل العمل، أو تشغيل على جهاز آخر.
أوقات التعديل وحدها لا تكسر البصمة، لكن المحتوى يكسرها.

**`SKIPPED` لأهداف لم تُشغَّل**
اعتمادية فشلت أو تجاوزت المهلة أو تخطّت. أصلح السبب الجذري أولًا؛ Crucible
لا يعيد المحاولة تلقائيًا.

**`--jobs must be a positive integer`**
مرّر عددًا صحيحًا ≥ 1، مثل `--jobs 4`.

**`Cannot run program ...` في تفصيل الهدف**
المهايئة تبني اسمًا تنفيذيًا غير موجود في `PATH`. ثبّت سلسلة الأدوات أو اضبط
`PATH` قبل التشغيل.

**`permission denied` بعد استعادة مخزن**
الإدخال يحمل `format=2` ووضعًا صريحًا. إن كنت تنقل مخزنًا بين أنظمة ملفات
لا تدعم POSIX، فلن تُستعاد البتات؛ أعد البناء على النظام الهدف.

## التحقق والاختبارات

نُفّذ محليًا في 2025-04-07 باستخدام OpenJDK 25.0.5.1 و27.0.1.1 مع Maven
3.10.0 على Linux x86-64، ويشغّل CI المجموعة نفسها على Temurin 25 و27:

<div dir="ltr" align="left">

```sh
JAVA_HOME=/usr/lib/jvm/java-25-openjdk mvn --batch-mode clean verify
JAVA_HOME=/usr/lib/jvm/java-27-openjdk mvn --batch-mode clean verify
```

</div>

النتيجة على كلا الإصدارين: `BUILD SUCCESS`، و12 اختبارًا، و0 فشل، و0 خطأ،
و0 متخطى. تغطي المجموعة ترتيب DAG والدورات، وثبات البصمة، والمقاطعة،
والمهلة، والتوازي، واحتواء الفشل، والتحقق من المخزن، واستعادة الصلاحيات.

نُفّذ مسار سطر الأوامر أعلاه عبر `bin/sifr-crucible` على
`examples/exec/crucible.json`: أبلغ التشغيل الأول `SUCCEEDED` للهدفين،
والثاني `CACHE_HIT restored verified outputs` لكليهما.

## القياسات

لا يُنشر قياس أداء. ادعاءات إصابة المخزن والجدولة ادعاءات صحة تثبتها
الاختبارات، لا قياسات إنتاجية. السكربتان `bench/crucible-benchmark.sh`
(رسم اصطناعي للجدولة والمخزن) و`bench/adapter-matrix.sh` (مصفوفة المهايئات
مقابل سلاسل أدوات حقيقية) ينتجان سطور JSON، ويسجّلان الأدوات المفقودة
`skipped` لا `passed`. نتائج التشغيلات السابقة وظروفها في
`docs/ENGINEERING.md`.

## القيود

- لا مخزن بعيد، ولا عامل موزّع، ولا ضمان مجموعة عمليات، ولا صندوق رمل أمني.
- محتويات سلسلة الأدوات غير المعلنة في الهدف غير قابلة للإعادة إنتاج.
- تُرفض المدخلات التي هي روابط رمزية (symlink).
- الهدف الفاشل أو المنتهي بالمهلة لا يُخزَّن أبدًا.
- لا تحاكي المهايئات رسم الاعتماديات الكامل لمحرك البناء الأساسي؛ يجب إعلان
  إعداد CMake وملفات القفل والمدخلات الأصلية.
- مهايئة Gradle غير متحققة من طرف إلى طرف.
- إدخالات المخزن محلية على الجهاز لأن مسارات البيئة تدخل البصمة.
- الهدف الذي يتعذّر بدؤه يفشل وحده؛ هذا احتواء لا إعادة محاولة.

## خارطة الطريق (غير منفّذة)

- مخزن بعيد ومشترك.
- تنفيذ موزّع.
- عزل مجموعات العمليات وcgroups.
- مهايئة Gradle متحققة وتغطية أوسع لسلاسل الأدوات.
- استنتاج اعتماديات سلسلة الأدوات في عالم مغلق.
- أوصاف بيئة قابلة للإعادة عبر الأجهزة.

## الأمان

تُنفّذ Crucible ملفات البيان بصلاحيات المستخدم المستدعي. لا يوجد صندوق رمل أو
عزل أسماء أو سياسة syscalls أو فصل امتيازات. شغّل ملفات بيان موثوقة فقط.
الأوامر مصفوفات `argv` لا سلاسل صدفة مُفسَّرة؛ وجود `/bin/sh -c` صراحةً في بيان
يمنح ذلك البيان دلالات صدفة عمدًا. راجع [SECURITY.md](SECURITY.md).

## الترخيص

MIT؛ انظر [LICENSE](LICENSE).

## روابط

- النسخة الإنجليزية: [README.md](README.md)
- سجل الهندسة: [docs/ENGINEERING.md](docs/ENGINEERING.md) — [العربية](docs/ar/ENGINEERING.md)
- المساهمة: [CONTRIBUTING.md](CONTRIBUTING.md)
- الأمان: [SECURITY.md](SECURITY.md)

</div>
