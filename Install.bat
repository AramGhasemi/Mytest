@echo off
echo Installing SkiaDBGrid Component...
echo.

REM Check if Delphi is installed
if not exist "C:\Program Files (x86)\Embarcadero\Studio" (
    echo Error: Delphi not found in default location
    echo Please install Delphi 10.4+ or 13+ first
    pause
    exit /b 1
)

echo Delphi found, proceeding with installation...
echo.

REM Create package directory
if not exist "C:\Program Files (x86)\Embarcadero\Studio\Packages" mkdir "C:\Program Files (x86)\Embarcadero\Studio\Packages"
if not exist "C:\Program Files (x86)\Embarcadero\Studio\Packages\SkiaDBGrid" mkdir "C:\Program Files (x86)\Embarcadero\Studio\Packages\SkiaDBGrid"

REM Copy package files
echo Copying package files...
xcopy /E /I /Y "Core" "C:\Program Files (x86)\Embarcadero\Studio\Packages\SkiaDBGrid\Core"
xcopy /E /I /Y "VCL" "C:\Program Files (x86)\Embarcadero\Studio\Packages\SkiaDBGrid\VCL"
xcopy /E /I /Y "FMX" "C:\Program Files (x86)\Embarcadero\Studio\Packages\SkiaDBGrid\FMX"
xcopy /Y "SkiaDBGrid.dpk" "C:\Program Files (x86)\Embarcadero\Studio\Packages\SkiaDBGrid\"

echo.
echo Package files copied successfully!
echo.
echo Next steps:
echo 1. Open Delphi
echo 2. Open the package file: C:\Program Files (x86)\Embarcadero\Studio\Packages\SkiaDBGrid\SkiaDBGrid.dpk
echo 3. Compile the package
echo 4. Install the package
echo 5. The SkiaDBGrid components will appear in the Tool Palette
echo.
echo Installation complete!
pause