unit uSmokeRect;
{< cSmokeRectTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeRectTests }

  cSmokeRectTests = class(cSmokeTestBase)
  published
    procedure TestRectBorder;
    procedure TestRectFilled;
  end;

implementation

procedure cSmokeRectTests.TestRectBorder;
begin
  MustTrue(R.RectBorder(0, 0, 20, 20), 'RectBorder');
end;

procedure cSmokeRectTests.TestRectFilled;
begin
  MustTrue(R.RectFilled(0, 0, 20, 20), 'RectFilled');
end;

end.
