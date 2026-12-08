program TestHeadlessCircle;
{<
  Headless circle primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessCircle

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelCircle, uSmokeCircle;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelCircleTests, 'Pixel');
  Root.AddChildTest(cSmokeCircleTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessCircle', @Setup);
end.
