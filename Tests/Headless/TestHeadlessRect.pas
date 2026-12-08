program TestHeadlessRect;
{<
  Headless rect primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessRect

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelRect, uSmokeRect;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelRectTests, 'Pixel');
  Root.AddChildTest(cSmokeRectTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessRect', @Setup);
end.
