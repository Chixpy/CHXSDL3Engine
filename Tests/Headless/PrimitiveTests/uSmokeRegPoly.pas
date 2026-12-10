unit uSmokeRegPoly;
{< cSmokeRegPolyTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeRegPolyTests }

  cSmokeRegPolyTests = class(cSmokeTestBase)
  published
    procedure TestRegularPolygons;
    procedure TestRegularPolygonLimits;
  end;

implementation

procedure cSmokeRegPolyTests.TestRegularPolygons;
begin
  MustTrue(R.RegPolyCCBorder(200, 60, 20, 5), 'RegPolyCCBorder');
  MustTrue(R.RegPolyCCFilled(200, 60, 20, 5), 'RegPolyCCFilled');
  MustTrue(R.RegPolyCCFillOnly(200, 60, 20, 5), 'RegPolyCCFillOnly');
  MustTrue(R.RegPolySSBorder(250, 60, 20, 6), 'RegPolySSBorder');
  MustTrue(R.RegPolySSFilled(250, 60, 20, 6), 'RegPolySSFilled');
  MustTrue(R.RegPolySSFillOnly(250, 60, 20, 6), 'RegPolySSFillOnly');

  MustTrue(R.FPRegPolyCCBorder(200, 160, 20, 5), 'FPRegPolyCCBorder');
  MustTrue(R.FPRegPolyCCFilled(200, 160, 20, 5), 'FPRegPolyCCFilled');
  MustTrue(R.FPRegPolyCCFillOnly(200, 160, 20, 5), 'FPRegPolyCCFillOnly');
  MustTrue(R.FPRegPolySSBorder(250, 160, 20, 6), 'FPRegPolySSBorder');
  MustTrue(R.FPRegPolySSFilled(250, 160, 20, 6), 'FPRegPolySSFilled');
  MustTrue(R.FPRegPolySSFillOnly(250, 160, 20, 6), 'FPRegPolySSFillOnly');
end;

procedure cSmokeRegPolyTests.TestRegularPolygonLimits;
begin
  // Regular polygon safety limits.
  MustFalse(R.RegPolyCCBorder(10, 10, 10, 0), 'RegPolyCCBorder(NSides=0)');
  MustFalse(R.RegPolyCCBorder(10, 10, 10,
    MaxRegPolySides + 1), 'RegPolyCCBorder(NSides too big)');
end;

end.
