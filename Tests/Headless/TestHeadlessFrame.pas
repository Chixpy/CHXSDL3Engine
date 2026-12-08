program TestHeadlessFrame;
{<
  Headless frame primitive tests (pixel + smoke).

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestHeadlessFrame

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  ucCHXTestGroup, uHeadlessSuite,
  uPrimPixelFrame, uSmokeFrame;

procedure Setup(const Root: cCHXTestGroup);
begin
  Root.AddChildTest(cPrimPixelFrameTests, 'Pixel');
  Root.AddChildTest(cSmokeFrameTests, 'Smoke');
end;

begin
  RunHeadlessSuite('TestHeadlessFrame', @Setup);
end.
