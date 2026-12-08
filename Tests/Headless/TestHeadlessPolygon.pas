program TestHeadlessPolygon;
{<
  Headless polygon primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessPolygon

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelPolygon, uSmokePolygon;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelPolygonTests, 'Pixel');
  Root.AddChildTest(cSmokePolygonTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessPolygon', @Setup);
end.
