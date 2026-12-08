program TestHeadlessRndRect;
{<
  Headless rounded-rect primitive smoke tests.

  There are no pixel-level rounded-rect tests yet, so this suite only runs the
  smoke checks.

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessRndRect

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uSmokeRndRect;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cSmokeRndRectTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessRndRect', @Setup);
end.
