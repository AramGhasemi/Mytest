# Skia DBGrid Component for Delphi VCL & FMX

A high-performance, Skia-rendered DBGrid component for Delphi 10.4+ and Delphi 13, supporting both VCL and FireMonkey (FMX) frameworks with full cross-platform capabilities.

## کامپوننت Skia DBGrid برای دلفی VCL و FMX

یک کامپوننت DBGrid با کارایی بالا و رندرینگ Skia برای دلفی 10.4+ و دلفی 13 که از هر دو فریمورک VCL و FireMonkey (FMX) با قابلیت کراس‌پلتفرم کامل پشتیبانی می‌کند.

---

## Features | ویژگی‌ها

### English
- ✅ **Full DBGrid Compatibility**: Simulates all standard DBGrid features
- ✅ **Skia Rendering**: Hardware-accelerated graphics using Skia4Delphi
- ✅ **Dual Framework Support**: Works with both VCL and FMX
- ✅ **Cross-Platform**: FMX version runs on Windows, macOS, iOS, Android, Linux
- ✅ **Modern UI**: Beautiful, customizable interface with smooth rendering
- ✅ **Column Management**: Full column editor with customizable properties
- ✅ **Data Editing**: In-place editing, insert, delete operations
- ✅ **Navigation**: Keyboard and mouse navigation support
- ✅ **Row Selection**: Single and multi-row selection modes
- ✅ **Alternate Row Colors**: Automatic zebra-striping for better readability
- ✅ **Scrollbars**: Automatic horizontal and vertical scrolling
- ✅ **Design-Time Support**: Full integration with Delphi IDE

### فارسی
- ✅ **سازگاری کامل با DBGrid**: شبیه‌سازی تمام ویژگی‌های DBGrid استاندارد
- ✅ **رندرینگ Skia**: گرافیک سخت‌افزاری شتاب‌دهنده‌شده با استفاده از Skia4Delphi
- ✅ **پشتیبانی از دو فریمورک**: کار با VCL و FMX
- ✅ **کراس‌پلتفرم**: نسخه FMX روی ویندوز، مک، iOS، اندروید، لینوکس اجرا می‌شود
- ✅ **رابط کاربری مدرن**: رابط زیبا و قابل تنظیم با رندرینگ روان
- ✅ **مدیریت ستون‌ها**: ویرایشگر کامل ستون با ویژگی‌های قابل تنظیم
- ✅ **ویرایش داده**: ویرایش درجا، عملیات درج و حذف
- ✅ **ناوبری**: پشتیبانی از ناوبری صفحه‌کلید و ماوس
- ✅ **انتخاب سطر**: حالت‌های انتخاب تک و چند سطری
- ✅ **رنگ‌های متناوب سطر**: راه‌راه‌کاری خودکار برای خوانایی بهتر
- ✅ **نوارهای پیمایش**: پیمایش خودکار افقی و عمودی
- ✅ **پشتیبانی زمان طراحی**: یکپارچگی کامل با محیط توسعه دلفی

---

## Requirements | پیش‌نیازها

### English
- Delphi 10.4 Sydney or later (including Delphi 13)
- Skia4Delphi library installed ([Download](https://github.com/skia4delphi/skia4delphi))
- For VCL: Windows platform
- For FMX: Any supported platform (Windows, macOS, iOS, Android, Linux)

### فارسی
- دلفی 10.4 سیدنی یا جدیدتر (شامل دلفی 13)
- کتابخانه Skia4Delphi نصب‌شده ([دانلود](https://github.com/skia4delphi/skia4delphi))
- برای VCL: پلتفرم ویندوز
- برای FMX: هر پلتفرم پشتیبانی‌شده (ویندوز، مک، iOS، اندروید، لینوکس)

---

## Installation | نصب

### English

#### Step 1: Install Skia4Delphi
1. Download and install Skia4Delphi from the [official repository](https://github.com/skia4delphi/skia4delphi)
2. Follow the Skia4Delphi installation instructions for your Delphi version

#### Step 2: Install SkiaDBGrid Package

**For VCL:**
1. Open Delphi IDE
2. Go to `File > Open Project...`
3. Navigate to `Packages/SkiaDBGridVCL.dpk`
4. Right-click on the project in Project Manager and select `Build`
5. Right-click again and select `Install`
6. The component will appear in the "Skia Data Controls" palette

**For FMX:**
1. Open Delphi IDE
2. Go to `File > Open Project...`
3. Navigate to `Packages/SkiaDBGridFMX.dpk`
4. Right-click on the project in Project Manager and select `Build`
5. Right-click again and select `Install`
6. The component will appear in the "Skia Data Controls" palette

### فارسی

#### مرحله 1: نصب Skia4Delphi
1. Skia4Delphi را از [مخزن رسمی](https://github.com/skia4delphi/skia4delphi) دانلود و نصب کنید
2. دستورالعمل‌های نصب Skia4Delphi را برای نسخه دلفی خود دنبال کنید

#### مرحله 2: نصب پکیج SkiaDBGrid

**برای VCL:**
1. محیط توسعه دلفی را باز کنید
2. به `File > Open Project...` بروید
3. به مسیر `Packages/SkiaDBGridVCL.dpk` بروید
4. روی پروژه در Project Manager کلیک راست کنید و `Build` را انتخاب کنید
5. دوباره کلیک راست کنید و `Install` را انتخاب کنید
6. کامپوننت در پالت "Skia Data Controls" ظاهر می‌شود

**برای FMX:**
1. محیط توسعه دلفی را باز کنید
2. به `File > Open Project...` بروید
3. به مسیر `Packages/SkiaDBGridFMX.dpk` بروید
4. روی پروژه در Project Manager کلیک راست کنید و `Build` را انتخاب کنید
5. دوباره کلیک راست کنید و `Install` را انتخاب کنید
6. کامپوننت در پالت "Skia Data Controls" ظاهر می‌شود

---

## Usage | استفاده

### English

#### VCL Example

```pascal
procedure TForm1.FormCreate(Sender: TObject);
begin
  // Create and setup SkiaDBGrid
  with TSkiaDBGridVCL.Create(Self) do
  begin
    Parent := Self;
    Align := alClient;
    DataSource := DataSource1; // Your TDataSource
    
    // Configure options
    Options := [dgEditing, dgTitles, dgIndicator, dgColumnResize, 
                dgColLines, dgRowLines, dgTabs];
    
    // Customize appearance
    RowHeight := 28;
    TitleHeight := 32;
    FixedColor := $FFF8F9FA;
    SelectedColor := $FF2196F3;
    AlternateColor := $FFF5F5F5;
    GridLineColor := $FFDDDDDD;
    
    // Auto-create columns from dataset
    // Or manually configure columns:
    with Columns.Add do
    begin
      FieldName := 'ID';
      Title.Caption := 'ID';
      Width := 60;
      Alignment := taCenter;
    end;
    
    with Columns.Add do
    begin
      FieldName := 'Name';
      Title.Caption := 'Name';
      Width := 200;
    end;
  end;
end;
```

#### FMX Example

```pascal
procedure TForm1.FormCreate(Sender: TObject);
begin
  // Create and setup SkiaDBGrid
  with TSkiaDBGridFMX.Create(Self) do
  begin
    Parent := Self;
    Align := TAlignLayout.Client;
    DataSource := DataSource1; // Your TDataSource
    
    // Configure options
    Options := [dgEditing, dgTitles, dgIndicator, dgColumnResize, 
                dgColLines, dgRowLines, dgTabs];
    
    // Customize appearance
    RowHeight := 28;
    TitleHeight := 32;
    FixedColor := TAlphaColorRec.Lightgray;
    SelectedColor := TAlphaColorRec.Skyblue;
    AlternateColor := TAlphaColorRec.Whitesmoke;
    GridLineColor := TAlphaColorRec.Silver;
    
    // Auto-create columns from dataset
    // Or manually configure columns:
    with Columns.Add do
    begin
      FieldName := 'ID';
      Title.Caption := 'ID';
      Width := 60;
      Alignment := taCenter;
    end;
    
    with Columns.Add do
    begin
      FieldName := 'Name';
      Title.Caption := 'Name';
      Width := 200;
    end;
  end;
end;
```

### فارسی

#### مثال VCL

```pascal
procedure TForm1.FormCreate(Sender: TObject);
begin
  // ایجاد و تنظیم SkiaDBGrid
  with TSkiaDBGridVCL.Create(Self) do
  begin
    Parent := Self;
    Align := alClient;
    DataSource := DataSource1; // TDataSource شما
    
    // تنظیم گزینه‌ها
    Options := [dgEditing, dgTitles, dgIndicator, dgColumnResize, 
                dgColLines, dgRowLines, dgTabs];
    
    // سفارشی‌سازی ظاهر
    RowHeight := 28;
    TitleHeight := 32;
    FixedColor := $FFF8F9FA;
    SelectedColor := $FF2196F3;
    AlternateColor := $FFF5F5F5;
    GridLineColor := $FFDDDDDD;
    
    // ایجاد خودکار ستون‌ها از دیتاست
    // یا تنظیم دستی ستون‌ها:
    with Columns.Add do
    begin
      FieldName := 'ID';
      Title.Caption := 'شناسه';
      Width := 60;
      Alignment := taCenter;
    end;
    
    with Columns.Add do
    begin
      FieldName := 'Name';
      Title.Caption := 'نام';
      Width := 200;
    end;
  end;
end;
```

#### مثال FMX

```pascal
procedure TForm1.FormCreate(Sender: TObject);
begin
  // ایجاد و تنظیم SkiaDBGrid
  with TSkiaDBGridFMX.Create(Self) do
  begin
    Parent := Self;
    Align := TAlignLayout.Client;
    DataSource := DataSource1; // TDataSource شما
    
    // تنظیم گزینه‌ها
    Options := [dgEditing, dgTitles, dgIndicator, dgColumnResize, 
                dgColLines, dgRowLines, dgTabs];
    
    // سفارشی‌سازی ظاهر
    RowHeight := 28;
    TitleHeight := 32;
    FixedColor := TAlphaColorRec.Lightgray;
    SelectedColor := TAlphaColorRec.Skyblue;
    AlternateColor := TAlphaColorRec.Whitesmoke;
    GridLineColor := TAlphaColorRec.Silver;
    
    // ایجاد خودکار ستون‌ها از دیتاست
    // یا تنظیم دستی ستون‌ها:
    with Columns.Add do
    begin
      FieldName := 'ID';
      Title.Caption := 'شناسه';
      Width := 60;
      Alignment := taCenter;
    end;
    
    with Columns.Add do
    begin
      FieldName := 'Name';
      Title.Caption := 'نام';
      Width := 200;
    end;
  end;
end;
```

---

## Properties | ویژگی‌ها

### English

#### Main Properties

| Property | Type | Description |
|----------|------|-------------|
| `Columns` | TSkiaDBGridColumns | Collection of grid columns |
| `DataSource` | TDataSource | Link to dataset |
| `Options` | TSkiaDBGridOptions | Grid behavior options |
| `RowHeight` | Integer/Single | Height of data rows |
| `TitleHeight` | Integer/Single | Height of title row |
| `DefaultColWidth` | Integer/Single | Default column width |
| `FixedColor` | Color | Background color for fixed cells |
| `SelectedColor` | Color | Background color for selected cells |
| `AlternateColor` | Color | Background color for alternate rows |
| `GridLineColor` | Color | Color of grid lines |
| `TitleFont` | TFont | Font for title row |

#### Options

| Option | Description |
|--------|-------------|
| `dgEditing` | Allow cell editing |
| `dgAlwaysShowEditor` | Always show editor |
| `dgTitles` | Show column titles |
| `dgIndicator` | Show indicator column |
| `dgColumnResize` | Allow column resizing |
| `dgColLines` | Show column lines |
| `dgRowLines` | Show row lines |
| `dgTabs` | Enable tab navigation |
| `dgRowSelect` | Select entire row |
| `dgAlwaysShowSelection` | Always show selection |
| `dgConfirmDelete` | Confirm before delete |
| `dgCancelOnExit` | Cancel edit on exit |
| `dgMultiSelect` | Allow multi-selection |

### فارسی

#### ویژگی‌های اصلی

| ویژگی | نوع | توضیحات |
|-------|-----|---------|
| `Columns` | TSkiaDBGridColumns | مجموعه ستون‌های جدول |
| `DataSource` | TDataSource | اتصال به دیتاست |
| `Options` | TSkiaDBGridOptions | گزینه‌های رفتار جدول |
| `RowHeight` | Integer/Single | ارتفاع سطرهای داده |
| `TitleHeight` | Integer/Single | ارتفاع سطر عنوان |
| `DefaultColWidth` | Integer/Single | عرض پیش‌فرض ستون |
| `FixedColor` | Color | رنگ پس‌زمینه سلول‌های ثابت |
| `SelectedColor` | Color | رنگ پس‌زمینه سلول‌های انتخاب‌شده |
| `AlternateColor` | Color | رنگ پس‌زمینه سطرهای متناوب |
| `GridLineColor` | Color | رنگ خطوط جدول |
| `TitleFont` | TFont | فونت سطر عنوان |

#### گزینه‌ها

| گزینه | توضیحات |
|-------|---------|
| `dgEditing` | اجازه ویرایش سلول |
| `dgAlwaysShowEditor` | همیشه ویرایشگر نمایش داده شود |
| `dgTitles` | نمایش عناوین ستون |
| `dgIndicator` | نمایش ستون نشانگر |
| `dgColumnResize` | اجازه تغییر اندازه ستون |
| `dgColLines` | نمایش خطوط ستون |
| `dgRowLines` | نمایش خطوط سطر |
| `dgTabs` | فعال‌سازی ناوبری با Tab |
| `dgRowSelect` | انتخاب کل سطر |
| `dgAlwaysShowSelection` | همیشه انتخاب نمایش داده شود |
| `dgConfirmDelete` | تایید قبل از حذف |
| `dgCancelOnExit` | لغو ویرایش در خروج |
| `dgMultiSelect` | اجازه انتخاب چندتایی |

---

## Keyboard Shortcuts | میانبرهای صفحه‌کلید

### English

| Key | Action |
|-----|--------|
| Arrow Up/Down | Navigate rows |
| Arrow Left/Right | Navigate columns |
| Page Up/Down | Scroll one page |
| Home | First column / First record (with Ctrl) |
| End | Last column / Last record (with Ctrl) |
| F2 / Enter | Begin editing |
| Esc | Cancel editing |
| Insert | Insert new record |
| Delete | Delete current record |
| Tab | Next column |
| Shift+Tab | Previous column |

### فارسی

| کلید | عملکرد |
|------|---------|
| فلش بالا/پایین | حرکت بین سطرها |
| فلش چپ/راست | حرکت بین ستون‌ها |
| Page Up/Down | پیمایش یک صفحه |
| Home | اولین ستون / اولین رکورد (با Ctrl) |
| End | آخرین ستون / آخرین رکورد (با Ctrl) |
| F2 / Enter | شروع ویرایش |
| Esc | لغو ویرایش |
| Insert | درج رکورد جدید |
| Delete | حذف رکورد فعلی |
| Tab | ستون بعدی |
| Shift+Tab | ستون قبلی |

---

## Design-Time Features | ویژگی‌های زمان طراحی

### English

The component includes a full design-time editor accessible by:
1. Right-clicking the component
2. Selecting "Columns Editor..." from the context menu
3. Or selecting "Auto-Create Columns" to automatically generate columns from the connected dataset

### فارسی

کامپوننت شامل یک ویرایشگر کامل زمان طراحی است که از طریق:
1. کلیک راست روی کامپوننت
2. انتخاب "Columns Editor..." از منوی زمینه
3. یا انتخاب "Auto-Create Columns" برای تولید خودکار ستون‌ها از دیتاست متصل

---

## Project Structure | ساختار پروژه

```
SkiaDBGrid/
├── Source/
│   ├── Common/
│   │   └── SkiaDBGrid.Common.pas      # Common types and classes
│   ├── VCL/
│   │   ├── SkiaDBGrid.VCL.pas         # VCL component
│   │   └── SkiaDBGrid.VCL.Design.pas  # VCL design-time editor
│   └── FMX/
│       ├── SkiaDBGrid.FMX.pas         # FMX component
│       └── SkiaDBGrid.FMX.Design.pas  # FMX design-time editor
├── Packages/
│   ├── SkiaDBGridVCL.dpk              # VCL package
│   └── SkiaDBGridFMX.dpk              # FMX package
└── README.md
```

---

## License | مجوز

This component is provided as-is for use in your Delphi projects.

این کامپوننت برای استفاده در پروژه‌های دلفی شما ارائه شده است.

---

## Support | پشتیبانی

### English
For issues, questions, or contributions, please open an issue in the repository.

### فارسی
برای مشکلات، سوالات یا مشارکت، لطفاً یک issue در مخزن باز کنید.

---

## Credits | اعتبار

Built with:
- [Skia4Delphi](https://github.com/skia4delphi/skia4delphi) - Skia rendering library for Delphi
- Delphi VCL & FMX frameworks

ساخته‌شده با:
- [Skia4Delphi](https://github.com/skia4delphi/skia4delphi) - کتابخانه رندرینگ Skia برای دلفی
- فریمورک‌های دلفی VCL و FMX
