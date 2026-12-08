program TestHeadlessEllipse;
{<
  Headless ellipse primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessEllipse

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelEllipse, uSmokeEllipse;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelEllipseTests, 'Pixel');
  Root.AddChildTest(cSmokeEllipseTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessEllipse', @Setup);
end.
