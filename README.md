# SkiaDBGrid - Advanced Skia-Rendered DBGrid Component for Delphi

A comprehensive, cross-platform DBGrid component for Delphi 10.4+ and 13+ that provides full Skia rendering capabilities for both VCL and FMX platforms.

## Features

### 🎨 **Full Skia Rendering**
- High-quality graphics rendering using Skia
- Smooth animations and transitions
- Customizable visual styles and themes
- Cross-platform rendering consistency

### 🔧 **Complete DBGrid Functionality**
- Full data binding with TDataSource
- Column management and customization
- Row and cell selection
- In-place editing capabilities
- Sorting and filtering
- Navigation and scrolling
- Header customization

### 🎯 **Advanced Features**
- Multiple selection modes (single, multi, row, column, cell)
- Customizable editing modes (in-place, modal, popup)
- Flexible navigation modes (tab, arrow, mouse, keyboard)
- Alternating row/column/cell styles
- Custom cell and column drawing events
- Real-time property updates
- Comprehensive event system

### 🌐 **Cross-Platform Support**
- **VCL**: Full Windows support with native look and feel
- **FMX**: Cross-platform support for Windows, macOS, Linux, iOS, Android
- Unified API across both platforms
- Platform-specific optimizations

### 🎨 **Styling and Theming**
- Dark and light themes
- Custom theme support
- Alternating row/column/cell styles
- Customizable colors, fonts, and layouts
- Real-time style updates

## Installation

### Prerequisites
- Delphi 10.4 or 13+
- Skia library (included in Delphi 12+)
- VCL and/or FMX support

### Package Installation
1. Open `SkiaDBGrid.dpk` in Delphi
2. Compile the package
3. Install the package
4. The components will appear in the Tool Palette

### Manual Installation
1. Add the `Core` folder to your library path
2. Add the `VCL` folder to your library path (for VCL projects)
3. Add the `FMX` folder to your library path (for FMX projects)
4. Add the units to your uses clause

## Quick Start

### VCL Usage
```pascal
uses
  SkiaDBGridVCL;

procedure TForm1.FormCreate(Sender: TObject);
begin
  // Create the grid
  SkiaDBGrid1 := TSkiaDBGridVCL.Create(Self);
  SkiaDBGrid1.Parent := Self;
  SkiaDBGrid1.Align := alClient;
  
  // Set data source
  SkiaDBGrid1.DataSource := DataSource1;
  
  // Configure properties
  SkiaDBGrid1.ShowHeader := True;
  SkiaDBGrid1.ShowGridLines := True;
  SkiaDBGrid1.AllowEdit := True;
  SkiaDBGrid1.AllowSort := True;
  
  // Add columns
  SkiaDBGrid1.AddColumn('ID', 'ID', 50);
  SkiaDBGrid1.AddColumn('Name', 'Name', 150);
  SkiaDBGrid1.AddColumn('Email', 'Email', 200);
end;
```

### FMX Usage
```pascal
uses
  SkiaDBGridFMX;

procedure TForm1.FormCreate(Sender: TObject);
begin
  // Create the grid
  SkiaDBGrid1 := TSkiaDBGridFMX.Create(Self);
  SkiaDBGrid1.Parent := Self;
  SkiaDBGrid1.Align := TAlignLayout.Client;
  
  // Set data source
  SkiaDBGrid1.DataSource := DataSource1;
  
  // Configure properties
  SkiaDBGrid1.ShowHeader := True;
  SkiaDBGrid1.ShowGridLines := True;
  SkiaDBGrid1.AllowEdit := True;
  SkiaDBGrid1.AllowSort := True;
  
  // Add columns
  SkiaDBGrid1.AddColumn('ID', 'ID', 50);
  SkiaDBGrid1.AddColumn('Name', 'Name', 150);
  SkiaDBGrid1.AddColumn('Email', 'Email', 200);
end;
```

## Component Architecture

### Core Components
- **TSkiaDBGridCore**: Main grid controller
- **TSkiaDBGridData**: Data management and binding
- **TSkiaDBGridColumns**: Column management
- **TSkiaDBGridSelection**: Selection handling
- **TSkiaDBGridEditing**: Editing capabilities
- **TSkiaDBGridNavigation**: Navigation and scrolling
- **TSkiaDBGridStyles**: Styling and theming
- **TSkiaDBGridRenderer**: Skia rendering engine

### Platform Components
- **TSkiaDBGridVCL**: VCL-specific implementation
- **TSkiaDBGridFMX**: FMX-specific implementation

## Properties

### Grid Properties
- `DataSource`: Data source for binding
- `RowHeight`: Height of grid rows
- `HeaderHeight`: Height of header row
- `ColumnWidth`: Default width of columns
- `BorderWidth`: Width of grid borders
- `ScrollBarWidth`: Width of scroll bars

### Display Properties
- `ShowHeader`: Show/hide header row
- `ShowGridLines`: Show/hide grid lines
- `ShowSelection`: Show/hide selection
- `ShowFocus`: Show/hide focus indicator
- `ShowScrollBars`: Show/hide scroll bars

### Behavior Properties
- `AllowResize`: Allow column resizing
- `AllowSort`: Allow column sorting
- `AllowEdit`: Allow cell editing
- `AllowMultiSelect`: Allow multiple selection

### Selection Properties
- `SelectionMode`: Selection mode (single, multi, row, column, cell)
- `CurrentRow`: Current row index
- `CurrentColumn`: Current column index
- `TopRow`: Top visible row
- `LeftColumn`: Left visible column

## Methods

### Data Operations
- `RefreshData()`: Refresh data from source
- `RefreshColumns()`: Refresh column definitions
- `RefreshGrid()`: Refresh entire grid

### Navigation
- `GoToRow(Row)`: Navigate to specific row
- `GoToColumn(Column)`: Navigate to specific column
- `GoToCell(Row, Column)`: Navigate to specific cell
- `GoToFirstRow()`: Navigate to first row
- `GoToLastRow()`: Navigate to last row
- `GoToNextRow()`: Navigate to next row
- `GoToPreviousRow()`: Navigate to previous row

### Selection
- `SelectRow(Row, AddToSelection)`: Select specific row
- `SelectColumn(Column, AddToSelection)`: Select specific column
- `SelectCell(Row, Column, AddToSelection)`: Select specific cell
- `SelectAll()`: Select all cells
- `ClearSelection()`: Clear selection
- `InvertSelection()`: Invert current selection

### Editing
- `StartEdit()`: Start editing current cell
- `StopEdit()`: Stop editing
- `CancelEdit()`: Cancel editing
- `CommitEdit()`: Commit changes
- `IsEditing()`: Check if editing
- `CanEdit()`: Check if editing is allowed

### Column Management
- `AddColumn(FieldName, Title, Width)`: Add new column
- `RemoveColumn(Index)`: Remove column
- `MoveColumn(FromIndex, ToIndex)`: Move column
- `ResizeColumn(Index, NewWidth)`: Resize column
- `ShowColumn(Index)`: Show column
- `HideColumn(Index)`: Hide column
- `SortColumn(Index, Direction)`: Sort column

## Events

### Drawing Events
- `OnCellDraw`: Custom cell drawing
- `OnColumnDraw`: Custom column header drawing

### User Interaction Events
- `OnCellClick`: Cell click event
- `OnCellSelect`: Cell selection event
- `OnCellEdit`: Cell edit event
- `OnColumnResize`: Column resize event

### Layout Events
- `OnRowHeight`: Custom row height
- `OnColumnWidth`: Custom column width

## Styling and Theming

### Built-in Themes
- **Light Theme**: Clean, modern light appearance
- **Dark Theme**: Professional dark appearance
- **Custom Theme**: Fully customizable appearance

### Style Customization
```pascal
// Customize cell styles
SkiaDBGrid1.Grid.Styles.SetCellBackgroundColor(TAlphaColorRec.White);
SkiaDBGrid1.Grid.Styles.SetCellTextColor(TAlphaColorRec.Black);
SkiaDBGrid1.Grid.Styles.SetCellFont('Arial', 12, [fsBold]);

// Customize header styles
SkiaDBGrid1.Grid.Styles.SetHeaderBackgroundColor(TAlphaColorRec.LightGray);
SkiaDBGrid1.Grid.Styles.SetHeaderTextColor(TAlphaColorRec.Black);
SkiaDBGrid1.Grid.Styles.SetHeaderFont('Arial', 12, [fsBold]);

// Apply themes
SkiaDBGrid1.Grid.Styles.ApplyDarkTheme();
SkiaDBGrid1.Grid.Styles.ApplyLightTheme();
SkiaDBGrid1.Grid.Styles.ApplyCustomTheme();
```

## Demo Applications

### VCL Demo
- Location: `Demos/VCL/`
- Project: `SkiaDBGridDemoVCL.dpr`
- Features: Complete VCL demonstration with all features

### FMX Demo
- Location: `Demos/FMX/`
- Project: `SkiaDBGridDemoFMX.dpr`
- Features: Complete FMX demonstration with all features

## Keyboard Shortcuts

### Navigation
- **Arrow Keys**: Navigate cells
- **Home/End**: Go to first/last row
- **Page Up/Down**: Navigate pages
- **Tab/Shift+Tab**: Navigate between cells

### Editing
- **F2**: Start editing
- **Enter**: Commit edit
- **Escape**: Cancel edit
- **Delete**: Clear cell content

### Selection
- **Ctrl+A**: Select all
- **Ctrl+Click**: Multi-select
- **Shift+Click**: Range select

## Performance Considerations

### Optimization Tips
- Use `DoubleBuffered := True` for VCL
- Limit the number of visible rows for large datasets
- Use virtual scrolling for very large datasets
- Minimize custom drawing operations
- Cache frequently used styles

### Memory Management
- The component automatically manages memory
- Skia objects are properly disposed
- No memory leaks in normal usage

## Troubleshooting

### Common Issues
1. **Skia not found**: Ensure Skia library is installed
2. **Compilation errors**: Check library paths
3. **Runtime errors**: Verify data source binding
4. **Performance issues**: Check optimization settings

### Debug Mode
- Enable debug mode for detailed logging
- Use event handlers to monitor grid behavior
- Check status panel for current state

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## Support

For support and questions:
- Create an issue on GitHub
- Check the documentation
- Review the demo applications
- Contact the maintainers

## Changelog

### Version 1.0.0
- Initial release
- Full VCL and FMX support
- Complete DBGrid functionality
- Skia rendering engine
- Cross-platform compatibility
- Comprehensive demo applications

## Acknowledgments

- Skia team for the excellent graphics library
- Delphi community for feedback and suggestions
- Contributors and testers

---

**SkiaDBGrid** - Bringing modern graphics to Delphi data grids! 🚀