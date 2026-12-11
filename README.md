# VanadoraHub — حزمة المصادر الكاملة

مكتبتكم كاملة، **بدون تشفير**، مع الصور والملفات والأدوات.

```
VanadoraHub-v1.9-src/
├── src/          ← المصادر الخام (قابلة للقراءة والتعديل)
├── release/      ← الحزم المبنية غير مشفّرة
├── assets/       ← الصور والشعارات
├── examples/     ← أمثلة تشغيل
├── docs/         ← التوثيق
├── tools/        ← أدوات البناء والتشفير
├── samples/      ← عينات بثلاث مستويات
├── tests/        ← اختبارات
└── previews/     ← معاينات HTML
```

---

## 1 · `src/` — المصادر الخام

هذه هي الأشكال **قبل** التشفير. تُقرأ وتُعدّل مباشرة.

| ملف | الحجم | الوصف |
|---|---|---|
| `Util.lua` | 30 KB | الأدوات الأساسية: `create`, `corner`, `gradient`, `tween` |
| `Theme.lua` | 52 KB | نظام الثيمات الكامل — ألوان، أحجام، ظلال |
| `Icons.lua` | 20 KB | حزمة أيقونات `solar` مع `RemoteCommit` مثبّت |
| `AnimeArt.lua` | 32 KB | الرسوم المتحركة والزخارف |
| `Elements.lua` | 28 KB | عناصر الواجهة (أزرار، بطاقات، حقول) |
| `Library.lua` | 302 KB | النواة — النوافذ، التبويبات، الأحداث |
| `Bundle.lua` | 432 KB | باني الوحدات (`__vh_modules` / `__vh_node`) |
| `Extras.lua` | 14 KB | أدوات مساعدة: منتقي الثيمات، لوحة الأوامر، تشخيص |

### لماذا `Bundle.lua` أكبر من مجموع الباقي؟

`Bundle.lua` مصدر **باني**: يضم نص كل وحدة داخل جدول `__vh_modules` ويحقن `__vh_require`، فتقدر تشغّله كملف واحد بدون `ModuleScript` منفصل.

---

## 2 · `release/` — الحزم المبنية

| ملف | الحجم |
|---|---|
| `Util.lua` | 592 KB |
| `Elements.lua` | 348 KB |
| `Library.lua` | 2.2 MB |
| `Bundle.lua` | 864 KB |

**ملاحظة مهمة:** هذه الأنوية في `VanadoraHub/` الحالي **مشفّرة** (توقيعها `ForgeFuscator v5.2`). النسخ في مجلد `release/` هنا هي نفسها — لكن **المصادر في `src/` هي غير مشفّرة**، وهي المرجع الذي تعدّل عليه.

لو تبي إعادة بناء النسخ غير المشفّرة من `src/`:

```bash
node tools/build-cores.js --level 3
```

---

## 3 · `assets/` — الصور

| ملف | الحجم | الأبعاد | الوصف |
|---|---|---|---|
| `vanadora_logo.png` | 364 KB | 512×512 | الشعار — الدرع المعدني بالجوهرة البنفسجية |
| `vanadora_wordmark.png` | 56 KB | 1000×~140 | الاسم الكامل `VANADORA HUB` بجانب الشعار |
| `stat_ring.png` | 102 KB | 512×512 | حلقة الإحصائيات — ثلاث قطع ملوّنة |

الصور شفافة (PNG) وجاهزة للاستخدام في Roblox أو أي مكان آخر.

---

## 4 · التركيب في Roblox

### الطريقة أ — Modules منفصلة

```
ReplicatedStorage
└── VanadoraHub            (Folder)
    ├── Library            (ModuleScript) ← release/Library.lua
    ├── Theme              (ModuleScript) ← src/Theme.lua
    ├── Util               (ModuleScript) ← src/Util.lua
    ├── Icons              (ModuleScript) ← src/Icons.lua
    ├── AnimeArt           (ModuleScript) ← src/AnimeArt.lua
    └── Elements           (ModuleScript) ← src/Elements.lua
```

### الطريقة ب — ملف واحد

```
ReplicatedStorage
└── VanadoraHub            (ModuleScript) ← src/Bundle.lua
```

### التشغيل

حط `examples/Example.client.lua` في `StarterPlayerScripts` كـLocalScript.

---

## 5 · أدوات البناء

| أداة | الوظيفة |
|---|---|
| `build-cores.js` | يبني الأنوية الأربع من `src/` |
| `build-vanadora.js` | يجمّع ملف VanadoraHub الواحد من أجزائه |
| `pack-release.sh` | يضغط الحزمة النهائية |
| `reencrypt-cores.js` | يعيد التشفير (يتطلب `ForgeFuscator/`) |
| `gen-theme-pack.js` | يولّد حزمة الثيمات |
| `vu-hook.js` | خطاف VanadoraHub |

### البناء الكامل

```bash
bash tools/build-all.sh
```

ينفّذ: بناء → تشغيل على محاكي Roblox → ضغط.

**تنبيه:** أدوات البناء تحتاج `ForgeFuscator/` (مجلد خاص غير مرفق). بدونها يعمل `build-cores.js` فقط لإنتاج نسخ غير مشفّرة.

---

## 6 · العينات والاختبارات

`samples/` — أربع عينات جاهزة:

| ملف | الوصف |
|---|---|
| `Sample-L1.lua` | حماية خفيفة |
| `Sample-L2.lua` | حماية متوسطة |
| `Sample-L3.lua` | حماية كاملة |
| `Sample-user.lua` | نموذج سكربت مستخدم |

`tests/` — `luau-edge.lua`, `roblox-surface.lua`, `run-protection-tests.sh`.

---

## 7 · المعاينات

افتح أي ملف في المتصفح مباشرة:

- `previews/design-preview.html` — إعادة تصميم البطاقات والأزرار
- `previews/border-preview.html` — حدود الصفوف
- `previews/borders-final.html` — الحدود النهائية
- `previews/library-sheen.html` — لمعان المكتبة

---

## 8 · ما في هذه الحزمة وما ليس فيها

**موجود:**
- ✅ كل مصادر VanadoraHub الخام
- ✅ كل الصور الثلاث بأبعادها الكاملة
- ✅ الأدوات، العينات، الاختبارات، المعاينات
- ✅ التوثيق الكامل

**غير موجود:**
- ❌ `ForgeFuscator/` — محرك التشفير (مجلد خاص منفصل)
- ❌ الأنوية المشفّرة — استُبدلت بمصادرها الخام
- ❌ أي ملف `.zip` قديم يحتوي نسخاً مشفّرة

---

## الترخيص

راجع `LICENSE` — MIT.
