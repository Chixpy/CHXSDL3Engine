unit uSmokeRndRect;
{< cSmokeRndRectTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeRndRectTests }

  cSmokeRndRectTests = class(cSmokeTestBase)
  published
    procedure TestRoundedRects;
  end;

implementation

procedure cSmokeRndRectTests.TestRoundedRects;
begin
  MustTrue(R.FPRndRectCBorder(20, 160, 40, 30, 8), 'RndRectCBorder');
  MustTrue(R.FPRndRectCFilled(20, 160, 40, 30, 8), 'RndRectCFilled');
  MustTrue(R.FPRndRectCFillOnly(20, 160, 40, 30, 8),
    'RndRectCFillOnly');
  MustTrue(R.RndRectCFilled(20, 160, 40, 30, 8), 'RndRectCFilled');
  MustTrue(R.RndRectEFilled(80, 160, 40, 30, 12, 8), 'RndRectEFilled');
  MustTrue(R.FPRndRectEBorder(80, 160, 40, 30, 12, 8),
    'RndRectEBorder');
  MustTrue(R.FPRndRectEFilled(80, 160, 40, 30, 12, 8),
    'RndRectEFilled');
  MustTrue(R.FPRndRectEFillOnly(80, 160, 40, 30, 12, 8),
    'RndRectEFillOnly');
end;

end.
