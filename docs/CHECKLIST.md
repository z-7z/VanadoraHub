# تشغيل عبر ريبو عام مؤقت

## 1. اجعل الريبو عاماً
`Settings` → آخر الصفحة → **Danger Zone** → **Change visibility** → **Make public**
(يكتب `z-7z/TestLib` للتأكيد)

## 2. تحقق أن الرابط يشتغل
افتح هذا في المتصفح:

```
https://raw.githubusercontent.com/z-7z/TestLib/arena/6e432894-testlib/dist/VanadoraHub-BloxFruits.lua
```

**لازم** تشوف نص السكربت يبدأ بـ:

```
do local F={n=[[ForgeFuscator]],v=[[6.0-beta]]}end;
```

- طلع نص؟ ✅ كمّل.
- طلع `404`؟ الريبو ما صار عام، أو الفرع غلط.
- طلع صفحة HTML فيها كلام؟ الريبو خاص.

## 3. شغّل في الإكسيوتر

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/arena/6e432894-testlib/dist/VanadoraHub-BloxFruits.lua", true))()
```

## 4. بعد الاختبار — ارجعه خاصاً
`Settings` → **Danger Zone** → **Change visibility** → **Make private**

> مهم: رجّعه خاصاً بعد الاختبار. الريبو فيه مشفّرك `ForgeFuscator` كامل
> ومكتبتك ومصادر مشاريعك. الرابط يشتغل وانت عام، ولحظة ما ترجعه خاص يتوقف
> فوراً — لكن أي أحد فتحه وانت عام يكون نسخه.

---

## بدائل إذا صار الرابط صعب

| البديل | متى |
| --- | --- |
| الصق الملف كامل | أفضل وأأمن — بلا ريبو عام أصلاً |
| ريبو عام جديد فارغ | إذا ما تبي تفتح `TestLib` |
| استخدم `z-7z/VanadoraHub` | موجود عام أصلاً |

### ريبو عام جديد فارغ (الأأمن)
1. `New repository` → اسم `vh-test` → **Public** → Create
2. **Add file → Upload files** → اسحب `dist/VanadoraHub-BloxFruits.lua`
3. الرابط:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/vh-test/refs/heads/main/VanadoraHub-BloxFruits.lua", true))()
```
4. بعد الاختبار: **Delete repository** — أنظف من تحويل `TestLib` عاماً.

---

## بعد التشغيل

- النافذة تفتح في أقل من ثانية
- `RightCtrl` أو `Insert` = فتح/إغلاق
- كل المزايا مطفية — شغّل اللي تبيه
- خطأ؟ افتح صفحة **Diagnostics** وأرسل صورة (مو الكونسول)
