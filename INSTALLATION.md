# Installation Guide | راهنمای نصب

Complete installation instructions for SkiaDBGrid component.

راهنمای کامل نصب کامپوننت SkiaDBGrid

---

## Prerequisites | پیش‌نیازها

### 1. Delphi Installation | نصب دلفی

**English:**
- Install Delphi 10.4 Sydney or later (tested with Delphi 10.4, 11, 12, and 13)
- Ensure your Delphi installation is properly activated

**فارسی:**
- دلفی 10.4 سیدنی یا جدیدتر را نصب کنید (تست‌شده با دلفی 10.4، 11، 12 و 13)
- مطمئن شوید نصب دلفی شما به درستی فعال شده است

### 2. Skia4Delphi Installation | نصب Skia4Delphi

**English:**

#### Option A: Using GetIt Package Manager (Recommended)
1. Open Delphi IDE
2. Go to `Tools > GetIt Package Manager`
3. Search for "Skia4Delphi"
4. Click "Install"
5. Restart Delphi IDE

#### Option B: Manual Installation
1. Download Skia4Delphi from: https://github.com/skia4delphi/skia4delphi
2. Extract the downloaded archive
3. Open Delphi IDE
4. Navigate to the extracted folder
5. Open `Packages\Delphi\Skia.Package.RTL.dproj`
6. Right-click and select "Build"
7. Open `Packages\Delphi\Skia.Package.VCL.dproj` (for VCL)
8. Right-click and select "Build" then "Install"
9. Open `Packages\Delphi\Skia.Package.FMX.dproj` (for FMX)
10. Right-click and select "Build" then "Install"
11. Restart Delphi IDE

**فارسی:**

#### گزینه الف: استفاده از مدیر پکیج GetIt (توصیه می‌شود)
1. محیط توسعه دلفی را باز کنید
2. به `Tools > GetIt Package Manager` بروید
3. "Skia4Delphi" را جستجو کنید
4. روی "Install" کلیک کنید
5. محیط توسعه دلفی را مجدداً راه‌اندازی کنید

#### گزینه ب: نصب دستی
1. Skia4Delphi را از این آدرس دانلود کنید: https://github.com/skia4delphi/skia4delphi
2. فایل فشرده دانلود‌شده را استخراج کنید
3. محیط توسعه دلفی را باز کنید
4. به پوشه استخراج‌شده بروید
5. `Packages\Delphi\Skia.Package.RTL.dproj` را باز کنید
6. کلیک راست کرده و "Build" را انتخاب کنید
7. `Packages\Delphi\Skia.Package.VCL.dproj` را باز کنید (برای VCL)
8. کلیک راست کرده و "Build" سپس "Install" را انتخاب کنید
9. `Packages\Delphi\Skia.Package.FMX.dproj` را باز کنید (برای FMX)
10. کلیک راست کرده و "Build" سپس "Install" را انتخاب کنید
11. محیط توسعه دلفی را مجدداً راه‌اندازی کنید

---

## Installing SkiaDBGrid | نصب SkiaDBGrid

### Method 1: For VCL Projects | روش 1: برای پروژه‌های VCL

**English:**

1. **Open Package File:**
   - Launch Delphi IDE
   - Go to `File > Open Project...`
   - Navigate to `SkiaDBGrid\Packages\SkiaDBGridVCL.dpk`
   - Click "Open"

2. **Build Package:**
   - In Project Manager, right-click on `SkiaDBGridVCL.bpl`
   - Select "Build"
   - Wait for compilation to complete
   - Check for any errors in the Messages window

3. **Install Package:**
   - Right-click on `SkiaDBGridVCL.bpl` again
   - Select "Install"
   - You should see a confirmation message
   - The component will appear in the "Skia Data Controls" palette

4. **Verify Installation:**
   - Go to `Component > Install Packages...`
   - Look for "Skia DBGrid for VCL" in the list
   - Ensure it's checked
   - Click "OK"

**فارسی:**

1. **باز کردن فایل پکیج:**
   - محیط توسعه دلفی را اجرا کنید
   - به `File > Open Project...` بروید
   - به مسیر `SkiaDBGrid\Packages\SkiaDBGridVCL.dpk` بروید
   - روی "Open" کلیک کنید

2. **ساخت پکیج:**
   - در Project Manager، روی `SkiaDBGridVCL.bpl` کلیک راست کنید
   - "Build" را انتخاب کنید
   - منتظر اتمام کامپایل بمانید
   - پنجره Messages را برای خطاها بررسی کنید

3. **نصب پکیج:**
   - دوباره روی `SkiaDBGridVCL.bpl` کلیک راست کنید
   - "Install" را انتخاب کنید
   - باید یک پیام تایید ببینید
   - کامپوننت در پالت "Skia Data Controls" ظاهر می‌شود

4. **تایید نصب:**
   - به `Component > Install Packages...` بروید
   - "Skia DBGrid for VCL" را در لیست پیدا کنید
   - مطمئن شوید که علامت زده شده است
   - روی "OK" کلیک کنید

### Method 2: For FMX Projects | روش 2: برای پروژه‌های FMX

**English:**

1. **Open Package File:**
   - Launch Delphi IDE
   - Go to `File > Open Project...`
   - Navigate to `SkiaDBGrid\Packages\SkiaDBGridFMX.dpk`
   - Click "Open"

2. **Build Package:**
   - In Project Manager, right-click on `SkiaDBGridFMX.bpl`
   - Select "Build"
   - Wait for compilation to complete
   - Check for any errors in the Messages window

3. **Install Package:**
   - Right-click on `SkiaDBGridFMX.bpl` again
   - Select "Install"
   - You should see a confirmation message
   - The component will appear in the "Skia Data Controls" palette

4. **Verify Installation:**
   - Go to `Component > Install Packages...`
   - Look for "Skia DBGrid for FireMonkey (FMX)" in the list
   - Ensure it's checked
   - Click "OK"

**فارسی:**

1. **باز کردن فایل پکیج:**
   - محیط توسعه دلفی را اجرا کنید
   - به `File > Open Project...` بروید
   - به مسیر `SkiaDBGrid\Packages\SkiaDBGridFMX.dpk` بروید
   - روی "Open" کلیک کنید

2. **ساخت پکیج:**
   - در Project Manager، روی `SkiaDBGridFMX.bpl` کلیک راست کنید
   - "Build" را انتخاب کنید
   - منتظر اتمام کامپایل بمانید
   - پنجره Messages را برای خطاها بررسی کنید

3. **نصب پکیج:**
   - دوباره روی `SkiaDBGridFMX.bpl` کلیک راست کنید
   - "Install" را انتخاب کنید
   - باید یک پیام تایید ببینید
   - کامپوننت در پالت "Skia Data Controls" ظاهر می‌شود

4. **تایید نصب:**
   - به `Component > Install Packages...` بروید
   - "Skia DBGrid for FireMonkey (FMX)" را در لیست پیدا کنید
   - مطمئن شوید که علامت زده شده است
   - روی "OK" کلیک کنید

---

## Troubleshooting | عیب‌یابی

### Common Issues | مشکلات رایج

#### Issue 1: "Package Skia.Package.RTL not found" | مشکل 1: پکیج Skia.Package.RTL یافت نشد

**English:**
- **Cause:** Skia4Delphi is not installed or not in the library path
- **Solution:** 
  1. Install Skia4Delphi first (see prerequisites)
  2. Verify installation via `Component > Install Packages...`
  3. Add Skia4Delphi library path to `Tools > Options > Language > Delphi > Library`

**فارسی:**
- **علت:** Skia4Delphi نصب نشده یا در مسیر کتابخانه نیست
- **راه‌حل:**
  1. ابتدا Skia4Delphi را نصب کنید (پیش‌نیازها را ببینید)
  2. نصب را از طریق `Component > Install Packages...` تایید کنید
  3. مسیر کتابخانه Skia4Delphi را به `Tools > Options > Language > Delphi > Library` اضافه کنید

#### Issue 2: "File not found: SkiaDBGrid.Common.pas" | مشکل 2: فایل یافت نشد

**English:**
- **Cause:** Incorrect relative paths in package file
- **Solution:**
  1. Ensure the folder structure is maintained
  2. The package should be in `Packages\` folder
  3. Source files should be in `Source\Common\`, `Source\VCL\`, `Source\FMX\`

**فارسی:**
- **علت:** مسیرهای نسبی نادرست در فایل پکیج
- **راه‌حل:**
  1. مطمئن شوید ساختار پوشه حفظ شده است
  2. پکیج باید در پوشه `Packages\` باشد
  3. فایل‌های منبع باید در `Source\Common\`، `Source\VCL\`، `Source\FMX\` باشند

#### Issue 3: Component doesn't appear in palette | مشکل 3: کامپوننت در پالت ظاهر نمی‌شود

**English:**
- **Cause:** Package installed but not registered properly
- **Solution:**
  1. Close all projects
  2. Uninstall package: `Component > Install Packages...` > Uncheck > OK
  3. Close and restart Delphi
  4. Reinstall the package
  5. If still not visible, try `Tools > Options > User Interface > IDE > Refresh Component Palette`

**فارسی:**
- **علت:** پکیج نصب شده اما به درستی ثبت نشده است
- **راه‌حل:**
  1. همه پروژه‌ها را ببندید
  2. پکیج را حذف کنید: `Component > Install Packages...` > علامت را بردارید > OK
  3. دلفی را ببندید و مجدداً باز کنید
  4. پکیج را دوباره نصب کنید
  5. اگر هنوز نمایش داده نمی‌شود: `Tools > Options > User Interface > IDE > Refresh Component Palette`

#### Issue 4: Compilation errors in Delphi 10.4 | مشکل 4: خطاهای کامپایل در دلفی 10.4

**English:**
- **Cause:** Some modern Delphi syntax may not be compatible
- **Solution:**
  1. Ensure you have the latest Delphi 10.4 update
  2. Check that inline variable declarations are supported
  3. If needed, modify the code to use traditional variable declarations

**فارسی:**
- **علت:** برخی از نحو مدرن دلفی ممکن است سازگار نباشد
- **راه‌حل:**
  1. مطمئن شوید آخرین آپدیت دلفی 10.4 را دارید
  2. بررسی کنید که اعلان متغیرهای درون‌خطی پشتیبانی می‌شود
  3. در صورت نیاز، کد را برای استفاده از اعلان متغیرهای سنتی تغییر دهید

---

## Uninstallation | حذف نصب

### English

1. Open Delphi IDE
2. Go to `Component > Install Packages...`
3. Find "Skia DBGrid for VCL" or "Skia DBGrid for FireMonkey (FMX)"
4. Uncheck the package
5. Click "OK"
6. Restart Delphi IDE
7. Optionally, delete the BPL files from:
   - Windows: `C:\Users\[YourUsername]\Documents\Embarcadero\Studio\[Version]\Bpl\`

### فارسی

1. محیط توسعه دلفی را باز کنید
2. به `Component > Install Packages...` بروید
3. "Skia DBGrid for VCL" یا "Skia DBGrid for FireMonkey (FMX)" را پیدا کنید
4. علامت پکیج را بردارید
5. روی "OK" کلیک کنید
6. محیط توسعه دلفی را مجدداً راه‌اندازی کنید
7. به صورت اختیاری، فایل‌های BPL را از این مسیر حذف کنید:
   - ویندوز: `C:\Users\[YourUsername]\Documents\Embarcadero\Studio\[Version]\Bpl\`

---

## Updating | به‌روزرسانی

### English

1. Uninstall the current version (see Uninstallation)
2. Download the latest version
3. Follow installation steps again
4. Rebuild your projects that use the component

### فارسی

1. نسخه فعلی را حذف کنید (بخش حذف نصب را ببینید)
2. آخرین نسخه را دانلود کنید
3. دوباره مراحل نصب را دنبال کنید
4. پروژه‌های خود که از کامپوننت استفاده می‌کنند را دوباره بسازید

---

## Support | پشتیبانی

### English
If you encounter any issues during installation:
1. Check the Troubleshooting section above
2. Review the README.md file
3. Open an issue on the GitHub repository
4. Include:
   - Delphi version
   - Operating system
   - Error messages
   - Steps to reproduce

### فارسی
اگر در حین نصب با مشکلی روبرو شدید:
1. بخش عیب‌یابی بالا را بررسی کنید
2. فایل README.md را مطالعه کنید
3. یک issue در مخزن GitHub باز کنید
4. موارد زیر را شامل کنید:
   - نسخه دلفی
   - سیستم عامل
   - پیام‌های خطا
   - مراحل بازتولید مشکل
