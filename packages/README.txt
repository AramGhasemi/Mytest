How to install packages:

Prerequisites:
- Install Skia4Delphi into your IDE (Skia, Skia.Vcl, Skia.FMX units must resolve).

Delphi 10.4 and 13:
1) Open these runtime packages and build:
   - packages/SkDBGrid.Core.dpk
   - packages/SkDBGrid.Vcl.dpk
   - packages/SkDBGrid.Fmx.dpk
2) Open these design-time packages and install:
   - packages/SkDBGrid.Vcl.Design.dpk
   - packages/SkDBGrid.Fmx.Design.dpk

Palette:
- Components appear under category 'Skia DB' as 'TSkDBGridVCL' and 'TSkDBGridFMX'.

Usage:
- Drop the grid on a form, set `DataSource`.
- Add columns via `Columns` collection, set each `FieldName` and optional `Title`/`Width`.
- Styling via `Style` record of defaults (non-persistent). Change at runtime.
