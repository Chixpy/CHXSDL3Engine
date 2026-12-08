unit uSmokeFrame;
{< cSmokeFrameTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeFrameTests }

  cSmokeFrameTests = class(cSmokeTestBase)
  published
    procedure TestFrame;
  end;

implementation

procedure cSmokeFrameTests.TestFrame;
begin
  MustTrue(R.FrameBorder(20, 210, 40, 20, 2), 'FrameBorder');
  MustTrue(R.FrameFilled(20, 210, 40, 20, 2), 'FrameFilled');
  MustTrue(R.FrameFillOnly(20, 210, 40, 20, 2), 'FrameFillOnly');
end;

end.
