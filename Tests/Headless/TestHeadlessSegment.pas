program TestHeadlessSegment;
{<
  Headless segment primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessSegment

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelSegment, uSmokeSegment;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelSegmentTests, 'Pixel');
  Root.AddChildTest(cSmokeSegmentTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessSegment', @Setup);
end.
