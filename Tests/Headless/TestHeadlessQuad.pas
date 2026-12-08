program TestHeadlessQuad;
{<
  Headless quad primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessQuad

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelQuad, uSmokeQuad;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelQuadTests, 'Pixel');
  Root.AddChildTest(cSmokeQuadTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessQuad', @Setup);
end.
