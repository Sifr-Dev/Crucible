<div dir="rtl" align="right">

# التحقق

تسجل هذه الصفحة ما نُفّذ وما أثبته. المجموعة هي العقد: لا يُدرج ادعاء بلا
اختبار أو أمر.

## البيئة

كل رقم ومخرج في هذه الصفحة أُنتج على:

| العنصر | القيمة |
|---|---|
| المعالج | AMD Ryzen 7 7435HS، 8 أنوية، 16 خيطًا |
| الذاكرة | 16 GB |
| النواة | Linux 7.3.6 x86-64 |
| JDK | OpenJDK 27.0.1.1 |
| Maven | 3.10.0 |

يستهدف المشروع JDK 25 وأحدث. يشغّل CI المجموعة نفسها على Temurin 25 و27.

## مجموعة الاختبارات

<div dir="ltr" align="left">

```sh
mvn --batch-mode clean verify
```

</div>

النتيجة:

<div dir="ltr" align="left">

```text
Tests run: 12, Failures: 0, Errors: 0, Skipped: 0
BUILD SUCCESS
```

</div>

ويخرج `mvn -q verify` أيضًا بالرمز 0.

| الاختبار | ما يثبته |
|---|---|
| `deterministicDagAndCycleDetection` | الهدف المعتمد يلي اعتماديته، والدورة الذاتية تفشل |
| `inputContentChangesTransitiveFingerprintButMtimeDoesNot` | تغيير وقت التعديل لا يغيّر بصمة المعتمد، وتغيير المحتوى يغيّرها |
| `realExecutionPublishesAndRestoresOnlySuccessfulOutputs` | الهدف الناجح يُخزَّن ويُستعاد، وتغيّر المدخل والوصفة يعيد البناء |
| `interruptedExecutionTerminatesChildProcess` | مقاطعة العامل تزيل عملية `sleep` الابنة |
| `failedAndTimedOutTargetsAreNeverCached` | الخروج 7 يعطي `FAILED`، والمهلة المنتهية تعطي `TIMEOUT`، ولا يُكتب إدخال |
| `parallelExecutionPreservesDependenciesAndOrder` | أربعة أهداف مستقلة 400 ms وهدف جامع تكتمل بأربعة عمال في أقل من الحد التسلسلي |
| `parallelFailureSkipsTransitiveDependentsAndNeverCaches` | فشل هدف وسط يعطي `FAILED` و`SKIPPED` للمعتمدين، ويُخزَّن الهدف الناجح وحده |
| `sameFingerprintAcrossJobCountsIsDeterministic` | تشغيل بعامل واحد وتشغيل بأربعة يعطيان بصمات وترتيب خطة متساويين |
| `corruptCacheIsReportedRatherThanTrusted` | الكتابة فوق كتلة تحوّل إصابة محتملة إلى `FAILED` |
| `unspawnableExecutableFailsOnlyThatTargetAndKeepsSiblings` | ملف تنفيذي غائب يفشل هدفه، ويترك هدفًا مستقلًا يعمل، ويتخطى المعتمد |
| `missingDeclaredInputFailsOnlyThatTarget` | المدخل المعلن الغائب فشل محلي في الهدف |
| `cacheRestorePreservesExecutablePermission` | البايتات المتطابقة تتشارك كتلة، ويبقى مخرج 755 قابلًا للتنفيذ بعد الاستعادة |

## سطر الأوامر

الجار المحزوم هو `target/sifr-crucible.jar`. يعلن بيانه
`Main-Class: dev.sifr.crucible.Main`، ويشغّله `bin/sifr-crucible` بـ
`java -jar`.

على `examples/exec/crucible.json`:

<div dir="ltr" align="left">

```sh
bin/sifr-crucible plan examples/exec/crucible.json
```

```text
generate [exec] /bin/sh -c printf 'generated from declared input\n' > generated.txt -> [generated.txt]
verify [exec] /bin/sh -c cmp generated.txt expected.txt -> []
```

</div>

<div dir="ltr" align="left">

```sh
bin/sifr-crucible run examples/exec/crucible.json
```

```text
generate SUCCEEDED
verify SUCCEEDED
```

</div>

التشغيل الثاني:

<div dir="ltr" align="left">

```sh
bin/sifr-crucible run examples/exec/crucible.json
```

```text
generate CACHE_HIT restored verified outputs
verify CACHE_HIT restored verified outputs
```

</div>

و`why` على البيان نفسه:

<div dir="ltr" align="left">

```sh
bin/sifr-crucible why examples/exec/crucible.json
```

```text
generate fingerprint=80b56284e7a4fe7521a2b7648c66a116531e7a5d4bac90657efdb06f479476c7 inputs=101c08422771f4b670d9c314893184d5b1d8354732b5d059081581da8cd0581b dependencies={}
verify fingerprint=a55c45f037c83a944a8ed35cfbeefac78d4549ff42266f28ebcfde42f50a0407 inputs=df6a9460cf07e413d8a28d63ea4abfacc94ea64e55813b94029af0a3a0c44c1d dependencies={generate=80b56284e7a4fe7521a2b7648c66a116531e7a5d4bac90657efdb06f479476c7}
```

</div>

يُنشأ المخزن في `examples/exec/.crucible/cache`، وهو مستبعد من Git.

## مصفوفة المهايئات

<div dir="ltr" align="left">

```sh
mkdir -p target/bench-tmp
TMPDIR="$PWD/target/bench-tmp" bench/adapter-matrix.sh "$PWD/target/adapters.jsonl"
```

</div>

كل حالة تنفّذ بناءً باردًا حقيقيًا ثم تشغيلًا ثانيًا يجب أن يعلن `CACHE_HIT`.

| المهايئة | سلسلة الأدوات على هذا الجهاز | النتيجة |
|---|---|---|
| `exec` | `/bin/sh` | PASSED |
| `cmake` + `ninja` | CMake 4.5.1، Ninja 1.13.2 | PASSED |
| `cargo` | Cargo 1.100.0 | PASSED |
| `zig` | Zig 0.17.1 | PASSED |
| `go` | Go 1.27.4 | PASSED |
| `maven` | Maven 3.10.0 | PASSED |
| `uv` | uv 0.13.10 | PASSED |
| `node` | Node 26.13.1 | PASSED |
| `dart` | Dart 3.14.1 | PASSED |
| `dotnet` | .NET 10.0.114 | PASSED |

لا تتضمن المصفوفة مهايئة `gradle`. تلك المهايئة تستدعي `gradle` من `PATH`؛
والمشروع الذي يثبّت إصدار غلاف يعبّر عنه بهدف `exec` يشغّل `./gradlew`.
Gradle 9.9.0 مثبَّت على هذا الجهاز، لكن المهايئة نفسها ليست جزءًا من المصفوفة
المتحققة.

## عقد المهايئة

كل حالة مهايئة تحقق القواعد نفسها:

- البيان يعلن مدخلاته ومخرجاته؛
- البناء البارد يخرج بالرمز 0 وينتج المخرج المعلن؛
- التشغيل الدافئ يعلن `CACHE_HIT` للهدف نفسه؛
- سلسلة الأدوات الغائبة تُسجل `skipped` مع السبب، لا `passed`.

تكتب السكربتات سطر JSON لكل حالة، ويمكن إعادة تشغيلها بأمان. لا تلمس مخزن
المستودع.

</div>
