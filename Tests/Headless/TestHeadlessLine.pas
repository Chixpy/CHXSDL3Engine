program TestHeadlessLine;
{<
  Headless line/point primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessLine

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelLine, uSmokeLine;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelLineTests, 'Pixel');
  Root.AddChildTest(cSmokeLineTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessLine', @Setup);
end.
