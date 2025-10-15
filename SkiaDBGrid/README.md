# Skia DBGrid Components

A modern, high-performance database grid component for Delphi with Skia rendering support for both VCL and FireMonkey (FMX) platforms.

## Features

### Core Features
- **High-Performance Skia Rendering**: Hardware-accelerated graphics rendering using Google's Skia library
- **Cross-Platform Compatibility**: Works on VCL (Windows) and FMX (Windows, macOS, iOS, Android, Linux)
- **Modern UI Themes**: Beautiful, modern interface with customizable themes
- **Advanced Data Binding**: Full database connectivity with automatic column generation
- **Rich Editing Capabilities**: In-place editing with various editor types (text, combo, date, checkbox)

### Advanced Features
- **Multi-Column Sorting**: Sort by multiple columns with visual indicators
- **Flexible Selection**: Single, multiple, and range selection modes
- **Find & Replace**: Built-in search and replace functionality
- **Export/Import**: CSV, XML, JSON export with customizable options
- **Printing Support**: Print and print preview capabilities
- **Auto-Sizing**: Intelligent column width calculation
- **Data Validation**: Custom validation rules with error messages
- **Grouping & Summaries**: Data grouping with summary calculations
- **Touch Support**: Mobile-friendly touch gestures and interactions

## System Requirements

- **Delphi Version**: 10.4 Sydney or later (tested up to Delphi 13)
- **Platforms**: 
  - VCL: Windows 32/64-bit
  - FMX: Windows, macOS, iOS, Android, Linux
- **Dependencies**: 
  - Skia4Delphi library (included in Delphi 11.3+)
  - Standard database components (DB, DBClient, etc.)

## Installation

### Method 1: Package Installation (Recommended)

1. **Install Skia4Delphi** (if not already installed):
   - For Delphi 11.3+: Already included
   - For earlier versions: Download from https://github.com/skia4delphi/skia4delphi

2. **Install SkiaDBGrid Packages**:
   ```
   1. Open Delphi IDE
   2. Go to Component → Install Packages
   3. Click "Add" and browse to:
      - For VCL: SkiaDBGrid\Packages\SkiaDBGridVCL.bpl
      - For FMX: SkiaDBGrid\Packages\SkiaDBGridFMX.bpl
      - For Design-Time: SkiaDBGrid\Packages\SkiaDBGridDesign.bpl
   4. Click "OK" to install
   ```

3. **Verify Installation**:
   - Check the "Skia DBGrid" tab in the Tool Palette
   - You should see TSkiaDBGridVCL and TSkiaDBGridFMX components

### Method 2: Manual Installation

1. **Add Source Path**:
   ```
   Tools → Options → Environment Options → Delphi Options → Library
   Add to Library Path: [YourPath]\SkiaDBGrid\Source
   ```

2. **Add Units to Project**:
   ```pascal
   uses
     SkiaDBGrid.VCL,        // For VCL projects
     SkiaDBGrid.FMX,        // For FMX projects
     SkiaDBGrid.Features;   // For enhanced features
   ```

## Quick Start

### VCL Example

```pascal
uses
  SkiaDBGrid.VCL, SkiaDBGrid.Features;

procedure TForm1.FormCreate(Sender: TObject);
var
  Grid: TSkiaDBGridVCL;
  Column: TSkiaDBGridColumn;
begin
  // Create the grid
  Grid := TSkiaDBGridVCL.Create(Self);
  Grid.Parent := Self;
  Grid.Align := alClient;
  
  // Connect to data
  Grid.DataSource := DataSource1;
  
  // Configure appearance
  Grid.UseModernTheme := True;
  Grid.GridLineColor := clSilver;
  Grid.HeaderHeight := 32;
  Grid.RowHeight := 24;
  
  // Add columns manually (or use auto-generation)
  Column := Grid.Columns.Add;
  Column.FieldName := 'CustomerName';
  Column.Title := 'Customer';
  Column.Width := 150;
  Column.ColumnType := ctText;
end;
```

### FMX Example

```pascal
uses
  SkiaDBGrid.FMX;

procedure TForm1.FormCreate(Sender: TObject);
var
  Grid: TSkiaDBGridFMX;
begin
  // Create the grid
  Grid := TSkiaDBGridFMX.Create(Self);
  Grid.Parent := Self;
  Grid.Align := TAlignLayout.Client;
  
  // Connect to data
  Grid.DataSource := DataSource1;
  
  // Configure for mobile
  Grid.UseModernTheme := True;
  Grid.RowHeight := 40;  // Larger for touch
  Grid.AllowColumnResize := True;
  Grid.SelectionMode := smSingle;
end;
```

## Component Properties

### Visual Properties
- `UseModernTheme`: Enable modern flat design theme
- `GridLineColor`: Color of grid lines
- `GridLineWidth`: Width of grid lines (0 to hide)
- `HeaderHeight`: Height of column headers
- `RowHeight`: Height of data rows
- `AlternateRowColor`: Color for alternating rows
- `SelectedRowColor`: Color for selected rows
- `HeaderColor`: Background color for headers

### Behavior Properties
- `SelectionMode`: Single, Multiple, or Range selection
- `ReadOnly`: Disable editing
- `AllowColumnResize`: Enable column resizing
- `AllowSorting`: Enable column sorting
- `AutoEdit`: Start editing on single click

### Data Properties
- `DataSource`: Link to TDataSource component
- `Columns`: Collection of column definitions

## Column Configuration

```pascal
var
  Column: TSkiaDBGridColumn;
begin
  Column := Grid.Columns.Add;
  Column.FieldName := 'Price';
  Column.Title := 'Unit Price';
  Column.Width := 100;
  Column.ColumnType := ctNumber;
  Column.Alignment := taRightJustify;
  Column.ReadOnly := False;
  Column.Visible := True;
end;
```

### Column Types
- `ctText`: Standard text editing
- `ctNumber`: Numeric values with validation
- `ctDate`: Date/time picker
- `ctBoolean`: Checkbox editor
- `ctMemo`: Multi-line text editor
- `ctImage`: Image display (read-only)

## Advanced Features

### Enhanced Grid with All Features

```pascal
uses
  SkiaDBGrid.Features;

var
  EnhancedGrid: TSkiaDBGridEnhanced;
begin
  EnhancedGrid := TSkiaDBGridEnhanced.Create(Self);
  
  // Access advanced features
  EnhancedGrid.FindReplace.ShowFindDialog;
  EnhancedGrid.Clipboard.Copy;
  EnhancedGrid.AutoSizer.AutoSizeAllColumns;
  EnhancedGrid.Summary.AddSummaryFunction(Column, 'SUM');
  EnhancedGrid.Grouping.AddGroupColumn(Column);
end;
```

### Export Data

```pascal
// Export to CSV
Grid.ExportToCSV('data.csv');

// Export to stream
var
  Stream: TStringStream;
begin
  Stream := TStringStream.Create;
  try
    Grid.SaveToStream(Stream, 'JSON');
    // Use Stream.DataString
  finally
    Stream.Free;
  end;
end;
```

### Custom Validation

```pascal
Grid.Validator.AddValidationRule('Price', 
  function(Value: Variant): Boolean
  begin
    Result := VarToFloat(Value) >= 0;
  end, 
  'Price must be positive');
```

## Events

```pascal
procedure TForm1.GridCellClick(Sender: TObject; Column: TSkiaDBGridColumn; Row: Integer);
begin
  // Handle cell click
end;

procedure TForm1.GridSort(Sender: TObject; Column: TSkiaDBGridColumn; 
  var SortOrder: TSkiaDBGridSortOrder);
begin
  // Handle sorting
  case SortOrder of
    soAscending: DataSet.IndexFieldNames := Column.FieldName;
    soDescending: DataSet.IndexFieldNames := Column.FieldName + ' DESC';
  else
    DataSet.IndexFieldNames := '';
  end;
end;
```

## Demo Applications

The package includes comprehensive demo applications:

- **VCL Demo**: `Demos\VCL\SkiaDBGridVCLDemo.dpr`
- **FMX Demo**: `Demos\FMX\SkiaDBGridFMXDemo.dpr`

Both demos showcase:
- Basic grid setup and configuration
- Column management
- Data binding
- Export functionality
- Theme customization
- Advanced features

## Troubleshooting

### Common Issues

1. **Skia4Delphi Not Found**:
   - Install Skia4Delphi from GetIt Package Manager
   - Or download from: https://github.com/skia4delphi/skia4delphi

2. **Component Not Visible**:
   - Ensure packages are properly installed
   - Check Tools → Options → Environment Options → Delphi Options → Library paths

3. **Design-Time Errors**:
   - Install SkiaDBGridDesign.bpl package
   - Restart Delphi IDE

4. **Runtime Errors**:
   - Ensure Skia4Delphi runtime packages are deployed
   - Check platform-specific requirements

### Performance Tips

1. **Large Datasets**:
   - Use virtual mode for datasets > 10,000 records
   - Implement data paging
   - Limit visible columns

2. **Mobile Optimization**:
   - Increase row height for touch interfaces
   - Use larger fonts
   - Simplify column layouts

3. **Rendering Performance**:
   - Enable hardware acceleration
   - Minimize frequent redraws
   - Use BeginUpdate/EndUpdate for bulk changes

## License

This component is provided as-is for educational and commercial use. Please refer to the license file for detailed terms.

## Support

For support, bug reports, and feature requests:
- Create an issue in the project repository
- Check the demo applications for usage examples
- Refer to the inline documentation in source files

## Version History

### Version 1.0
- Initial release
- VCL and FMX support
- Basic grid functionality
- Skia rendering integration
- Modern theme support
- Export capabilities
- Demo applications

---

**Note**: This component requires Skia4Delphi and is compatible with Delphi 10.4 Sydney and later versions.