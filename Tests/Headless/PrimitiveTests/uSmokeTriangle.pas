unit uSmokeTriangle;
{< cSmokeTriangleTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeTriangleTests }

  cSmokeTriangleTests = class(cSmokeTestBase)
  published
    procedure TestTriangle;
  end;

implementation

procedure cSmokeTriangleTests.TestTriangle;
begin
  MustTrue(R.TriangleBorder(240, 160, 280, 160, 260, 200),
    'TriangleBorder');
  MustTrue(R.TriangleFilled(240, 160, 280, 160, 260, 200),
    'TriangleFilled');
  MustTrue(R.TriangleFillOnly(240, 160, 280, 160, 260,
    200), 'TriangleFillOnly');
  MustTrue(R.FPTriangleBorder(240, 160, 280, 160, 260,
    200), 'FPTriangleBorder');
  MustTrue(R.FPTriangleFilled(240, 160, 280, 160, 260,
    200), 'FPTriangleFilled');
  MustTrue(R.FPTriangleFillOnly(240, 160, 280, 160, 260,
    200), 'FPTriangleFillOnly');
end;

end.
