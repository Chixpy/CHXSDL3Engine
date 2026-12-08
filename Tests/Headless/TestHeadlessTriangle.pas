program TestHeadlessTriangle;
{<
  Headless triangle primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessTriangle

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelTriangle, uSmokeTriangle;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelTriangleTests, 'Pixel');
  Root.AddChildTest(cSmokeTriangleTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessTriangle', @Setup);
end.
