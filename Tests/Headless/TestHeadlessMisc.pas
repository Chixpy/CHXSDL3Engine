program TestHeadlessMisc;
{<
  Headless renderer smoke tests for non-shape state (color stack and logical
  presentation).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessMisc

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uSmokeMisc;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cSmokeMiscTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessMisc', @Setup);
end.
