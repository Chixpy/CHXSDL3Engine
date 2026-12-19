unit ucCHXSDL3Renderer;
(*< Unit of cCHXSDL3Renderer class.

  cCHXSDL3Renderer is an encapsulation of `SDL_Renderer` and expands
  its funcionality.

  This way, instead of using `SDL_[...](PSDL_Renderer, [...])` functions,
  they will become direct methods of the class itself.

  In the context of `cCHXSDL3Engine`, this class is created by
  `cCHXSDL3Window` on its own creation and freed by it.

  ## `SDL_Renderer`:

  SDL3 only provides the following basic functions for drawing:

  @unorderedList( @itemSpacing Compact
    @item(`SDL_Set[/Get]RenderDrawColor[Float]`)
    @item(`SDL_Set[/Get]RenderDrawColor[Float]`)
    @item(`SDL_RenderClear`)
    @item(`SDL_Set[/Get]RenderDrawBlendMode`)
    @item(`SDL_RenderPoint[s]`)
    @item(`SDL_RenderLine[s]`)
    @item(`SDL_RenderRect[s]`)
    @item(`SDL_Render[Fill]Rect[s]`)
    @item(`SDL_RenderGeometry[Raw]`)
  )

  All drawing functions use float parameters `CFloat`, which is
  equivalent to `Single` in _FPC_.

  Internally, SDL3 _[s]_ variants are actually used for drawing. Single point,
  line or rectangle versions only create an `array of TSDL_FPoint` or
  `TSDL_FRect` with one element.

  As side note, SDL2 does the same with the addition of converting integer
  values to float.

  **For colors, SDL3 uses floats** internally too, while SDL2 uses Byte.

  Additionally, there are the `SDL_RenderGeometry[Raw]` functions used
  to draw filled triangles, which are more advanced as they allow gradient and
  textured rendering. They are faster for drawing filled polygons with
  color.

  ## `SDL_gfx`:

  Initially, this unit was intended for SDL2 and `cCHXSDL2Engine` and had
  the purpose of remove the dependency of `SDL_gfx`. This unit was created
  before making anything with SDL3, so the rant will be in `ucCHXSDL2Renderer`
  if this algorithms are ported there. XD

  Anyways, `SDL_gfx`, other units and SDL native functions can be used to draw
  as `PSDL_Renderer` is exposed with `SDLRenderer` property.

  ## cCHXSDL3Renderer:

  The purpose of this class is as follows:

  - Encapsulate `TSDL_Renderer` drawing functions within a dedicated class.
  - Add significant primitive drawing functions.
  - Alternative methods to different kind of drawing:
    - Default methods: Centered-stroke/default primitive behavior (SDL geometry
      or primitive-specific implementation).
    - `SDL[x]` variants : Direct calls to equivalent SDL functions.
    - `FP[x]` methods (_Full Pixel_): Integer rasterization algorithms that
      draw on the whole-pixel grid. Parameters are expected pre-rounded,
      except `FPLine`, which rounds its coordinates at entry.
  - Add some Quality of Life features:
    - Overloaded variants of functions for various parameter types:
      - Point: `P: TSDL_FPoint` ⇔ `X, Y: CFloat`
      - Rectangle: `R: TSDL_FRect` ⇔ `X, Y, W, H: CFloat`
      - Color: `aColor: TSDL_FColor` ⇔ `R, G, B, A: CFloat` ⇔
        `Grey, A: CFloat`
      - Point Array: `PArr: Array of TSDL_FPoint` (`TSDLFPointDynArray`)
      - Rect Array: `RArr: Array of TSDL_FRect` (`TSDLFRectDynArray`)
    - If a primitive method changes current draw color internally,
          it restores previous one.
  - Provide methods to draw primitives:
    - Default: Combined Border and Only Fill with different colors.
    - `[x]Border`: Border/Edges/Perimeter only.
    - `[x]Filled`:Full filled with a color.
    - `[x]FillOnly`:Only fill without border.

  Separately in `uCHXSDL3TypeHelpers`, there are several useful types and
  helpers for SDL data structures.

  ### Drawing families:

  Primitives have two main method names (some also expose `SDL[x]` direct
  variants):

  - Default (`Ellipse`, `Line`, `Circle`, ...):
    - Default name methods are geometry based. SDL draws them with triangles,
      rects or lines, and they are smooth and follow the current Logical
      Presentation.
    - Points, Lines and Borders are drawn with the centered-stroke
      convention (`-0.5` offset).

  - FP (`FPEllipse`, `FPLine`, `FPCircle`, ...):
    - They are _Full Pixel_ rasterizations. The classic integer algorithms
      draw on the whole-pixel grid; some primitives use fractional values as
      subpixel offsets.
    - Use `CFloat` parameters, but coordinates and other parameters are
      expected to be pre-rounded to reduce overhead.
      - `RoundCFloat`: Rounds `CFloat`/`Single` without an intermediate
        `Int64` and autocasting to `CFloat` again. As FPC's `Round`, it
        rounds 0.5 to the nearest even number (0.5 becomes 0);
        `SDL_round` rounds 0.5 away from 0.
      - `RoundRect`: Rounds a TSDL_FRect, rounding its sides' position, not
        its values.

  ### Improvements

  More features can be added:

  - Primitive rotations.
  - Variable edge thickness for shapes.
  - Antialiasing for shapes (which goes hand in hand with thick lines).
  - Rotations and rotation pivot points.
  - Push and Pop relative coordinate systems. So we can transform points
    with Translation, Rotation and Scale...

  ## ToDo:

  - Use `SDL_SetError` and try not to halt execution and catch
    exceptions, except in constructors that will have Exceptions.
  - Support use a texture as a target.

  (C) 2026 Chixpy https://github.com/Chixpy
*)

{$MODE ObjFPC}{$H+}{$INLINE ON}
{$MACRO ON}{$INCLUDEPATH CHXSDL3Renderer}

interface

uses
  SysUtils, CTypes, Math, // FPC RTL
  SDL3, // SDL3
  uCHXSDL3TypeHelpers; // CHXSDL3engine

const
  MaxRegPolySides = 255;
  {< Safety limit for regular polygon vertex/index generation. }

  MaxRasterIterations = 100000;
  {< Safety limit for software rasterization loops. }

  ksErrorFmt = '%s(%s) %s: ';

resourcestring
  rsCHXSDL3RendererNilError = 'cCHXSDL3Renderer.Create: %s is nil.';
  rsArrayEmptyFmt = ksErrorFmt + 'Empty array and Count <> 0';
  rsArrayIndexFmt = ksErrorFmt
    + '(Index(%d) not in [0..%d]) or (Count(%d) < 0)';
  rsArrayRangeFmt = ksErrorFmt + '(Index(%d) + Count(%d)) > Array Length(%d)';
  rsArrayCountDivisorFmt = ksErrorFmt + 'Count(%d) is not a multiple of %d';

type
  TCHXTrianglePoints = array[0..2] of TSDL_FPoint;
  {< Three points forming a triangle. Fixed array to avoid allocations. }

  TCHXQuadFillKind = (qfkConvex, qfkConcave, qfkCrossed, qfkDegenerate);
  {< Classification of a quadrilateral by `QuadFillTriangles`. }

  TFPArcFilter = record
    Enabled : Boolean;
    {< Apply the angular filter. When @False, drawing is unfiltered. }
    CX, CY : CFloat;
    {< Center of the arc. }
    StartAngle, Sweep : CFloat;
    {< Start angle and signed sweep, in radians. }
  end;
  {< Angular filter shared by the FP border and FP arc rasterizers. }

  { Wrapper of SDL_Renderer and expanded to draw more primitives.

    It doesn't call `SDL_Init[SubSystem]` or `SDL_Quit[SubSystem]`
    as it expects at least a `SDL_Window` already created. In `cCHXSDL3Engine`
    context, this class is created by `cCHXSDL3Window` automatically too.

    Nearly all methods are functions with boolean Result as SDL_Renderer
    functions are. They return @False on error and `SDL_GetError` can give
    information, cCHXSDL3Renderer ones included. `cCHXSDL3Renderer`
    constructors throw an Exception instead.

    `Unsafe` methods skip most range validation. In RELEASE builds they also
    capture exceptions and return @False silently; in DEBUG they propagate.
  }
  cCHXSDL3Renderer = class (tObject) // Maybe (tPersistent)
  protected
    ColorStack : TSDLFColorDynArray;
    //< Stack of pushed Colors with PushDrawColor.

  {
    SDL auxiliar methods
  }

    function GetRenderBounds(out MinX, MinY, MaxX, MaxY : CFloat) : Boolean;
    (*< Get the current renderer logical bounds.

      When logical presentation is disabled, the output size is used instead.

      @hint(It's useful to skip algorithm iteration steps, to clip or to not
        try to draw out of bounds complex primitives. But for simple SDL
        primitives, line and rect, lets SDL deal with it.)

      @returns(@False if SDL can't provide a valid size. In that case the
        output values must be ignored.)
    *)

  {
    Array auxiliar methods
  }

    function IsValidArrayRange(const ArrLength, idxFirst : CInt;
      var Count : CInt; const Divisor : CInt;
      const Filename, LineNumber, FuncName : String) : Boolean;
    (*< Check if `[idxFirst..(idxFirst+Count-1)]` is a valid range inside
      `[0..(ArrLength-1)]` and if `Count` is a multiple of `Divisor`.

      @param(ArrLength Length of the array. And it's supossed to begin from 0.)
      @param(idxFirst Index of the first element.)
      @param(Count Number of elements, including `idxFirst` one.)
      @param(Divisor Number wich 'Count' must be divisible by.)
      @param(Filename Use `{$I %FILE%}`.)
      @param(LineNumber Use `{$I %LINE%}`.)
      @param(FuncName Use `{$I %CURRENTROUTINE%}`.)

      @returns(@True on valid range. Sets `SDL_SetError` and changes `Count`
        to its maximum possible value or `-1` if `idxFirst` is out of range.)
    *)

  {
    Quad auxiliar methods
  }

    function QuadFillTriangles(const PArr : array of TSDL_FPoint;
      const idxFirst : CInt; out Tri1, Tri2 : TCHXTrianglePoints;
      out Kind : TCHXQuadFillKind) : CInt;
    {< Split a quadrilateral in triangles for even-odd filling.

      Classifies the quad as convex, concave or crossed (self-intersecting)
      and fills `Tri1` and `Tri2` with two triangles covering the same area
      as an even-odd fill.

      @param(PArr Array with at least `idxFirst + 3` points.)
      @param(idxFirst Index of the first vertex.)
      @param(Tri1 First triangle. Zeroed when there is nothing to fill.)
      @param(Tri2 Second triangle. Zeroed when there is nothing to fill.)
      @param(Kind How the quadrilateral was classified.)
      @returns(Number of triangles: `0` for degenerate quads, `2` otherwise.)
    }

  {
    RndRect auxiliar methods
  }

    function RndRectOutline(out PArr : TSDLFPointDynArray;
      const X, Y, W, H, RX, RY : CFloat) : Boolean;
    {< Build the ordered outline of a rounded rectangle.

      `W` and `H` must be already normalized and positive. Radii are clamped
      to half of the rectangle size.

      @param(PArr Outline points, ordered around the shape.)
      @param(X Horizontal position of the top left corner.)
      @param(Y Vertical position of the top left corner.)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(RX Horizontal radius of the corners.)
      @param(RY Vertical radius of the corners.)
      @returns(@False if the outline can't be generated.)
    }

    function RndRectFilledGeometry(
      const X, Y, W, H, RX, RY : CFloat) : Boolean;
    {< Fill a rounded rectangle with a triangle fan.

      `W` and `H` must be already normalized and positive.

      @param(X Horizontal position of the top left corner.)
      @param(Y Vertical position of the top left corner.)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(RX Horizontal radius of the corners.)
      @param(RY Vertical radius of the corners.)
      @returns(@False on renderer error.)
    }

    function RndRectFanFilled(const PArr : TSDLFPointDynArray;
      const CX, CY : CFloat) : Boolean;
    {< Fill a closed polygon with a triangle fan from `(CX, CY)`.

      The polygon must be convex and `(CX, CY)` inside it.

      @param(PArr Ordered outline points, without repeating the first one.)
      @param(CX Horizontal position of the fan center.)
      @param(CY Vertical position of the fan center.)
      @returns(@False on renderer error or with less than 3 points.)
    }

  {
    Polygon auxiliar methods
  }

    function PolygonTriangulate(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt; out TriArr : TSDLFPointDynArray) : CInt;
    {< Triangulate a simple polygon with ear clipping.

      Consecutive duplicates are removed, orientation is fixed from the signed
      area and collinear vertices are skipped. Self-intersecting polygons are
      rejected.

      @param(PArr Array of polygon points, without repeating the first one.)
      @param(idxFirst Index of the first vertex.)
      @param(Count Number of vertices.)
      @param(TriArr Triangle list as consecutive triples of points. `nil` on
        failure.)
      @returns(Number of triangles, `0` on failure.)
    }

  {
    Arc auxiliar methods
  }

    function ArcSweepAngle(const StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean) : CFloat;
    {< Return the signed sweep angle of an arc.

      Angles are in radians, `0` points to +X and positive angles go
      counter-clockwise on screen (matching `CircleVertices` and
      `EllipseVertices`). Equal angles give `0`; any other difference is
      wrapped in the requested direction, keeping exact full turns as `2*Pi`.
    }

    procedure ArcRawVertices(var PArr : TSDLFPointDynArray;
      const X, Y, RX, RY, StartAngle, Sweep : CFloat;
      const Segments : CInt);
    {< Fill `PArr` with the centerline points of an arc.

      `Sweep` is signed and `Segments >= 1`; both endpoints are included.
    }

    function ArcCircleSegments(const R, Sweep : CFloat;
      const OctPoints : CInt) : CInt;
    function ArcEllipseSegments(const RX, RY, Sweep : CFloat;
      const QuadPoints : CInt) : CInt;
    {< Return the number of segments for an arc sweep using the circle/ellipse
      density rules. }

    function ArcBandFilled(const X, Y, RX, RY, StartAngle, Sweep, Thickness
      : CFloat; const Segments : CInt) : Boolean;
    {< Draw an arc band with current color as a triangle strip.

      `RX`, `RY` and `Thickness` must be positive, `Sweep` non-zero and
      `Segments >= 1`. The curve is offset by `Thickness * 0.5` along its
      normal on both sides.
    }

    function ArcIsFullSweep(const Sweep : CFloat) : Boolean;
    {< Check whether a sweep normalized by `ArcSweepAngle` covers a full turn.

      Uses a small tolerance because `Sweep` is a single-precision value.
    }

    function ArcShapeCanDraw(const X, Y, RX, RY : CFloat;
      out Skip : Boolean) : Boolean;
    {< Check whether an arc-derived shape needs drawing.

      Sets `Skip` when the full bounding ellipse is completely outside the
      render bounds. Returns @False with `SDL_SetError` when the radii exceed
      `MaxRasterIterations`.

      @param(X Horizontal position of the center.)
      @param(Y Vertical position of the center.)
      @param(RX Horizontal radius.)
      @param(RY Vertical radius.)
      @param(Skip @True if the shape is completely outside the visible area.)
      @returns(@False on radius limit error.)
    }

    function ArcFanFilled(const PArc : TSDLFPointDynArray;
      const CX, CY : CFloat) : Boolean;
    {< Fill a fan from `(CX, CY)` to an ordered arc polyline.

      Triangles are built between the apex and each consecutive pair of arc
      points. Used with the arc center for sectors and the chord midpoint for
      segments. `PArc` must contain at least two points.

      @param(PArc Ordered arc points from start to end.)
      @param(CX Horizontal position of the fan apex.)
      @param(CY Vertical position of the fan apex.)
      @returns(@False on renderer error or with less than two points.)
    }

    function FPArcAngleInSweep(const X, Y : CFloat;
      const Filter : TFPArcFilter) : Boolean;
    {< Check whether a point is inside the angular sweep of an FP arc filter.

      The angle is measured from the filter center, `0` pointing to +X and
      growing counter-clockwise on screen. Both sweep endpoints are included
      (with a small tolerance for floating point error). A disabled filter
      always returns @True.

      @param(X Horizontal position of the point.)
      @param(Y Vertical position of the point.)
      @param(Filter Angular filter with center, start angle and sweep.)
    }

    function FPArcPoint(const X, Y : CFloat;
      const Filter : TFPArcFilter) : Boolean;
    {< Draw a whole pixel with current color if it is inside the sweep. }

    function FPArcRect(const aRect : TSDL_FRect;
      const Filter : TFPArcFilter) : Boolean;
    {< Draw a rect with current color clipped by the angular sweep.

      The rect is decomposed in 1 px rows and every row is kept when its
      center is inside the sweep. With a disabled filter it is a simple
      `RectFilled`.
    }

    function FPMirrorHFiltered(const X, Y, OffsetX : CFloat;
      const Filter : TFPArcFilter) : Boolean;
    function FPMirrorVFiltered(const X, Y, OffsetY : CFloat;
      const Filter : TFPArcFilter) : Boolean;
    function FPMirrorHVFiltered(const X, Y, OffsetX, OffsetY : CFloat;
      const Filter : TFPArcFilter) : Boolean;
    {< `FPPointMirrorH/V/HV` with the angular filter applied per pixel.

      With a disabled filter they call the original mirrored functions, so
      the result is identical.
    }

    function FPCircleBorderRaster(const X, Y, R : CFloat;
      const Filter : TFPArcFilter) : Boolean;
    function FPEllipseBorderRaster(const X, Y, RX, RY : CFloat;
      const Filter : TFPArcFilter) : Boolean;
    {< Shared rasterization loop of the FP circle/ellipse borders and arcs.

      `R` must be >= 1 and `Floor(RX)`, `Floor(RY)` >= 1; limits and render
      bounds are checked by the caller. With a disabled filter the result is
      identical to the original border algorithms.
    }

  {
    Circle / Ellipse auxiliar methods
  }

    function CircleOctPoints(const R : CFloat; OctPoints : CInt) : CInt;
    {< Resolve the number of points per octant used by `CircleVertices`.

      @param(R Radius of the circle.)
      @param(OctPoints Requested points per octant. If < 0 the automatic
        number is selected.)
      @returns(The number of points per octant after clamping.)
    }

    function EllipseQuadPoints(const RX, RY : CFloat;
      QuadPoints : CInt) : CInt;
    {< Resolve the number of points per quadrant used by `EllipseVertices`.

      @param(RX Horizontal radius of the ellipse.)
      @param(RY Vertical radius of the ellipse.)
      @param(QuadPoints Requested points per quadrant. If < 0 the automatic
        number is selected.)
      @returns(The number of points per quadrant after clamping.)
    }

  {
    Ring auxiliar methods
  }

    function RingBandFilled(const POuter, PInner : TSDLFPointDynArray)
      : Boolean;
    {< Draw the band between two matching closed outlines.

      `POuter` and `PInner` must have the same length and point `i` of
      `PInner` must be inside point `i` of `POuter` (same angle or parametric
      position). Every segment is emitted as two triangles, so the band has
      no overdraw.

      @param(POuter Ordered outer outline, without repeating the first one.)
      @param(PInner Ordered inner outline, without repeating the first one.)
      @returns(@False on renderer error or with mismatched outlines.)
    }

  public
    SDLRenderer : PSDL_Renderer;
    //< Actual SDL_Renderer pointer.
    FreeRenderer : Boolean;
    //< Free SDL_Renderer on Destroy.
    PrevBlendMode : TSDL_BlendMode;
    //< Previous blend mode when changing color.

    MinOctCircleVertices : CInt;
    //< Minimum additional vertices per circle octant.
    MaxOctCircleVertices : CInt;
    //< Maximum additional vertices per circle octant.
    AutoOctCircleVerticesRatio : CFloat;
    //< Ratio of number of automatic additional vertices

  {
    Constructors and Destructor
  }

    constructor Create(const PSDLWindow : PSDL_Window;
      const Drivers : PAnsiChar = nil); overload;
    {< Create a cCHXSDL3Renderer with a new SDL_Renderer and assign
       the SDL_Window to it.

      @param(PSDLWindow SDL_Window that will asociated be to SDL_Renderer.)
      @param(Drivers Space separated list of drivers to try to use.)
    }
    constructor Create(const PSDLRenderer : PSDL_Renderer;
      const FreeOnDestroy : Boolean); overload;
    {< Create a cCHXSDL3Renderer with an already created SDL_Renderer.

      @param(PSDLRenderer SDL_Renderer to use.)
      @param(FreeRenderer ¿Free SDL_Renderer on Destroy?)
    }

    destructor Destroy; override;
    {< Destructor of cCHXSDL3Renderer.

      if FreeRenderer is @True, destroys SDL_Renderer too.
    }

  {
    DrawColor
  }

    function SetDrawColor(const R, G, B : CFloat; const A : CFloat = 1)
      : Boolean; overload;
    function SetDrawColor(const Grey : CFloat; const A : CFloat = 1) : Boolean;
      overload; inline;
    function SetDrawColor(const aColor : TSDL_FColor) : Boolean; overload;
      inline;
    {<< Set current draw color for primitives and `Clear`.

      @param(aColor Color with components in float [0..1] range.)

      @param(R Red in float [0..1] range.)
      @param(G Green in float [0..1] range.)
      @param(B Blue in float [0..1] range.)

      @param(Grey Grey in float [0..1] range.)

      @param(Alpha Opacity in float [0..1] range.)
    }

    function GetDrawColor : TSDL_FColor; overload; inline;
    {< Get current draw color.

      Ignores SDL errors, to return the color as result.

      @returns(Color with components in float [0..1] range.)
    }
    function GetDrawColor(out R, G, B, A : CFloat) : Boolean; overload; inline;
    function GetDrawColor(out aColor : TSDL_FColor) : Boolean; overload;
      inline;
    {<< Get current draw color.

      @param(aColor Returned color with components in float [0..1] range.)

      @param(R Returned Red in float [0..1] range.)
      @param(G Returned Green in float [0..1] range.)
      @param(B Returned Blue in float [0..1] range.)
      @param(Alpha Returned Opacity in float [0..1] range.)
    }

    function PushDrawColor(const R, G, B : CFloat; const A : CFloat = 1)
      : Boolean; overload;
    function PushDrawColor(const Grey : CFloat; const A : CFloat = 1)
      : Boolean; overload; inline;
    function PushDrawColor(const aColor : TSDL_FColor) : Boolean; overload;
      inline;
    {<< Push current draw color into a stack, so previous color(s) can
        restored with PopDrawColor.

      @param(aColor Color with components in float [0..1] range.)

      @param(R Red in float [0..1] range.)
      @param(G Green in float [0..1] range.)
      @param(B Blue in float [0..1] range.)

      @param(Grey Grey in float [0..1] range.)

      @param(Alpha Opacity in float [0..1] range.)
    }

    function PopDrawColor(const PopCount : CInt = 1) : Boolean;
    {< Restore previous color.

      @param(PopCount Number of colors to pop out.)
    }

  {
    Clear
  }

    function Clear : Boolean; overload; inline;
    {< Clear render's target (usually a SDL_Window) with current color.
    }
    function Clear(const R, G, B : CFloat; const A : CFloat = 1) : Boolean;
      overload;
    function Clear(const Grey : CFloat; const A : CFloat = 1) : Boolean;
      overload; inline;
    function Clear(const aColor : TSDL_FColor) : Boolean; overload; inline;
    {< Clear render's target (usually a SDL_Window).

      Restores previous draw color if one is given.

      @param(aColor Color to clear the render's target.)

      @param(R Red in float [0..1] range.)
      @param(G Green in float [0..1] range.)
      @param(B Blue in float [0..1] range.)
      @param(A Alpha in float [0..1] range. SDL3 ignores it when clearing.)

      @param(Grey Grey in float [0..1] range.)
    }

  {
    RenderTexture
  }

    function RenderTexture(aTexture: PSDL_Texture; aSrcRect: PSDL_FRect = nil;
      aDstRect: PSDL_FRect = nil): Boolean;
    {< Draw a texture via SDL_RenderTexture. }

  {
    Point[s]
  }

    function SDLPoint(const X, Y : CFloat) : Boolean; overload; inline;
    function SDLPoint(const P : TSDL_FPoint) : Boolean; overload; inline;

    function Point(const X, Y : CFloat) : Boolean; overload; inline;
    function Point(const P : TSDL_FPoint) : Boolean; overload; inline;

    function FPPoint(const X, Y : CFloat) : Boolean; overload; inline;
    function FPPoint(const P : TSDL_FPoint) : Boolean; overload; inline;
    {<< Draw a point with current draw color.

      - `SDLPoint`: Calls SDL_RenderPoint directly.
      - `Point`: Applies -0.5 offset (stroke-centered).
      - `FPPoint`: Draws a point on the FP grid; expects pre-rounded
        coordinates.

      @note(Renderer If Logical Presentation is used, it will draw it as
        a rect with 1 logical pixel of size.)

      @param(X Horizontal coordinate.)
      @param(Y Vertical coordinate.)

      @param(P Point coordinates.)
    }

    function SDLPointsUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean; inline;
    function SDLPoints(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;

    function PointsUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean;
    function Points(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;

    function FPPointsUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean;
    function FPPoints(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;
    {<< Draw an array of points with current draw color.

      @note(Renderer Logical Presentation draw them as a rect with 1 logical
        pixel of size.)

      @param(PArr Array of points.)
      @param(idxFirst First point to draw.)
      @param(Count Number of points to draw. `0` means until the end of the
        array.)
    }

  {
    PointMirror[X]
  }

    function PointMirrorH(const X, Y : CFloat; const OffsetX : CFloat = 0)
      : Boolean;
    function FPPointMirrorH(const X, Y : CFloat; const OffsetX : CFloat = 0)
      : Boolean;
    {<< Draw a point and its horizontal reflection relative to `X=0`, and then
      shifted by OffsetX.

      Do not confuse with reflection directly around OffsetX.

      Intended as an internal helper for complex primitive generation.

      @param(X Horizontal position of the point.)
      @param(Y Vertical position of the point.)
      @param(OffsetX Horizontal offset.)
    }

    function PointMirrorHFilled(const X, Y : CFloat;
      const OffsetX : CFloat = 0) : Boolean; inline;
    function FPPointMirrorHFilled(const X, Y : CFloat;
      const OffsetX : CFloat = 0) : Boolean;
    {<< Draw a line between the point and its horizontal reflection relative
      to `X=0`, and then shifted by OffsetX.

      Do not confuse with reflection directly around OffsetX.

      Intended as an internal helper for complex primitive generation.

      @param(X Horizontal position of the point.)
      @param(Y Vertical position of the point.)
      @param(OffsetX Horizontal offset.)
    }

    function PointMirrorV(const X, Y : CFloat; const OffsetY : CFloat = 0)
      : Boolean;
    function FPPointMirrorV(const X, Y : CFloat; const OffsetY : CFloat = 0)
      : Boolean;
    {<< Draw a point and its vertical reflection relative to `Y=0`, and then
      shifted by OffsetY.

      Do not confuse with reflection directly around OffsetY.

      Intended as an internal helper for complex primitive generation.

      @param(X Horizontal position of the point.)
      @param(Y Vertical position of the point.)
      @param(OffsetY Vertical offset.)
    }

    function PointMirrorVFilled(const X, Y : CFloat;
      const OffsetY : CFloat = 0) : Boolean; inline;
    function FPPointMirrorVFilled(const X, Y : CFloat;
      const OffsetY : CFloat = 0) : Boolean;
    {<< Draw a line between the point and its vertical reflection relative
      to `Y=0`, and then shifted by OffsetY.

      Do not confuse with reflection directly around OffsetY.

      Intended as an internal helper for complex primitive generation.

      @param(X Horizontal position of the point.)
      @param(Y Vertical position of the point.)
      @param(OffsetY Vertical offset.)
    }

    function PointMirrorHV(const X, Y : CFloat; const OffsetX : CFloat = 0;
      const OffsetY : CFloat = 0) : Boolean;
    function FPPointMirrorHV(const X, Y : CFloat; const OffsetX : CFloat = 0;
      const OffsetY : CFloat = 0) : Boolean;
    {<< Draw a point and its horizontal and vertical reflections relative to
      `X=0` and `Y=0`, and then shifted by `OffsetX` and `OffsetY`.

      Do not confuse with reflection directly around `OffsetX` and `OffsetY`.

      Intended as an internal helper for complex primitive generation.
      `FPPointMirrorHV` expects pre-rounded inputs.

      @param(X Horizontal position of the point.)
      @param(Y Vertical position of the point.)
      @param(OffsetX Horizontal offset.)
      @param(OffsetY Vertical offset.)
    }

    function PointMirrorHVFilled(const X, Y : CFloat;
      const FillH : Boolean = True; const FillV : Boolean = True;
      const OffsetX : CFloat = 0; const OffsetY : CFloat = 0) : Boolean;
    function FPPointMirrorHVFilled(const X, Y : CFloat;
      const FillH : Boolean = True; const FillV : Boolean = True;
      const OffsetX : CFloat = 0; const OffsetY : CFloat = 0) : Boolean;
    {<< Draw lines between a point and its horizontal and vertical reflections
      relative to `X=0` and `Y=0`, and then shifted by `OffsetX` and `OffsetY`.

      Do not confuse with reflection directly around `OffsetX` and `OffsetY`.

      Intended as an internal helper for complex primitive generation.

      @note(If FillH and FillV are constant parameters consider change the
        call to this function with:

      @unorderedList( @itemSpacing Compact
        @item(`T`, `T`: `RectBorder`. Special cases with `|X| <= 0.5` or
          `|Y| <= 0.5` are drawn as filled rectangles.)
        @item(`T`, `F`: `LineMirrorV`.)
        @item(`F`, `T`: `LineMirrorH`.)
        @item(`F`, `F`: `PointMirrorHV`.)
      )

      `FPPointMirrorHVFilled` expects pre-rounded inputs.

      @param(X Horizontal position of the point.)
      @param(Y Vertical position of the point.)
      @param(FillH Draw lines between horizontal reflections.)
      @param(FillV Draw lines between vertical reflections.)
      @param(OffsetX Horizontal offset.)
      @param(OffsetY Vertical offset.)

      ToDo: Actually, it's not used with variable parameters anymore. But...
        if alternatives will repeat complex parameters, as 'X + FracX - 1',
        maybe its better keep as is...
    }

  {
    Line[s]
  }

    function SDLLine(const X1, Y1, X2, Y2 : CFloat) : Boolean; overload;
    function SDLLine(const P1, P2 : TSDL_FPoint) : Boolean; overload; inline;
    function SDLLine(const Seg : TCHXSDLFSegment) : Boolean; overload; inline;

    function Line(const X1, Y1, X2, Y2 : CFloat) : Boolean; overload;
    function Line(const P1, P2 : TSDL_FPoint) : Boolean; overload; inline;
    function Line(const Seg : TCHXSDLFSegment) : Boolean; overload; inline;

    function FPLine(const X1, Y1, X2, Y2 : CFloat;
      const SkipFirst : Boolean = False) : Boolean; overload;
    function FPLine(const P1, P2 : TSDL_FPoint;
      const SkipFirst : Boolean = False) : Boolean; overload; inline;
    function FPLine(const Seg : TCHXSDLFSegment;
      const SkipFirst : Boolean = False) : Boolean; overload; inline;
    {<< Draw a line with current draw color.

      `SDLLine` uses SDL's geometric line directly (axis-aligned lines are
      drawn as filled rects to avoid overlapping points). `Line` applies a
      -0.5 offset (stroke-centered) and delegates to `SDLLine`.
      `FPLine` rasterizes a 1 px line with a Zingl/Bresenham variant using
      float error terms: it rounds `X1`, `Y1`, `X2`, `Y2` with `RoundCFloat`
      at entry, draws axis-aligned segments as filled rects and doesn't adapt
      to subpixels (intentional, for polygon consistency). It rejects lengths
      above `MaxRasterIterations` and skips segments completely outside the
      render bounds. `SkipFirst` omits the first point for complex primitives.

      @note(Renderer Logical Presentation draws default `Line` _smooth_, with
        1 logical pixel of width. If Length < 2, 2 logical pixels will overlap
        their opacity. This was fixed for horizontal and vertical lines.)

      @param(P1 First point coordinates.)
      @param(P2 Second point coordinates.)

      @param(X1 Horizontal coordinate of the first point.)
      @param(Y1 Vertical coordinate of the first point.)
      @param(X2 Horizontal coordinate of the second point.)
      @param(Y2 Vertical coordinate of the second point.)

      @param(Seg TCHXSDLFSegment to draw.)

      @param(SkipFirst In FP methods, don't draw first point. For
        complex primitives.)
    }

    function SDLLinesUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean; inline;
    function SDLLines(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;

    function LinesUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean;
    function Lines(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;

    function FPLinesUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean;
    function FPLines(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;
    {<< Draw an array of concatenated lines with current draw color.

      `SDLLines` uses SDL's geometric lines directly. `Lines` applies centered
      -0.5 offset and delegates to `SDLLines`. `FPLines` draws pixelated
      segments with `FPLine` and does not draw shared polyline vertices twice.

      @note(Renderer Logical Presentation draws default `Lines` _smooth_, with
        1 logical pixel of width. If Length < 2, 2 logical pixels will overlap
        their opacity.)

      @param(PArr Array of points.)
      @param(idxFirst First point of the first line.)
      @param(Count Number of points used to draw the lines. `0` means until
        the end of the array.)
    }

  {
    LineMirror[X]

    `FP*` variants rasterize with `FPLine`, which rounds the final
    coordinates.
  }

    function LineMirrorH(const X1, Y1, X2, Y2, OffsetX : CFloat) : Boolean;
    function FPLineMirrorH(const X1, Y1, X2, Y2, OffsetX : CFloat) : Boolean;

    function LineMirrorV(const X1, Y1, X2, Y2, OffsetY : CFloat) : Boolean;
    function FPLineMirrorV(const X1, Y1, X2, Y2, OffsetY : CFloat) : Boolean;

    function LineMirrorHV(const X1, Y1, X2, Y2, OffsetX, OffsetY : CFloat)
      : Boolean;
    function FPLineMirrorHV(const X1, Y1, X2, Y2, OffsetX, OffsetY : CFloat)
      : Boolean;

  {
    Segments[X]: For one segment use Line
  }

    function SegmentsUnsafe(const SegArr : TSDLFSegmentDynArray;
      const idxFirst, Count : CInt) : Boolean; overload;
    function SegmentsUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, PairCount : CInt) : Boolean; overload;
    function Segments(const SegArr : TSDLFSegmentDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean; overload;
    function Segments(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; PairCount : CInt = 0) : Boolean;
      overload;
    {<< Draw an array of segments, not concatenated, with current draw color.

      @note(Renderer Logical Presentation draw it _smooth_, with 1 logical
        pixel of width. If Length < 2, 2 logical pixels will overlap their
        opacity.)

      @param(SegArr Array of points.)
      @param(PArr Array of points.)
      @param(idxFirst First segment or point of the first segment.)
      @param(Count Number of segments used to draw. `0` means until
        the end of the array.)

      @param(PairCount Number of pairs of points to be used to draw segments.
        `0` means until the end of the array.)
    }

  {
    Triangle[X]
  }

    function TriangleUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
    function Triangle(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
      overload;
    function Triangle(const PArr : TSDLFPointDynArray;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function Triangle(const P1, P2, P3 : TSDL_FPoint;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function Triangle(const X1, Y1, X2, Y2, X3, Y3 : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;

    function FPTriangleUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
    function FPTriangle(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
      overload;
    function FPTriangle(const PArr : TSDLFPointDynArray;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function FPTriangle(const P1, P2, P3 : TSDL_FPoint;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function FPTriangle(const X1, Y1, X2, Y2, X3, Y3 : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    {<< Draw a filled triangle and its border with different colors.

      With idxFirst, three contiguous points can be used from a bigger array.

      @param(PArr Array of points.)
      @param(idxFirst First point of the triangle.)

      @param(P1 First point.)
      @param(P2 Second point.)
      @param(P3 Third point.)

      @param(X1 Horizontal coordinate of the first point.)
      @param(Y1 Vertical coordinate of the first point.)
      @param(X2 Horizontal coordinate of the second point.)
      @param(Y2 Vertical coordinate of the second point.)
      @param(X3 Horizontal coordinate of the third point.)
      @param(Y3 Vertical coordinate of the third point.)

      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function TriangleBorderUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean; inline;
    function TriangleBorder(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function TriangleBorder(const P1, P2, P3 : TSDL_FPoint) : Boolean;
      overload; inline;
    function TriangleBorder(const X1, Y1, X2, Y2, X3, Y3 : CFloat) : Boolean;
      overload; inline;

    function FPTriangleBorderUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean; inline;
    function FPTriangleBorder(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function FPTriangleBorder(const P1, P2, P3 : TSDL_FPoint) : Boolean;
      overload; inline;
    function FPTriangleBorder(const X1, Y1, X2, Y2, X3, Y3 : CFloat) : Boolean;
      overload; inline;
    {<< Draw a triangle border with current draw color.

      With idxFirst, three contiguous points can be used from a bigger array.

      @param(PArr Array of points.)
      @param(idxFirst First point of the triangle.)

      @param(P1 First point.)
      @param(P2 Second point.)
      @param(P3 Third point.)

      @param(X1 Horizontal coordinate of the first point.)
      @param(Y1 Vertical coordinate of the first point.)
      @param(X2 Horizontal coordinate of the second point.)
      @param(Y2 Vertical coordinate of the second point.)
      @param(X3 Horizontal coordinate of the third point.)
      @param(Y3 Vertical coordinate of the third point.)
    }

    function SDLTriangleFilledUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean;
    function SDLTriangleFilled(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function SDLTriangleFilled(const P1, P2, P3 : TSDL_FPoint) : Boolean;
      overload; inline;
    function SDLTriangleFilled(const X1, Y1, X2, Y2, X3, Y3 : CFloat) : Boolean;
      overload; inline;

    function TriangleFilledUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean;
    function TriangleFilled(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function TriangleFilled(const P1, P2, P3 : TSDL_FPoint) : Boolean;
      overload; inline;
    function TriangleFilled(const X1, Y1, X2, Y2, X3, Y3 : CFloat) : Boolean;
      overload; inline;

    function FPTriangleFilledUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean;
    function FPTriangleFilled(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function FPTriangleFilled(const P1, P2, P3 : TSDL_FPoint) : Boolean;
      overload; inline;
    function FPTriangleFilled(const X1, Y1, X2, Y2, X3, Y3 : CFloat) : Boolean;
      overload; inline;
    {<< Draw a filled triangle with current draw color.

      With idxFirst, three contiguous points can be used from a bigger array.

      @param(PArr Array of points.)
      @param(idxFirst First point of the triangle.)

      @param(P1 First point.)
      @param(P2 Second point.)
      @param(P3 Third point.)

      @param(X1 Horizontal coordinate of the first point.)
      @param(Y1 Vertical coordinate of the first point.)
      @param(X2 Horizontal coordinate of the second point.)
      @param(Y2 Vertical coordinate of the second point.)
      @param(X3 Horizontal coordinate of the third point.)
      @param(Y3 Vertical coordinate of the third point.)
    }

    function TriangleFillOnlyUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean;
    function TriangleFillOnly(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function TriangleFillOnly(const P1, P2, P3 : TSDL_FPoint) : Boolean;
      overload; inline;
    function TriangleFillOnly(const X1, Y1, X2, Y2, X3, Y3 : CFloat) : Boolean;
      overload; inline;

    function FPTriangleFillOnlyUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean;
    function FPTriangleFillOnly(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function FPTriangleFillOnly(const P1, P2, P3 : TSDL_FPoint) : Boolean;
      overload; inline;
    function FPTriangleFillOnly(const X1, Y1, X2, Y2, X3, Y3 : CFloat)
      : Boolean; overload; inline;
    {<< Draw the fill of a triangle with current draw color.

      Default `TriangleFillOnly*` insets vertices along angle bisectors by
      `0.5` (centered 1 px border) before drawing geometry; degenerate or
      inverted inset cases are skipped. `FPTriangleFillOnly*` uses integer
      rasterization.

      With idxFirst, three contiguous points can be used from a bigger array.

      @param(PArr Array of points.)
      @param(idxFirst First point of the triangle.)

      @param(P1 First point.)
      @param(P2 Second point.)
      @param(P3 Third point.)

      @param(X1 Horizontal coordinate of the first point.)
      @param(Y1 Vertical coordinate of the first point.)
      @param(X2 Horizontal coordinate of the second point.)
      @param(Y2 Vertical coordinate of the second point.)
      @param(X3 Horizontal coordinate of the third point.)
      @param(Y3 Vertical coordinate of the third point.)
    }

  {
    Rect[s][X]: Axis Aligned Rectangle.
  }

    function Rect(const aRect : TSDL_FRect; const BorderC, FillC : TSDL_FColor)
      : Boolean; overload;
    function Rect(const X, Y, W, H : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;


    function FPRect(const aRect : TSDL_FRect;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    function FPRect(const X, Y, W, H : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    {<< Draw a filled Axis Aligned Rectangle and its border with
       different colors.

      `Rect` applies centered-stroke border/fill composition. `FPRect*`
      composes the FP border/fill methods and expects pre-rounded inputs.

      @param(aRect Rectangle to draw.)
      @param(X Horizontal coordinate of the top left corner.)
      @param(Y Vertical coordinate of the top left corner.)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function SDLRectBorder(const aRect : TSDL_FRect) : Boolean;  overload;
    function SDLRectBorder(const X, Y, W, H : CFloat) : Boolean; overload;
      inline;

    function RectBorder(const aRect : TSDL_FRect) : Boolean;  overload;
    function RectBorder(const X, Y, W, H : CFloat) : Boolean; overload;
      inline;

    function FPRectBorder(const aRect : TSDL_FRect) : Boolean; overload;
    function FPRectBorder(const X, Y, W, H : CFloat) : Boolean; overload;
      inline;
    {<< Draw an Axis Aligned Rectangle border with current color.

      `SDLRectBorder` calls SDL directly. `RectBorder` applies centered-stroke
      offset (`X/Y - 0.5`, `W/H + 1`) and delegates to `SDLRectBorder`.
      `FPRectBorder` calls `SDLRectBorder` directly and expects pre-rounded
      inputs.

      @param(aRect Rectangle to draw.)
      @param(X Horizontal coordinate of the top left corner.)
      @param(Y Vertical coordinate of the top left corner.)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
    }

    function SDLRectFilled(const aRect : TSDL_FRect) : Boolean; overload; inline;
    function SDLRectFilled(const X, Y, W, H : CFloat) : Boolean; overload;

    function RectFilled(const aRect : TSDL_FRect) : Boolean; overload; inline;
    function RectFilled(const X, Y, W, H : CFloat) : Boolean; overload; inline;

    function FPRectFilled(const aRect : TSDL_FRect) : Boolean; overload;
      inline;
    function FPRectFilled(const X, Y, W, H : CFloat) : Boolean; overload;
      inline;
    {<< Draw a filled Axis Aligned Rectangle with current color.

      `SDLRectFilled` calls SDL directly. `RectFilled` stays as the direct fill
      area (no centered-stroke offset). `FPRectFilled` expects pre-rounded
      inputs and also calls `SDLRectFilled`.

      @param(aRect Rectangle to draw.)
      @param(X Horizontal coordinate of the top left corner.)
      @param(Y Vertical coordinate of the top left corner.)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
    }

    function RectFillOnly(aRect : TSDL_FRect) : Boolean; overload;
    function RectFillOnly(const X, Y, W, H : CFloat) : Boolean; overload;
      inline;


    function FPRectFillOnly(aRect : TSDL_FRect) : Boolean; overload;
      inline;
    function FPRectFillOnly(const X, Y, W, H : CFloat) : Boolean; overload;
      inline;
    {<< Draw the fill of Axis Aligned Rectangle with current color.

      `RectFillOnly` applies centered-stroke inset (`X/Y + 0.5`, `W/H - 1`),
      excludes the 1 px border and returns True when there is no inner area.
      `FPRectFillOnly` insets by 1 px, calls `SDLRectFilled` and expects
      pre-rounded inputs.

      @param(aRect Rectangle to draw.)
      @param(X Horizontal coordinate of the top left corner.)
      @param(Y Vertical coordinate of the top left corner.)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
    }

    function SDLRectsBorderUnsafe(const RArr : TSDLFRectDynArray;
      const idxFirst, Count : CInt) : Boolean; inline;
    function SDLRectsBorder(const RArr : TSDLFRectDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;

    function RectsBorderUnsafe(const RArr : TSDLFRectDynArray;
      const idxFirst, Count : CInt) : Boolean; inline;
    function RectsBorder(const RArr : TSDLFRectDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;
    {<< Draw an array of Axis Aligned Rectangle borders with current color.

      @param(RArr Array of rectangles.)
      @param(idxFirst First rectangle to draw.)
      @param(Count Number of rectangles to draw. `0` means until the end of
        the array.)
    }

    function SDLRectsFilledUnsafe(const RArr : TSDLFRectDynArray;
      const idxFirst, Count : CInt) : Boolean; inline;
    function SDLRectsFilled(const RArr : TSDLFRectDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;

    function RectsFilledUnsafe(const RArr : TSDLFRectDynArray;
      const idxFirst, Count : CInt) : Boolean; inline;
    function RectsFilled(const RArr : TSDLFRectDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;
    {<< Draw an array of filled Axis Aligned Rectangles with current color.

      @param(RArr Array of rectangles.)
      @param(idxFirst First rectangle to draw.)
      @param(Count Number of rectangles to draw. `0` means until the end of
        the array.)
    }

  {
    Frame[x]: Axis aligned rectangle with a rectangle hole in the middle.
  }

    function Frame(const aRect : TSDL_FRect;
      const BorderL, BorderT, BorderR, BorderB : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    function Frame(const aRect : TSDL_FRect; const BorderV, BorderH : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function Frame(const aRect : TSDL_FRect; const BorderW : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function Frame(const X, Y, W, H, BorderL, BorderT, BorderR,
      BorderB : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
      overload; inline;
    function Frame(const X, Y, W, H, BorderV, BorderH : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function Frame(const X, Y, W, H, BorderW : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;


    function FPFrame(const aRect : TSDL_FRect;
      BorderL, BorderT, BorderR, BorderB : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    function FPFrame(const aRect : TSDL_FRect; const BorderV, BorderH : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function FPFrame(const aRect : TSDL_FRect; const BorderW : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function FPFrame(const X, Y, W, H, BorderL, BorderT, BorderR,
      BorderB : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
      overload; inline;
    function FPFrame(const X, Y, W, H, BorderV, BorderH : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function FPFrame(const X, Y, W, H, BorderW : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    {<< Draw a filled Axis aligned rectangle with a rectangle hole in
      the middle and its border with different colors.

      Overloads with `BorderV/BorderH` set horizontal/vertical borders and
      overloads with `BorderL/BorderT/BorderR/BorderB` set each side; the
      four bands share corners without overlap. `BorderW` is the total band
      width, including the two 1px rectangle borders.

      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(BorderW Size of the border. )
      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function FrameBorder(aRect : TSDL_FRect; BorderL, BorderT,
      BorderR, BorderB : CFloat) : Boolean; overload;
    function FrameBorder(const aRect : TSDL_FRect; const BorderV,
      BorderH : CFloat) : Boolean; overload; inline;
    function FrameBorder(const aRect : TSDL_FRect; const BorderW : CFloat)
      : Boolean; overload; inline;
    function FrameBorder(const X, Y, W, H, BorderL, BorderT, BorderR,
      BorderB : CFloat) : Boolean; overload; inline;
    function FrameBorder(const X, Y, W, H, BorderV, BorderH : CFloat)
      : Boolean; overload; inline;
    function FrameBorder(const X, Y, W, H, BorderW : CFloat) : Boolean;
      overload; inline;


    function FPFrameBorder(const aRect : TSDL_FRect;
      BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean; overload;
    function FPFrameBorder(const aRect : TSDL_FRect;
      const BorderV, BorderH : CFloat) : Boolean; overload; inline;
    function FPFrameBorder(const aRect : TSDL_FRect; const BorderW : CFloat)
      : Boolean; overload; inline;
    function FPFrameBorder(const X, Y, W, H,
      BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean; overload; inline;
    function FPFrameBorder(const X, Y, W, H, BorderV, BorderH : CFloat)
      : Boolean; overload; inline;
    function FPFrameBorder(const X, Y, W, H, BorderW : CFloat) : Boolean;
      overload; inline;
    {<< Draw the border of an axis-aligned frame.

      `BorderW` is the total band width, including the two 1px rectangle
      borders. If any side is `<2`, the bands are drawn with `FrameFilled`
      so the two borders do not overlap. Otherwise the outer rect and an
      inner rect inset by `BorderW-1` are drawn. `BorderW=0` draws nothing.

      @param(aRect Rectangle to draw.)
      @param(X Horizontal position of the top left corner.)
      @param(Y Vertical position of the top left corner.)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(BorderW Border width.)
    }

    function FrameFilled(const aRect : TSDL_FRect;
      const BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean; overload;
    function FrameFilled(const aRect : TSDL_FRect;
      const BorderV, BorderH : CFloat) : Boolean; overload; inline;
    function FrameFilled(const aRect : TSDL_FRect; const BorderW : CFloat)
      : Boolean; overload; inline;
    function FrameFilled(const X, Y, W, H,
      BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean; overload; inline;
    function FrameFilled(const X, Y, W, H, BorderV, BorderH : CFloat)
      : Boolean; overload; inline;
    function FrameFilled(const X, Y, W, H, BorderW : CFloat) : Boolean;
      overload; inline;


    function FPFrameFilled(const aRect : TSDL_FRect;
      BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean; overload;
    function FPFrameFilled(const aRect : TSDL_FRect;
      const BorderV, BorderH : CFloat) : Boolean; overload; inline;
    function FPFrameFilled(const aRect : TSDL_FRect; const BorderW : CFloat)
      : Boolean; overload; inline;
    function FPFrameFilled(const X, Y, W, H, BorderL, BorderT, BorderR,
      BorderB : CFloat) : Boolean; overload; inline;
    function FPFrameFilled(const X, Y, W, H, BorderV, BorderH : CFloat)
      : Boolean; overload; inline;
    function FPFrameFilled(const X, Y, W, H, BorderW : CFloat) : Boolean;
      overload; inline;
    {<< Draw a filled axis-aligned frame.

      Bands are exactly `BorderW` wide, including the two 1px rectangle
      borders, so `BorderW=0` draws nothing. Negative widths are passed to
      SDL without normalization or `Abs`.

      @param(aRect Rectangle to draw.)
      @param(X Horizontal position of the top left corner.)
      @param(Y Vertical position of the top left corner.)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(BorderW Border width.)
    }

    function FrameFillOnly(aRect : TSDL_FRect;
      BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean; overload;
    function FrameFillOnly(const aRect : TSDL_FRect;
      const BorderV, BorderH : CFloat) : Boolean; overload; inline;
    function FrameFillOnly(const aRect : TSDL_FRect; const BorderW : CFloat)
      : Boolean; overload; inline;
    function FrameFillOnly(const X, Y, W, H, BorderL, BorderT, BorderR,
      BorderB : CFloat) : Boolean; overload; inline;
    function FrameFillOnly(const X, Y, W, H, BorderV, BorderH : CFloat)
      : Boolean; overload; inline;
    function FrameFillOnly(const X, Y, W, H, BorderW : CFloat) : Boolean;
      overload; inline;


    function FPFrameFillOnly(const aRect : TSDL_FRect;
      BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean; overload;
    function FPFrameFillOnly(const aRect : TSDL_FRect;
      const BorderV, BorderH : CFloat) : Boolean; overload; inline;
    function FPFrameFillOnly(const aRect : TSDL_FRect; const BorderW : CFloat)
      : Boolean; overload; inline;
    function FPFrameFillOnly(const X, Y, W, H, BorderL, BorderT, BorderR,
      BorderB : CFloat) : Boolean; overload; inline;
    function FPFrameFillOnly(const X, Y, W, H, BorderV, BorderH : CFloat)
      : Boolean; overload; inline;
    function FPFrameFillOnly(const X, Y, W, H, BorderW : CFloat) : Boolean;
      overload; inline;
    {<< Draw the fill of an axis-aligned frame without its two 1px borders.

      `BorderW` is the total band width, so the fill uses `BorderW-2`. Sides
      `<=2` draw nothing. `FPFrameFillOnly` delegates to `FrameFillOnly`
      without rounding; it expects pre-rounded inputs.

      @param(aRect Rectangle to draw.)
      @param(X Horizontal position of the top left corner.)
      @param(Y Vertical position of the top left corner.)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(BorderW Border width.)
    }

  {
    Quad[X]: Quadrilateral.
  }

    function QuadUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
    function Quad(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
      overload;
    function Quad(const PArr : TSDLFPointDynArray;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function Quad(const P1, P2, P3, P4 : TSDL_FPoint;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    function Quad(const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;

    function FPQuadUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
    function FPQuad(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
      overload;
    function FPQuad(const PArr : TSDLFPointDynArray;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function FPQuad(const P1, P2, P3, P4 : TSDL_FPoint;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    function FPQuad(const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    {<< Draw a filled quadrilateral and its border with different colors.

      With idxFirst, four contiguous points can be used from a bigger array.

      @warning(Vertices in border will acumulate border opacity because
        `Lines` is used.)

      @param(PArr Array of points.)
      @param(idxFirst First point of the triangle.)

      @param(P1 First point.)
      @param(P2 Second point.)
      @param(P3 Third point.)
      @param(P3 Fourth point.)

      @param(X1 Horizontal coordinate of the first point.)
      @param(Y1 Vertical coordinate of the first point.)
      @param(X2 Horizontal coordinate of the second point.)
      @param(Y2 Vertical coordinate of the second point.)
      @param(X3 Horizontal coordinate of the third point.)
      @param(Y3 Vertical coordinate of the third point.)
      @param(X4 Horizontal coordinate of the fourth point.)
      @param(Y4 Vertical coordinate of the fourth point.)

      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function QuadBorderUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean; inline;
    function QuadBorder(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function QuadBorder(const P1, P2, P3, P4 : TSDL_FPoint) : Boolean;
      overload;
    function QuadBorder(const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat)
      : Boolean; overload;

    function FPQuadBorderUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean; inline;
    function FPQuadBorder(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function FPQuadBorder(const P1, P2, P3, P4 : TSDL_FPoint) : Boolean;
      overload;
    function FPQuadBorder(const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat)
      : Boolean; overload;
    {<< Draw a quadrilateral border with current color.

      With idxFirst, four contiguous points can be used from a bigger array.

      @warning(Vertices in border will acumulate border opacity because
        `Lines` is used.)

      @param(PArr Array of points.)
      @param(idxFirst First point of the triangle.)

      @param(P1 First point.)
      @param(P2 Second point.)
      @param(P3 Third point.)
      @param(P3 Fourth point.)

      @param(X1 Horizontal coordinate of the first point.)
      @param(Y1 Vertical coordinate of the first point.)
      @param(X2 Horizontal coordinate of the second point.)
      @param(Y2 Vertical coordinate of the second point.)
      @param(X3 Horizontal coordinate of the third point.)
      @param(Y3 Vertical coordinate of the third point.)
      @param(X4 Horizontal coordinate of the fourth point.)
      @param(Y4 Vertical coordinate of the fourth point.)
    }

    function QuadFilledUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean; inline;
    function QuadFilled(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function QuadFilled(const P1, P2, P3, P4 : TSDL_FPoint) : Boolean;
      overload;
    function QuadFilled(const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat)
      : Boolean; overload;

    function FPQuadFilledUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean; inline;
    function FPQuadFilled(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function FPQuadFilled(const P1, P2, P3, P4 : TSDL_FPoint) : Boolean;
      overload;
    function FPQuadFilled(const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat)
      : Boolean; overload;
    {<< Draw a filled quadrilateral with current color.

      With idxFirst, four contiguous points can be used from a bigger array.

      @param(PArr Array of points.)
      @param(idxFirst First point of the triangle.)

      @param(P1 First point.)
      @param(P2 Second point.)
      @param(P3 Third point.)
      @param(P3 Fourth point.)

      @param(X1 Horizontal coordinate of the first point.)
      @param(Y1 Vertical coordinate of the first point.)
      @param(X2 Horizontal coordinate of the second point.)
      @param(Y2 Vertical coordinate of the second point.)
      @param(X3 Horizontal coordinate of the third point.)
      @param(Y3 Vertical coordinate of the third point.)
      @param(X4 Horizontal coordinate of the fourth point.)
      @param(Y4 Vertical coordinate of the fourth point.)
    }

    function QuadFillOnlyUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean;
    function QuadFillOnly(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function QuadFillOnly(const P1, P2, P3, P4 : TSDL_FPoint) : Boolean;
      overload;
    function QuadFillOnly(const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat):
      Boolean; overload;

    function FPQuadFillOnlyUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt) : Boolean; inline;
    function FPQuadFillOnly(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0) : Boolean; overload;
    function FPQuadFillOnly(const P1, P2, P3, P4 : TSDL_FPoint) : Boolean;
      overload;
    function FPQuadFillOnly(const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat):
      Boolean; overload;
    {<< Draw the fill of a quadrilateral with current color.

      With idxFirst, four contiguous points can be used from a bigger array.

      @param(PArr Array of points.)
      @param(idxFirst First point of the triangle.)

      @param(P1 First point.)
      @param(P2 Second point.)
      @param(P3 Third point.)
      @param(P3 Fourth point.)

      @param(X1 Horizontal coordinate of the first point.)
      @param(Y1 Vertical coordinate of the first point.)
      @param(X2 Horizontal coordinate of the second point.)
      @param(Y2 Vertical coordinate of the second point.)
      @param(X3 Horizontal coordinate of the third point.)
      @param(Y3 Vertical coordinate of the third point.)
      @param(X4 Horizontal coordinate of the fourth point.)
      @param(Y4 Vertical coordinate of the fourth point.)
    }

  {
    Polygon[X]: Polygon
  }

    function PolygonUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt;
      const BorderC, FillC : TSDL_FColor) : Boolean;
    function Polygon(const PArr : TSDLFPointDynArray; const idxFirst : CInt;
      Count : CInt; const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    function Polygon(const PArr : TSDLFPointDynArray;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;

    function FPPolygonUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt;
      const BorderC, FillC : TSDL_FColor) : Boolean;
    function FPPolygon(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt; Count : CInt;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    function FPPolygon(const PArr : TSDLFPointDynArray;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    {<< Draw a filled polygon and its border with different colors.

      With idxFirst and Count can select which points will be used from a
      bigger array.

      @warning(Vertices will acumulate border opacity because `Lines` is used.)

      @param(PArr Array of points.)
      @param(idxFirst First point of the polygon.)
      @param(Count Number of points of the polygon.
        `0` means until array's end.)

      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function PolygonBorderUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean; inline;
    function PolygonBorder(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;

    function FPPolygonBorderUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean;
    function FPPolygonBorder(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;
    {<< Draw a polygon border with current color.

      With idxFirst and Count can select which points will be used from a
      bigger array.

      @warning(Vertices will acumulate border opacity because `Lines` is used.)

      @param(PArr Array of points.)
      @param(idxFirst First point of the polygon.)
      @param(Count Number of points of the polygon.
        `0` means until array's end.)
    }

    function PolygonFilledUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean;
    function PolygonFilledScanlines(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt; const LineHeight : CFloat = 1) : Boolean;
    function PolygonFilled(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;

    function FPPolygonFilledUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean;
    function FPPolygonFilled(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;
    {<< Draw a filled polygon with current color.

      With idxFirst and Count can select which points will be used from a
      bigger array.

      @param(PArr Array of points.)
      @param(idxFirst First point of the polygon.)
      @param(Count Number of points of the polygon.
        `0` means until array's end.)
    }

    function PolygonFillOnlyUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean;
    function PolygonFillOnlyScanlines(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt; const LineHeight : CFloat = 1) : Boolean;
    function PolygonFillOnly(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;

    function FPPolygonFillOnlyUnsafe(const PArr : TSDLFPointDynArray;
      const idxFirst, Count : CInt) : Boolean;
    function FPPolygonFillOnly(const PArr : TSDLFPointDynArray;
      const idxFirst : CInt = 0; Count : CInt = 0) : Boolean;
    {<< Draw the fill of a polygon with current color.

      With idxFirst and Count can select which points will be used from a
      bigger array.

      @param(PArr Array of points.)
      @param(idxFirst First point of the polygon.)
      @param(Count Number of points of the polygon.
        `0` means until array's end.)
    }

  {
    RegPolyCC[X]: Regular Polygon by its Circumscribed Circle.
  }

    function RegPolyCCVertices(out PArr : TSDLFPointDynArray;
      const X, Y, R : CFloat; const NSides : CInt; Angle : CFloat = 0)
      : Boolean;
    {< Populate `PArr` with the vertices of a Regular Polygon with `NSides`
      defined by it's circumscribed circunference and rotated an `Angle`.

      @param(PArr Array of points returned.)
      @param(X Horizontal position of the center of the circumscribed
        circunference of the regular polygon.)
      @param(Y Vertical position of the center of the circumscribed
        circunference of the regular polygon.)
      @param(R Radious of the circumscribed circunference of the regular
        polygon.)
      @param(NSides Number of sides of the regular polygon.)
      @param(Angle Angle of rotation of the regular polygon.)
    }

    function RegPolyCC(const X, Y, R : CFloat; const NSides : CInt;
      const BorderC, FillC : TSDL_FColor; const Angle : CFloat = 0) : Boolean;
    {< Draw a filled regular polygon and its border with different colors
      described by its circumscribed circunference.

      @warning(Vertices will acumulate border opacity because `Lines` is used.)

      @param(X Horizontal position of the center of the polygon and it's
        circumscribed circunference.)
      @param(Y Vertical position of the center of the polygon and it's
        circumscribed circunference.)
      @param(R Radius of circumscribed circunference.)
      @param(NSides Number of sides of the polygon.)
      @param(Angle Rotation angle of the polygon. `0` first vertex at top.)
      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function RegPolyCCBorder(const X, Y, R : CFloat; const NSides : CInt;
      const Angle : CFloat = 0) : Boolean;
    {< Draw a regular polygon border with current draw color described by
      its circumscribed circunference.

      @warning(Vertices will acumulate border opacity because `Lines` is used.)

      @param(X Horizontal position of the center of the polygon and it's
        circumscribed circunference.)
      @param(Y Vertical position of the center of the polygon and it's
        circumscribed circunference.)
      @param(R Radius of circumscribed circunference.)
      @param(NSides Number of sides of the polygon.)
      @param(Angle Rotation angle of the polygon. `0` first vertex at top.)
    }

    function RegPolyCCFilled(const X, Y, R : CFloat; const NSides : CInt;
      const Angle : CFloat = 0) : Boolean; inline;
    {< Draw a filled regular polygon with current draw color described by
      its circumscribed circunference.

      Uses SDL geometry (no border offset); the centered 1 px border is drawn
      by the border/line path.

      @param(X Horizontal position of the center of the polygon and it's
        circumscribed circunference.)
      @param(Y Vertical position of the center of the polygon and it's
        circumscribed circunference.)
      @param(R Radius of circumscribed circunference.)
      @param(NSides Number of sides of the polygon.)
      @param(Angle Rotation angle of the polygon. `0` first vertex at top.)
    }

    function RegPolyCCFillOnly(const X, Y, R : CFloat; const NSides : CInt;
      const Angle : CFloat = 0) : Boolean;
    {< Draw the fill of a regular polygon with current draw color described by
      its circumscribed circunference.

      Insets the polygon by 0.5 px from each edge (apothem - 0.5, i.e.
      circumradius - 0.5/cos(pi/NSides)) for a centered 1 px border.
      Returns True and draws nothing when there is no fill area
      (`NSides < 3` or inset radius <= 0).

      @param(X Horizontal position of the center of the polygon and it's
        circumscribed circunference.)
      @param(Y Vertical position of the center of the polygon and it's
        circumscribed circunference.)
      @param(R Radius of circumscribed circunference.)
      @param(NSides Number of sides of the polygon.)
      @param(Angle Rotation angle of the polygon. `0` first vertex at top.)
    }

  {
    RegPolySS[X]: Regular Polygon by its Side Length.
  }

    function RegPolySSVertices(out PArr : TSDLFPointDynArray;
      const X, Y, SideSize : CFloat; const NSides : CInt;
      const Angle : CFloat = 0) : Boolean;
    {< Populate `PArr` with the vertices of a Regular Polygon with `NSides`
      defined by Side length and rotated an `Angle`.

      @param(PArr Array of points returned.)
      @param(X Horizontal position of the center of the circumscribed
        circunference of the regular polygon.)
      @param(Y Vertical position of the center of the circumscribed
        circunference of the regular polygon.)
      @param(SideSize Length of the edges of the regular polygon.)
      @param(NSides Number of sides of the regular polygon.)
      @param(Angle Angle of rotation of the regular polygon.)
    }

    function RegPolySS(const X, Y, SideSize : CFloat; const NSides : CInt;
      const BorderC, FillC : TSDL_FColor; const Angle : CFloat = 0) : Boolean;
    {< Draw a filled regular polygon and its border with different colors
      described by its center and side length.

      @warning(Vertices will acumulate border opacity because `Lines` is used.)

      @param(X Horizontal position of the center of the polygon.)
      @param(Y Vertical position of the center of the polygon.)
      @param(SideSize Length of its sides.)
      @param(NSides Number of sides of the polygon.)
      @param(Angle Rotation angle of the polygon. `0` first vertex at top.)
      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function RegPolySSBorder(const X, Y, SideSize : CFloat;
      const NSides : CInt; const Angle : CFloat = 0) : Boolean;
    {< Draw a regular polygon border with current color
      described by its center and side length.

      @warning(Vertices will acumulate border opacity because `Lines` is used.)

      @param(X Horizontal position of the center of the polygon.)
      @param(Y Vertical position of the center of the polygon.)
      @param(SideSize Length of its sides.)
      @param(NSides Number of sides of the polygon.)
      @param(Angle Rotation angle of the polygon. `0` first vertex at top.)
    }

    function RegPolySSFilled(const X, Y, SideSize : CFloat;
      const NSides : CInt; const Angle : CFloat = 0) : Boolean;
    {< Draw a filled regular polygon with current color
      described by its center and side length.

      @param(X Horizontal position of the center of the polygon.)
      @param(Y Vertical position of the center of the polygon.)
      @param(SideSize Length of its sides.)
      @param(NSides Number of sides of the polygon.)
      @param(Angle Rotation angle of the polygon. `0` first vertex at top.)
    }

    function RegPolySSFillOnly(const X, Y, SideSize : CFloat;
      const NSides : CInt; const Angle : CFloat = 0) : Boolean;
    {< Draw the fill of a regular polygon with current color
      described by its center and side length.

      @param(X Horizontal position of the center of the polygon.)
      @param(Y Vertical position of the center of the polygon.)
      @param(SideSize Length of its sides.)
      @param(NSides Number of sides of the polygon.)
      @param(Angle Rotation angle of the polygon. `0` first vertex at top.)
    }

  {
    FPRegPolyCC[X]: Full Pixel Regular Polygon by its Circumscribed Circle.
  }

    function FPRegPolyCC(const X, Y, R : CFloat; const NSides : CInt;
      const BorderC, FillC : TSDL_FColor; const Angle : CFloat = 0) : Boolean;
    {< Draw a filled regular polygon and its border with different colors
      using the full pixel rasterizer. }

    function FPRegPolyCCBorder(const X, Y, R : CFloat; const NSides : CInt;
      const Angle : CFloat = 0) : Boolean;
    {< Draw a regular polygon border with current draw color using the full
      pixel rasterizer. }

    function FPRegPolyCCFilled(const X, Y, R : CFloat; const NSides : CInt;
      const Angle : CFloat = 0) : Boolean;
    {< Draw a filled regular polygon with current draw color using the full
      pixel rasterizer. }

    function FPRegPolyCCFillOnly(const X, Y, R : CFloat; const NSides : CInt;
      const Angle : CFloat = 0) : Boolean;
    {< Draw the fill of a regular polygon with current draw color using the
      full pixel rasterizer. }

  {
    FPRegPolySS[X]: Full Pixel Regular Polygon by its Side Length.
  }

    function FPRegPolySS(const X, Y, SideSize : CFloat; const NSides : CInt;
      const BorderC, FillC : TSDL_FColor; const Angle : CFloat = 0) : Boolean;
    {< Draw a filled regular polygon and its border with different colors
      using the full pixel rasterizer. }

    function FPRegPolySSBorder(const X, Y, SideSize : CFloat;
      const NSides : CInt; const Angle : CFloat = 0) : Boolean;
    {< Draw a regular polygon border with current draw color using the full
      pixel rasterizer. }

    function FPRegPolySSFilled(const X, Y, SideSize : CFloat;
      const NSides : CInt; const Angle : CFloat = 0) : Boolean;
    {< Draw a filled regular polygon with current draw color using the full
      pixel rasterizer. }

    function FPRegPolySSFillOnly(const X, Y, SideSize : CFloat;
      const NSides : CInt; const Angle : CFloat = 0) : Boolean;
    {< Draw the fill of a regular polygon with current draw color using the
      full pixel rasterizer. }

  {
    [FP]Circle[X]: Circle / Circunference.
  }

    procedure CircleVertices(var PArr : TSDLFPointDynArray;
      const X, Y, R : CFloat; var OctPoints : CInt); overload;
    procedure CircleVertices(var PArr : TSDLFPointDynArray;
      const X, Y, R : CFloat); overload;
    {< Return an array of points of a Circle.

      @param(PArr Array of points returned.)
      @param(X Horizontal position of the center of the circunference.)
      @param(Y Vertical position of the center of the circunference.)
      @param(R Radius of the circunference.)
      @param(OctPoints Number of points for every octant of the circle.
        If < 0 the automatic number is selected. It returns the number of
        points actually used, so related outlines can share the same points.
        The 4 parameter overload always uses the automatic number.)
    }

    function Circle(const X, Y, R : CFloat;
      const BorderC, FillC : TSDL_FColor; const OctPoints : CInt = -1)
      : Boolean;
    function FPCircle(const X, Y, R : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean;
    {< Draw a circle and a its circunference with different colors.

      `FPCircle` expects pre-rounded coordinates and rasterizes with the
      integer pixel-circle algorithm adapted to Logical Presentation subpixels
      (the fractional part of `R` is used as a subpixel offset).

      @param(X Horizontal position of the center of the circunference.)
      @param(Y Vertical position of the center of the circunference.)
      @param(R Radius of the circunference.)
      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)

      @param(OctPoints Number of points for every octant of the circle.
        if OctPoints < 0 then automatic number is selected.)
    }

    function CircleBorder(const X, Y, R : CFloat;
      const OctPoints : CInt = -1) : Boolean;
    function FPCircleBorder(const X, Y, R : CFloat) : Boolean;
    {< Draw a circunference with current color.

      `FPCircleBorder` expects pre-rounded coordinates and rasterizes with the
      integer pixel-circle algorithm adapted to Logical Presentation subpixels
      (the fractional part of `R` is used as a subpixel offset).

      @param(X Horizontal position of the center of the circunference.)
      @param(Y Vertical position of the center of the circunference.)
      @param(R Radius of the circunference.)
    }

    function CircleFilled(const X, Y, R : CFloat;
      const OctPoints : CInt = -1) : Boolean; inline;
    function FPCircleFilled(const X, Y, R : CFloat) : Boolean;
    {< Draw a circle with current color.

      `CircleFilled` uses raw geometry (no border offset); the centered 1 px
      border is drawn by the border/line path.

      `FPCircleFilled` expects pre-rounded coordinates and rasterizes with the
      integer pixel-circle algorithm adapted to Logical Presentation subpixels
      (the fractional part of `R` is used as a subpixel offset).

      @param(X Horizontal position of the center of the circle.)
      @param(Y Vertical position of the center of the circle.)
      @param(R Radius of the circle.)
    }

    function CircleFillOnly(const X, Y, R : CFloat;
      const OctPoints : CInt = -1) : Boolean; inline;
    function FPCircleFillOnly(const X, Y, R : CFloat) : Boolean;
    {< Draw the fill of a circle with current color.

      `CircleFillOnly` insets radius by 0.5 px for a centered 1 px border
      (`R - 0.5`) and draws nothing when `RInset <= 0`.

      `FPCircleFillOnly` expects pre-rounded coordinates and rasterizes with
      the integer pixel-circle algorithm adapted to Logical Presentation
      subpixels (the fractional part of `R` is used as a subpixel offset).

      @param(X Horizontal position of the center of the circle.)
      @param(Y Vertical position of the center of the circle.)
      @param(R Radius of the circle.)
    }

  {
    Ellipse[X]: Axis Aligned Ellipse.
  }

    procedure EllipseVertices(var PArr : TSDLFPointDynArray;
      const X, Y, RX, RY : CFloat; var QuadPoints : CInt); overload;
    procedure EllipseVertices(var PArr : TSDLFPointDynArray;
      const X, Y, RX, RY : CFloat); overload;
    {< Return an array of points to draw an Ellipse.

      @param(PArr Array of points returned.)
      @param(X Horizontal position of the center of the circunference.)
      @param(Y Vertical position of the center of the circunference.)
      @param(RX Horizontal radius.)
      @param(RY Vertical radius.)
      @param(QuadPoints Number of points for every quadrant of the ellipse.
        If < 0 the automatic number is selected. It returns the number of
        points actually used, so related outlines can share the same points.
        The 5 parameter overload always uses the automatic number.)
    }

    function Ellipse(const X, Y, RX, RY : CFloat;
      const BorderC, FillC : TSDL_FColor; const QuadPoints : CInt = -1)
      : Boolean;
    function FPEllipse(const X, Y, RX, RY : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean;
    {< Draw a filled Axis Aligned Ellipse and its border with different colors
      described by its center and radii.

      @param(X Horizontal position of the ellipse's center.)
      @param(Y Vertical position of the ellipse's center.)
      @param(RX Horizontal radius of the ellipse.)
      @param(RY Vertical radius of the ellipse.)
      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function EllipseBorder(const X, Y, RX, RY : CFloat;
      const QuadPoints : CInt = -1) : Boolean; overload;
      overload;
    function FPEllipseBorder(const X, Y : CFloat; RX, RY : CFloat) : Boolean;
    {< Draw an Axis Aligned Ellipse border with current draw color
      described by its center and radii.

      @param(X Horizontal position of the ellipse's center.)
      @param(Y Vertical position of the ellipse's center.)
      @param(RX Horizontal radius of the ellipse.)
      @param(RY Vertical radius of the ellipse.)
    }

    function EllipseFilled(const X, Y, RX, RY : CFloat;
      const QuadPoints : CInt = -1) : Boolean; overload;
      overload;
    function FPEllipseFilled(const X, Y : CFloat; RX, RY : CFloat) : Boolean;
    {< Draw a filled Axis Aligned Ellipse with current draw color
      described by its center and radii.

      `EllipseFilled` uses raw geometry (no border offset); the centered 1 px
      border is drawn by the border/line path.

      @param(X Horizontal position of the ellipse's center.)
      @param(Y Vertical position of the ellipse's center.)
      @param(RX Horizontal radius of the ellipse.)
      @param(RY Vertical radius of the ellipse.)
    }

    function EllipseFillOnly(const X, Y : CFloat; RX, RY : CFloat;
      const QuadPoints : CInt = -1) : Boolean;
    function FPEllipseFillOnly(const X, Y : CFloat; RX, RY : CFloat) : Boolean;
    {< Draw the fill of an Axis Aligned Ellipse with current draw color
      described by its center and radii.

      `EllipseFillOnly` insets radii by 0.5 px for a centered 1 px border
      (`RX-0.5`, `RY-0.5`) and draws nothing when an inset radius <= 0.

      @param(X Horizontal position of the ellipse's center.)
      @param(Y Vertical position of the ellipse's center.)
      @param(RX Horizontal radius of the ellipse.)
      @param(RY Vertical radius of the ellipse.)
    }

    function EllipseInRect(const aRect : TSDL_FRect;
      const BorderC, FillC : TSDL_FColor; const QuadPoints : CInt = -1)
      : Boolean; overload; inline;
    function EllipseInRect(const X, Y, W, H : CFloat;
      const BorderC, FillC : TSDL_FColor; const QuadPoints : CInt = -1)
      : Boolean; overload;

    function FPEllipseInRect(const aRect : TSDL_FRect;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function FPEllipseInRect(const X, Y, W, H : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    {<< Draw a filled Axis Aligned Ellipse and its border with different colors
      described by the rectagle where is inside.

      With this functions we can create circles and ellipses with odd diameter,
      if integer coordinates are used.

      @param(aRect Rect where the ellipse is inside)

      @param(X Horizontal position of the top-left corner of the rectangle.)
      @param(Y Vertical position of the top-left corner of the rectangle.)
      @param(W Width of the rectangle or ellipse horizontal diameter.)
      @param(H Height of the rectangle or ellipse vertical diameter.)

      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function EllipseInRectBorder(const aRect : TSDL_FRect;
      const QuadPoints : CInt = -1) : Boolean; overload; inline;
    function EllipseInRectBorder(X, Y, W, H : CFloat;
      const QuadPoints : CInt = -1) : Boolean; overload;

      overload; inline;

    function FPEllipseInRectBorder(const aRect : TSDL_FRect) : Boolean;
      overload; inline;
    function FPEllipseInRectBorder(X, Y, W, H : CFloat) : Boolean; overload;
    {<< Draw an Axis Aligned Ellipse border with current draw color
      described by the rectagle where is inside.

      With this functions we can create circles and ellipses with odd diameter,
      if integer coordinates are used.

      @param(X Horizontal position of the top-left corner of the rectangle.)
      @param(Y Vertical position of the top-left corner of the rectangle.)
      @param(W Width of the rectangle or ellipse horizontal diameter.)
      @param(H Height of the rectangle or ellipse vertical diameter.)

      @param(aRect Rect where the ellipse is inside)
    }

    function EllipseInRectFilled(const aRect : TSDL_FRect;
      const QuadPoints : CInt = -1) : Boolean; overload; inline;
    function EllipseInRectFilled(X, Y, W, H : CFloat;
      const QuadPoints : CInt = -1) : Boolean; overload;

      overload; inline;

    function FPEllipseInRectFilled(const aRect : TSDL_FRect) : Boolean;
      overload; inline;
    function FPEllipseInRectFilled(X, Y, W, H : CFloat) : Boolean; overload;
    {<< Draw a filled Axis Aligned Ellipse with current draw color
      described by the rectagle where is inside.

      With this functions we can create circles and ellipses with odd diameter,
      if integer coordinates are used.

      @param(X Horizontal position of the top-left corner of the rectangle.)
      @param(Y Vertical position of the top-left corner of the rectangle.)
      @param(W Width of the rectangle or ellipse horizontal diameter.)
      @param(H Height of the rectangle or ellipse vertical diameter.)

      @param(aRect Rect where the ellipse is inside)
    }

    function EllipseInRectFillOnly(const aRect : TSDL_FRect;
      const QuadPoints : CInt = -1) : Boolean; overload; inline;
    function EllipseInRectFillOnly(X, Y, W, H : CFloat;
      const QuadPoints : CInt = -1) : Boolean; overload;

      overload; inline;

    function FPEllipseInRectFillOnly(const aRect : TSDL_FRect) : Boolean;
      overload; inline;
    function FPEllipseInRectFillOnly(X, Y, W, H : CFloat) : Boolean; overload;
    {<< Draw the fill of an Axis Aligned Ellipse with current draw color
      described by the rectagle where is inside.

      With this functions we can create circles and ellipses with odd diameter,
      if integer coordinates are used.

      @param(X Horizontal position of the top-left corner of the rectangle.)
      @param(Y Vertical position of the top-left corner of the rectangle.)
      @param(W Width of the rectangle or ellipse horizontal diameter.)
      @param(H Height of the rectangle or ellipse vertical diameter.)

      @param(aRect Rect where the ellipse is inside)
    }

  {
    RingC[E]: Ring (frame) between two concentric circles / ellipses.
  }

    function RingC(const X, Y, R, Thickness : CFloat;
      const BorderC, FillC : TSDL_FColor; const OctPoints : CInt = -1)
      : Boolean;
    {< Draw a ring (circular frame) with border and fill colors.

      The ring is the band between the circle of radius `R` and the concentric
      circle of radius `R - Thickness`. If `Thickness >= R` the whole circle is
      filled.

      @param(X Horizontal position of the center.)
      @param(Y Vertical position of the center.)
      @param(R Outer radius.)
      @param(Thickness Width of the ring band.)
      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
      @param(OctPoints Number of points for every octant of the circle.
        if OctPoints < 0 then automatic number is selected.)
    }

    function RingCBorder(const X, Y, R, Thickness : CFloat;
      const OctPoints : CInt = -1) : Boolean;
    {< Draw the outer and inner circumferences of a ring with current color.

      The inner circumference is skipped when `R - Thickness <= 0`.
    }

    function RingCFilled(const X, Y, R, Thickness : CFloat;
      const OctPoints : CInt = -1) : Boolean;
    {< Draw the whole ring band with current color.

      Uses a triangle strip between both outlines, so there is no overdraw.
    }

    function RingCFillOnly(const X, Y, R, Thickness : CFloat;
      const OctPoints : CInt = -1) : Boolean;
    {< Draw the fill of a ring with current color.

      Insets the outer outline and outsets the inner one by 0.5 px for a
      centered 1 px border.
    }

    function RingE(const X, Y, RX, RY, ThicknessX, ThicknessY : CFloat;
      const BorderC, FillC : TSDL_FColor; const QuadPoints : CInt = -1)
      : Boolean;
    {< Draw a ring (elliptical frame) with border and fill colors.

      The ring is the band between the ellipse of radii `RX`, `RY` and the
      concentric ellipse of radii `RX - ThicknessX`, `RY - ThicknessY`. If an
      inner radius is <= 0 the whole ellipse is filled.

      @param(X Horizontal position of the center.)
      @param(Y Vertical position of the center.)
      @param(RX Outer horizontal radius.)
      @param(RY Outer vertical radius.)
      @param(ThicknessX Ring width along the horizontal axis.)
      @param(ThicknessY Ring width along the vertical axis.)
      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
      @param(QuadPoints Number of points for every quadrant of the ellipse.
        if QuadPoints < 0 then automatic number is selected.)
    }

    function RingEBorder(const X, Y, RX, RY, ThicknessX, ThicknessY : CFloat;
      const QuadPoints : CInt = -1) : Boolean;
    {< Draw the outer and inner borders of an elliptical ring with current
      color.

      The inner border is skipped when an inner radius is <= 0.
    }

    function RingEFilled(const X, Y, RX, RY, ThicknessX, ThicknessY : CFloat;
      const QuadPoints : CInt = -1) : Boolean;
    {< Draw the whole elliptical ring band with current color.

      Uses a triangle strip between both outlines, so there is no overdraw.
    }

    function RingEFillOnly(const X, Y, RX, RY, ThicknessX, ThicknessY : CFloat;
      const QuadPoints : CInt = -1) : Boolean;
    {< Draw the fill of an elliptical ring with current color.

      Insets the outer outline and outsets the inner one by 0.5 px for a
      centered 1 px border.
    }

  {
    ArcC[E]: Circular / Elliptical Arc.
  }

    procedure ArcCVertices(var PArr : TSDLFPointDynArray;
      const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1);
    procedure ArcEVertices(var PArr : TSDLFPointDynArray;
      const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1);
    {< Return the centerline points of a circular / elliptical arc.

      Angles are in radians, `0` points to +X and positive angles go
      counter-clockwise on screen. `CounterClockwise` selects the sweep
      direction; equal angles return an empty array and exact full turns keep
      all segments. Radii are used as absolute values.

      @param(X Horizontal position of the center.)
      @param(Y Vertical position of the center.)
      @param(R Radius of the circle.)
      @param(RX Horizontal radius of the ellipse.)
      @param(RY Vertical radius of the ellipse.)
      @param(StartAngle Start angle of the arc.)
      @param(EndAngle End angle of the arc.)
      @param(CounterClockwise If @True the arc sweeps counter-clockwise.)
      @param(OctPoints Additional points per octant for circles. If < 0 the
        automatic density is used.)
      @param(QuadPoints Additional points per quadrant for ellipses. If < 0
        the automatic density is used.)
    }

    function ArcC(const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const Thickness : CFloat = 1;
      const OctPoints : CInt = -1) : Boolean;
    function ArcE(const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const Thickness : CFloat = 1;
      const QuadPoints : CInt = -1) : Boolean;
    {< Draw a circular / elliptical arc with current color.

      The stroke is centered on the curve with uniform normal thickness, flat
      ends and is drawn as geometry (follows Logical Presentation). A sweep
      of `0`, non-positive radii or `Thickness <= 0` draw nothing.

      @param(X Horizontal position of the center.)
      @param(Y Vertical position of the center.)
      @param(R Radius of the circle.)
      @param(RX Horizontal radius of the ellipse.)
      @param(RY Vertical radius of the ellipse.)
      @param(StartAngle Start angle in radians.)
      @param(EndAngle End angle in radians.)
      @param(CounterClockwise If @True the arc sweeps counter-clockwise.)
      @param(Thickness Centered stroke width.)
      @param(OctPoints Additional points per octant for circles. If < 0 the
        automatic density is used.)
      @param(QuadPoints Additional points per quadrant for ellipses. If < 0
        the automatic density is used.)
    }

    function FPArcC(const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True) : Boolean;
    function FPArcE(const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True) : Boolean;
    {< Draw a circular / elliptical arc with current color using the full
      pixel rasterizer.

      The drawn pixels are those of `FPCircleBorder`/`FPEllipseBorder` inside
      the angular sweep: Jesko's circle algorithm and Zingl's ellipse
      algorithm respectively, with a 1 px width and without rounding the
      coordinates. Angles follow `ArcC`/`ArcE`, both endpoints are included
      and a full turn delegates to the border. Radii below `1` or a zero
      sweep draw nothing.

      @param(X Horizontal position of the center.)
      @param(Y Vertical position of the center.)
      @param(R Radius of the circle.)
      @param(RX Horizontal radius of the ellipse.)
      @param(RY Vertical radius of the ellipse.)
      @param(StartAngle Start angle in radians.)
      @param(EndAngle End angle in radians.)
      @param(CounterClockwise If @True the arc sweeps counter-clockwise.)
    }

  {
    SegmentC[E]: Circular / Elliptical Segment (arc and its chord).
  }

    procedure SegmentCVertices(var PArr : TSDLFPointDynArray;
      const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1);
    procedure SegmentEVertices(var PArr : TSDLFPointDynArray;
      const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1);
    {< Return the polygon points of a circular / elliptical segment.

      Angles, radii normalization and sampling follow `ArcC`/`ArcE`. The array
      contains the arc points without repeating the first one; the chord that
      closes the segment is implicit for `Polygon*`. Exact full turns omit the
      duplicated endpoint. Degenerate inputs return an empty array.

      @param(PArr Segment polygon points.)
      @param(X Horizontal position of the center.)
      @param(Y Vertical position of the center.)
      @param(R Radius of the circle.)
      @param(RX Horizontal radius of the ellipse.)
      @param(RY Vertical radius of the ellipse.)
      @param(StartAngle Start angle in radians.)
      @param(EndAngle End angle in radians.)
      @param(CounterClockwise If @True the arc sweeps counter-clockwise.)
      @param(OctPoints Additional points per octant for circles. If < 0 the
        automatic density is used.)
      @param(QuadPoints Additional points per quadrant for ellipses. If < 0
        the automatic density is used.)
    }

    function SegmentCBorder(const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1) : Boolean;
    function SegmentCFilled(const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1) : Boolean;
    function SegmentCFillOnly(const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1) : Boolean;
    function SegmentEBorder(const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1) : Boolean;
    function SegmentEFilled(const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1) : Boolean;
    function SegmentEFillOnly(const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1) : Boolean;
    {< Draw a circular / elliptical segment with current color.

      `Border` draws the arc and its chord with `PolygonBorder`, `Filled`
      fills the segment polygon with `PolygonFilled` and `FillOnly` fills it
      with a triangle fan from the chord midpoint (`ArcFanFilled`) without
      scanline overdraw. An exact full turn delegates to
      `Circle*`/`Ellipse*`. Degenerate sweeps or non-positive radii draw
      nothing.
    }

    function SegmentC(const X, Y, R, StartAngle, EndAngle : CFloat;
      const BorderC, FillC : TSDL_FColor;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1) : Boolean;
    function SegmentE(const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const BorderC, FillC : TSDL_FColor;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1) : Boolean;
    {< Draw a circular / elliptical segment with border and fill colors.

      Follows the `Circle`/`Ellipse` color rules: equal colors use only the
      filled path and non-transparent fill is drawn before the border.
    }

  {
    SectorC[E]: Circular / Elliptical Sector (arc and two radii).
  }

    procedure SectorCVertices(var PArr : TSDLFPointDynArray;
      const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1);
    procedure SectorEVertices(var PArr : TSDLFPointDynArray;
      const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1);
    {< Return the polygon points of a circular / elliptical sector.

      The first point is the center followed by the arc points from start to
      end. Angles, radii normalization, sampling and full-turn duplicate
      removal follow `SegmentCVertices`/`SegmentEVertices`. Degenerate inputs
      return an empty array.

      @param(PArr Sector polygon points, starting with the center.)
      @param(X Horizontal position of the center.)
      @param(Y Vertical position of the center.)
      @param(R Radius of the circle.)
      @param(RX Horizontal radius of the ellipse.)
      @param(RY Vertical radius of the ellipse.)
      @param(StartAngle Start angle in radians.)
      @param(EndAngle End angle in radians.)
      @param(CounterClockwise If @True the arc sweeps counter-clockwise.)
      @param(OctPoints Additional points per octant for circles. If < 0 the
        automatic density is used.)
      @param(QuadPoints Additional points per quadrant for ellipses. If < 0
        the automatic density is used.)
    }

    function SectorCBorder(const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1) : Boolean;
    function SectorCFilled(const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1) : Boolean;
    function SectorCFillOnly(const X, Y, R, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1) : Boolean;
    function SectorEBorder(const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1) : Boolean;
    function SectorEFilled(const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1) : Boolean;
    function SectorEFillOnly(const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1) : Boolean;
    {< Draw a circular / elliptical sector with current color.

      `Border` draws the arc and both radii with `PolygonBorder`; `Filled`
      and `FillOnly` use a triangle fan from the center (`ArcFanFilled`). An
      exact full turn delegates to `Circle*`/`Ellipse*`. Degenerate sweeps
      or non-positive radii draw nothing.
    }

    function SectorC(const X, Y, R, StartAngle, EndAngle : CFloat;
      const BorderC, FillC : TSDL_FColor;
      const CounterClockwise : Boolean = True;
      const OctPoints : CInt = -1) : Boolean;
    function SectorE(const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
      const BorderC, FillC : TSDL_FColor;
      const CounterClockwise : Boolean = True;
      const QuadPoints : CInt = -1) : Boolean;
    {< Draw a circular / elliptical sector with border and fill colors.

      Follows the `Circle`/`Ellipse` color rules: equal colors use only the
      filled path and non-transparent fill is drawn before the border.
    }

  {
    RndRect[x]: Axis aligned rectangle with rounded corners.
  }

    function RndRectCFilled(const aRect : TSDL_FRect; const R : CFloat)
      : Boolean; overload; inline;
    function RndRectCFilled(X, Y, W, H, R : CFloat) : Boolean; overload;
    {<< Draw a filled Axis Aligned Rectangle with rounded corners with a
      Circle.

      @param(aRect Rectangle to Draw.)
      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(R Radius of the corners.)
    }

    function RndRectEFilled(const aRect : TSDL_FRect; const RX, RY : CFloat)
      : Boolean; overload; inline;
    function RndRectEFilled(X, Y, W, H, RX, RY : CFloat) : Boolean; overload;
    {<< Draw a filled Axis Aligned Rectangle with rounded corners with an
      Ellipse.

      @param(aRect Rectangle to Draw.)
      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(RX Radius of the corners in the X axis.)
      @param(RY Radius of the corners in the Y axis.)
    }

    function RndRectCBorder(const aRect : TSDL_FRect; const R : CFloat)
      : Boolean; overload; inline;
    function RndRectCBorder(X, Y, W, H, R : CFloat) : Boolean; overload;
    {<< Draw the border of an Axis Aligned Rectangle with rounded corners
      with a Circle.

      @param(aRect Rectangle to Draw.)
      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(R Radius of the corners.)
    }

    function RndRectCFillOnly(const aRect : TSDL_FRect; const R : CFloat)
      : Boolean; overload; inline;
    function RndRectCFillOnly(X, Y, W, H, R : CFloat) : Boolean; overload;
    {<< Draw the fill of an Axis Aligned Rectangle with rounded corners with
      a Circle, without its border.

      @param(aRect Rectangle to Draw.)
      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(R Radius of the corners.)
    }

    function RndRectC(const aRect : TSDL_FRect; const R : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function RndRectC(X, Y, W, H, R : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    {<< Draw a filled Axis Aligned Rectangle with rounded corners with a
      Circle and its border with different colors.

      @param(aRect Rectangle to Draw.)
      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(R Radius of the corners.)
      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function RndRectEBorder(const aRect : TSDL_FRect; const RX, RY : CFloat)
      : Boolean; overload; inline;
    function RndRectEBorder(X, Y, W, H, RX, RY : CFloat) : Boolean; overload;
    {<< Draw the border of an Axis Aligned Rectangle with rounded corners
      with an Ellipse.

      @param(aRect Rectangle to Draw.)
      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(RX Radius of the corners in the X axis.)
      @param(RY Radius of the corners in the Y axis.)
    }

    function RndRectEFillOnly(const aRect : TSDL_FRect; const RX, RY : CFloat)
      : Boolean; overload; inline;
    function RndRectEFillOnly(X, Y, W, H, RX, RY : CFloat) : Boolean; overload;
    {<< Draw the fill of an Axis Aligned Rectangle with rounded corners with
      an Ellipse, without its border.

      @param(aRect Rectangle to Draw.)
      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(RX Radius of the corners in the X axis.)
      @param(RY Radius of the corners in the Y axis.)
    }

    function RndRectE(const aRect : TSDL_FRect; const RX, RY : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function RndRectE(X, Y, W, H, RX, RY : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    {<< Draw a filled Axis Aligned Rectangle with rounded corners with an
      Ellipse and its border with different colors.

      @param(aRect Rectangle to Draw.)
      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)
      @param(RX Radius of the corners in the X axis.)
      @param(RY Radius of the corners in the Y axis.)
      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function FPRndRectC(const aRect : TSDL_FRect; const R : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function FPRndRectC(const X, Y, W, H, R : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    {<< Draw a filled Axis Aligned Rectangle with rounded corners with a Circle
      and its border with different colors.

      @param(aRect Rectangle to Draw.)

      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)

      @param(R Radius of the corners.)

      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function FPRndRectCBorder(const aRect : TSDL_FRect; const R : CFloat)
      : Boolean; overload; inline;
    function FPRndRectCBorder(X, Y, W, H, R : CFloat) : Boolean; overload;
    {<< Draw the border of a Axis Aligned Rectangle with rounded corners
      with a Circle.

      @param(aRect Rectangle to Draw.)

      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)

      @param(R Radius of the corners.)
    }

    function FPRndRectCFilled(const aRect : TSDL_FRect; const R : CFloat)
      : Boolean; overload; inline;
    function FPRndRectCFilled(X, Y, W, H, R : CFloat) : Boolean; overload;
    {<< Draw the border of a Axis Aligned Rectangle with rounded corners
      with a Circle.

      @param(aRect Rectangle to Draw.)

      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)

      @param(R Radius of the corners.)
    }

    function FPRndRectCFillOnly(const aRect : TSDL_FRect; const R : CFloat)
      : Boolean; overload; inline;
    function FPRndRectCFillOnly(X, Y, W, H, R : CFloat) : Boolean; overload;
    {<< Draw the border of a Axis Aligned Rectangle with rounded corners
      with a Circle.

      @param(aRect Rectangle to Draw.)

      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)

      @param(R Radius of the corners.)
    }

    function FPRndRectE(const aRect : TSDL_FRect; const RX, RY : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload; inline;
    function FPRndRectE(const X, Y, W, H, RX, RY : CFloat;
      const BorderC, FillC : TSDL_FColor) : Boolean; overload;
    {<< Draw a filled Axis Aligned Rectangle with rounded corners with an
      Ellipse and its border with different colors.

      @param(aRect Rectangle to Draw.)

      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)

      @param(RX Radius of the corners in the X axis.)
      @param(RY Radius of the corners in the Y axis.)

      @param(BorderC Color of the border.)
      @param(FillC Color for fill.)
    }

    function FPRndRectEBorder(const aRect : TSDL_FRect; const RX, RY : CFloat)
      : Boolean; overload; inline;
    function FPRndRectEBorder(X, Y, W, H, RX, RY : CFloat) : Boolean; overload;
    {<< Draw the border of Axis Aligned Rectangle with rounded corners with an
      Ellipse.

      @param(aRect Rectangle to Draw.)

      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)

      @param(RX Radius of the corners in the X axis.)
      @param(RY Radius of the corners in the Y axis.)
    }

    function FPRndRectEFilled(const aRect : TSDL_FRect; const RX, RY : CFloat)
      : Boolean; overload; inline;
    function FPRndRectEFilled(X, Y, W, H, RX, RY : CFloat) : Boolean; overload;
    {<< Draw a filled Axis Aligned Rectangle with rounded corners with an
      Ellipse.

      @param(aRect Rectangle to Draw.)

      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)

      @param(RX Radius of the corners in the X axis.)
      @param(RY Radius of the corners in the Y axis.)
    }

    function FPRndRectEFillOnly(const aRect : TSDL_FRect; const RX, RY : CFloat)
      : Boolean; overload; inline;
    function FPRndRectEFillOnly(X, Y, W, H, RX, RY : CFloat) : Boolean; overload;
    {<< Draw the fill of a Axis Aligned Rectangle with rounded corners with an
      Ellipse.

      @param(aRect Rectangle to Draw.)

      @param(X Horizontal position of the top left "corner".)
      @param(Y Vertical position of the top left "corner".)
      @param(W Width of the rectangle.)
      @param(H Height of the rectangle.)

      @param(RX Radius of the corners in the X axis.)
      @param(RY Radius of the corners in the Y axis.)
    }

  {
    DebugText[F]
  }
    // ToDo: ¿Overload with the same name?
    function DebugText(const X, Y : CFloat; const aStr : String) : Boolean;
      inline;
    function DebugTextF(const X, Y : CFloat; const aFmtStr : String;
      const Args : Array of Const) : Boolean;

  end;

implementation

const
  kSin45 = SqRt(2) * 0.5; //< Sin(45 degrees).

{ Circumscribed circle radius of a regular polygon with a known side length. }
function RegPolyCircumRadiusFromSide(const NSides : CInt;
  const SideL: Double): Double; inline;
begin
  Result := SideL * 0.5 * Cosecant(Pi / NSides);
end;

// Create

constructor cCHXSDL3Renderer.Create(const PSDLWindow : PSDL_Window;
  const Drivers : PAnsiChar);
begin
  if not Assigned(PSDLWindow) then
  begin
    SDL_SetError(PAnsiChar(rsCHXSDL3RendererNilError), ['PSDLWindow']);
    raise Exception.CreateFmt(rsCHXSDL3RendererNilError, ['PSDLWindow']);
  end;

  Self.Create(SDL_CreateRenderer(PSDLWindow, Drivers), True);
end;

constructor cCHXSDL3Renderer.Create(const PSDLRenderer : PSDL_Renderer;
  const FreeOnDestroy : Boolean);
begin
  if not Assigned(PSDLRenderer) then
  begin
    SDL_SetError(PAnsiChar(rsCHXSDL3RendererNilError), ['PSDLRenderer']);
    raise Exception.CreateFmt(rsCHXSDL3RendererNilError, ['PSDLRenderer']);
  end;
  inherited Create;

  SDLRenderer := PSDLRenderer;
  FreeRenderer := FreeOnDestroy;

  // Circle configuration
  MinOctCircleVertices := 0;
  MaxOctCircleVertices := 7;
  AutoOctCircleVerticesRatio := {2 * } Pi / 8;

  // Setting initial default BlendMode
  PrevBlendMode := SDL_BLENDMODE_BLEND;
  SDL_SetRenderDrawBlendMode(SDLRenderer, SDL_BLENDMODE_BLEND);

  SetLength(ColorStack, 1);
  SetDrawColor(1);
end;

destructor cCHXSDL3Renderer.Destroy;
begin
  if FreeRenderer then
    SDL_DestroyRenderer(SDLRenderer);

  inherited;
end;

{
  In an attempt to keep organized, implementations are in files to be
  included in `CHXSDL3Renderer` directory.
}
{$include 'CHXSDL3Renderer/Auxiliar.inc'}
{$include 'CHXSDL3Renderer/Color.inc'}
{$include 'CHXSDL3Renderer/Clear.inc'}

function cCHXSDL3Renderer.RenderTexture(aTexture: PSDL_Texture;
  aSrcRect: PSDL_FRect; aDstRect: PSDL_FRect): Boolean;
begin
  Result := SDL_RenderTexture(SDLRenderer, aTexture, aSrcRect, aDstRect);
end;

{$include 'CHXSDL3Renderer/Point.inc'}
{$include 'CHXSDL3Renderer/Line.inc'}
{$include 'CHXSDL3Renderer/Triangle.inc'}
{$include 'CHXSDL3Renderer/Rect.inc'}
{$include 'CHXSDL3Renderer/Frame.inc'}
{$include 'CHXSDL3Renderer/Quad.inc'}
{$include 'CHXSDL3Renderer/Polygon.inc'}
{$include 'CHXSDL3Renderer/RegPoly.inc'}
{$include 'CHXSDL3Renderer/Circle.inc'}
{$include 'CHXSDL3Renderer/Ellipse.inc'}
{$include 'CHXSDL3Renderer/Ring.inc'}
{$include 'CHXSDL3Renderer/Arc.inc'}
{$include 'CHXSDL3Renderer/Segment.inc'}
{$include 'CHXSDL3Renderer/Sector.inc'}
{$include 'CHXSDL3Renderer/RndRect.inc'}

// DebugText[F]

function cCHXSDL3Renderer.DebugText(const X, Y : CFloat; const aStr : String)
  : Boolean;
begin
  Result := SDL_RenderDebugText(Self.SDLRenderer, X, Y, PAnsiChar(aStr));
end;

function cCHXSDL3Renderer.DebugTextF(const X, Y : CFloat;
  const aFmtStr : String; const Args : Array of Const) : Boolean;
begin
  // It's not that easy :,-(
  // Result := SDL_RenderDebugTextFormat(Self.SDLRenderer, X, Y,
  //   PAnsiChar(aStr), Args);
  Result := SDL_RenderDebugText(Self.SDLRenderer, X, Y,
  PAnsiChar(Format(aFmtStr, Args)));
end;

end.
{< This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 3 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 59 Temple Place - Suite 330, Boston,
  MA 02111-1307, USA.
}
