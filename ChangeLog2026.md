# ChangeLog 2026

## 2026-12-19 18:40

Add FPArcC/FPArcE full pixel arcs

### `Classes/ucCHXSDL3Renderer.pas`
- Add `TFPArcFilter` and protected FP arc helpers: angular filter, filtered
  point/mirror/rect drawing and shared border rasterizers.
- Add `FPArcC`/`FPArcE`: 1 px arcs with the pixels of
  `FPCircleBorder`/`FPEllipseBorder` inside the sweep, without rounding
  coordinates and without thickness.

### `Classes/CHXSDL3Renderer/Arc.inc`
- Implement the angular filter (geometric angle, endpoints included through
  `SameValue`), the filtered drawing helpers and `FPArcC`/`FPArcE`.

### `Classes/CHXSDL3Renderer/Circle.inc`, `Classes/CHXSDL3Renderer/Ellipse.inc`
- Split `FPCircleBorder`/`FPEllipseBorder` into their guards plus shared
  `FPCircleBorderRaster`/`FPEllipseBorderRaster` loops. The unfiltered path
  keeps the original output.

### `Tests/Headless/PrimitiveTests/uPrimPixelArc.pas`, `uSmokeArc.pas`
- Add FP arc cases: full turn equality with the borders, masked
  subset/coverage checks for partial, fractional, non-aligned and clockwise
  sweeps, degenerate inputs and smoke limits.

### `Tests/Primitives/TestArc.pas`, `TestCircle.pas`, `TestRing.pas`
- Update the visual tests: FP arc drawing, shape combinations and a
  draw/fill mode split for rings.

### Docs
- Update `CheatSheet.md`.

## 2026-12-19 15:53

Add RingC/RingE primitives and shared vertex densities

### `Classes/ucCHXSDL3Renderer.pas`
- Add `RingC`/`RingE` with `Border`, `Filled` and `FillOnly` variants: a
  circular/elliptical frame defined by the outer radii and independent X/Y
  band thickness.
- Add protected `RingBandFilled` helper: triangle strip between two matching
  outlines, so the band has no overdraw.
- Add protected `CircleOctPoints`/`EllipseQuadPoints` density resolvers.
- `CircleVertices`/`EllipseVertices` now take `var OctPoints`/`var QuadPoints`
  and return the density actually used; add overloads without the density
  parameter.

### `Classes/CHXSDL3Renderer/Ring.inc`
- Implement the ring primitives. `Border`, `Filled` and `FillOnly` share the
  density resolved from the nominal outer outline; `FillOnly` insets the outer
  outline and outsets the inner one by 0.5 px. A band with an inner radius
  <= 0 draws a full circle/ellipse.

### `Classes/CHXSDL3Renderer/Circle.inc`, `Classes/CHXSDL3Renderer/Ellipse.inc`
- Move density resolution to the new helpers and update the vertex generators
  and their callers.

### `Tests/Headless`
- Add `TestHeadlessRing` with pixel and smoke suites (`uPrimPixelRing`,
  `uSmokeRing`) covering the band, both borders, fill-only, degenerate
  thicknesses, translucent no-overdraw, the `var` density API and the
  shared-density equality between `RingCBorder` and `CircleBorder`.
- Hook the suite into `run_tests.sh`, `RunTests.bat`, `SmokePrimitives` and
  `TestPrimitivesPixels`.

### `Tests/Primitives/TestRing.pas`
- Add an interactive visual test for `RingC`/`RingE` with adjustable radii,
  independent X/Y border widths and per-primitive draw mode.

### Docs
- Update `CheatSheet.md` and `Tests/Readme.md`.

## 2026-12-19 13:09

Add SegmentC/E and SectorC/E renderer primitives

### `Classes/ucCHXSDL3Renderer.pas`
- Declare `SegmentC`/`SegmentE` (arc plus chord) and `SectorC`/`SectorE`
  (arc plus two radii) with `Border`, `Filled`, `FillOnly`, vertex helpers and
  colored overloads.
- Add `ArcIsFullSweep`, `ArcShapeCanDraw` and `ArcFanFilled` protected helpers
  and include the new `Segment.inc` and `Sector.inc` implementations.

### `Classes/CHXSDL3Renderer/Segment.inc`
- Implement segment vertices, border (`PolygonBorder`), fill
  (`PolygonFilled`) and fill-only as a triangle fan from the chord midpoint
  (`ArcFanFilled`).
- Normalize radii and full turns; full turns delegate to `Circle*`/`Ellipse*`.

### `Classes/CHXSDL3Renderer/Sector.inc`
- Implement sector vertices starting at the center, border
  (`PolygonBorder`), direct triangle-fan fill and fill-only (`ArcFanFilled`)
  from the center.
- Normalize radii and full turns; full turns delegate to `Circle*`/`Ellipse*`.

### `Classes/CHXSDL3Renderer/Arc.inc`
- Add `ArcIsFullSweep`, `ArcShapeCanDraw` and `ArcFanFilled` helpers.

### `Tests/Headless`
- Add `TestHeadlessSegment.pas`, `TestHeadlessSector.pas` and their
  `uPrimPixelSegment.pas`, `uPrimPixelSector.pas`, `uSmokeSegment.pas` and
  `uSmokeSector.pas` units, including fill-only fan coverage and uniform
  alpha checks.
- Register both suites in `run_tests.sh` and `RunTests.bat`, and both families
  in `SmokePrimitives.pas` and `TestPrimitivesPixels.pas`.

### `Tests/Primitives`
- Add interactive visual tests `TestSegment.pas` and `TestSector.pas`.

### Documentation
- Document both primitive families in `CheatSheet.md`, update suite lists in
  `README.md` and `Tests/Readme.md`, and refresh pending items in `ToDo.md`.

## 2026-12-19 11:08

Add ArcC/ArcE renderer primitives and headless arc tests

### `Classes/ucCHXSDL3Renderer.pas`, `Classes/CHXSDL3Renderer/Arc.inc`
- Add `ArcC`/`ArcE` to draw circular and elliptical arcs as centered
  triangle-strip bands (geometry, uniform normal thickness, flat ends).
- Add `ArcCVertices`/`ArcEVertices` returning centerline polylines for
  reuse by future sector/pie primitives.
- Angles in radians with `0` on +X and positive counter-clockwise on screen;
  support direction selection, angle wrapping, full turns, absolute radii,
  automatic/explicit point density and off-screen/huge-radius handling.

### `Tests/Headless`
- Add `uPrimPixelArc.pas`, `uSmokeArc.pas` and `TestHeadlessArc.pas`.
- Register the Arc family in `run_tests.sh`, `RunTests.bat`,
  `SmokePrimitives.pas` and `TestPrimitivesPixels.pas`.
- Update `Tests/Headless/CHXTests` submodule to `2de6378` (no-Sigma
  `SameValue` overloads).

### `Tests/Primitives/TestArc.pas`
- Add interactive visual test for `ArcC`/`ArcE` with centered circle/ellipse
  toggle, radius and angle controls and a draw-mode selector prepared for
  future `FPArc*` variants.

### Documentation
- Document arc API and semantics in `CheatSheet.md`.
- List `TestHeadlessArc.pas` in `README.md` and `Tests/Readme.md`.

## 2026-12-19 09:24

Complete cCHXSDL3TextEdit with selection, clipboard and key capture

### `Classes/ucCHXSDL3TextEdit.pas`
- Add text selection (anchor + cursor) with `SelectionStart`/`SelectionEnd`,
  `SelectedText`, `SelectAll`, `ClearSelection` and a configurable `SelColor`
  highlight drawn behind the visible text.
- Mouse selection: click places the cursor, dragging extends it, Shift+click
  extends from the anchor. Keyboard selection: Shift+arrows/Home/End; plain
  moves collapse it; Ctrl+A selects all.
- Backspace, Delete and text input replace the selection. Add Ctrl+C, Ctrl+X
  and Ctrl+V through the SDL clipboard (freed with `SDL_free`).
- Capture printable key down/up events (any modifier, including Shift and
  AltGr), text input and text editing while focused, so they do not reach
  other components or the engine. Escape, Tab and function keys still pass.
- Clamp `CursorPos`, keep the horizontal scroll following the cursor and
  restore selection state on focus changes.

### `ucCHXSDL3Engine.pas`
- Do not dispatch keyboard/text events that were already handled to the rest
  of components (mouse dispatch is unchanged).

### `Tests/Headless/TestTextEdit.pas`
- New headless CHXTests suite covering creation, UTF-8 helpers, keyboard and
  mouse selection, editing, clipboard, key capture, cursor visibility with
  long text, selection drawing and editing without a font.

### `Tests/Headless/TestComponentsSetup.pas`
- Add a dispatch test with an injected key event: a component that handles it
  stops the event from reaching the other components.

### `Tests/Components/TestTextEditVisual.pas`
- New interactive visual test with `--snapshot` support for basic editing,
  long-text scrolling, selection, focus borders and an empty field.

### `Tests/Headless/run_tests.sh`, `Tests/Headless/RunTests.bat`
- Register `TestTextEdit`.

### `README.md`, `Tests/Readme.md`, `CheatSheet.md`
- Document the completed text edit and list the new headless and visual tests.

## 2026-12-19 00:46

Complete TSDL_Rect helpers, integer lists and TypeHelpers tests

### `Units/uCHXSDL3TypeHelpers.pas`
- `TSDLRectH` now mirrors `TSDLFRectH` with `CInt`: `Normalize`,
  `Normalized`, `Shrink`, `ToString`, `ToStringFmt` and `FromString`.
- Add exact `operator =` for `TSDL_Rect`, the `SDLRect(X, Y, W, H)` creation
  function and an implicit `TSDL_Rect` -> `TSDL_FRect` conversion (the reverse
  float -> integer conversion is intentionally not provided).
- Add `cSDLPointGenList`/`cSDLPointList` and `cSDLRectGenList`/`cSDLRectList`
  with `IndexOf`/`LastIndexOf` using the unit equality operators.
- Document that integer `div`/`mod` by zero keeps raising the runtime error
  (plain Pascal behavior) while float division follows IEEE-754.

### `Tests/Headless/TestTypeHelpers.pas`
- Cover the new `TSDL_Rect` helpers, equality, `SDLRect`, implicit conversion,
  integer point/rect lists and `InitRandom`/`InitRandomPolar` ranges with a
  fixed seed.

### `CheatSheet.md`, `Tests/Readme.md`
- Document the new helpers, lists, operators and division-by-zero notes; add
  the `TestTypeHelpers` suite description.

## 2026-12-19 00:02

Complete cCHXSDL3Button with caption, glyph, states and tests

### `Classes/ucCHXSDL3Button.pas`
- Replace the minimal button with a complete one: caption through
  `caCHXSDL3Font`, glyph through `cCHXSDL3Texture` (both referenced, not
  owned), `Padding`, `Gap`, `CaptionAlign` and `AutoSize`.
- Add `TCHXSDL3ButtonState` (`bsNormal`, `bsHover`, `bsPressed`, `bsDisabled`)
  with a read-only `State`, `Enabled`, and per-state `Styles` initialized from
  the component base colors; focused buttons keep using `HLColor` as border.
- Track hover with mouse motion, press on left mouse down inside, click on
  mouse up inside (release outside cancels), and Space/Return/keypad Enter with
  key down (no repeats) and click on key up. Mouse and keyboard presses are
  tracked separately. Disabled buttons ignore input and lose focus.
- Draw background/border per state, the glyph fitted on the left, the caption
  clipped to the remaining width and the disabled caption with half alpha,
  restoring the font color afterwards.

### `Tests/Headless/TestButton.pas`
- New headless CHXTests suite with a software renderer covering creation and
  minimum size, `AutoSize`, mouse/keyboard states, click and cancel semantics,
  disabled behavior, drawing into a target texture (background, border, glyph
  and caption) and font color restoration.

### `Tests/Components/TestButtonVisual.pas`
- New interactive visual test with `--snapshot` support showing every state,
  caption alignment, glyph/caption combinations, custom styles, padding/gap
  and `AutoSize`.

### `Tests/Headless/run_tests.sh`, `Tests/Headless/RunTests.bat`
- Register `TestButton`.

### `README.md`, `Tests/Readme.md`, `CheatSheet.md`
- Document the completed button and list the new headless and visual tests.

## 2026-12-18 23:21

Add cCHXSDL3Texture wrapper with headless and visual tests

### `Classes/ucCHXSDL3Texture.pas`
- New RAII wrapper around `PSDL_Texture`, normally an internal `RGBA32`
  target texture; constructors and loaders never raise and log failures with
  `SDL_LogWarn` and leave an unloaded safe object.
- Constructors and loaders: empty wrapper, target creation, `CreateFromSDL`
  (owned/non-owned, optional conversion to target), `CreateFromSurface`
  (raw pointer or `cCHXSDL3Surface`), `CreateFromFile` (BMP/PNG via
  `SDL_LoadSurface`) and `LoadFrom*` equivalents returning `False` on failure.
- Properties for pointer, renderer, loaded/target state, size, format,
  access, texture rect, anchor offset, alignment and scale mode.
- Texture state: byte/float color mod, alpha mod, blend mode and scale mode
  with `Set`/`Get` helpers.
- Render-target stack (`SetAsRenderTarget`/`RestoreRenderTarget`), `Clear`,
  safe `Release` that restores the previous target when needed, and renderer
  state save/restore around internal target switches.
- Drawing: `TargetRect` with stretch modes/alignment/offset, `Draw`,
  `DrawRect`, `DrawEx`, `DrawPartEx` (rotation and flipping) and `DrawTiled`.
- Slow pixel access: `ReadSurface`, `UpdateFromSurface` and `UpdatePixels`.
- Offline in-place preparation transforms (documented as not for per-frame
  use): `Flip`/`FlipH`/`FlipV`, `Rotate90`/`Rotate180`/`Rotate270`, `Rotate`,
  `Scale`, `Resize`, `Cut` and `Crop`; failures leave the texture untouched.

### `Tests/Headless/TestTexture.pas`
- New headless CHXTests suite with a software renderer covering creation and
  validation, SDL wrapping with/without conversion and ownership, surfaces,
  files and reloading, texture state, render-target stack and renderer state
  restoration, `TargetRect`, all drawing helpers, slow pixel access, offline
  transforms with pixel checks and unloaded-object safety.

### `Tests/Components/TestTextureVisual.pas`
- New interactive visual test with `--snapshot` support showing stretch
  modes and alignment, color/alpha modulation, `DrawEx` rotation/flipping,
  `DrawTiled`, `DrawRect` and offline transforms.

### `Tests/Headless/run_tests.sh`, `Tests/Headless/RunTests.bat`
- Register `TestTexture`.

### `README.md`, `Tests/Readme.md`, `CheatSheet.md`
- Document `cCHXSDL3Texture` and list the new headless and visual tests.

## 2026-12-18 20:28

Add cCHXSDL3Surface wrapper with headless tests

### `Classes/ucCHXSDL3Surface.pas`
- New RAII wrapper around `PSDL_Surface` that owns and frees the surface by
  default; constructors never raise and log failures with `SDL_LogWarn` and
  leave an unloaded safe object.
- Constructors: `Create`, `CreateFromFile` (BMP/PNG via `SDL_LoadSurface`),
  `CreateFromSDL` (owned or non-owned) and `CreateFromPixels` (caller-owned
  pixel buffer). Non-positive dimensions are rejected.
- Read-only properties for pointer, size, pitch, format, flags and pixels.
- Pixels and state: `Lock`/`Unlock`/`MustLock`, `MapRGB`/`MapRGBA`,
  `ReadPixel`/`WritePixel`, color and alpha mod, blend mode, color key, clip
  rect, RLE and `PremultiplyAlpha`.
- Operations: `Clear`, `Fill`/`FillRect`, `BlitTo`/`BlitScaledTo`, `SaveBMP`,
  `Duplicate`, `Convert`, `Scale`, `Rotate` and in-place `Flip`.

### `Tests/Headless/TestSurface.pas`
- New headless CHXTests suite covering creation and validation, SDL wrapping
  and ownership, pixel buffers, pixel and state access, copies and
  transforms, flips, blits and clipping, BMP save/load and unloaded-object
  safety.

### `Tests/Headless/run_tests.sh`, `Tests/Headless/RunTests.bat`
- Register `TestSurface`; also add the missing `TestTypeHelpers` steps to the
  Windows runner.

### `README.md`, `Tests/Readme.md`, `CheatSheet.md`
- Document `cCHXSDL3Surface` and list the new headless suite.

### `.gitignore`
- Ignore local `.opencode/plan` and fix the stale `LastChanges.example.md`
  comment.

## 2026-12-18 01:07

Complete type helpers and add their test suite

### `Units/uCHXSDL3TypeHelpers.pas`

- Add `CeilF` and `FloorF`. The float variants use `SDL_ceilf`, `SDL_truncf`
  and `SDL_floorf` without an intermediate integer, while `RoundF` keeps
  `RoundCFloat` (half-to-even) instead of `SDL_roundf` (half away from zero).
- Fix `TSDLFRectH.ToString` to use the requested delimiter, `operator mod`
  for `TSDL_Point` to apply `mod` instead of `div`, and `TSDLPointH.Rotate90`
  for both directions.
- Compare `Abs(aDistance)` in `InDistance` when `IncEqual` is set.
- Document `Normalize`/`Shrink` edge behavior. `SetAngle` now uses the polar
  components, which measured faster than rotating by the angle difference.
- Document `TSDL_FRect` equality (`SameValue`) and `TSDL_Vertex` equality
  (fully transparent colors are equal regardless of RGB).
- Add `Generics.Collections.TList<T>` wrappers for float/byte colors,
  points, rectangles and vertices. Their `IndexOf`/`LastIndexOf` use the unit
  equality operators (and therefore `Contains`, `Remove` and `Extract` too).
  The point list also gets batch `Rotate` (one `SinCos` for the whole list),
  `Translate`, `Scale` and `Normalize`.
- Add `TSDL_Color` (Byte) support: equality operator with the same
  transparency rule, conversions between `TSDL_Color` and `TSDL_FColor`
  (float to byte clamps to [0..1] and rounds), `TSDLColorDynArray` and
  `cSDLColorList`.
- Fix the HUE range 214..255: the float helper produced negative components
  and the byte helper relied on a Byte overflow.

### Tests and docs

- Add `Tests/Headless/TestTypeHelpers.pas` (15 cases, 509 assertions)
  covering colors, conversions, points, operators, rectangles, vertices,
  segments and lists, and register it in `run_tests.sh`.
- Update `CheatSheet.md` with the current type helper API, including the
  corrected `TSDL_Rect`/`TSDL_Vertex` sections, the specialized lists,
  operators and creation functions.

## 2026-12-17 22:45

Stabilize engine and component lifecycle

### `ucCHXSDL3Engine.pas`
- Use `FreeAndNil(FPSMng)` when `Run` finishes.
- Clear fonts and finalize/free components on repeated `Init`; reset window, renderer and SDL pointers before recreating them so a failed initialization leaves no dangling references.
- Keep `AutoSave` saving only in `Destroy`, not at the end of `Run`.
- Ignore reentrant `Run` calls with a warning; allow sequential `Run` calls to reactivate components finished by the previous cycle.
- Defer component removal/free while `Compute`, `Draw` or event callbacks iterate over a snapshot; keep `FocusedComp` coherent when components are removed or cleared.
- Finalize only active components in `RemoveComponent`, `ClearComponents` and `Run` teardown.

### `Abstracts/ucaCHXSDL3Component.pas`
- Add `Active`, `Activate` and `Deactivate` to balance `Setup`/`Finish` and prevent double finalization.
- Add `TCHXSDL3ComponentDynArray` for component snapshots.

### Tests and docs
- Extend `TestComponentsSetup` with repeated/failed `Init`, repeated/reentrant `Run`, removal and clearing before/during/after `Run`, callback-time removals and `AutoSave` behavior.
- Clarify `AutoSave` timing in `README.md`.

## 2026-12-17 21:41

Add engine config persistence and component removal

### `ucCHXSDL3Engine.pas`
- Add `AutoInit` parameter to the INI file and `TCustomIniFile` constructors (default `True`).
- Add `RemoveComponent` and `ClearComponents`; both call `Finish` and free the removed components.
- Add `SaveConfig` to save the current configuration manually.
- Save configuration on `Run` exit and destruction when `Config.AutoSave` is enabled.

### `Classes/ucCHXSDL3Config.pas`
- Add `AutoSave` option (INI key `AutoSave`, CLI `--autosave`/`--no-autosave`, default `False`).

### `Abstracts/ucaCHXSDL3Component.pas`
- Mark mouse clicks that focus or unfocus a component as `Handled`.

### Tests and docs
- Extend headless config and component tests for `AutoSave`, INI `AutoInit`, `SaveConfig`, component removal/clear and mouse focus handling.
- Update `README.md` and `CheatSheet.md`.

## 2026-12-17 18:51

Add SDL3_ttf font class and unify the font contract

### `Abstracts/ucaCHXSDL3Font.pas`
- Document the single-line font contract: `LineHeight` vertical box, measured width, alignment over full text width, real clipping preserving the previous renderer clip, and `Color` read on every render.
- Add protected helpers `ColorToByte`, `GetSDLColor`, `AlignedTextX`, `BeginClipBox` and `EndClipBox`.

### `Classes/ucCHXSDL3FontTTF.pas`
- Add `cCHXSDL3FontTTF` (TTF/OTF via SDL3_ttf) with UTF-8 measurement, variable widths, RGBA color, alignment, clipping and safe failure handling.
- Expose `Font`, `FontFile`, `PointSize` and `IsLoaded`; balance `TTF_Init`/`TTF_Quit` per instance and free surfaces, textures and fonts on every path.

### `Classes/ucCHXSDL3FontBitmap.pas`
- Apply the common clip contract: align over full measured width, crop drawing to the clip box and restore the previous renderer clip; use the shared color conversion and clip helpers.

### `Classes/ucCHXSDL3FontDebug.pas`
- Apply the common clip contract, alignment and shared helpers to the debug font.

### `Tests/Headless/TestFontTTF.pas`
- Add headless coverage for loading, scaling, lifecycle, UTF-8 measurement, color/alpha, alignment, clipping, previous-clip restore and invalid/empty cases.
- Resolve the bundled test font from `Fonts/` next to the executable.

### `Tests/BinData/`
- Add tracked runtime data copied into the ignored `Tests/bin/` directory by build scripts: Windows x64 `SDL3.dll`, `SDL3_image.dll`, `SDL3_ttf.dll` and `libpng16-16.dll`, their licenses, the bundled DejaVu test font with its license, and readable 8x8 bitmap test atlases (`font8x8.bmp` and `font8x8_color.bmp`) replacing the placeholder file from `Tests/Components/`.
- Add `Tests/copydata.sh` and `Tests/copydata.bat` and invoke them from every category `build.sh`/`Build.bat` so `Tests/bin/` remains self-contained after cleaning it.
- Update `Tests/Components/TestComponents.pas` to load the copied `Fonts/font8x8.bmp` atlas.

### `Tests/Headless/TestFontDebug.pas` and `Tests/Headless/TestFontBitmap.pas`
- Add debug font tests and extend bitmap tests for partial clipping and renderer clip restoration.

### `Tests/Components/TestFontTTFVisual.pas`, `TestFontDebugVisual.pas` and `TestFontBitmapVisual.pas`
- Add interactive visual tests for `cCHXSDL3FontTTF`, `cCHXSDL3FontDebug`, `cCHXSDL3FontBitmapGray`/`cCHXSDL3FontBitmapColor` and `cCHXSDL3Label` covering sizes, UTF-8, variable widths, RGBA/alpha, fallback glyphs, color keys, alignment/clipping and label components.
- Resolve the bundled TTF font and bitmap atlases from `Fonts/` next to the executable.
- Support `--snapshot` for a one-frame BMP capture alongside the engine's `--screenshot-dir` and `--render` options.

### `Tests/Headless/run_tests.sh` and `Tests/Headless/RunTests.bat`
- Add `TestFontDebug` and `TestFontTTF` to the headless runners.

### `README.md`, `CheatSheet.md` and `Tests/Readme.md`
- Document `cCHXSDL3FontTTF`, the common font contract, the SDL3_ttf runtime requirement, the new headless suites, the visual font tests and the `Tests/BinData/` runtime data copy workflow.

## 2026-12-13 23:32

Harden Unsafe methods and adapt headless tests

### `Classes/CHXSDL3Renderer/*.inc`
- Add RELEASE-only exception capture to every `*Unsafe` method, with basic
  `Count` handling where it applies.
- Restore the pushed draw color when an exception is captured after
  `PushDrawColor`.
- Normalize the pre-existing unconditional `try..except` in `FPLinesUnsafe`
  and `SegmentsUnsafe` to RELEASE only; fix `FPLinesUnsafe` using an
  uninitialized result.
- Fix `FPCircle*` to use the radius magnitude for negative radii.

### `Classes/ucCHXSDL3Renderer.pas`
- Update existing documentation for `FPLine` limits and visibility,
  `*Unsafe` behavior, `RoundCFloat`/`RoundRect` and the `SDL[x]` family.

### `Tests/Headless/run_tests.sh`
- Add `--no-fail-fast` to run every suite and report all failures; the
  default remains fail-fast.

### `Tests/Headless/PrimitiveTests/*.pas`
- Adapt Line/Rect/Frame/Circle/Ellipse/Polygon expectations to FP methods no
  longer rounding parameters, partial subpixel support and the reworked
  polygon scanline fill.
- Add `CheckFrameNotEqual`.
- Fix `FPEllipseInRect` subpixel bounding boxes and the crossed-polygon
  fallback reference.

### `CheatSheet.md`
- Remove the retired SP family, rename `Raw` methods to `SDL[x]`, refresh FP
  semantics and type-helper entries.

All headless suites pass and the visual test programs compile.

## 2026-12-13 20:56

Rework FP primitives, rename SDL methods and reorganize renderer includes

### `Classes/ucCHXSDL3Renderer.pas`
- Reorganize the method declarations and update their PasDoc comments.
- Rename `[x]Raw` methods to `SDL[x]`: `SDLPoint[s]`, `SDLLine[s]`,
  `SDLRect[Border|Filled]`, `SDLRects[Border|Filled]` and
  `SDLTriangleFilled`.
- Add `PolygonFilledScanlines` and `PolygonFillOnlyScanlines`.
- Lower `MaxRegPolySides` to 255 and `MaxRasterIterations` to 100000.
- Include the implementation files with `{$INCLUDEPATH CHXSDL3Renderer}`
  and drop the unused `InvertDraw` hack.

### `Classes/CHXSDL3Renderer/*.inc`
- Reorder methods by primitive family and move helpers to their unit.
- FP methods no longer round their parameters automatically: callers are
  expected to pre-round them with `RoundCFloat`/`RoundRect`, except `FPLine`.
  Some rasterizers keep partial subpixel support from fractional values.
- `FPLine` now uses an Alois Zingl/Bresenham variant with float error terms.
- Rework polygon filling:
  - `PolygonFilledScanlines`: even-odd scanlines with configurable
    `LineHeight`, fitted to the default draw mode.
  - `PolygonFillOnlyScanlines`: less overdraw; it calls the filled version.
  - `FPPolygon[Border|Filled|FillOnly]`: vertices and spans snapped to the
    integer grid.
- `FPPoint[s]` alias the SDL calls; `FPRect*`, `FPFrame*` and `FPRndRect*`
  delegate without rounding.
- `[x]Unsafe` methods handle fewer cases and may fail silently; safe methods
  drop some redundant checks.

### `Units/uCHXSDL3TypeHelpers.pas`
- Rename `RoundFloat` to `RoundCFloat`.
- Move `RoundRect` here from the renderer.
- Rename `TSDLFPointH.TruncateFloat` to `TruncateF`.

### `Tests/...`
- Update the headless pixel suites (`uPrimPixelCircle/Frame/Line/Quad`) and
  the visual primitive tests (`TestCircle`, `TestPointMirror`, `TestRect`)
  for the renamed helpers and new FP behavior.

### `README.md`, `CheatSheet.md`
- Refresh the documented drawing families, method names and FP semantics.

## 2026-12-10 01:02

Rework polygon fills and add FP regular polygon methods.

### `Classes/ucCHXSDL3Renderer.pas`
- Add `PolygonTriangulate` (ear clipping) and the `FPRegPolyCC*`/`FPRegPolySS*`
  declarations.

### `Classes/CHXSDL3Renderer/Polygon.inc`
- `FPPolygonFilled`/`FPPolygonFillOnly` snap scanlines and X intersections to
  the integer pixel grid.
- `FPPolygonBorder` honors `idxFirst`/`Count`.
- `PolygonFilled` triangulates with a convex fan fast path and one geometry
  call; self-intersecting polygons fall back to the scanline.
- `PolygonFillOnly` keeps the FP scanline.

### `Classes/CHXSDL3Renderer/RegPoly.inc`
- Add `FPRegPolyCC*` and `FPRegPolySS*`: vertices rounded with `RoundF` plus
  the FP polygon rasterizer.

### `Tests/Headless/PrimitiveTests/uPrimPixelPolygon.pas`
- Test convex, concave, crossed fallback, fill-only, alpha and FP alignment.

### `Tests/Headless/PrimitiveTests/uSmokeRegPoly.pas`
- Cover the FP regular polygon methods.

### `Tests/Primitives/TestPolygon.pas`, `Tests/Primitives/TestRegPoly.pas`
- Replace SP modes with default and full pixel modes, and add an all mode.

## 2026-12-09 20:58

Add default RndRect family and fix FP RndRect drawing.

### `Classes/ucCHXSDL3Renderer.pas`
- Add `RndRectC`/`RndRectE` with `Border`, `Filled`, `FillOnly` and combined
  color overloads.
- Add `RndRectOutline`, `RndRectFilledGeometry` and `RndRectFanFilled` helpers.

### `Classes/CHXSDL3Renderer/RndRect.inc`
- Implement the default rounded rectangle family with SDL geometry.
- Rework `FPRndRectC*`/`FPRndRectE*` to use the integer outline and FP
  primitives, fixing the +0.5 offset and the even-diameter arc gaps.
- Normalize negative sizes and radii consistently.

### `Tests/Headless/PrimitiveTests/uPrimPixelRndRect.pas`
- New pixel tests for the default and FP rounded rectangles.

### `Tests/Primitives/TestRndRectC.pas`, `Tests/Primitives/TestRndRectE.pas`
- Replace the SP mode with default and full-pixel modes, and add an all mode.

### `Tests/Headless/TestHeadlessRndRect.pas`, `Tests/Headless/PrimitiveTests/uSmokeRndRect.pas`
- Wire the pixel tests and cover the default methods.

## 2026-12-09 17:34

Fix FP primitives to draw on the pixel grid.

### `Classes/CHXSDL3Renderer/Line.inc`
- `FPLine` and `FPLines` draw with `FPPoint` instead of the centered `Point`.
- `FPLineMirror*` round their parameters on entry and use `FPPointMirror*`
  for single points.

### `Classes/CHXSDL3Renderer/Point.inc`
- Reimplement `FPPointMirror*` and their `Filled` variants on the pixel grid:
  round parameters on entry, draw raw points and use `FPLine` for spans.

### `Classes/CHXSDL3Renderer/Circle.inc`
- FP circle methods use `FPPointMirror*` and round `X`, `Y` and `R` on entry;
  `R < 1` draws with `FPPoint`.

### `Classes/CHXSDL3Renderer/Ellipse.inc`
- FP ellipse methods use `FPPointMirror*`.
- Fix negative `W`/`H` normalization in `FPEllipseInRect*`.

### `Classes/CHXSDL3Renderer/Polygon.inc`
- `FPPolygonFillOnly` draws spans with `LineRaw`, so they no longer overlap
  the border.

### `Tests/Headless/PrimitiveTests/*`
- Replace obsolete SP comparisons with grid-based expectations, exact pixels
  and `FPLine` references; adapt even-diameter ellipse expectations to FP
  rounding and remove tautological SP helpers.

## 2026-12-09 01:59

Quad fill uses its own triangulation and SDL geometry.

### `Classes/ucCHXSDL3Renderer.pas`
- Add `TCHXQuadFillKind` and `TCHXTrianglePoints`.
- Add protected `QuadFillTriangles` to classify quads (convex, concave,
  crossed or degenerate) and split them into two triangles.

### `Classes/CHXSDL3Renderer/Quad.inc`
- `QuadFilled` and `QuadFillOnly` use the quad triangulation and SDL geometry
  (`TriangleFilledRaw`, `TriangleFillOnly`) instead of the general polygon
  scanline.
- `QuadFillOnly` insets the quad by 0.5 and validates the result, falling back
  to the FP scanline when the inset is not usable.
- Crossed quads are filled and inset per lobe around the crossing point.

### `Classes/CHXSDL3Renderer/Polygon.inc`
- Dispatch `Count = 4` to the quad fill methods in `PolygonFilledUnsafe` and
  `PolygonFillOnlyUnsafe`.
- `PolygonFillOnly` delegates in `PolygonFillOnlyUnsafe`.
- Remove quad ToDos that are now resolved.

### `Tests/Headless/PrimitiveTests/uPrimPixelQuad.pas`
- Add pixel tests for convex, concave, crossed, degenerate and clipped quads,
  plus fill-only inset and thin-quad cases.

## 2026-12-08 22:30

Split headless primitive tests into per-family suites

### `Tests/Headless/PrimitiveTests/`
- Add `uSmokeBase` and split the renderer smoke checks into `uSmokeLine`,
  `uSmokeRect`, `uSmokeFrame`, `uSmokeCircle`, `uSmokeEllipse`,
  `uSmokeTriangle`, `uSmokeQuad`, `uSmokePolygon`, `uSmokeRegPoly`,
  `uSmokeRndRect` and `uSmokeMisc`.
- Split `uPrimPixelRectFrame` into `uPrimPixelRect` and `uPrimPixelFrame`.
- Split `uPrimPixelPoly` into `uPrimPixelTriangle`, `uPrimPixelQuad`,
  `uPrimPixelPolygon` and `uPrimPixelRegPoly`.
- Keep the existing pixel assertions unchanged and split the combined
  rect/frame and triangle/quad/polygon cases.

### `Tests/Headless/`
- Add `uHeadlessSuite` for shared SDL, writer and JSON setup.
- Add `TestHeadlessLine`, `TestHeadlessRect`, `TestHeadlessFrame`,
  `TestHeadlessCircle`, `TestHeadlessEllipse`, `TestHeadlessTriangle`,
  `TestHeadlessQuad`, `TestHeadlessPolygon`, `TestHeadlessRegPoly`,
  `TestHeadlessRndRect` and `TestHeadlessMisc`.
- Keep `SmokePrimitives` and `TestPrimitivesPixels` as manual aggregate
  programs over the new family units.
- Remove the obsolete `CHX_RUN_SPREF` branch from `TestPrimitivesPixels`.

### `Tests/Headless/run_tests.sh`, `Tests/Headless/RunTests.bat`
- Build and run the per-family primitive suites instead of the aggregates.

### `README.md`, `Tests/Readme.md`
- Document the per-family suites and the manual aggregate programs.

## 2026-12-08 19:03

Frame rework for positive widths and EllipseInRect alignment fix.

### `Classes/CHXSDL3Renderer/Frame.inc`
- Reworked `FrameBorder`/`FrameFilled`/`FrameFillOnly` geometry for the intended positive-width behavior.
- `FrameFilled` draws raw frame bands (no centered outer expansion).
- `FrameFillOnly` insets by 0.5 px and delegates to `FrameFilled` with borders reduced by 1.
- `FrameBorder` draws the outer centered border and the inner border/band with the new band logic.

### `Classes/ucCHXSDL3Renderer.pas`
- Updated `FrameBorder` signature to match the implementation.

### `Classes/CHXSDL3Renderer/Rect.inc`
- `RectBorderRaw`: treat small negative W/H as the filled-rect fallback too (range `-2..2`) and clarify the comment.

### `Tests/Headless/PrimitiveTests/uPrimPixelRectFrame.pas`
- Updated frame pixel expectations to the new `FrameFilled` raw-band / `FrameBorder` outer+inner geometry.
- Updated `CheckFPFrameFilledSides` reference to the raw-band model.
- Relaxed brittle inner-border point checks to small-area checks where float border placement is renderer-dependent.

### `Tests/Primitives/TestFrame.pas`
- Removed obsolete `SP` draw mode/duplicate drawing.
- `All` fill mode now draws `Filled + FillOnly + Border` (keeps border mode selection).

### `Classes/CHXSDL3Renderer/Ellipse.inc`
- `EllipseInRect*` (default and FP, border/filled/fill-only): use full rect half-size (`W*0.5`, `H*0.5`) so the ellipse aligns with the wrapping rect (top/left unchanged, width/height +1).

### `Tests/Primitives/TestEllipseInRect.pas`
- Removed obsolete `SubPixel` draw mode and duplicate FP drawing in `All` mode.

## 2026-12-07 22:17

Convert default Ellipse/EllipseInRect to centered 1 px stroke model

### `Classes/CHXSDL3Renderer/Ellipse.inc`
- Make `EllipseFilled` draw raw geometry (remove the old `+0.5` center/radius offset), matching the centered-stroke model used by other primitives.
- Rework `EllipseFillOnly` to inset radii by `0.5` px for a centered 1 px border (`RX-0.5`, `RY-0.5`, instead of the previous `-1` whole-pixel inset). Keep a safe no-fill return when an inset radius is `<= 0`.
- Leave `EllipseInRect*` delegation unchanged (it now inherits the corrected default ellipse behavior).

### `Classes/ucCHXSDL3Renderer.pas`
- Update `EllipseFilled`/`EllipseFillOnly` PasDoc to document raw filled geometry and radial inset behavior.

### `Tests/Headless/PrimitiveTests/uPrimPixelEllipse.pas`
- Add `TestDefaultEllipse` pixel checks for default `EllipseBorder`/`EllipseFilled`/`EllipseFillOnly` and an `EllipseInRectBorder` delegation smoke case.

## 2026-12-07 21:22

Convert default Circle to centered 1 px stroke model

### `Classes/CHXSDL3Renderer/Circle.inc`
- Make `CircleFilled` draw raw geometry (remove the old `+0.5` center/radius offset), matching the centered-stroke model used by other primitives.
- Rework `CircleFillOnly` to inset the fill by `0.5` px radially for a centered 1 px border (`RInset := R - 0.5`, without center offset). Keep a safe no-fill return when `RInset <= 0`.
- Remove the unnecessary `CircleFilledRaw` helper (not a direct SDL call wrapper).

### `Classes/ucCHXSDL3Renderer.pas`
- Remove `CircleFilledRaw` declaration and update `CircleFilled`/`CircleFillOnly` PasDoc to document raw filled geometry and radial inset behavior.

### `Tests/Headless/PrimitiveTests/uPrimPixelCircle.pas`
- Add default `CircleBorder`/`CircleFilled`/`CircleFillOnly` pixel checks covering centered border, raw fill, and radial fill-only inset.

## 2026-12-07 19:55

Convert RegPolyCC/RegPolySS to centered 1 px stroke model

### `Classes/CHXSDL3Renderer/RegPoly.inc`
- Make `RegPolyCCFilled` draw raw geometry (remove the old `+0.5` radius hack), matching the centered-stroke model used by other primitives.
- Rework `RegPolyCCFillOnly` to inset the fill by `0.5` px from each edge for a centered 1 px border (`RInset := R - 0.5 / cos(Pi / NSides)`, apothem `-0.5`). Keep safe no-fill returns for `NSides < 3` or non-positive inset radius.
- Remove the unnecessary `RegPolyCCFilledRaw` helper (not a direct SDL call wrapper); `RegPolySS*` keeps delegating to `RegPolyCC*`.

### `Classes/ucCHXSDL3Renderer.pas`
- Remove `RegPolyCCFilledRaw` declaration and update `RegPolyCCFilled`/`RegPolyCCFillOnly` PasDoc to document raw filled geometry and edge inset behavior.

### `Tests/Headless/PrimitiveTests/uPrimPixelPoly.pas`
- Add `TestRegPoly` pixel checks for `RegPolyCCBorder`, `RegPolyCCFilled`, `RegPolyCCFillOnly` (including the `0.5/cos(pi/n)` inset regression for `n=3`) and an `RegPolySSBorder` delegation smoke case.

### `Tests/Primitives/TestRegPoly.pas`
- Remove the obsolete `SubPixel` draw mode from the visual RegPoly test, leaving default/full-pixel placeholders.

## 2026-12-07 18:17

Implement centered TriangleFillOnly inset using vertex bisectors

### `Classes/CHXSDL3Renderer/Triangle.inc`
- Rework `TriangleFillOnlyUnsafe` to inset each vertex along its angle bisector by `0.5` for centered 1 px borders.
- Remove the previous fixed `+0.5/+0.5` vertex offset.
- Skip degenerate or inverted/collapsed inset triangles safely.

### `Classes/ucCHXSDL3Renderer.pas`
- Update `TriangleFillOnly*` PasDoc to document bisector inset behavior and degenerate/inverted-case skipping.

### `Tests/Headless/PrimitiveTests/uPrimPixelPoly.pas`
- Adjust triangle/quad/polygon pixel expectations for the centered-stroke cascade offsets where applicable.

## 2026-12-07 17:37

Remove SP* renderer API and consolidate pixel rasterization in FP*

### `Classes/ucCHXSDL3Renderer.pas`
- Remove `SP*` primitive declarations/docs (point, line, rect, frame, circle, ellipse, polygon, quad, triangle, rounded rect).
- Keep `*Raw` direct-SDL variants where applicable and `FP*` as the integer rasterization API.
- Update renderer model docs and `SkipFirst` parameter docs to match the current API.

### `Classes/CHXSDL3Renderer/Point.inc`
- Remove `SPPoint`/`SPPoints` aliases and SP mirror helpers; route to `Point*`/`FPPoint*` as appropriate.

### `Classes/CHXSDL3Renderer/Line.inc`
- Move SP DDA line rasterization into `FPLine` (rounded entry, keeps `SkipFirst`) and add `FPLines*`.
- Remove `SPLine*`/`SPLines*`; keep `Line*` default centered offset and `LineRaw*` direct SDL calls.

### `Classes/CHXSDL3Renderer/Rect.inc`
- Remove `SPRect*` aliases; keep `Rect*`/`Rect*Raw*`/`FPRect*` with FP rounding before default rect calls.

### `Classes/CHXSDL3Renderer/Frame.inc`
- Remove `SPFrame*` aliases; keep default centered frame behavior and `FPFrame*` rounded wrappers.

### `Classes/CHXSDL3Renderer/Circle.inc`
- Move SP circle rasterization into `FPCircle*` (rounded entry) and remove `SPCircle*`.
- Keep default circle geometry/polygon-based methods unchanged.

### `Classes/CHXSDL3Renderer/Ellipse.inc`
- Move SP ellipse rasterization into `FPEllipse*`/`FPEllipseInRect*` and remove `SPEllipse*`.
- Fix `FPEllipseInRect(X,Y,W,H,...)` to dispatch to fill/border routines (avoid self-recursion).

### `Classes/CHXSDL3Renderer/Polygon.inc`
- Rename `SPPolygon*` pixel routines to `FPPolygon*`; keep default polygon behavior unchanged.

### `Classes/CHXSDL3Renderer/Quad.inc`
- Rename `SPQuad*` pixel routines to `FPQuad*`; keep default quad behavior unchanged.

### `Classes/CHXSDL3Renderer/Triangle.inc`
- Rename `SPTriangle*` pixel routines to `FPTriangle*` (including fill-only/fill/border variants); keep default triangle behavior unchanged.

### `Classes/CHXSDL3Renderer/RndRect.inc`
- Rename `SPRndRect*` pixel routines to `FPRndRect*`.

### `Tests/`
- Update headless and visual primitive tests to use `FP*`/default names instead of removed `SP*` APIs.
- Rename rect/frame pixel reference cases to `TestRectRef`/`TestFrameRef` and keep smoke/pixel coverage building.

### `README.md`
- Update the outdated SP regular-polygon note to reflect FP naming.

## 2026-12-07 01:25

Make TriangleFilled raw and add TriangleFilledRaw

### `Classes/CHXSDL3Renderer/Triangle.inc`
- Remove the old `+0.5` vertex hack from `TriangleFilledUnsafe` and draw
  directly with `SDL_RenderGeometryRaw`.
- Add `TriangleFilledRaw*` variants as explicit raw SDL geometry entry points;
  `TriangleFilled*` remains raw.

### `Classes/ucCHXSDL3Renderer.pas`
- Declare `TriangleFilledRaw*` methods.

### `Tests/Primitives/TestRect.pas`
- Restore visual rect test to its previous state.

## 2026-12-06 23:25

Adjust Frame primitives for centered-stroke rect model

### `Classes/CHXSDL3Renderer/Frame.inc`
- Expand `FrameFilled` logical rect by `-0.5/+1` so filled frame bands match
  centered-stroke borders.
- Update `FrameFillOnly` to centered inset (`+0.5/-1`, border threshold `<=1`,
  border width `-1`) and draw raw bands directly.

### `Tests/Headless/PrimitiveTests/uPrimPixelRectFrame.pas`
- Update frame pixel expectations for centered-stroke outer/inner border and
  fill-only geometry.

### `Tests/Primitives/TestVisualDebug.pas`
- Add a quick visual debug program that draws rect/frame centered-stroke cases
  and saves a PNG via SDL3_image.

### `Tests/Primitives/TestRect.pas`
- Update visual rect test case.

## 2026-12-06 21:06

Add raw Rect variants and apply centered-stroke border/fill inset

### `Classes/ucCHXSDL3Renderer.pas`
- Declare `RectBorderRaw`/`RectFilledRaw` and `RectsBorderRaw*`/`RectsFilledRaw*`.
- Document centered-stroke Rect behavior: `RectBorder` offsets `X/Y - 0.5` and
  `W/H + 1`; `RectFillOnly` insets `X/Y + 0.5` and `W/H - 1`; `RectFilled`
  remains raw fill area.

### `Classes/CHXSDL3Renderer/Rect.inc`
- Add `RectBorderRaw`/`RectFilledRaw` as direct SDL rect calls (border raw keeps
  the small-size SDL overdraw guard).
- Make `RectBorder` apply centered-stroke offset and delegate to
  `RectBorderRaw`; keep `SP/FP` wrappers aligned.
- Make `RectFillOnly` apply centered-stroke inset (`+0.5/-1`, small-size guard
  adjusted) and draw via `RectFilledRaw`.
- Add `RectsBorderRaw*`/`RectsFilledRaw*` and make non-raw array variants alias
  them for consistency.

### `Tests/Headless/PrimitiveTests/uPrimPixelRectFrame.pas`
- Update rect/frame pixel expectations affected by the centered RectBorder/
  RectFillOnly geometry (border corners/bounds and small-size cases).

## 2026-12-06 20:00

Add raw Point/Line wrappers and apply centered-stroke offset

### `Classes/ucCHXSDL3Renderer.pas`
- Declare `PointRaw`/`PointsRaw*` and `LineRaw`/`LinesRaw*` wrappers.
- Document the experimental centered-stroke convention: default `Point`/`Line`
  apply a `-0.5` offset and delegate to raw SDL/primitive calls.

### `Classes/CHXSDL3Renderer/Point.inc`
- Add `PointRaw`/`PointsRawUnsafe`/`PointsRaw` as direct SDL point calls.
- Make `Point`/`Points`/`PointsUnsafe` apply the `-0.5` offset and delegate to
  raw variants.
- Keep `SPPoint`/`SPPoints` as default aliases; keep `FPPoint`/`FPPoints` on
  the raw rounded path pending FP semantics.
- Update `PointMirrorH/V/HV` to apply the `-0.5` offset directly and call
  `PointsRawUnsafe`; apply the offset to `RectFilled` special cases.
- Update `PointMirrorHVFilled` to apply the `-0.5` offset to `RectFilled`
  special cases and use raw line/point array calls.

### `Classes/CHXSDL3Renderer/Line.inc`
- Add `LineRaw`/`LinesRawUnsafe`/`LinesRaw` as direct SDL/primitive line calls.
- Make `Line`/`Lines`/`LinesUnsafe` apply the `-0.5` offset and delegate to raw
  variants.
- Keep the axis-aligned `LineRaw` workaround via `RectFilled` and use
  `PointRaw` for the zero-length case.

## 2026-12-06 11:04

Reorganize test programs into category folders with shared build scripts.

### `Tests/` layout
- Move tests into `Basic/`, `Components/`, `Primitives/` and `Headless/`.
- Move the CHXTests submodule to `Tests/Headless/CHXTests` and update
  `.gitmodules`.
- Rename `Tests/TestPoints.pas` to `Tests/Primitives/TestPointsArrSpd.pas`;
  keep `Tests/Primitives/TestPoints.pas`.
- Move `TestLineVsRect.pas` and `TestPointVsRect.pas` to `Primitives/`.

### Build scripts
- Add `build.sh`/`Build.bat`/`fpcfg.cfg` per category, using shared
  `Tests/bin` and `Tests/lib` (`-FE../bin -FU../lib`).
- Add per-category `buildall` scripts and root `Tests/buildall.sh` /
  `BuildAll.bat` to compile all tests without running them.
- Remove obsolete root `Tests/build.sh`, `Tests/Build.bat` and
  `Tests/fpcfg.cfg`.

### Headless suites
- Move `run_tests.sh`/`RunTests.bat` to `Tests/Headless/` and update paths to
  `../bin/`.
- Split `TestPrimitivesPixels` into one program plus family units in
  `Tests/Headless/PrimitiveTests/` (`uPrimPixelBase` and ellipse/line/
  rect-frame/circle/poly units), keeping the same case coverage and SP ref
  filter mode.

### Visual primitive tests
- Normalize `TestTriangle`, `TestQuad`, `TestPolygon`, `TestRegPoly`,
  `TestRndRectC`, `TestRndRectE` and `TestEllipseInRect` to the common
  draw/fill comparison style where applicable, without enabling
  unimplemented primitive modes.

### Documentation
- Update `README.md`, `Tests/Readme.md` and `Tests/Primitives/Readme.md` for
  the new test layout and commands.

## 2026-12-06 00:29

Fix RenderDynStrClipped overflow alignment for bitmap and debug fonts.

### `Classes/ucCHXSDL3FontBitmap.pas`
- Keep logical text alignment when text is wider than `ClipWidth`: remove the
  `DrawX < X` clamp so `taRight`/`taCenter` can anchor outside the clip area.
- Clip glyph drawing symmetrically to `[X, X + ClipWidth]` on both left and
  right edges to avoid spilling outside the clip.
- Use Markdown backticks instead of PasDoc `@code` in the unit header comments.

### `Classes/ucCHXSDL3FontDebug.pas`
- When text overflows `ClipWidth`, select the visible UTF-8 character window by
  alignment: prefix for `taLeft`, suffix for `taRight`, center for `taCenter`.
- Keep the existing `ClipWidth` character limit and width/alignment calculation.

### `Tests/TestFontBitmap.pas`
- Update `TestClip` to cover logical overflow alignment with a known color
  atlas (`?` red/black, `A` white/black): `taLeft` shows prefix, `taRight`
  shows tail, `taCenter` keeps the center.
- Keep the full-width return value and `ClipWidth = 0` checks.

### `Units/uCHXSDL3TypeHelpers.pas`
- Fix a `RoundFloat` syntax error (`;` before `else`) that broke compilation.

## 2026-12-05 23:34

Fixing little things in `RELEASE` build, that don't show on `DEBUG` build.

- Removings warning about not initialized vars in `CHXSDL3TypeHelpers` and
  `Frame.inc`.
- **¡`SPLine` lose `X1` parameter value!**, when optimizations are enabled ¿?
  ¿FPC bug? Disabling them and `SPLine` works as expected.

## 2026-12-05 18:01

Add FP circles and point/line mirror variants

### `Classes/CHXSDL3Renderer/Circle.inc`
- Add `FPCircle`, `FPCircleBorder`, `FPCircleFilled` and
  `FPCircleFillOnly`; round inputs with `RoundFloat` and delegate to the
  matching SP method.

### `Classes/ucCHXSDL3Renderer.pas`
- Declare the new FP circle and point/line mirror methods.
- Document that FP variants round inputs with `RoundFloat` and delegate to SP.

### `Classes/CHXSDL3Renderer/Point.inc`
- Add `FPPointMirrorHV` and `FPPointMirrorHVFilled`.
- Unify `FPPointMirrorH/V/HFilled/VFilled` to round inputs and delegate to SP.
- Fix `FPPointMirrorV` using `Y` as its `X` coordinate.

### `Classes/CHXSDL3Renderer/Line.inc`
- Add `FPLineMirrorH`, `FPLineMirrorV` and `FPLineMirrorHV`; round inputs
  and delegate to SP.

### `Tests/TestPrimitivesPixels.pas`
- Add `TestFPCircleRef` and `TestFPMirrorRef` covering FP/SP equivalence and
  fractional-input rounding.

### `Tests/Primitives/TestCircle.pas`
### `Tests/Primitives/TestEllipse.pas`
- Align the visual tests with `TestFrame`/`TestRect`: draw/fill enums, name
  arrays, `dmAll` and FP drawing paths.

### Documentation
- Update `CheatSheet.md`, `README.md` and `Tests/Readme.md` for the new FP
  coverage.

## 2026-12-05 16:12

Use BWidth as the total frame band width

### `Classes/CHXSDL3Renderer/Frame.inc`
- `FrameFilled` draws bands exactly `BorderW` wide; `BorderW=0` draws nothing.
- Keep non-overlapping corner ownership: top owns upper-left, right upper-right, bottom lower-right, left lower-left.
- `FrameBorder` delegates to `FrameFilled` when any side is `<2`; otherwise it draws the outer rect and an inner rect inset by `BorderW-1`.
- `FrameFillOnly` shrinks 1px, subtracts 2 per side, and skips sides `<=2`.
- `FPFrameFillOnly` delegates with the rounded `TempRect`.

### `Classes/ucCHXSDL3Renderer.pas`
- Update PasDoc for `Frame`, `FrameBorder`, `FrameFilled` and `FrameFillOnly`: total band width, small-width behavior and negative pass-through.

### `Tests/TestPrimitivesPixels.pas`
- Update frame pixel expectations for `BWidth`-wide bands and the new corner ownership.
- Cover empty `BWidth=0` filled/border, `BWidth=1`, `BWidth=2`, `BWidth=4` borders, `FrameFillOnly` `B<=2` empty and `B=3` 1px fill.
- Update the FP frame reference helper to mirror `RoundRect`/`RoundFloat` band rounding.
- Cover fractional `FPFrameFillOnly` and `Frame` border + fill colors.
- Remove non-finite and huge-input frame assertions; these values are passed through to SDL.
- Suite: 24 cases, 1836 assertions, 0 unfreed blocks.

### `CheatSheet.md`
- Document total band width, empty `BWidth=0`, `FrameBorder` `<2` delegation, `FrameFillOnly` `<=2` empty and FP delegation.

### `Tests/Readme.md`
- Update `TestFPFrameRef` and `TestFrameWidthsRef` coverage notes.

### `Tests/Primitives/TestFrame.pas`
- Draw the default, SP and FP variants for `dmAll` in the `bmWidthWH` and `bmSides` border modes.

Verification: `SDL_VIDEODRIVER=dummy ./run_tests.sh` (all headless suites passed); `Tests/Primitives/TestFrame.pas` compiles.

## 2026-12-04 23:10

FPFrame[X] implementation.

- General cleaning of IA code in `cCHXSDL3Renderer`.
- Removed infinite / NaN checks, specially in **unsafe** methods.
- Implemented FPFrame[X] methods by hand.
- Some other little modifications: `IsValidArrayRange`, `RoundFloat`, etc.

## 2026-11-29 19:48

Add FPRect full-pixel rectangles and simplify SPRect

### `Classes/CHXSDL3Renderer/Rect.inc`
- Add `FPRect`, `FPRectBorder`, `FPRectFilled`, `FPRectFillOnly`, with `TSDL_FRect` and X/Y/W/H overloads.
- `FPRect*` validates finite `X/Y/W/H`, rounds `X/Y` with `CHXSDL3Round`, rounds opposite edges `X+W/Y+H`, computes `W=round(X+W)-round(X)`, `H=round(Y+H)-round(Y)`, and delegates `SPRect*`.
- `FPRectX` uses `SPRectX`, `SPRectX` uses `RectX`; no recursion.
- Add internal `CHXSDL3RoundFPRect` function and `CHXSDL3FPRectFinite`.
- No `CHXSDL3Round(W/H)` shortcut, no `MaxRasterIterations`, no `GetRenderBounds`, no `Int64`, no extra range checks. Preserve `BorderC/FillC`, color stack, negative `W/H`, `W/H<2`, no `X+W/Y+H`, no double-alpha.
- Make all `SPRect*` simple `Rect*` wrappers; no extra rounding/normalization. `SPRect -> Rect`, `SPRectBorder -> RectBorder`, `SPRectFilled -> RectFilled`, `SPRectFillOnly -> RectFillOnly`.
- `RectBorder` uses native `SDL_RenderRect` 1px instead of four `SDL_RenderFillRect` bands; no manual `W=0/H=0`, no float `=`, preserve `InvertDraw`, `W<2/H<2`, negative border adjustment.
- `RectFilled` no extra `W/H<0` normalization; preserve `InvertDraw`.
- `RectFillOnly` preserve original negative `W/H` handling, `InvertDraw`, inner rectangle and `Abs(W/H)<=2` no-fill.
- Validate finite rectangles in `Rect*`.
- Preserve `SPLine` axis-aligned rect behavior while `SPRectFilled` no longer rounds W/H; avoid `SPRectFilled` inline issue.

### `Classes/ucCHXSDL3Renderer.pas`
- Declare `FPRect*`, document Full Pixel opposite-edge rounding, finite validation, no `MaxRasterIterations`, no `GetRenderBounds`, no extra range checks, no `X+W/Y+H`.
- Update `SPRect*` docs: simple `Rect*`, no rounding, native `SDL_RenderRect`; no `inline` in implementations.

### `Classes/CHXSDL3Renderer/Auxiliar.inc`
- Keep `CHXSDL3Round` `CFloat`, no `Int64`, half-to-even.

### `Tests/TestPrimitivesPixels.pas`
- Add and register `TestFPRectRef`, `TestSPRectRef`, `CheckFPRectFilled`.
- `TestFPRectRef`: integer FP/SP, fractional/opposite-edge rounding, `.4/.2/.1`, `-2.4`, `2.99/3.01`, centered `2x4`, negative, `W/H=0`, `<1`, `W<2`, border/fill-only, no `X+W/Y+H`, no double-alpha, colors, overloads, non-finite, invisible, huge no `range error`.
- `TestSPRectRef`: `SPRect* == Rect*`, no rounding, subpixel, negative, `W<2`, `W=0`, `2x2`, `SDL_RenderRect`, color restoration, no `X+W`.
- Keep `SPLine`, `SPLines`, `SPFrame`, `SPRect` regressions.
- Suite has 23 cases and 1564 assertions; debug and `-dRELEASE`, no unfreed blocks in debug; `CHX_RUN_SPREF` updated.

### `CheatSheet.md`
- Document `FPRect*`, `SPRect*`, `RectBorder`, `FPRect` opposite-edge rounding, no `MaxRasterIterations`, no `GetRenderBounds`, centered `2.99/3.01 -> 2x4`.

### `README.md`
- FP family now includes rectangles.

### `Tests/Readme.md`
- Document `TestFPRectRef` and `TestSPRectRef`.

### `Tests/Primitives/TestRect.pas`
- Enable FP modes for `FPRectBorder`, `FPRectFilled`, `FPRect`.
- Note centered `W=2.99/H=3.01` can produce `2x4`, since `X`/`X+W`, `Y`/`Y+H` round separately.

## 2026-11-29 03:17

Add FPLine full-pixel rendering

### `Classes/ucCHXSDL3Renderer.pas`
- Add `FPLine` overloads for `TSDL_FPoint`, raw coordinates and `TCHXSDLFSegment`.
- Document Full Pixel semantics, `CHXSDL3Round`, `SPLine` delegation, finite validation, `MaxRasterIterations`, invisibility checks and unchanged FP/SP pixel equivalence for integer inputs.
- Document `CHXSDL3Round` and `FPEllipse*` rounding changes.
- Harden `SPLinePlot` to use `CHXSDL3Round`, safe `CFloat` pixel accumulators, `GetRenderBounds` visibility checks and no `Int64` intermediary for pixel rounding.

### `Classes/CHXSDL3Renderer/Auxiliar.inc`
- Add `CHXSDL3Round(X: CFloat): CFloat`, preserving FPC `Round` half-to-even behavior without `Int64`, `RoundTo` or `SimpleRoundTo`.

### `Classes/CHXSDL3Renderer/Line.inc`
- Replace the `FPLine` placeholder with the Full Pixel implementation.
- Keep `SPLine`, `SPLines`, mirrors and variable-width drawing behavior out of `FPLine` scope.

### `Classes/CHXSDL3Renderer/Ellipse.inc`
- Replace `Round` with `CHXSDL3Round` in `FPEllipse*` and `FPEllipseInRect*`.

### `Tests/TestPrimitivesPixels.pas`
- Add and register `TestFPLineRef`.
- Cover horizontal/vertical/diagonal/shallow/steep/reversed lines, points, length `<1`, integer FP/SP equivalence, fractional rounding, subpixels, negative coordinates, clipping, huge values, non-finite values, `MaxRasterIterations`, no double alpha, all overloads and `SPLine`/`SPLines` regressions.
- Suite now has 22 cases and 1373 assertions; verified in debug and `-dRELEASE`, with no unfreed blocks in debug.

### `CheatSheet.md`
- Document `FPLine`, `CHXSDL3Round`, corrected `CHXSDL3Round` usage, `SPLine` semantics and updated FP coverage.

### `README.md`
- Update `Known limitations`: FP now includes points, simple 1px lines and ellipses.

### Cleanup
- Remove obsolete template `Classes/CHXSDL3Renderer/0Base.inc`.
- Remove obsolete intentionally-invalid template `Tests/Primitives/0Base.pas`.
- Remove `Tests/.gitignore` entry `TestSDL3gfx.pas`, whose file no longer exists.

## 2026-11-28 17:29

Implement pixelated SP line, rect and frame primitives

### Renderer
- `Classes/ucCHXSDL3Renderer.pas`: add `SPLinePlot` helper declaration; update PasDoc for SP line/rect/frame semantics and fix the copy-paste frame doc comments.
- `Classes/CHXSDL3Renderer/Line.inc`: `SPLine` uses a pixelated DDA with subpixel offset, NaN/Inf/length checks, and point fallback for length < 1; `SPLines`/`SPLinesUnsafe` draw pixelated segments without double-drawing shared vertices and no longer call `LinesUnsafe`; `SPLineMirrorH/V/HV` use SP line/mirror primitives.
- `Classes/CHXSDL3Renderer/Rect.inc`: `SPRectFilled`/`SPRectFillOnly` normalize W/H, round size to integer (min 1 px), keep fractional position and no-op on empty rects; `SPRectBorder` draws four 1 px bands (fills when W/H < 2); `SPRect` dispatches to SP fill/border with `PushDrawColor`/`PopDrawColor`.
- `Classes/CHXSDL3Renderer/Frame.inc`: `SPFrame*` use SP rect primitives. `BWidth=0` draws a single border, `BWidth<0` expands outward, large positive `BWidth` fills, and fill-only draws nothing when the effective band width is <= 2.

### Tests
- `Tests/TestPrimitivesPixels.pas`: add SP line/lines/rect/frame reference pixel tests; `TestSPLineRef`, `TestSPLinesRef`, `TestSPRectRef` and `TestSPFrameRef` are enabled in the normal suite (21 cases, 0 skipped).

### Docs
- `CheatSheet.md`: add SP line/rect/frame signatures and short SP semantics.
- `README.md`: update known limitations (SP diagonal lines/rect/frame done; SP RegPoly still pending).

Verification: `SDL_VIDEODRIVER=dummy ./run_tests.sh` (all headless suites green), `TestPrimitivesPixels` (21 ok, 0 skipped, 0 leaks), affected primitive demos compile.
## 2026-11-28 12:33

Complete the ellipse FP family and add primitive pixel tests

### Renderer
- `Classes/ucCHXSDL3Renderer.pas`: declare and document `FPEllipse`, `FPEllipseBorder`, `FPEllipseFilled`, `FPEllipseFillOnly`, `FPEllipseInRect`, `FPEllipseInRectBorder`, `FPEllipseInRectFilled` and `FPEllipseInRectFillOnly` (`CFloat`).
- `Classes/CHXSDL3Renderer/Ellipse.inc`: implement FP as finite validation + `Round` + SP delegation; remove the old commented FP block and `EllipseInRectOnlyFillFP`. `FPEllipse` color dispatch uses `PushDrawColor`/`PopDrawColor`.

### Tests
- `Tests/SmokePrimitives.pas`: FP ellipse smoke cases (border, fill, fill-only, colors, rounding, negatives, W/H negatives, NaN, large radii, off-screen).
- `Tests/TestPrimitivesPixels.pas`: new 320x240 pixel suite (17 cases, 972 assertions) for ellipses and the other primitives; integrated in `run_tests.sh`, `RunTests.bat` and `Tests/Readme.md`.

### Docs
- `CheatSheet.md`: drawing families, FP rounding/limits and ellipse signatures.
- `README.md`: headless suite list and renderer variant limitations.
- `RoadMap.md`, `ToDo.md`: phase tracking and ToDo updates.

Verification: 6 headless suites green, debug and -dRELEASE builds, no memory leaks.
## 2026-11-27 00:47

Harden bitmap fonts: renderer wrappers, texture state and pixel tests

### Abstracts/ucaCHXSDL3Font.pas
- Store a `cCHXSDL3Renderer` reference, exposed as the new `Render` property.
- Keep `Renderer` as a read-only `PSDL_Renderer` shortcut to `Render.SDLRenderer`.

### Classes/ucCHXSDL3FontBitmap.pas
- Draw through `cCHXSDL3Renderer.RenderTexture`; texture functions still call SDL directly on purpose.
- Restore blend mode, color mod and alpha mod independently and only when saved.
- Add read-only `AtlasCols`/`AtlasRows` from `SDL_GetTextureSize`; warn on incomplete atlases and skip out-of-range glyphs.
- Draw a visible fallback (`'?'` if present in the atlas, otherwise the first glyph) for non-ASCII bytes and missing codepoints.
- Guard `RenderDynStrClipped` against empty text, zero clip width, missing texture/renderer and non-finite coordinates.
- Replace the Gray RTTI check with a virtual `GetTintEnabled` method.
- Fix `AColorKey`: `TSDL_Color` components are 0..255 bytes, not floats.

### Classes/ucCHXSDL3FontDebug.pas, ucCHXSDL3Engine.pas, Tests/TestComponents.pas
- Use `SetDrawColor`/`DebugText` renderer wrappers and pass `Render` when creating fonts.

### Classes/ucCHXSDL3Renderer.pas
- Remove `Get/SetTextureBlendMode`: they are texture functions, not renderer functions.

### Tests/TestFontBitmap.pas
- New headless pixel suite (8 cases, 53 assertions): Gray/Color rendering, tint, alpha, texture state restoration, color key, fallback glyph, clipping and invalid inputs.
- Generates its BMP atlas at runtime and removes its temporary directory.

### Tests/
- Add `TestFontBitmap` to `run_tests.sh` and `RunTests.bat`; document the suite in `Readme.md`.
- Fix the stale `uaCHXSDL3Component` unit name in `TestComponentsSetup.pas`.
- Use float `SameValue` assertions with sigma for colors and drop redundant integer casts.

### Docs
- `CheatSheet.md`: renderer-based font API, atlas limits, fallback rule and color key handling.
- `README.md`: known limitations for bitmap fonts, alignment and unfinished primitives.

## 2026-11-26 23:00

FontBitmap: refactor to Gray/Color variants and renderer helpers

### Classes/ucCHXSDL3FontBitmap.pas
- Refactor to `caCHXSDL3FontBitmap` base, `cCHXSDL3FontBitmapGray` (alpha mask from luminance, white=opaque/black=transparent, color/alpha mod from `Font.Color`), and `cCHXSDL3FontBitmapColor` (optional color key via `AColorKey`, no default key; respects surface alpha if no key). Keep `cCHXSDL3FontBitmap` as alias to Gray for compatibility.
- Add basic validation/logging for glyph size and columns; document atlas/grid format in comments.
- Render uses `SDL_RenderTexture` and restores texture color/alpha mod and blend mode as needed.

### Classes/ucCHXSDL3Renderer.pas
- Add `RenderTexture`, `SetTextureBlendMode`, and `GetTextureBlendMode` wrappers (no `inline` in implementation).

### Tests/TestComponents.pas
- Add comments clarifying default Gray usage and `cCHXSDL3FontBitmapColor` example with optional color key.

### CheatSheet.md
- Update FontBitmap section (base/Gray/Color/alias and notes).

## 2026-11-26 17:24

Cleanup text input and add Tab focus cycling

### `ucCHXSDL3Engine.pas`
- Removed obsolete commented text input code (STI*/TextInput/IsEditingText, IME/text input event handling, related Run/Init/Destroy comments). Kept `SDL3_textinput.h` style flow replaced by `cCHXSDL3TextEdit`.
- Added Tab/Shift+Tab to cycle focus among components in `HandleEvent` (fallback).

### `ToDo.md`
- Marked engine text input cleanup as done; noted Tab/Shift+Tab focus cycling done, arrows pending.

## 2026-11-26 16:32

Fonts, TextEdit and docs checkpoint

### Renames and API cleanup
- Renamed `Abstracts/uaCHXSDL3Component.pas` → `ucaCHXSDL3Component.pas`, `Abstracts/uaCHXSDL3Font.pas` → `ucaCHXSDL3Font.pas`; updated all `uses`.
- `caCHXSDL3Font.Color` exposed as public field (removed redundant property); `cCHXSDL3Label.Caption/Font/TextAlign` exposed as public fields.

### Components and fonts
- Added `cCHXSDL3Label` (one-line, clipped, aligned) and `cCHXSDL3TextEdit` (basic: focus via SDL text input, UTF-8 helpers, cursor, editing, horizontal scroll to keep cursor visible). Fixed focus by calling inherited mouse handling in `TextEdit.HandleEvent`.
- Added minimal `cCHXSDL3FontBitmap` (grid BMP atlas) and example usage in `Tests/TestComponents.pas`; added sample `Tests/font8x8.bmp`.

### Docs and roadmap
- Updated `RoadMap.md` (phases 1–5 marked, verification notes), `ToDo.md` (phase 6 TTF plan), `README.md` (project structure), `CheatSheet.md` (font/label/textedit sections).

## 2026-11-24 21:50

# Last changes (draft)

## Screenshots (PrtScr) and config

- `Classes/ucCHXSDL3Config.pas`: add `ScreenshotDir` (default `scrshots`), INI key `ScreenshotDir`, CLI `--screenshot-dir`, sanitize empty to default.
- `ucCHXSDL3Engine.pas`: handle `SDLK_PRINTSCREEN` in `HandleEvent` (set `RequestScreenshot`); take BMP before present via `SDL_RenderReadPixels` + `SDL_SaveBMP`, create dir if needed, name `<ExeBase>-YYYYMMDD-HHMMSS_N.bmp` (local time, suffix from `_1`), log via `SDL_Log`/`SDL_LogWarn`; add `RequestScreenshot`/`TakeScreenshotNow`.

## Tests and docs

- New `Tests/TestScreenshot.pas` (dummy/software) and integrated into `Tests/build.sh`, `Tests/Build.bat`, `Tests/run_tests.sh`, `Tests/RunTests.bat`.
- Updated `README.md` and `Tests/Readme.md` (headless suites list, `ScreenshotDir`, `--screenshot-dir`, screenshot note).
- `RoadMap.md` marked completed for the BMP screenshot plan.

## 2026-11-24 18:16

Update CHXTests and add opt-in JSON test reports

### Tests/CHXTests
- Update the submodule from 7cddc8d to 43512b1: JSON writer, failure
  summaries, documentation and fgl-based lists.

### ucCHXSDL3Engine.pas
- Document AddComponent as the only component initialization point and
  remove the duplicate Setup loop from Run.

### Tests/TestComponentsSetup.pas
- Add a headless suite that checks one Setup/Finish call for components
  added before Run and from the engine Setup, plus colors and LogPres.

### Tests/uCHXTestJSON.pas
- Add a shared helper for `--json`/`--json=` and `CHXTESTS_JSON`. Directories
  get one report per suite. A save error sets exit code 2 when the tests
  passed.

### Tests/TestConfig.pas, Tests/SmokePrimitives.pas,
### Tests/TestComponentsSetup.pas
- Keep the console writer and add the JSON writer only on demand.

### Tests/run_tests.sh, Tests/RunTests.bat
- Build and run the new TestComponentsSetup suite.

### README.md, Tests/Readme.md, ToDo.md
- Document the JSON option and the new suite; mark the double Setup item as
  done and note the pending SDL error investigation.

## 2026-11-17 17:41

Use CHXTests for headless tests and add cross-platform runners

### `.gitmodules`
- Register the CHXTests submodule under `Tests/CHXTests`.

### `Tests/CHXTests`
- Add CHXTests as a submodule pinned to `7cddc8d`.

### `Tests/fpcfg.cfg`
- Add `-FuCHXTests` and `-FiCHXTests` for the headless suites.

### `Tests/TestConfig.pas`
- Convert the program to a `cCHXTestGroup` suite with a console writer.
- Replace local `Check*` helpers with CHXTests assertions.
- Keep the 9 cases and 60 assertions.

### `Tests/SmokePrimitives.pas`
- Convert the program to a `cCHXTestGroup` suite with a shared window.
- Split the existing checks into 18 cases and 84 assertions.
- Keep the software renderer and the headless dummy-driver requirement.

### `Tests/run_tests.sh`
- Add a headless runner that builds and runs both suites.
- Default to `SDL_VIDEODRIVER=dummy` and propagate CHXTests exit codes.

### `Tests/RunTests.bat`
- Add the Windows equivalent based on `Build.bat`.

### `README.md`
- Document the CHXTests dependency, headless runners and project layout.

### `Tests/Readme.md`
- Document the CHXTests submodule, both runners and exit codes.

### `Classes/ucCHXSDL3Renderer.pas`
- Document that SDL3 `Clear` ignores alpha.

## 2026-11-16 18:13

Fix ShellCheck warnings in build and commit scripts

### `Tests/build.sh`
- Exit if `pushd` or `popd` fails.
- Quote `"$@"` so compiler arguments are preserved.

### `Tests/Primitives/build.sh`
- Exit if `pushd` or `popd` fails.
- Quote `"$@"` so compiler arguments are preserved.

### `git_commit.sh`
- Generate the yearly changelog index with `compgen` instead of `ls`.
- Use an explicit no-op redirection to truncate `LastChanges.md`.

## 2026-11-14 00:33

Add configurable engine settings and command line options

### `Classes/ucCHXSDL3Config.pas`
- Add `FPS`, `LogicalPresentation`, `ShowFrameRate` and `VSync` settings.
- Use `TSDL_RendererLogicalPresentation` and SDL3 constants directly.
- Add `ApplyCommandLine` overloads with sequential argument processing.
- Support `--config`, `--width`, `--height`, `--scale`, `--fullscreen`,
  `--render`, `--fps`, `--logical`, `--show-fps` and `--vsync`.
- Accept `--key=value`, `--key value`, boolean `--no-*` and
  `--key=true|false`, and `--` as the end of engine options.
- Add `Sanitize` to clamp ranges and validate the logical presentation mode.
- Change `LoadFromIni` and `SaveToIni` to accept `TCustomIniFile`.
- Add helpers to convert logical presentation modes to and from strings.

### `Classes/ucCHXSDL3Window.pas`
- Add logical presentation and VSync parameters to `Create`.
- Apply `SDL_SetRenderVSync` and use the requested logical presentation mode.

### `ucCHXSDL3Engine.pas`
- Add a values constructor with `AutoInit` first and the new settings.
- Add constructors for an INI filename and an already opened `TCustomIniFile`.
- Apply and sanitize configuration in `Init`, including command line options.
- Use `Config.FPS` in `Run` and keep `ShowFrameRate` synchronized with
  `Config`.

### `Tests/TestConfig.pas`
- Add non-interactive tests for defaults, INI serialization, command line
  parsing, repeated options and configuration precedence.

### `Tests`
- Update engine constructor calls to the new signature.
- Document the configuration tests in `Tests/Readme.md`.

### Documentation
- Document the configuration constructors, INI keys and command line options.
- Update `CheatSheet.md` with the new configuration API.

### `.gitignore`
- Ignore the local `PENDIENTES.md` audit notes.

## 2026-11-13 20:01

Harden drawing primitives and SDL resource handling

### `Classes/CHXSDL3Renderer/Auxiliar.inc`
- Add `CHXSDL3IsFinite` to reject NaN and infinite geometry values.
- Add `GetRenderBounds` to query the current logical or output render
  bounds at call time.
- Normalize array range validation parameters to `CInt`.

### `Classes/ucCHXSDL3Renderer.pas`
- Add `MaxRegPolySides` and `MaxRasterIterations` safety limits.
- Normalize SDL-facing index and count parameters to `CInt`.
- Remove `inline` from polygon border helpers that now set SDL errors.
- Fix the `PointMirrorHVFilled` documentation mapping.
- Document that `SDL_RenderGeometryRaw`, `SDL_RenderPresent`,
  `SDL_RenderDebugTextFormat` and `SDL_RenderCopy` remain outside the
  basic wrapper.

### `Classes/CHXSDL3Renderer/Circle.inc`
- Reject non-finite coordinates and radii.
- Skip circles completely outside the render bounds.
- Limit huge radii before entering rasterization loops.
- Guard misconfigured vertex counts.
- Use `Cardinal` indices for `SDL_RenderGeometryRaw` and pass
  `SizeOf(Cardinal)`.
- Preserve validation failures in border wrappers.

### `Classes/CHXSDL3Renderer/Ellipse.inc`
- Reject non-finite coordinates and radii.
- Skip ellipses completely outside the render bounds.
- Limit huge radii before entering rasterization loops.
- Use `Cardinal` indices for `SDL_RenderGeometryRaw` and pass
  `SizeOf(Cardinal)`.
- Preserve validation failures in border wrappers.

### `Classes/CHXSDL3Renderer/RndRect.inc`
- Add finite-value, radius and off-screen guards to the circular and
  elliptical rounded-rectangle rasterizers.
- Prevent huge radii from entering integer rasterization loops.

### `Classes/CHXSDL3Renderer/Polygon.inc`
- Validate unsafe polygon ranges with `Int64` arithmetic.
- Reject non-finite polygon points.
- Clip scanlines and X spans to the visible viewport.
- Bound scanline iterations with `MaxRasterIterations`.
- Preserve validation failures in border and fill wrappers.
- Handle one and two point polygons in `SPPolygonFilledUnsafe`.
- Remove the incorrect `Odd(PairCount)` check from `SegmentsUnsafe`.

### `Classes/CHXSDL3Renderer/RegPoly.inc`
- Add `NSides` and finite-value guards.
- Limit the number of regular polygon sides.
- Use `Cardinal` indices for `SDL_RenderGeometryRaw`.

### `Classes/CHXSDL3Renderer/Color.inc`
- Keep the color cache coherent only after successful SDL color updates.
- Roll back `PushDrawColor` and `PopDrawColor` on failure.

### Other renderer primitives
(`Classes/CHXSDL3Renderer/Line.inc`, `Point.inc`, `Quad.inc`, `Rect.inc`,
`Triangle.inc`)
- Normalize SDL-facing index and count types to `CInt`.
- Keep native point, line and rect calls inside the basic primitives.

### `Classes/ucCHXSDL3Window.pas`
- Add `ReleaseResources` and free the renderer, window and video subsystem
  if construction fails.
- Roll back logical presentation stack changes on failure.
- Use `CInt` for render sizes.

### `ucCHXSDL3Engine.pas`
- Use `LogPresMode` in all `PushRenderSize` calls.
- Fix SDL error and allocation diagnostics in the destructor.

### `Classes/ucCHXSDL3FPSManager.pas`
- Clamp and cast the `SDL_Delay` argument to `UInt32`.

### `Tests/SmokePrimitives.pas`, `Tests/Readme.md`
- Add a non-interactive smoke test for valid and invalid primitives,
  safety limits and resource stacks.
- Document running the smoke test with the dummy video driver.

### `git_commit.sh`
- Add emoji markers to status messages.

## 2026-11-11 03:37

Add per-year changelog and commit helper script

### `git_commit.sh`
- Translate the script to English.
- Write entries to `ChangeLog<YYYY>.md` and regenerate `CHANGELOG.md`
  as the yearly index.
- Strip HTML comments from the draft before using it as the commit
  message and changelog entry.
- Back up and restore the changelog files if the commit fails.
- Check for a Git work tree with `git rev-parse --is-inside-work-tree`,
  so the script also works from submodules and subdirectories.
- Keep `LastChanges.md` on failure and clear it only after a successful
  commit.

### `.gitignore`
- Ignore the local `LastChanges.md` draft.

### `LastChanges.example.md`
- Add the changelog entry template and instructions.

### `CHANGELOG.md`, `ChangeLog2026.md`
- Add the changelog index and the initial yearly file.

### `README.md`
- Document the development process and the changelog workflow.

