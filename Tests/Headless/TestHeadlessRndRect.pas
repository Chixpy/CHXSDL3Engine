program TestHeadlessRndRect;
{<
  Headless rounded-rect primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessRndRect

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelRndRect, uSmokeRndRect;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelRndRectTests, 'Pixel');
  Root.AddChildTest(cSmokeRndRectTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessRndRect', @Setup);
end.
