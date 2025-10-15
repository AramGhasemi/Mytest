# Installation Guide for Skia DBGrid Components

This guide provides step-by-step instructions for installing the Skia DBGrid components in Delphi 10.4+ and Delphi 13.

## Prerequisites

### 1. Delphi Version
- **Minimum**: Delphi 10.4 Sydney
- **Recommended**: Delphi 11.3+ or Delphi 13 (includes Skia4Delphi)
- **Tested**: Delphi 10.4, 11.x, 12.x, 13.x

### 2. Skia4Delphi Dependency

#### For Delphi 11.3+ and Delphi 13:
Skia4Delphi is included by default. No additional installation required.

#### For Delphi 10.4 - 11.2:
1. Open **Tools → GetIt Package Manager**
2. Search for "Skia4Delphi"
3. Click **Install**

**Alternative Manual Installation:**
1. Download from: https://github.com/skia4delphi/skia4delphi
2. Follow the installation instructions in their repository

## Installation Methods

### Method 1: Package Installation (Recommended)

#### Step 1: Prepare the Environment
1. Close all Delphi projects
2. Ensure Skia4Delphi is properly installed
3. Extract SkiaDBGrid files to a permanent location (e.g., `C:\Components\SkiaDBGrid\`)

#### Step 2: Compile Packages
1. Open Delphi IDE
2. Navigate to the `SkiaDBGrid\Packages\` folder

**For VCL Support:**
1. Open `SkiaDBGridVCL.dpk`
2. Right-click in Project Manager → **Compile**
3. Verify successful compilation

**For FMX Support:**
1. Open `SkiaDBGridFMX.dpk`
2. Right-click in Project Manager → **Compile**
3. Verify successful compilation

**For Design-Time Support:**
1. Open `SkiaDBGridDesign.dpk`
2. Right-click in Project Manager → **Compile**
3. Right-click in Project Manager → **Install**

#### Step 3: Verify Installation
1. Go to **Component → Install Packages**
2. Verify the following packages are listed:
   - `SkiaDBGridVCL`
   - `SkiaDBGridFMX`
   - `SkiaDBGridDesign`
3. Check the **Tool Palette** for "Skia DBGrid" tab
4. Verify components are visible:
   - `TSkiaDBGridVCL`
   - `TSkiaDBGridFMX`
   - `TSkiaDBGridEnhanced`

### Method 2: Source Path Installation

#### Step 1: Add Library Path
1. Go to **Tools → Options**
2. Navigate to **Environment Options → Delphi Options → Library**
3. Select your target platform (Win32/Win64/etc.)
4. Click **Browse** next to "Library path"
5. Add the path: `[YourPath]\SkiaDBGrid\Source`
6. Click **OK** to save

#### Step 2: Manual Component Registration
Add to your project or create a custom package:

```pascal
// For VCL projects
uses
  SkiaDBGrid.VCL,
  SkiaDBGrid.Features,
  SkiaDBGrid.DataBinding;

// For FMX projects  
uses
  SkiaDBGrid.FMX,
  SkiaDBGrid.Features,
  SkiaDBGrid.DataBinding;
```

### Method 3: Project-Specific Installation

#### Step 1: Copy Source Files
1. Create a `Components` folder in your project directory
2. Copy the entire `SkiaDBGrid\Source` folder contents
3. Add to your project's search path

#### Step 2: Add Units to Project
```pascal
// Add to your main form or data module
uses
  SkiaDBGrid.Base,
  SkiaDBGrid.Renderer,
  {$IFDEF VCL}
  SkiaDBGrid.VCL,
  {$ENDIF}
  {$IFDEF FMX}
  SkiaDBGrid.FMX,
  {$ENDIF}
  SkiaDBGrid.DataBinding,
  SkiaDBGrid.Features;
```

## Platform-Specific Configuration

### Windows (VCL)
```pascal
// Project Options → Delphi Compiler → Conditional defines
{$DEFINE VCL}
{$DEFINE SKIA}
```

### Windows/macOS/Linux (FMX)
```pascal
// Project Options → Delphi Compiler → Conditional defines
{$DEFINE FMX}
{$DEFINE SKIA}
```

### Mobile (iOS/Android)
```pascal
// Project Options → Delphi Compiler → Conditional defines
{$DEFINE FMX}
{$DEFINE SKIA}
{$DEFINE MOBILE}
```

## Verification Steps

### 1. Design-Time Test
1. Create a new VCL or FMX application
2. Drop a `TSkiaDBGridVCL` or `TSkiaDBGridFMX` on the form
3. Set basic properties in Object Inspector
4. Compile the project successfully

### 2. Runtime Test
```pascal
procedure TForm1.FormCreate(Sender: TObject);
var
  Grid: TSkiaDBGridVCL; // or TSkiaDBGridFMX for FMX
begin
  Grid := TSkiaDBGridVCL.Create(Self);
  Grid.Parent := Self;
  Grid.Align := alClient;
  Grid.UseModernTheme := True;
  
  ShowMessage('Skia DBGrid created successfully!');
end;
```

### 3. Demo Applications
1. Open `Demos\VCL\SkiaDBGridVCLDemo.dpr`
2. Compile and run
3. Verify all features work correctly
4. Repeat for FMX demo

## Troubleshooting

### Issue: "Unit not found" errors
**Solution:**
1. Verify Skia4Delphi is installed
2. Check library paths are correct
3. Ensure all source files are present
4. Restart Delphi IDE

### Issue: "Package not found" during installation
**Solution:**
1. Compile packages before installing
2. Check for missing dependencies
3. Verify Delphi version compatibility
4. Run Delphi as Administrator

### Issue: Components not visible in Tool Palette
**Solution:**
1. Install SkiaDBGridDesign.dpk package
2. Check Component → Install Packages
3. Restart Delphi IDE
4. Manually register components if needed

### Issue: Runtime "Access Violation" errors
**Solution:**
1. Ensure Skia4Delphi runtime files are deployed
2. Check platform-specific requirements
3. Verify proper initialization order
4. Test with demo applications first

### Issue: Skia rendering not working
**Solution:**
1. Verify GlobalUseSkia := True in project
2. Check Skia4Delphi installation
3. Ensure proper conditional defines
4. Test on different platforms

## Deployment

### Desktop Applications (Windows/macOS/Linux)
- Include Skia4Delphi runtime libraries
- No additional files required for SkiaDBGrid

### Mobile Applications (iOS/Android)
- Skia libraries are statically linked
- No additional deployment steps required

### Distribution Package Contents
```
SkiaDBGrid/
├── Source/                 # Component source files
├── Packages/              # Delphi packages
├── Demos/                 # Example applications
│   ├── VCL/              # VCL demo
│   └── FMX/              # FMX demo
├── README.md             # Documentation
├── INSTALL.md            # This file
└── LICENSE               # License information
```

## Post-Installation

### 1. Configure IDE
- Add frequently used properties to favorites
- Create component templates for common configurations
- Set up code templates for quick grid setup

### 2. Test All Platforms
- Compile for all target platforms
- Test on physical devices (mobile)
- Verify performance on different hardware

### 3. Explore Features
- Review demo applications
- Test advanced features (export, printing, etc.)
- Customize themes and appearance

## Getting Help

### Documentation
- Read README.md for feature overview
- Study demo application source code
- Check inline documentation in source files

### Support Channels
- Create issues in project repository
- Check existing documentation
- Review troubleshooting section

### Community
- Share configurations and customizations
- Report bugs and feature requests
- Contribute improvements

---

**Success!** You should now have Skia DBGrid components fully installed and ready to use in your Delphi projects.