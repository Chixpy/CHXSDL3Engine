unit uSmokeQuad;
{< cSmokeQuadTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeQuadTests }

  cSmokeQuadTests = class(cSmokeTestBase)
  published
    procedure TestQuad;
  end;

implementation

procedure cSmokeQuadTests.TestQuad;
begin
  MustTrue(R.QuadBorder(180, 100, 220, 100, 220, 140,
    180, 140), 'QuadBorder');
  MustTrue(R.QuadFilled(180, 100, 220, 100, 220, 140,
    180, 140), 'QuadFilled');
  MustTrue(R.QuadFillOnly(180, 100, 220, 100, 220, 140,
    180, 140), 'QuadFillOnly');
  MustTrue(R.FPQuadBorder(180, 100, 220, 100, 220, 140,
    180, 140), 'FPQuadBorder');
  MustTrue(R.FPQuadFilled(180, 100, 220, 100, 220, 140,
    180, 140), 'FPQuadFilled');
  MustTrue(R.FPQuadFillOnly(180, 100, 220, 100, 220, 140,
    180, 140), 'FPQuadFillOnly');
end;

end.
