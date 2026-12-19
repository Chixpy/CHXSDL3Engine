program TestHeadlessArc;
{<
  Headless arc primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessArc

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelArc, uSmokeArc;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelArcTests, 'Pixel');
  Root.AddChildTest(cSmokeArcTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessArc', @Setup);
end.
