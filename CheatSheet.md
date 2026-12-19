# CHXSDL3Engine

Omitted:

- Not accessible methods, fields or properties.
- Constructor `Create`, if it doesn't have parameters.
- Destructor `Destroy`, unless it has another name or it has an alternative.
- `constructor`, `destructor`, `function`, `procedure`, `operator` keywords.
  - As well `inline`, `overload`, `override`, etc.
  - Functions and Operators will show return type.
- `property` keyword and difference with fields. **{R}** = Read-only.
- `const` of parameters, parameters type and default values.
  - `var` (when used as return value) and `out` are showed in cursive.
- FCL / RTL inherited methods or properties.
- Full declaration and comments. See documentation or source code.

## ucCHXSDL3Engine.pas

### cCHXSDL3Engine

- Properties and Fields:
  - **Config** : cCHXSDL3Config
  - **Window** : cCHXSDL3Window
  - **Render** : cCHXSDL3Renderer
  - **FPSMng** : cCHXSDL3FPSManager
  - **SDLRenderer** : PSDL_Renderer
  - **SDLWindow** : PSDL_Window
  - **Title** : String
  - **ShowFrameRate** : Boolean
- Methods:
  - **Create** (AutoInit, Title, Width, Height, Scale, FullScreen,
    RenderDrivers, FPS, LogicalPresentation, ShowFrameRate, VSync)
  - **Create** (Title, IniFilename, AutoInit)
  - **Create** (Title, IniFile, AutoInit)
  - **Init**
  - **Run**
  - **SaveConfig** (Filename)
  - **Setup**
  - **Compute** (_ExitProg_)
  - **Draw**
  - **HandleEvent** (Event, _Handled_, _ExitProg_)
  - **Finish**

## Classes/ucCHXSDL3Config.pas

- Constants and Resource Strings:
  - **krsIniSectionSDL3Engine**, **krsIniKeyWidth**, **krsIniKeyHeight**,
    **krsIniKeyScale**, **krsIniKeyFullScreen**, **krsIniKeyRender**,
    **krsIniKeyFPS**, **krsIniKeyLogicalPresentation**, **krsIniKeyShowFrameRate**,
    **krsIniKeyVSync**, **krsIniKeyScreenshotDir**, **krsIniKeyAutoSave**
  - **cCHXSDL3DefaultFPS**, **cCHXSDL3MaxFPS**

### cCHXSDL3Config

- Inherits from:
  - TPersistent
- Properties and Fields:
  - **DefaultFileName** : String
  - **Width**, **Height** : CInt
  - **Scale** : CInt
  - **FullScreen** : Boolean
  - **Render** : String
  - **FPS** : CUInt16
  - **LogicalPresentation** : TSDL_RendererLogicalPresentation
  - **ShowFrameRate** : Boolean
  - **VSync** : Boolean
  - **ScreenshotDir** : String
  - **AutoSave** : Boolean
- Methods:
  - **ResetDefaultConfig**
  - **LoadFromFile** (Filename)
  - **LoadFromIni** (IniFile)
  - **SaveToFile** (Filename, ClearFile)
  - **SaveToIni** (IniFile)
  - **ApplyCommandLine**
  - **ApplyCommandLine** (Args) : TCHXSDL3StringArray
  - **Sanitize**

- Functions:
  - **CHXSDL3LogicalPresentationToString** (Mode) : String
  - **CHXSDL3StringToLogicalPresentation** (Value, _Mode_) : Boolean

## Classes/ucCHXSDL3FPSManager.pas

### cCHXSDL3FPSManager

- Properties and Fields:
  - **FrameCount** : CUInt64 {R}
  - **FPS** : CUInt16
  - **LastFullTime** : CUInt64 {R}
  - **LastBusyTime** : CUInt64 {R}
- Methods:
  - **Create** (FPS)
  - **TimePassed** : CUInt64
  - **Delay** : CInt64

## Classes/ucCHXSDL3Renderer.pas

- Constants and Resource Strings:
  - **rsCHXSDL3RendererNilError**

### cCHXSDL3Renderer

- Drawing families:
  - **Default** (`Ellipse`, `Line`, `Rect`, ...): accelerated geometry,
    smooth and aware of Logical Presentation. Centered stroke (`-0.5`).
  - **SDL** (`SDLPoint`, `SDLLine`, `SDLRectBorder`, `SDLTriangleFilled`, ...):
    direct SDL calls, without the centered-stroke offset.
  - **FP** (`FPEllipse`, `FPLine`, `FPRect`, `FPFrame`, `FPPoint`, ...):
    integer/full-pixel rasterization. Accepts `CFloat`, but parameters are
    expected pre-rounded with `RoundCFloat`/`RoundRect` (except `FPLine`,
    which rounds at entry). Subpixel support is partial and depends on the
    primitive.
- Properties and Fields:
  - **SDLRenderer** : PSDL_Renderer
  - **FreeRenderer** : Boolean
  - **PrevBlendMode** : TSDL_BlendMode
- Methods:
  - Constructors:
    - **Create** (SDLWindow, Drivers)
      - (SDLRenderer, FreeOnDestroy)
  - Draw Color:
    - **SetDrawColor** (Color) : Boolean
      - (R, G, B, A) : Boolean
      - (Grey, A) : Boolean
    - **GetDrawColor** : TSDL_FColor
      - (_Color_) : Boolean
      - (_R_, _G_, _B_, _A_) : Boolean
    - **PushDrawColor** (Color) : Boolean
      - (R, G, B, A) : Boolean
      - (Grey, A) : Boolean
    - **PopDrawColor** (PopCount);
  - Clear window:
    - **Clear** : Boolean
      - (Color) : Boolean
      - (R, G, B, A) : Boolean
      - (Grey, A) : Boolean
  - Points:
    - [T]**SDLPoint** (X, Y) : Boolean
      - (SDLFPoint) : Boolean
    - [T]**Point** (X, Y) : Boolean
      - (SDLFPoint) : Boolean
    - [T]**SDLPoints**[Unsafe] (PointArr, idxFirst, Count) : Boolean
    - [T]**Points**[Unsafe] (PointArr, idxFirst, Count) : Boolean
    - [T]**FPPoints**[Unsafe] (PointArr, idxFirst, Count) : Boolean
    - **PointMirrorH**[Filled] (X, Y, OffsetX) : Boolean
    - **PointMirrorV**[Filled] (X, Y, OffsetY) : Boolean
    - **PointMirrorHV** (X, Y, OffsetX, OffsetY) : Boolean
    - **PointMirrorHVFilled** (X, Y, FillH, FillV, OffsetX, OffsetY): Boolean
    - **FPPointMirrorH/V/HV**[Filled] (same parameters) : Boolean
  - Lines:
    - **SDLLine** (P1, P2) : Boolean
      - (X1, Y1, X2, Y2) : Boolean
      - (Seg : TCHXSDLFSegment) : Boolean
    - [T]**Line** (P1, P2) : Boolean
      - (X1, Y1, X2, Y2) : Boolean
    - **FPLine** (P1, P2) : Boolean
      - (X1, Y1, X2, Y2, SkipFirst) : Boolean
      - (Seg : TCHXSDLFSegment) : Boolean
    - [T]**SDLLines**[Unsafe] (PointArr, idxFirst, Count) : Boolean
    - [T]**Lines**[Unsafe] (PointArr, idxFirst, Count) : Boolean
    - [T]**FPLines**[Unsafe] (PointArr, idxFirst, Count) : Boolean
    - **LineMirrorH** (X1, Y1, X2, Y2, OffsetX) : Boolean
    - **LineMirrorV** (X1, Y1, X2, Y2, OffsetY) : Boolean
    - **LineMirrorHV** (X1, Y1, X2, Y2, OffsetX, OffsetY) : Boolean
    - **FPLineMirrorH/V/HV** (same parameters) : Boolean
  - Triangles:
    - **TriangleUnsafe** (PointArr, idxFirst, BorderC, FillC) : Boolean
    - **Triangle** (PointArr, idxFirst, BorderC, FillC) : Boolean
      - (PointArr, BorderC, FillC) : Boolean
      - (P1, P2, P3, BorderC, FillC) : Boolean
      - (X1, Y1, X2, Y2, X3, Y3, BorderC, FillC) : Boolean
    - **Triangle**[Border|Filled|FillOnly]**Unsafe** (PointArr, idxFirst) : Boolean
    - **Triangle**[Border|Filled|FillOnly] (PointArr, idxFirst) : Boolean
      - (P1, P2, P3) : Boolean
      - (X1, Y1, X2, Y2, X3, Y3) : Boolean
  - Rectangles (Axis Aligned):
    - **Rect** (aRect, BorderC, FillC) : Boolean
      - (X, Y, W, H, BorderC, FillC) : Boolean
    - [T]**Rect**[Border|Filled] (aRect) : Boolean
      - (X, Y, W, H) : Boolean
    - **RectFillOnly** (aRect) : Boolean
      - (X, Y, W, H) : Boolean
    - **SDLRectBorder** (aRect) : Boolean
      - (X, Y, W, H) : Boolean
    - **SDLRectFilled** (aRect) : Boolean
      - (X, Y, W, H) : Boolean
    - **FPRect** (aRect, BorderC, FillC) : Boolean
      - (X, Y, W, H, BorderC, FillC) : Boolean
    - **FPRectBorder** (aRect) : Boolean
      - (X, Y, W, H) : Boolean
    - **FPRectFilled** (aRect) : Boolean
      - (X, Y, W, H) : Boolean
    - **FPRectFillOnly** (aRect) : Boolean
      - (X, Y, W, H) : Boolean
    - **SDLRects**[Border|Filled][Unsafe] (RectArr, idxFirst, Count) : Boolean
    - **Rects**[Border|Filled][Unsafe] (RectArr, idxFirst, Count) : Boolean
  - Frames (Axis Aligned):
    - **Frame** (Rect, BWidth, BorderC, FillC) : Boolean
      - (X, Y, W, H, BWidth, BorderC, FillC) : Boolean
    - **Frame**[Border|Filled|FillOnly] (Rect, BWidth) : Boolean
      - (X, Y, W, H, BWidth) : Boolean
    - **Frame/FPFrame**[Border|Filled|FillOnly]
      (Rect, BWidthW, BWidthH) : Boolean
      - (X, Y, W, H, BWidthW, BWidthH) : Boolean
      - (Rect, BWidthL, BWidthT, BWidthR, BWidthB) : Boolean
      - (X, Y, W, H, BWidthL, BWidthT, BWidthR, BWidthB) : Boolean
    - **FPFrame** (Rect, BWidth/BWidthW/H/LTRB, BorderC, FillC) : Boolean
      - (X, Y, W, H, BWidth/BWidthW/H/LTRB, BorderC, FillC) : Boolean
   - Line/rect/frame semantics:
     - `SDLLine`: direct SDL line; axis-aligned segments are drawn as 1 px
       filled rects to avoid overlapping points.
     - `Line`: applies a -0.5 offset and delegates to `SDLLine`.
     - `FPLine`: Zingl/Bresenham variant with float error terms; rounds
       `X1,Y1,X2,Y2` at entry with `RoundCFloat`; no subpixel adaptation
       (intentional, for polygon consistency); axis-aligned segments as
       filled rects; rejects lengths above `MaxRasterIterations`; skips
       segments outside `GetRenderBounds`; `SkipFirst` omits the first point.
     - `*Unsafe`: skip most range validation; in RELEASE builds they capture
       exceptions and return False (in DEBUG they propagate).
     - `SDLLines`: direct SDL polyline; `Lines` applies the -0.5 offset.
     - `FPLines`: draws with `FPLine` and does not draw shared vertices twice.
     - `FPPoint`/`FPPoints`: aliases of the SDL calls; expect pre-rounded
       coordinates.
     - `FPPointMirror*`: use `FPRectFilled`, `FPPoints` or `SDLLine` depending
       on the degenerate case; they do not round automatically.
     - `FPRect*`: call the SDL rect methods directly (no rounding);
       `FPRectFillOnly` insets by 1 px and returns True when there is no
       inner area.
     - `RectBorder`: centered 1 px border (`X/Y-0.5`, `W/H+1`);
       `RectFilled` is the direct fill area; `RectFillOnly` insets by `0.5`
       and subtracts 1 from each side.
     - `Frame*`: `BWidthW/BWidthH` set horizontal/vertical borders;
       `BWidthL/BWidthT/BWidthR/BWidthB` set each side. Bands are exactly
       `BWidth` wide, including the two 1px rectangle borders, so
       `BWidth=0` draws nothing. Four bands do not overlap: top owns
       upper-left, right upper-right, bottom lower-right, left lower-left.
       `FrameBorder` calls `FrameFilled` when any side is `<2` (avoiding
       overlapping 1px borders); otherwise it draws the outer rect and an
       inner rect inset by `BWidth-1`. `FrameFillOnly` shrinks 1px and
       subtracts 2 from each side, so sides `<=2` draw nothing. Negative
       widths are passed to SDL in `FrameFilled`/`FrameBorder`.
     - `FPFrame*`: delegate to `Frame*` without rounding; they expect
       pre-rounded inputs. No finite checks, clamping or negative correction.
  - Quadrilaterals:
    - **QuadUnsafe** (PointArr, idxFirst, BorderC, FillC) : Boolean
    - **Quad** (PointArr, idxFirst, BorderC, FillC) : Boolean
      - (PointArr, BorderC, FillC) : Boolean
      - (P1, P2, P3, P4, BorderC, FillC) : Boolean
      - (X1, Y1, X2, Y2, X3, Y3, X4, Y4, BorderC, FillC) : Boolean
    - **Quad**[Border|Filled|FillOnly]Unsafe (PointArr, idxFirst) : Boolean
    - **Quad**[Border|Filled|FillOnly] (PointArr, idxFirst) : Boolean
      - (P1, P2, P3, P4) : Boolean
      - (X1, Y1, X2, Y2, X3, Y3, X4, Y4) : Boolean
  - Polygons:
    - **PolygonUnsafe** (PointArr, idxFirst, Count, BorderC, FillC) : Boolean
    - **Polygon** (PointArr, idxFirst, Count, BorderC, FillC)  : Boolean
      - (PointArr, BorderC, FillC) : Boolean
    - [T]**PolygonBorder**[Unsafe] (PointArr, idxFirst, Count) : Boolean
    - **Polygon**[Filled|FillOnly][Unsafe] (PointArr, idxFirst, Count) : Boolean
  - Regular polygons (**CC** = Circ. Circle / **SS** = Side Length)
    - **RegPolyCCVertices** (_PointArr_, X, Y, R, NSides, Angle) : Boolean
    - **RegPolyCC** (X, Y, R, NSides, BorderC, FillC, Angle) : Boolean
    - [T]**RegPolyCC**[Border|Filled] (X, Y, R, NSides, Angle) : Boolean
    - **RegPolyCCFillOnly** (X, Y, R, NSides, Angle) : Boolean
    - **RegPolySSVertices** (_PointArr_, X, Y, SideSize, NSides, Angle) : Boolean
    - **RegPolySS** (X, Y, SideSize, NSides, BorderC, FillC, Angle) : Boolean
    - [T]**RegPolySS**[Border|Filled] (X, Y, SideSize,NSides, Angle) : Boolean
    - **RegPolySSFillOnly** (X, Y, SideSize, NSides, Angle) : Boolean
  - Circles / Circunferences:
    - **Circle** (X, Y, R, BorderC, FillC) : Boolean
    - **Circle**[Border|Filled|FillOnly] (X, Y, R) : Boolean
    - **FPCircle** (X, Y, R, BorderC, FillC) : Boolean
    - **FPCircle**[Border|Filled|FillOnly] (X, Y, R) : Boolean
    - **CircleVertices** (_PArr_, X, Y, R, **var** OctPoints)
      - (_PArr_, X, Y, R)
    - **Circle**[Border|Filled] (X, Y, R, OctPoints) : Boolean
  - Ellipses:
    - **Ellipse** (X, Y, RX, RY, BorderC, FillC) : Boolean
    - **Ellipse**[Border|Filled|FillOnly] (X, Y, RX, RY) : Boolean
    - **EllipseVertices** (_PArr_, X, Y, RX, RY, **var** QuadPoints)
      - (_PArr_, X, Y, RX, RY)
    - **Ellipse**[Border|Filled] (X, Y, RX, RY, QuadPoints) : Boolean
    - **FPEllipse** (X, Y, RX, RY, BorderC, FillC) : Boolean
    - **FPEllipse**[Border|Filled|FillOnly] (X, Y, RX, RY) : Boolean
    - **EllipseInRect** (aRect, BorderC, FillC) : Boolean
      - (X, Y, W, H, BorderC, FillC) : Boolean
    - **EllipseInRect**[Border|Filled|FillOnly] (aRect) : Boolean
      - (X, Y, W, H) : Boolean
    - **FPEllipseInRect** (aRect, BorderC, FillC) : Boolean
      - (X, Y, W, H, BorderC, FillC) : Boolean
    - **FPEllipseInRect**[Border|Filled|FillOnly] (aRect) : Boolean
      - (X, Y, W, H) : Boolean
  - Rings (frame between two concentric circles/ellipses):
    - **RingC** (X, Y, R, Thickness, BorderC, FillC, OctPoints) : Boolean
    - **RingC**[Border|Filled|FillOnly] (X, Y, R, Thickness, OctPoints) : Boolean
    - **RingE** (X, Y, RX, RY, ThicknessX, ThicknessY, BorderC, FillC,
      QuadPoints) : Boolean
    - **RingE**[Border|Filled|FillOnly] (X, Y, RX, RY, ThicknessX, ThicknessY,
      QuadPoints) : Boolean
    - Ring semantics:
      - The band is between the outer outline and the concentric inner one
        (`R - Thickness`, or `RX - ThicknessX`/`RY - ThicknessY`). Radii and
        thicknesses are used as absolute values.
      - If the inner outline is empty (`Thickness >= R` or an inner radius
        `<= 0`) the whole circle/ellipse is filled and only the outer border is
        drawn.
      - `Filled` uses a triangle strip between both outlines (no overdraw);
        `FillOnly` insets the outer outline and outsets the inner one by 0.5 px
        for a centered 1 px border. Equal border/fill colors draw only
        `Filled`; non-transparent fill is drawn before the border.
      - `OctPoints`/`QuadPoints` follow the circle/ellipse density rules; the
        outer density is reused for the inner outline so points match.
  - Arcs:
    - **ArcC** (X, Y, R, StartAngle, EndAngle, CounterClockwise, Thickness,
      OctPoints) : Boolean
    - **ArcE** (X, Y, RX, RY, StartAngle, EndAngle, CounterClockwise,
      Thickness, QuadPoints) : Boolean
    - **ArcCVertices** (_PArr_, X, Y, R, StartAngle, EndAngle,
      CounterClockwise, OctPoints)
    - **ArcEVertices** (_PArr_, X, Y, RX, RY, StartAngle, EndAngle,
      CounterClockwise, QuadPoints)
    - Arc semantics:
      - Angles are in radians, `0` points to +X and positive angles go
        counter-clockwise on screen (same convention as
        `CircleVertices`/`EllipseVertices`). `CounterClockwise` defaults to
        `True`; equal angles draw nothing and any non-zero multiple of `2*Pi`
        sweeps a full turn.
      - `Thickness` (default `1`) is centered on the curve, with uniform
        normal width even on ellipses and flat ends; `<= 0`, non-positive
        radii or an empty sweep draw nothing. Radii are used as absolute
        values; radii above `MaxRasterIterations` fail unless the arc is
        completely outside `GetRenderBounds`.
      - `ArcC`/`ArcE` draw a triangle-strip band using geometry (follows
        Logical Presentation). `OctPoints`/`QuadPoints` use the same density
        rules as circles/ellipses (`< 0` picks the automatic density) and the
        segment count scales with the sweep with a minimum of one segment.
      - `ArcCVertices`/`ArcEVertices` return the centerline polyline including
        both endpoints (empty on degenerate input), used as the geometry base
        for `Segment*`/`Sector*`.
    - **FPArcC** (X, Y, R, StartAngle, EndAngle, CounterClockwise) : Boolean
    - **FPArcE** (X, Y, RX, RY, StartAngle, EndAngle, CounterClockwise)
      : Boolean
    - FP arc semantics:
      - 1 px arc with the same pixels as `FPCircleBorder`/`FPEllipseBorder`
        inside the sweep (Jesko / Zingl respectively), without rounding
        coordinates and without `Thickness`.
      - Radii below `1` or a zero sweep draw nothing; a full turn delegates
        to the border.
  - Segments (circular/elliptical segment: arc closed by its chord):
    - **SegmentC** (X, Y, R, StartAngle, EndAngle, BorderC, FillC,
      CounterClockwise, OctPoints) : Boolean
    - **SegmentE** (X, Y, RX, RY, StartAngle, EndAngle, BorderC, FillC,
      CounterClockwise, QuadPoints) : Boolean
    - **SegmentC**[Border|Filled|FillOnly] (X, Y, R, StartAngle, EndAngle,
      CounterClockwise, OctPoints) : Boolean
    - **SegmentE**[Border|Filled|FillOnly] (X, Y, RX, RY, StartAngle, EndAngle,
      CounterClockwise, QuadPoints) : Boolean
    - **SegmentCVertices** (_PArr_, X, Y, R, StartAngle, EndAngle,
      CounterClockwise, OctPoints)
    - **SegmentEVertices** (_PArr_, X, Y, RX, RY, StartAngle, EndAngle,
      CounterClockwise, QuadPoints)
    - Segment semantics:
      - Same angle, direction, radius normalization and sampling rules as
        `ArcC`/`ArcE`; degenerate sweeps or radii draw nothing and return an
        empty vertex array.
      - `*Vertices` return the arc points without repeating the first one (the
        chord is implicit when passed to `Polygon*`); an exact full turn omits
        the duplicated endpoint.
      - `Border` uses `PolygonBorder`, `Filled` uses `PolygonFilled` and
        `FillOnly` fills with a triangle fan from the chord midpoint
        (`ArcFanFilled`). A full turn delegates to `Circle*`/`Ellipse*`.
        Equal border/fill colors draw only `Filled`; non-transparent fill is
        drawn before the border. No `FP*` variants yet.
  - Sectors (circular/elliptical sector: arc plus both radii to the center):
    - **SectorC** (X, Y, R, StartAngle, EndAngle, BorderC, FillC,
      CounterClockwise, OctPoints) : Boolean
    - **SectorE** (X, Y, RX, RY, StartAngle, EndAngle, BorderC, FillC,
      CounterClockwise, QuadPoints) : Boolean
    - **SectorC**[Border|Filled|FillOnly] (X, Y, R, StartAngle, EndAngle,
      CounterClockwise, OctPoints) : Boolean
    - **SectorE**[Border|Filled|FillOnly] (X, Y, RX, RY, StartAngle, EndAngle,
      CounterClockwise, QuadPoints) : Boolean
    - **SectorCVertices** (_PArr_, X, Y, R, StartAngle, EndAngle,
      CounterClockwise, OctPoints)
    - **SectorEVertices** (_PArr_, X, Y, RX, RY, StartAngle, EndAngle,
      CounterClockwise, QuadPoints)
    - Sector semantics:
      - Same angle, direction, radius normalization, sampling and degenerate
        rules as `Segment*`. `*Vertices` return the center followed by the arc
        points (full turns omit the duplicated endpoint).
      - `Border` uses `PolygonBorder` (arc and both radii); `Filled` and
        `FillOnly` use a triangle fan from the center (`ArcFanFilled`).
        A full turn delegates to `Circle*`/`Ellipse*`. Equal border/fill
        colors draw only `Filled`; non-transparent fill is drawn before the
        border. No `FP*` variants yet.
   - FP ellipse limits and semantics:
     - Rejects radii above `MaxRasterIterations`; degenerate radii
       (`Floor(RX) < 1` or `Floor(RY) < 1`) draw a filled rectangle covering
       the bounding box for `Border`/`Filled`, while `FillOnly` draws nothing.
     - Parameters are expected pre-rounded: the fractional part of the radii
       is used as subpixel offset (partial Logical Presentation support).
     - `FPEllipseInRect*` normalizes negative `W`/`H`, converts them to
       center/radii and calls `FPEllipse*`; it does not round.
  - Rounded Rect:
    - **RndRectC** (aRect, R, BorderC, FillC) : Boolean
      - (X, Y, W, H, R, BorderC, FillC) : Boolean
    - **RndRectC**[Border|Filled|FillOnly] (aRect, R) : Boolean
      - (X, Y, W, H, R) : Boolean
    - **RndRectE** (aRect, RX, RY, BorderC, FillC) : Boolean
      - (X, Y, W, H, RX, RY, BorderC, FillC) : Boolean
    - **RndRectE**[Border|Filled|FillOnly] (aRect, RX, RY) : Boolean
      - (X, Y, W, H, RX, RY) : Boolean
    - **FPRndRectC** (aRect, R, BorderC, FillC) : Boolean
      - (X, Y, W, H, R, BorderC, FillC) : Boolean
    - **FPRndRectC**[Border|Filled|FillOnly] (aRect, R) : Boolean
      - (X, Y, W, H, R) : Boolean
    - **FPRndRectE** (aRect, RX, RY, BorderC, FillC) : Boolean
      - (X, Y, W, H, RX, RY, BorderC, FillC) : Boolean
    - **FPRndRectE**[Border|Filled|FillOnly] (aRect, RX, RY) : Boolean
      - (X, Y, W, H, RX, RY) : Boolean
  - Debug Text - Fallback Font
    - **DebugText** (X, Y, aStr: String) : Boolean
    - **DebugTextF** (X, Y, aFmtStr, ArgArr) : Boolean

## Classes/ucCHXSDL3Window.pas

### cCHXSDL3Window

- Properties and Fields:
  - **Renderer** : cCHXSDL3Renderer
  - **PSDLWindow** : PSDL_Window
  - **PSDLRenderer** : PSDL_Renderer
  - **Title** : String
  - **Width**, **Height** : CInt {R}
  - **WindowWidth**, **WindowHeight** : CInt {R}
  - **WindowID** : CUInt32 {R}
  - **FullScreen** : Boolean
  - **Shown** : Boolean {R}
  - **Maximized**, **Minimized** : Boolean {R}
  - **MouseFocus**, **KeyboardFocus** : Boolean {R}
- Methods:
  - **Focus**
  - **HandleEvent**(aEvent,  _Handled_)
  - Render size stack
    - **SetRenderSize** (aWidth, aHeight, Mode)
    - **PushRenderSize** (aWidth, aHeight, Mode)
    - **PopRenderSize** (PopCount)

## Classes/ucCHXSDL3Surface.pas

### cCHXSDL3Surface

- RAII wrapper over `PSDL_Surface`; owns and frees the surface by default.
  Constructors never raise: failures are logged with `SDL_LogWarn` and leave
  an unloaded object (`IsLoaded = False`). Methods on an unloaded object fail
  safely.
- Properties and Fields:
  - **SDLSurface** : PSDL_Surface {R}
  - **IsLoaded** : Boolean {R}
  - **Width**, **Height**, **Pitch** : CInt {R}
  - **Format** : TSDL_PixelFormat {R}
  - **SurfaceFlags** : TSDL_SurfaceFlags {R}
  - **Pixels** : Pointer {R}
- Constructors:
  - **Create** (AWidth, AHeight, AFormat = SDL_PIXELFORMAT_RGBA32)
  - **CreateFromFile** (AFileName)
  - **CreateFromSDL** (ASurface, AOwnsSurface = True)
  - **CreateFromPixels** (AWidth, AHeight, AFormat, APixels, APitch)
- Methods:
  - Lifecycle:
    - **Release**
  - Pixels:
    - **Lock** : Boolean
    - **Unlock**
    - **MustLock** : Boolean
    - **MapRGB** (R, G, B) : CUInt32
      - (AColor) : CUInt32
    - **MapRGBA** (R, G, B, A) : CUInt32
      - (AColor) : CUInt32
    - **ReadPixel** (X, Y, _R_, _G_, _B_, _A_) : Boolean
      - (X, Y, _AColor_) : Boolean
    - **WritePixel** (X, Y, R, G, B, A) : Boolean
      - (X, Y, AColor) : Boolean
  - Surface state:
    - **SetColorMod** (R, G, B) : Boolean
      - (AColor) : Boolean
    - **GetColorMod** (_R_, _G_, _B_) : Boolean
      - (_AColor_) : Boolean
    - **SetAlphaMod** (AAlpha) : Boolean
    - **GetAlphaMod** (_AAlpha_) : Boolean
    - **SetBlendMode** (AMode) : Boolean
    - **GetBlendMode** (_AMode_) : Boolean
    - **SetColorKey** (AColor, AEnabled = True) : Boolean
      - (AKey, AEnabled = True) : Boolean
    - **GetColorKey** (_AKey_) : Boolean
    - **HasColorKey** : Boolean
    - **SetClipRect** (ARect) : Boolean
      - (ARect: PSDL_Rect) : Boolean — `nil` disables clipping
    - **GetClipRect** (_ARect_) : Boolean
    - **SetRLE** (AEnabled) : Boolean
    - **HasRLE** : Boolean
    - **PremultiplyAlpha** (ALinear = False) : Boolean
  - Drawing, copying and saving:
    - **Clear** (AColor) : Boolean — float RGBA `TSDL_FColor`
    - **Fill** (AColor) : Boolean — `TSDL_Color`
    - **FillRect** (ARect, AColor) : Boolean
    - **BlitTo** (ADest, ASrcRect = nil, ADstRect = nil) : Boolean
    - **BlitScaledTo** (ADest, ASrcRect = nil, ADstRect = nil,
      AMode = SDL_SCALEMODE_NEAREST) : Boolean
    - **SaveBMP** (AFileName) : Boolean
    - **Duplicate** : cCHXSDL3Surface
    - **Convert** (AFormat) : cCHXSDL3Surface
    - **Scale** (AWidth, AHeight, AMode = SDL_SCALEMODE_NEAREST) :
      cCHXSDL3Surface
    - **Rotate** (AAngle) : cCHXSDL3Surface
    - **Flip** (AFlip) : Boolean
- Notes:
  - `CreateFromSDL` with `AOwnsSurface = False` wraps an external surface
    without taking ownership; the caller keeps it alive and frees it.
  - `CreateFromPixels` does not copy pixel data or free the caller's buffer;
    `APitch` is the byte stride between rows. `Lock`/`Unlock` are required
    when `MustLock` is True.
  - `Create`, `CreateFromPixels` and `Scale` reject non-positive dimensions
    with a warning and an unloaded object.
  - `Duplicate`, `Convert`, `Scale` and `Rotate` always return a new wrapper,
    unloaded on failure (never `nil`). `Flip` mutates in place; `Rotate`
    returns a copy.
  - `CreateFromFile` loads BMP and PNG via `SDL_LoadSurface` (SDL 3.4+).

## Classes/ucCHXSDL3Texture.pas

### TCHXSDL3StretchMode

- `tsmStretchBoth`: stretch to the destination box.
- `tsmKeepRatio`: largest uniform scale that fits inside the box.
- `tsmKeepRatioMax`: largest uniform scale that covers the box.
- `tsmStretchWidth` / `tsmStretchHeight`: stretch one dimension and keep the
  other at its source size.
- `tsmStretchWidthKR` / `tsmStretchHeightKR`: stretch one dimension and scale
  the other proportionally.

### TCHXSDL3HAlign / TCHXSDL3VAlign

- `TCHXSDL3HAlign`: `haLeft`, `haCenter`, `haRight`.
- `TCHXSDL3VAlign`: `vaTop`, `vaMiddle`, `vaBottom`.

### cCHXSDL3Texture

- RAII wrapper over `PSDL_Texture`, normally an `SDL_TEXTUREACCESS_TARGET`
  texture with format `RGBA32`. Constructors and loaders never raise: failures
  are logged with `SDL_LogWarn` and leave an unloaded safe object
  (`IsLoaded = False`). Methods on an unloaded object fail safely.
- Properties and Fields:
  - **Texture**, **SDLTexture** : PSDL_Texture {R}
  - **Renderer** : cCHXSDL3Renderer {R}
  - **SDLRenderer** : PSDL_Renderer {R}
  - **IsLoaded**, **IsTarget** : Boolean {R}
  - **Width**, **Height** : CInt {R}
  - **Format** : TSDL_PixelFormat {R}
  - **Access** : TSDL_TextureAccess {R}
  - **TexRect** : TSDL_FRect {R}
  - **Offset** : TSDL_FPoint {R}
  - **HAlign** : TCHXSDL3HAlign
  - **VAlign** : TCHXSDL3VAlign
  - **ScaleMode** : TSDL_ScaleMode
- Constructors:
  - **Create** (ARender)
  - **Create** (ARender, AWidth, AHeight, AFormat = SDL_PIXELFORMAT_RGBA32,
    AHAlign = haLeft, AVAlign = vaTop)
  - **CreateFromSDL** (ARender, ATexture, AOwnsTexture = True,
    AConvertToTarget = True, AHAlign = haLeft, AVAlign = vaTop)
  - **CreateFromSurface** (ARender, ASurface, AOwnsSurface = False,
    AHAlign = haLeft, AVAlign = vaTop)
    - (ARender, ASurface: cCHXSDL3Surface, AHAlign, AVAlign)
  - **CreateFromFile** (ARender, AFileName, AHAlign = haLeft,
    AVAlign = vaTop)
- Methods:
  - Lifecycle:
    - **Release**
    - **LoadFromSDL** (ATexture, AOwnsTexture = True,
      AConvertToTarget = True, AHAlign, AVAlign) : Boolean
    - **LoadFromSurface** (ASurface, AOwnsSurface = False, AHAlign,
      AVAlign) : Boolean
      - (ASurface: cCHXSDL3Surface, AHAlign, AVAlign) : Boolean
    - **LoadFromFile** (AFileName, AHAlign, AVAlign) : Boolean
  - Anchor:
    - **SetOffset** (X, Y)
      - (APoint)
  - Texture state:
    - **SetColorMod** (R, G, B) : Boolean
      - (AColor) : Boolean
    - **SetColorModFloat** (R, G, B) : Boolean
      - (AColor) : Boolean
    - **GetColorMod** (_R_, _G_, _B_) : Boolean
      - (_AColor_) : Boolean
    - **GetColorModFloat** (_R_, _G_, _B_) : Boolean
      - (_AColor_) : Boolean
    - **SetAlphaMod** (AAlpha) : Boolean
    - **SetAlphaModFloat** (AAlpha) : Boolean
    - **GetAlphaMod** (_AAlpha_) : Boolean
    - **GetAlphaModFloat** (_AAlpha_) : Boolean
    - **SetBlendMode** (AMode) : Boolean
    - **GetBlendMode** (_AMode_) : Boolean
    - **SetScaleMode** (AMode) : Boolean
    - **GetScaleMode** (_AMode_) : Boolean
  - Render target:
    - **SetAsRenderTarget** : Boolean — pushes the previous target.
    - **RestoreRenderTarget** : Boolean — pops the target pushed by the
      matching call.
    - **Clear** (AColor) : Boolean — float RGBA `TSDL_FColor`.
  - Geometry and drawing:
    - **TargetRect** (ASrc, ADst, AStretchMode = tsmStretchBoth,
      AHAlign = haCenter, AVAlign = vaMiddle, AOffsetVal = 0) : TSDL_FRect
    - **Draw** (X, Y) : Boolean
    - **Draw** (X, Y, W, H, AStretchMode, AHAlign, AVAlign, AOffsetVal) :
      Boolean
    - **DrawRect** (ASrcRect, X, Y) : Boolean
    - **DrawRect** (ASrcRect, X, Y, W, H, AStretchMode, AHAlign, AVAlign,
      AOffsetVal) : Boolean
    - **DrawEx** (X, Y, AAngle = 0, ARotCenter = True,
      AFlip = SDL_FLIP_NONE) : Boolean
    - **DrawEx** (X, Y, W, H, AAngle, ARotCenter, AFlip, AStretchMode,
      AHAlign, AVAlign, AOffsetVal) : Boolean
    - **DrawPartEx** (ASrcRect, X, Y, AAngle = 0, ARotCenter = True,
      AFlip = SDL_FLIP_NONE) : Boolean
    - **DrawPartEx** (ASrcRect, X, Y, W, H, AAngle, ARotCenter, AFlip,
      AStretchMode, AHAlign, AVAlign, AOffsetVal) : Boolean
    - **DrawTiled** (X, Y, W, H, AScale = 1) : Boolean
    - **DrawTiled** (ASrcRect, X, Y, W, H, AScale = 1) : Boolean
  - Slow pixel access:
    - **ReadSurface** : cCHXSDL3Surface — target textures only.
    - **UpdateFromSurface** (ASurface) : Boolean
      - (ASurface: cCHXSDL3Surface) : Boolean
    - **UpdatePixels** (APixels, APitch) : Boolean — buffer in texture format.
  - Offline in-place transformations (preparation, not per frame):
    - **Flip** (AFlip) : Boolean
    - **FlipH**, **FlipV**, **Rotate90**, **Rotate180**, **Rotate270** :
      Boolean
    - **Rotate** (AAngle, ADoCrop = True, AThreshold = 0) : Boolean
    - **Scale** (AFactor) : Boolean
      - (AFactorX, AFactorY) : Boolean
    - **Resize** (AWidth, AHeight) : Boolean
    - **Cut** (X, Y, W, H) : Boolean
      - (ARect: TSDL_Rect) : Boolean
    - **Crop** (AThreshold = 0) : Boolean
- Notes:
  - `CreateFromSDL` with `AConvertToTarget = True` copies into a new internal
    `RGBA32` target texture and keeps the source visual state out of the new
    wrapper. With `AConvertToTarget = False` it wraps the texture directly, so
    `IsTarget` reflects its real access mode and target-only methods
    (`SetAsRenderTarget`, `Clear`, `ReadSurface` and transformations) fail
    safely when it is not a target.
  - With `AOwnsTexture = True` the wrapper destroys the source texture,
    whether converted or wrapped; with `AOwnsSurface = True` it destroys the
    surface after creation. `CreateFromSurface` never retains the surface.
  - `HAlign`/`VAlign` define the anchor used by simple draw methods and are
    reflected in `Offset`. `SetOffset` sets a custom anchor until an alignment
    property is changed again. For point overloads `(X, Y)` is the anchor
    position; for box overloads `(X, Y)` is the box corner and alignment
    places the result inside.
  - `LoadFrom*` methods return `False` and leave the object unloaded when the
    source is nil/empty or loading fails. Constructors also leave an unloaded
    object without raising.
  - `CreateFromFile` loads BMP and PNG via `SDL_LoadSurface` (SDL 3.4+).
  - Internal target switches, `Clear`, pixel reads/updates and transformations
    save and restore renderer target, color, blend mode, scale, logical
    presentation, viewport and clip rect. `Release` restores the previous
    renderer target if the texture was active.
  - The in-place transformations allocate a new target texture and destroy the
    old one; they leave the original texture untouched on failure. Use them to
    prepare assets, not every frame. `Rotate` renders centered on a square
    canvas with the texture diagonal as side and optionally crops transparent
    borders before and after. `UpdateFromSurface` converts to the texture
    format and scales with nearest sampling if sizes differ.

## Units/uCHXSDL3TypeHelpers.pas

### Constants

- **kSigmaCFloat**, **kInv255**

### Auxiliar functions

- **RoundCFloat** (Value) : CFloat
- **RoundRect** (aRect) : TSDL_FRect

### TCHXSDLFSegment

- Fields:
  - **P1**, **P2** : TSDL_FPoint
- Methods:
  - **Init** (aP1, aP2)
    - (X1, Y1, X2, Y2)

### TCHXSDLSegment

- Fields:
  - **P1**, **P2** : TSDL_Point
- Methods:
  - **Init** (aP1, aP2)
    - (X1, Y1, X2, Y2)

### Dynamic Array types

- **TSDLColorDynArray** = Array of TSDL_Color
- **TSDLFColorDynArray** = Array of TSDL_FColor
- **TSDLFPointDynArray** = Array of TSDL_FPoint
- **TSDLPointDynArray** = Array of TSDL_Point
- **TSDLFRectDynArray** = Array of TSDL_FRect
- **TSDLRectDynArray** = Array of TSDL_Rect
- **TSDLVertexDynArray** = Array of TSDL_Vertex
- **TSDLFSegmentDynArray** = Array of TCHXSDLFSegment
- **TSDLSegmentDynArray** = Array of TCHXSDLSegment

### Specialized list types

Wrappers over `Generics.Collections.TList<T>`; their `IndexOf`/`LastIndexOf`
use the unit equality operators (also used by `Contains`, `Remove` and
`Extract`).

- **cSDLColorGenList** = `TList<TSDL_Color>`; **cSDLColorList**
- **cSDLFColorGenList** = `TList<TSDL_FColor>`; **cSDLFColorList**
- **cSDLFPointGenList** = `TList<TSDL_FPoint>`; **cSDLFPointList**
  - **Rotate** (aAngle) : rotates all points with a single `SinCos`
  - **Translate** (dX, dY) : batch move (`Move` is inherited from `TList`)
  - **Scale** (sX, sY)
  - **Normalize**
- **cSDLPointGenList** = `TList<TSDL_Point>`; **cSDLPointList**
- **cSDLFRectGenList** = `TList<TSDL_FRect>`; **cSDLFRectList**
- **cSDLRectGenList** = `TList<TSDL_Rect>`; **cSDLRectList**
- **cSDLVertexGenList** = `TList<TSDL_Vertex>`; **cSDLVertexList**

### TSDL_FColor helper (TSDLFColorH)

- **Init** (R, G, B, A)
  - (Grey, aA)
- **InitByte** (R255, G255, B255, A255)
  - (Grey255, A255)
- **InitFastHUE** (Hue, Alpha)
- **InitFastHUEByte** (Hue255, Alpha255)
- **IsEqual** (Color)
- **ToString** (Delim)
- **ToStringFmt** (aFmtStr)
- **FromString** (String, Delim)

### TSDL_Color helper (TSDLColorH)

- **Init** (R255, G255, B255, A255)
  - (Grey255, A255)
- **InitFastHUE** (Hue255, Alpha255)
- **IsEqual** (Color)
- **ToString** (Delim)
- **ToStringFmt** (aFmtStr)
- **FromString** (String, Delim)

### TSDL_FPoint helper (TSDLFPointH)

- Initialization
  - **Init** (aX, aY)
  - **InitPolar** (aMag, aAngle)
  - **InitRandom** (MinX, MaxX, MinY, MaxY)
  - **InitRandomPolar** (aMag)
- Polar data
  - **GetAngle** : CFloat
  - **SetAngle** (aAngle)
  - **GetSqrMag** : CFloat
  - **GetMagnitude** : CFloat
  - **SetMagnitude** (aMag)
- Comparisons
  - **IsZero** (aEpsilon) : Boolean
  - **IsEqual** (P, aEpsilon) : Boolean
  - **IsOpposite** (P, aEpsilon) : Boolean
  - **IsParallel** (P, aEpsilon) : Boolean
  - **IsCoaligned** (P, aEpsilon) : Boolean
  - **IsAntiParallel** (P, aEpsilon) : Boolean
  - **IsPerpendicular** (P, aEpsilon) : Boolean
- Self operations
  - **Negate**
  - **Add** (P)
  - **Subtract** (P)
  - **Multiply** (aScale)
  - **CompScale** (P)
  - **Divide** (aScale)
  - **DivInv** (aScale)
- Common operations (Point or Vector)
  - **Normalize**
  - **GetNormalized** : TSDL_FPoint
  - **Move** (dX, dY)
  - **Scale** (sX, sY)
  - **Rotate** (aAngle)
  - **ScalProd** (P) : CFloat
  - **VectProd** (P) : CFloat
  - **SqrDistance** (P) : CFloat
  - **Distance** (P) : CFloat
  - **InDistance** (P, aDistance, IncEqual) : Boolean;
  - **MidPoint** (P) : TSDL_FPoint
  - **Reflect** (aNormal) : TSDL_FPoint
  - **Refract** (aNormal, RefIdx) : TSDL_FPoint;
- Conversion to integer coords and remainder.
  - **Ceil** : TSDL_Point
  - **CeilF** : TSDL_FPoint
  - **Truncate** : TSDL_Point
  - **TruncateF** : TSDL_FPoint
  - **Floor** : TSDL_Point
  - **FloorF** : TSDL_FPoint
  - **Round** : TSDL_Point
  - **RoundF** : TSDL_FPoint
  - **FracCeil** : TSDL_FPoint
  - **FracTrunc** : TSDL_FPoint
  - **FracFloor** : TSDL_FPoint
- String
  - **ToString** (Delim)
  - **ToStringFmt** (aFmtStr)
  - **FromString** (String, Delim)

### TSDL_Point helper (TSDLPointH)

- Inicialization:
  - **Init** (aX, aY)
  - **InitRandom** (MinX, MaxX, MinY, MaxY)
- Polar data:
  - **GetAngle** : CFloat
  - **GetSqrMag** : CFloat
  - **GetMagnitude** : CFloat
- Comparisons:
  - **IsZero** : Boolean
  - **IsEqual** (P) : Boolean
  - **IsOpposite** (P) : Boolean
  - **IsParallel** (P) : Boolean
  - **IsCoaligned** (P) : Boolean
  - **IsAntiParallel** (P) : Boolean
  - **IsPerpendicular** (P) : Boolean
- Self operations:
  - **Negate**
  - **Add** (P)
  - **Subtract** (P)
  - **Multiply** (aScale)
  - **CompScale** (P)
  - **Divide** (aScale)
  - **DivInv** (aScale)
  - **Modulo** (aScale)
  - **ModInv** (aScale)
- Common operations (Point or Vector):
  - **Move** (dX, dY)
  - **Scale** (sX, sY)
  - **ScaleDiv** (sX, sY)
  - **Rotate90** (ClockWise)
  - **ScalProd** (P) : CFloat
  - **VectProd** (P) : CFloat
  - **SqrDistance** (P) : CFloat
  - **Distance** (P) : CFloat
  - **InDistance** (P, aDistance, IncEqual) : Boolean
  - **MidPoint** (P) : TSDL_Point
- Strings:
  - **ToString** (Delim) : String
  - **ToStringFmt** (aFmtStr) : String
  - **FromString** (aString, Delim)

### TSDL_FRect helper (TSDLFRectH)

- **Init** (aX, aY, aW, aH)
- **Normalize**
- **Normalized** : TSDL_FRect
- **Shrink** (aSize)
- **ToString** (Delim) : String
- **ToStringFmt** (aFmtStr) : String
- **FromString** (aString, Delim)

### TSDL_Rect helper (TSDLRectH)

- **Init** (aX, aY, aW, aH)
- **Normalize**
- **Normalized** : TSDL_Rect
- **Shrink** (aSize)
- **ToString** (Delim) : String
- **ToStringFmt** (aFmtStr) : String
- **FromString** (aString, Delim)

### TSDL_Vertex helper (TSDLVertexH)

- **Init** (PosX, PosY, R, G, B, A, PosU, PosV)
  - (Pos, aColor, TexCoord)
  - (Pos, aColor)

### Operators

- **=** : TSDL_Color, TSDL_FColor (both fully transparent colors are equal),
  TSDL_FPoint, TSDL_Point, TSDL_FRect (`SameValue`), TSDL_Rect (exact) and
  TSDL_Vertex
- `+`, `-` (binary and unary), `*`, `/` : TSDL_FPoint
- `+`, `-`, `*`, `div`, `mod` : TSDL_Point
- **:=** : TSDL_Point → TSDL_FPoint, TSDL_Rect → TSDL_FRect,
  TSDL_Color ↔ TSDL_FColor (float → byte clamps to [0..1] and rounds).
  The reverse float → integer conversions are not provided; use
  `Round`/`Truncate`/`Floor`/`Ceil` (or `RoundRect`).
- Integer `div`/`mod` by zero raises the runtime error, as in plain Pascal.
  Float `/` follows IEEE-754 (`Inf`/`NaN`) and is not checked.

### Type creation functions

- **SDLFColor** (R, G, B, A) / (Grey, A)
- **SDLFColorFastHUE** (Hue, Alpha)
- **SDLFColorFastHUEByte** (Hue255, Alpha255)
- **SDLColor** (R255, G255, B255, A255) / (Grey255, A255)
- **SDLColorFastHUE** (Hue255, Alpha255)
- **SDLFPoint** (X, Y)
- **SDLPoint** (X, Y)
- **SDLFRect** (X, Y, W, H)
- **SDLRect** (X, Y, W, H)
- **SDLFSegment** (P1, P2) / (X1, Y1, X2, Y2)


## Abstracts/ucaCHXSDL3Font.pas

### TCHXSDL3TextAlign
- `taLeft, taCenter, taRight`

### caCHXSDL3Font (abstract)
- Fields/props:
  - **Color** : TSDL_FColor — read on every render call.
  - **LineHeight** : Integer {R} — height in pixels of a single-line text box; render calls take `Y` as the top of that box.
  - **Render** : cCHXSDL3Renderer {R} — wrapper used for renderer calls.
  - **Renderer** : PSDL_Renderer {R} — read-only shortcut to `Render.SDLRenderer` (nil if none).
- Methods:
  - **Create** (Renderer: cCHXSDL3Renderer, Color)
  - **MeasureText** (Text) : Integer — single-line UTF-8 width; `0` for empty text or unavailable font.
  - **RenderDynStr** (X, Y, Text) : Integer — draw at `(X, Y)` with current `Color`; returns the full measured width.
  - **RenderDynStrClipped** (X, Y, Text, ClipWidth, Align) : Integer — align the full measured text inside `[X, X + ClipWidth)` and crop only the drawing to that box, preserving the previous renderer clip; returns the full measured width (or `0` when nothing is drawn, including `ClipWidth <= 0`).
- Protected helpers: `ColorToByte`, `GetSDLColor`, `AlignedTextX`, `BeginClipBox`, `EndClipBox`.

## Classes/ucCHXSDL3FontDebug.pas

### cCHXSDL3FontDebug
- Inherits: caCHXSDL3Font
- Uses `FRender.SetDrawColor` + `FRender.DebugText` (`SDL_RenderDebugText`); `LineHeight` = 8. `MeasureText` approx 8*UTF-8 char count.
- Shares the common alignment/clipping contract (preserves and restores the previous renderer clip).
- **Create** (Renderer: cCHXSDL3Renderer, Color)

## Classes/ucCHXSDL3FontBitmap.pas

### caCHXSDL3FontBitmap (base)
- Inherits: caCHXSDL3Font
- Grid bitmap font base (byte-per-glyph mapping). Props: **GlyphW, GlyphH, Columns, FirstChar, AtlasCols, AtlasRows, Texture** {R}.
- Atlas: BMP grid, row-major, `Columns` glyphs per row; glyph index = `byte - FirstChar`, glyph size `GlyphW x GlyphH`. `AtlasCols`/`AtlasRows` are computed with `SDL_GetTextureSize` (0 if unknown) and indices outside the atlas are not drawn directly.
- Missing characters: bytes >= `$80` (UTF-8 lead bytes) and indices outside the atlas draw `'?'` when it is in the atlas, otherwise the first glyph. Width is still advanced.
- Shares the common alignment/clipping contract: centers/right-aligns over the full measured width, crops the drawing to `[X, X + ClipWidth)` and restores the previous renderer clip.
- Texture functions (color/alpha mod, blend mode, size) call SDL directly on purpose; renderer functions go through `cCHXSDL3Renderer`.

### cCHXSDL3FontBitmapGray
- Inherits: caCHXSDL3FontBitmap
- BMP loaded as alpha mask: white = opaque, black = transparent (luminance from RGB → alpha). **Font.Color** applied via texture color/alpha mod; previous mod/blend state is restored after drawing.
- **Create** (Renderer: cCHXSDL3Renderer, Color, BMPFile, GlyphW, GlyphH, Columns, FirstChar)

### cCHXSDL3FontBitmapColor
- Inherits: caCHXSDL3FontBitmap
- Multicolor atlas from BMP. If `AColorKey` provided (`PSDL_Color`, 8-bit components), applied via `SDL_SetSurfaceColorKey`; if nil, no key (keeps surface alpha if any). No tint from `Font.Color`.
- **Create** (Renderer: cCHXSDL3Renderer, Color, BMPFile, GlyphW, GlyphH, Columns, FirstChar, AColorKey: PSDL_Color = nil)

### cCHXSDL3FontBitmap (alias)
- Alias of `cCHXSDL3FontBitmapGray` (compatibility).

## Classes/ucCHXSDL3FontTTF.pas

### cCHXSDL3FontTTF
- Inherits: caCHXSDL3Font
- TrueType/OpenType font via `SDL3_ttf` (`SDL3/units/SDL3_ttf.pas`). Requires `libSDL3_ttf` at runtime (on Windows, `SDL3_ttf.dll` next to the executable); other fonts do not link it.
- Single-line UTF-8 text with variable widths and no text cache. `LineHeight` uses `TTF_GetFontLineSkip`; `MeasureText` uses `TTF_GetStringSize`; rendering uses `TTF_RenderText_Blended` → surface → texture → `RenderTexture`, converts `Color` RGBA with clamp/rounding on every call and frees temporary resources. Shares the common alignment/clipping contract.
- Properties (read-only): **Font** : PTTF_Font (nil if not loaded); **FontFile** : string; **PointSize** : CFloat; **IsLoaded** : Boolean.
- **Create** (Renderer: cCHXSDL3Renderer, Color, FontFile, PointSize) — logs a warning on failure and leaves a safe unloaded object; balances `TTF_Init`/`TTF_Quit` per instance and closes the font before `TTF_Quit` in `Destroy`.

## Classes/ucCHXSDL3Button.pas

### TCHXSDL3ButtonState

- `bsNormal`, `bsHover`, `bsPressed`, `bsDisabled`. `bsDisabled` wins over the
  rest and `bsPressed` wins over `bsHover`.

### TCHXSDL3ButtonStyle / TCHXSDL3ButtonStyles

- Record with **BGColor** and **BorderColor** : TSDL_FColor.
- `TCHXSDL3ButtonStyles` is an array of the record indexed by
  `TCHXSDL3ButtonState`.

### cCHXSDL3Button

- Inherits: caCHXSDL3Component
- Push button with an optional font caption and an optional texture glyph.
  `Font` and `Glyph` are referenced, not owned.
- Properties and Fields:
  - **OnClick** : TComponentCB
  - **Styles** : TCHXSDL3ButtonStyles
  - **Caption** : string
  - **Font** : caCHXSDL3Font
  - **Glyph** : cCHXSDL3Texture
  - **Enabled** : Boolean
  - **State** : TCHXSDL3ButtonState {R}
  - **Padding**, **Gap** : CFloat
  - **CaptionAlign** : TCHXSDL3TextAlign
- Methods:
  - **Create** (AID, X, Y, W, H, AFont = nil, ACaption = '',
    AGlyph = nil)
  - **AutoSize** — fit glyph + measured caption + padding, minimum
    `MinSizeButton` (10).
  - **Draw** (Render) / **HandleEvent** (aEvent, _Handled_, _ExitProg_)
- Notes:
  - Hover is tracked with `SDL_EVENT_MOUSE_MOTION` (half-open rectangle).
    A left mouse down inside focuses and presses; the click fires on mouse up
    inside (releasing outside cancels). Space, Return and keypad Enter press on
    key down (no repeats) and click on key up. Disabled buttons ignore input
    and lose focus.
  - The glyph is drawn on the left, fitted to the content height, and the
    caption is aligned in the remaining width. The font color is restored
    after drawing; disabled captions use half alpha.

## Classes/ucCHXSDL3Label.pas

### cCHXSDL3Label
- Inherits: caCHXSDL3Component
- Fields: **Font** : caCHXSDL3Font; **Caption** : string; **TextAlign** : TCHXSDL3TextAlign
- **Create** (ID, X, Y, W, H, Font=nil, Caption='')

## Classes/ucCHXSDL3TextEdit.pas

### cCHXSDL3TextEdit
- Inherits: caCHXSDL3Component
- Single-line UTF-8 editor with cursor, selection, clipboard and horizontal
  scrolling that keeps the cursor visible.
- Fields: **Font** : caCHXSDL3Font; **Window** : PSDL_Window;
  **SelColor** : TSDL_FColor
- Props:
  - **Text** (read/write)
  - **CursorPos** (read/write, clamped to the text length)
  - **SelectionStart**, **SelectionEnd** : Integer {R}
  - **SelectedText** : string {R}
- Methods:
  - **Create** (ID, X, Y, W, H, Font=nil, Window=nil)
  - **SelectAll**
  - **ClearSelection**
  - UTF-8 class helpers: **UTF8CharCount**, **UTF8ByteIndexOfChar**,
    **UTF8DeleteCharAt**, **UTF8InsertAt**
- Free function **CHXSDL3TextEditIsTextKey** (AKey) : Boolean
- Notes:
  - Focus enables/disables SDL text input. Enter unfocuses and Escape is not
    consumed (the engine keeps it).
  - Editing keys: arrows, Home/End, Backspace/Delete. The text itself comes
    from `SDL_EVENT_TEXT_INPUT`.
  - Selection: mouse click/drag (Shift+click extends), Shift+arrows/Home/End
    and Ctrl+A. Backspace, Delete and text input replace the selection.
  - Clipboard: Ctrl+C, Ctrl+X and Ctrl+V through the SDL clipboard.
  - While focused, printable key events (any modifier, including Shift and
    AltGr), text input and text editing events are marked as handled so they
    do not reach other components or the engine. The engine does not dispatch
    already handled keyboard/text events to the rest of components.
