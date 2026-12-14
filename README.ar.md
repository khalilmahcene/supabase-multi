<div dir="rtl">

<p align="center">
  <img src="docs/images/icon.png" width="120" alt="أيقونة supabase-multi">
</p>

<h1 align="center">supabase-multi</h1>

<p align="center">
  <b>استعمل عدة حسابات Supabase من Claude Code وCodex في نفس الوقت.</b><br>
  تسجيل دخول من المتصفح، والوكيل يعمل على كل مشروع من خلال الحساب الذي يملكه.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-2dd4bf" alt="رخصة MIT"></a>
  <img src="https://img.shields.io/badge/Claude%20Code-plugin-38bdf8" alt="إضافة Claude Code">
  <img src="https://img.shields.io/badge/Codex-plugin-38bdf8" alt="إضافة Codex">
  <img src="https://img.shields.io/badge/sign--in-OAuth%2C%20no%20tokens-a7f3d0" alt="تسجيل دخول OAuth بدون توكنات">
</p>

<p align="center">
  <a href="README.md">English</a> · <b>العربية</b>
</p>

<p align="center">
  <img src="docs/images/demo.gif" width="820" alt="عرض: إضافة حساب Supabase إلى Claude Code في خمس خطوات">
</p>

> **غير تابعة لـ Supabase.** supabase-multi إضافة مستقلة ومفتوحة المصدر. تتصل بخادم Supabase الرسمي (`mcp.supabase.com`) ولا تشغّل أي خادم خاص بها.

---

## لماذا؟

موصّل Supabase الرسمي يتصل بحساب **واحد** فقط. إذا كانت مشاريعك موزعة على أكثر من حساب (حسابك، حساب فريقك، حساب عميل)، ستضطر للخروج والدخول كل مرة.

supabase-multi يعطي الوكيل **ثلاث خانات** للحسابات. اربط كل حساب مرة واحدة، ثم اطلب ما تريد مباشرة:

> *«أضف عمود `status` إلى جدول `orders` في مشروع my-shop.»*

يبحث الوكيل عن الحساب الذي يملك *my-shop*، ويعمل من خلاله فقط، ويخبرك أي حساب استعمل.

## المميزات

| | |
|---|---|
| 🔐 **دخول من المتصفح بدون توكنات** | كل حساب يسجّل الدخول في صفحة Supabase نفسها (OAuth). لا شيء تنسخه أو تلصقه. |
| 🪟 **بدون نوافذ طرفية** | على Windows يفتح المتصفح وحده، وكل الباقي يعمل في الخلفية. |
| 🧭 **توجيه تلقائي** | كل استعلام SQL أو migration أو سجلات أو edge function يذهب إلى الحساب الذي يملك المشروع. |
| 🚫 **منع التكرار** | ربط حساب مربوط مسبقًا يُرفض، وتظهر في المتصفح صفحة تشرح السبب. |
| 📋 **جدول واحد للحسابات** | ترى كل خانة، ومنظمتها، وإيميلها (اختياري)، ومشاريعها. |
| ✂️ **فصل في أي وقت** | حسب الخانة أو المنظمة أو الإيميل، ومشاريعك في Supabase لا تُمس. |
| 🤝 **Claude Code وCodex** | نفس الإضافة تُثبّت في البرنامجين. |

## كيف تعمل؟

<p align="center">
  <img src="docs/images/how-it-works.png" width="900" alt="Claude Code يرسل الطلب إلى supabase-multi، الذي يوجهه إلى الخانة التي يملك حسابها المشروع">
</p>

- تضيف الإضافة ثلاثة خوادم MCP: `supabase-1` و`supabase-2` و`supabase-3`. كل واحد منها هو خادم Supabase الرسمي، مسجّل بحساب مختلف.
- مهارة (skill) مرفقة تجعل الوكيل يبحث عن المشروع في كل الخانات المتصلة أولًا، ثم يستعمل الخانة التي تملكه فقط.
- ثلاث خانات هو الحد المنصوح به: كل خانة اتصال منفصل، والعدد القليل يبقي الأمور واضحة.

## المتطلبات

- **Claude Code** أو **Codex** (التطبيق أو سطر الأوامر).
- حساب Supabase لكل خانة تريد استعمالها.
- **Windows** لتسجيل الدخول التلقائي الكامل بدون نوافذ. على macOS وLinux كل شيء آخر يعمل بنفس الطريقة، والدخول يتم من `/mcp` (Claude Code) أو `codex mcp login` (Codex).

## التثبيت

### Claude Code

<div dir="ltr">

```text
/plugin install supabase-multi --marketplace khalilmahcene/supabase-multi
```

</div>

في إصدارات Claude Code الأقدم من 2.1.275، استعمل خطوتين بدلًا من ذلك:

<div dir="ltr">

```text
/plugin marketplace add khalilmahcene/supabase-multi
/plugin install supabase-multi@khalilmahcene
```

</div>

أعد تشغيل Claude Code. إذا كنت تستعمل موصّل Supabase العادي، يمكنك تعطيله في Claude Code حتى لا تظهر نفس الأدوات مرتين.

### Codex

<div dir="ltr">

```text
codex plugin marketplace add https://github.com/khalilmahcene/supabase-multi
codex plugin add supabase-multi@khalilmahcene
```

</div>

Codex يحتفظ بتسجيلات دخول خاصة به، لذلك اربط حساباتك في Codex أيضًا.

## اربط حسابك الأول

في Claude Code اكتب:

<div dir="ltr">

```text
/supabase-multi:add-account
```

</div>

أو قل فقط *«اربط حساب Supabase الخاص بي»*. بعدها:

1. يفتح المتصفح على صفحة Supabase. **سجّل الدخول، اختر المنظمة، ووافق.**
2. تفحص الإضافة الحساب (حوالي 20 ثانية)، ثم تفتح النتيجة في تبويب جديد:

| جارٍ الفحص | تم الربط | مرفوض (مكرر) |
|---|---|---|
| <img src="docs/images/page-checking.png" alt="صفحة جارٍ فحص الحساب"> | <img src="docs/images/page-connected.png" alt="صفحة تم الربط"> | <img src="docs/images/page-refused.png" alt="صفحة لم يتم الربط لأن الحساب مربوط مسبقًا"> |

3. اختياريًا: احفظ الإيميل الذي دخلت به ليظهر في جدول الحسابات. Supabase يعطي الإضافة اسم المنظمة فقط، لذلك تكتب الإيميل بنفسك، أو تتخطى هذه الخطوة.
4. افتح جلسة جديدة، أو اكتب مرة واحدة في الجلسة الحالية: `/mcp reconnect plugin:supabase-multi:supabase-1`.

**تريد إضافة حساب ثانٍ؟** أولًا **اخرج من supabase.com في المتصفح**. وإلا سيدخل المتصفح بالحساب المربوط مسبقًا، وسترفضه الإضافة لأنه مكرر.

## الأوامر

| الأمر | ماذا يفعل |
|---|---|
| `/supabase-multi:add-account` | يربط حسابًا في أول خانة فارغة. |
| `/supabase-multi:accounts` | يعرض كل الخانات: الحالة، المنظمة، الإيميل، المشاريع. |
| `/supabase-multi:disconnect` | يفصل حسابًا حسب الخانة أو المنظمة أو الإيميل، ويسألك قبل التنفيذ. |

في Codex اطلب نفس الأشياء بكلام عادي، فالمهارات نفسها.

<p align="center">
  <img src="docs/images/accounts-table.png" width="760" alt="مثال لجدول الحسابات بخانتين متصلتين وخانة فارغة">
</p>

## أمثلة

- *«ما هي حسابات Supabase المربوطة؟»*
- *«اعرض جداول مشروع TaskFlow.»*
- *«أنشئ migration يضيف عمود `deleted_at` إلى جدول `users` في my-shop.»*
- *«اعرض آخر أخطاء API في blog-api.»*
- *«شغّل مشروع old-demo من جديد.»* في الخطة المجانية يتحقق الوكيل أولًا من حد المشروعين النشطين في ذلك الحساب، ويخبرك أي مشروع يجب إيقافه.
- *«افصل My Agency.»*

## الخصوصية والأمان

- **لا خادم ولا تتبع.** الإضافة لا تجمع أي شيء ولا ترسل أي شيء لصاحبها.
- **الدخول يتم في صفحة Supabase.** التوكنات ينشئها Supabase ويحفظها Claude Code أو Codex مثل أي موصّل آخر، والإضافة لا تقرؤها أبدًا.
- **ملفات محلية فقط.** أسماء المنظمات والإيميلات الاختيارية وسجل آخر تسجيل دخول تُحفظ في `~/.supabase-multi/` على جهازك.

التفاصيل الكاملة: [PRIVACY.md](PRIVACY.md) (بالإنجليزية).

## أسئلة شائعة

<details>
<summary><b>لماذا ثلاثة حسابات فقط؟</b></summary>

كل خانة اتصال منفصل يبحث فيه الوكيل. ثلاث خانات تبقي العمل سريعًا وواضحًا. يمكنك إضافة خانات أكثر بتعديل `.mcp.json` في الإضافة، لكن هذا غير منصوح به.
</details>

<details>
<summary><b>هل أستعملها للحصول على مشاريع مجانية أكثر؟</b></summary>

استعملها لحسابات حقيقية ومستقلة: حسابك، حساب زميلك، حساب عميل. سياسة الاستخدام عند Supabase تمنع أن يمتلك شخص واحد عددًا مفرطًا من الحسابات، لذلك إنشاء حسابات إضافية فقط من أجل مشاريع مجانية أكثر قد يؤدي إلى إيقافها.
</details>

<details>
<summary><b>لماذا يطلب مني الخروج من supabase.com؟</b></summary>

Supabase يسجّل دخولك بالحساب المفتوح أصلًا في المتصفح. لربط حساب مختلف، اخرج أولًا.
</details>

<details>
<summary><b>لماذا لا يظهر إيميلي تلقائيًا؟</b></summary>

Supabase يعطي الإضافة المنظمة وليس الإيميل. يمكنك إضافة الإيميل بنفسك كتسمية اختيارية.
</details>

<details>
<summary><b>هل الفصل يحذف شيئًا؟</b></summary>

لا. هو فقط يسجّل خروج الخانة على جهازك. مشاريعك وبياناتك في Supabase تبقى كما هي تمامًا.
</details>

## حل المشاكل

| المشكلة | الحل |
|---|---|
| المتصفح لم يفتح | اكتب `/mcp`، اختر الخانة، ثم **Authenticate**، أو اطلب من الوكيل إعادة المحاولة. |
| «Not connected — already connected in supabase-N» | اخرج من supabase.com في المتصفح، ثم أضف الحساب من جديد بإيميل مختلف. |
| أدوات الحساب الجديد لا تظهر | افتح جلسة جديدة، أو اكتب `/mcp reconnect plugin:supabase-multi:supabase-N`. |
| انتهت مهلة تسجيل الدخول | لم يتغير شيء. اطلب من الوكيل إضافة الحساب مرة أخرى. |

## إزالة الإضافة

<div dir="ltr">

```text
/plugin uninstall supabase-multi@khalilmahcene
```

</div>

ثم احذف المجلد `~/.supabase-multi/`.

## المساهمة

الملاحظات وطلبات الدمج مرحب بها: <https://github.com/khalilmahcene/supabase-multi/issues>.

## الرخصة

[MIT](LICENSE) © 2026 خليل محسن

</div>
