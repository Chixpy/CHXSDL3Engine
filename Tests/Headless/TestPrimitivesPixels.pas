program TestPrimitivesPixels;
{<
  Non-interactive pixel tests for cCHXSDL3Renderer primitives, using CHXTests.

  A 320x240 software renderer with logical presentation disabled is used, so
  the expected pixels are deterministic.

  This is the manual aggregate of every `uPrimPixel*` family unit. The
  headless runner executes the per-family `TestHeadless*` programs instead, so
  cases are not duplicated there.

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestPrimitivesPixels

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelEllipse, uPrimPixelCircle, uPrimPixelRing, uPrimPixelLine,
  uPrimPixelRect, uPrimPixelFrame, uPrimPixelArc, uPrimPixelSegment,
  uPrimPixelSector,
  uPrimPixelTriangle, uPrimPixelQuad,
  uPrimPixelPolygon, uPrimPixelRegPoly;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelEllipseTests, 'Ellipse');
  Root.AddChildTest(cPrimPixelCircleTests, 'Circle');
  Root.AddChildTest(cPrimPixelRingTests, 'Ring');
  Root.AddChildTest(cPrimPixelArcTests, 'Arc');
  Root.AddChildTest(cPrimPixelSegmentTests, 'Segment');
  Root.AddChildTest(cPrimPixelSectorTests, 'Sector');
  Root.AddChildTest(cPrimPixelLineTests, 'Line');
  Root.AddChildTest(cPrimPixelRectTests, 'Rect');
  Root.AddChildTest(cPrimPixelFrameTests, 'Frame');
  Root.AddChildTest(cPrimPixelTriangleTests, 'Triangle');
  Root.AddChildTest(cPrimPixelQuadTests, 'Quad');
  Root.AddChildTest(cPrimPixelPolygonTests, 'Polygon');
  Root.AddChildTest(cPrimPixelRegPolyTests, 'RegPoly');
end;

begin
  RunHeadlessSuite('TestPrimitivesPixels', @Setup);
end.
