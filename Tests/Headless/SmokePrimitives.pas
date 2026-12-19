program SmokePrimitives;
{<
  Non-interactive smoke tests for cCHXSDL3Renderer error handling, using
  CHXTests.

  This is the manual aggregate of every `uSmoke*` family unit. The headless
  runner executes the per-family `TestHeadless*` programs instead, so cases
  are not duplicated there.

  It needs an SDL video driver. On headless environments it can be run with:

    SDL_VIDEODRIVER=dummy ./bin/SmokePrimitives

  The program exits with the CHXTests result code.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uSmokeLine, uSmokeRect, uSmokeFrame, uSmokeCircle, uSmokeEllipse,
  uSmokeRing, uSmokeArc, uSmokeSegment, uSmokeSector, uSmokeTriangle,
  uSmokeQuad,
  uSmokePolygon, uSmokeRegPoly,
  uSmokeRndRect, uSmokeMisc;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cSmokeLineTests, 'Line');
  Root.AddChildTest(cSmokeRectTests, 'Rect');
  Root.AddChildTest(cSmokeFrameTests, 'Frame');
  Root.AddChildTest(cSmokeCircleTests, 'Circle');
  Root.AddChildTest(cSmokeEllipseTests, 'Ellipse');
  Root.AddChildTest(cSmokeRingTests, 'Ring');
  Root.AddChildTest(cSmokeArcTests, 'Arc');
  Root.AddChildTest(cSmokeSegmentTests, 'Segment');
  Root.AddChildTest(cSmokeSectorTests, 'Sector');
  Root.AddChildTest(cSmokeTriangleTests, 'Triangle');
  Root.AddChildTest(cSmokeQuadTests, 'Quad');
  Root.AddChildTest(cSmokePolygonTests, 'Polygon');
  Root.AddChildTest(cSmokeRegPolyTests, 'RegPoly');
  Root.AddChildTest(cSmokeRndRectTests, 'RndRect');
  Root.AddChildTest(cSmokeMiscTests, 'Misc');
end;

begin
  RunHeadlessSuite('SmokePrimitives', @Setup);
end.
