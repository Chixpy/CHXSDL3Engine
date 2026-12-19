program TestHeadlessRing;
{<
  Headless ring primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessRing

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelRing, uSmokeRing;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelRingTests, 'Pixel');
  Root.AddChildTest(cSmokeRingTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessRing', @Setup);
end.
