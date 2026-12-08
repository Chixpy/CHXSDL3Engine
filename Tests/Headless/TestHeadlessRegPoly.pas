program TestHeadlessRegPoly;
{<
  Headless regular polygon primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessRegPoly

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelRegPoly, uSmokeRegPoly;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelRegPolyTests, 'Pixel');
  Root.AddChildTest(cSmokeRegPolyTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessRegPoly', @Setup);
end.
