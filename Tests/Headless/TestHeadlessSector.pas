program TestHeadlessSector;
{<
  Headless sector primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessSector

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelSector, uSmokeSector;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelSectorTests, 'Pixel');
  Root.AddChildTest(cSmokeSectorTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessSector', @Setup);
end.
