# الرفع إلى VanadoraHub من Termux

دليل عملي. الطريقة الأسرع في القسم 1، والطريقة الآمنة (بالسكربت) في القسم 3.

---

## 1. الإعداد مرة واحدة

```bash
pkg update
pkg install git openssh unzip
git config --global user.name  "z-7z"
git config --global user.email "349802404+z-7z@users.noreply.github.com"
```

### المصادقة — اختر واحدة

**أ) مفتاح SSH (الأفضل، لا ينتهي)**

```bash
ssh-keygen -t ed25519 -C "termux"        # اضغط Enter ثلاث مرات
cat ~/.ssh/id_ed25519.pub
```

انسخ الناتج → GitHub → `Settings → SSH and GPG keys → New SSH key` → الصق → `Add`.

```bash
ssh -T git@github.com        # يجب أن يرد: Hi z-7z!
```

**ب) توكن شخصي (Personal Access Token)**

GitHub → `Settings → Developer settings → Personal access tokens → Tokens (classic)`
→ `Generate new token` → اختر صلاحية **`repo`** فقط → انسخه.

> ⚠️ لا تلصق التوكن في محادثة أو في ملف يُرفع. احفظه في مدير كلمات مرور.

---

## 2. استنساخ المستودع

```bash
mkdir -p ~/hub && cd ~/hub
git clone git@github.com:z-7z/VanadoraHub.git      # مع SSH
# أو
git clone https://github.com/z-7z/VanadoraHub.git  # مع التوكن
cd VanadoraHub
```

---

## 3. الرفع — أمر واحد

السكربت: `sync-public.sh` — في جذر `TestLib`

### أولاً: جرّبه بلا رفع

```bash
cd ~/TestLib
bash sync-public.sh
```

مخرجات متوقعة:

```
▸ preflight
✓ git 2.x
✓ archive: VanadoraHub-v1.8.2.zip (1795774 B)
✓ library: 13 files
▸ scanning the library for private artefacts
✓ no leaks
▸ cloning https://github.com/z-7z/VanadoraHub.git
✓ cloned
▸ assembling the public tree
✓ tree assembled
▸ re-checking the staged copy
✓ archive is clean (21 entries)
✓ dry run finished — nothing was committed or pushed
     ./VanadoraHub
     ./VanadoraHub-v1.8.2.zip
     ./LICENSE
     ./README.md
```

### ثانياً: ارفع فعلاً

```bash
bash sync-public.sh --push
```

### ماذا يفعل بالضبط

| ينشر | لا ينشر أبداً |
|---|---|
| `VanadoraHub/` | `ForgeFuscator/` |
| `LICENSE` | `src/` |
| `VanadoraHub-v*.zip` (واحد فقط) | `tools/` |
| `README.md` (مُولّد) | `sync-public.sh` |

### الفحوصات التي يفرضها

1. **يمنع الرفع لو الشجرة متسخة** — تعديل نصف منتهٍ لا يصل للعام.
2. **يمسح `VanadoraHub/`** بحثاً عن `*.py` و`build_bundle*` و`*luraph*`.
3. **يفحص الأرشيف** الداخلي قبل الرفع.
4. **يفحص ما سيُدرج** في git قبل `push`.
5. **ينهي نفسه** بأي تسريب بدل المرور بصمت.

كل فحص يفشل يطبع اسم الملف المخالف ويوقف العملية.

---

## 4. الرفع اليدوي (بلا سكربت)

```bash
cd ~/hub/VanadoraHub

git pull --rebase            # اسحب آخر التغييرات أولاً
# انسخ ملفاتك المعدّلة هنا
git status                   # راجع ما تغيّر
git add VanadoraHub/
git commit -m "feat: وصف التعديل"
git push origin main
```

### لو رفض الدفع لأن الفرع متأخر

```bash
git pull --rebase origin main
git push origin main
```

### لو أردت فرعاً وPR بدل الدفع المباشر

```bash
git checkout -b update/theme
git add VanadoraHub/
git commit -m "feat: تحديث الثيم"
git push -u origin update/theme
```

ثم افتح PR من رابط يظهر في المخرجات.

---

## 5. بناء الحزمة `VanadoraHub-v*.zip`

السكربت ينشر الأرشيف الموجود — لا يبنيه. ابنه أولاً:

```bash
cd ~/TestLib
zip -r -9 VanadoraHub-v1.8.2.zip VanadoraHub LICENSE
```

تحقق قبل الرفع:

```bash
unzip -l VanadoraHub-v1.8.2.zip | grep -iE "ForgeFuscator|src/|tools/"
# يجب ألا يطبع شيئاً
```

---

## 6. حل المشاكل

| المشكلة | الحل |
|---|---|
| `Permission denied (publickey)` | مفتاح SSH غير مضاف — `ssh -T git@github.com` للتشخيص |
| `403` عند الدفع | التوكن بلا صلاحية `repo`، أو انتهى |
| `failed to push some refs` | `git pull --rebase origin main` ثم أعد الدفع |
| `unzip: command not found` | `pkg install unzip` — أو السكربت يستخدم python تلقائياً |
| `git: command not found` | `pkg install git` |
| السكربت يقول «working tree is dirty» | `git status` → `git add -A && git commit` أو `git stash` |
| تخزين مؤقت كبير | `git gc --aggressive --prune=now` |

---

## 7. نصائح Termux

```bash
termux-wake-lock            # يمنع النظام من قتل العملية أثناء الرفع
termux-setup-storage        # وصول إلى مجلد Downloads
pkg upgrade                 # تحديث الحزم
```

**الأرشيف كبير (~1.8 MB).** على شبكة بطيئة استخدم:

```bash
git config --global http.postBuffer 524288000
```

---

## 8. الخلاصة

```bash
# مرة واحدة
pkg install git unzip && ssh-keygen -t ed25519

# كل مرة
cd ~/TestLib
zip -r -9 VanadoraHub-v1.8.2.zip VanadoraHub LICENSE
bash sync-public.sh          # معاينة
bash sync-public.sh --push   # رفع
```

السكربت يمنع الأخطاء الشائعة نيابةً عنك — خصوصاً تسريب `ForgeFuscator` أو رفع تعديل نصف منتهٍ.
