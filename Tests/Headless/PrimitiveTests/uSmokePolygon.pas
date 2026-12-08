unit uSmokePolygon;
{< cSmokePolygonTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokePolygonTests }

  cSmokePolygonTests = class(cSmokeTestBase)
  published
    procedure TestPolygon;
    procedure TestPolygonRanges;
  end;

implementation

procedure cSmokePolygonTests.TestPolygon;
var
  PArr: TSDLFPointDynArray;
begin
  SetLength(PArr, 4);
  PArr[0].Init(10, 10);
  PArr[1].Init(50, 10);
  PArr[2].Init(50, 50);
  PArr[3].Init(10, 50);
  MustTrue(R.PolygonBorder(PArr), 'PolygonBorder');
  MustTrue(R.PolygonFilled(PArr), 'PolygonFilled');
  MustTrue(R.PolygonFillOnly(PArr), 'PolygonFillOnly');
  MustTrue(R.FPPolygonBorder(PArr), 'FPPolygonBorder');
  MustTrue(R.FPPolygonFilled(PArr), 'FPPolygonFilled');
  MustTrue(R.FPPolygonFillOnly(PArr), 'FPPolygonFillOnly');
end;

procedure cSmokePolygonTests.TestPolygonRanges;
var
  PArr: TSDLFPointDynArray;
  i: Integer;
begin
  // Invalid polygon ranges.
  SetLength(PArr, 4);
  for i := 0 to High(PArr) do
    PArr[i].Init(10 + i * 10, 10);
  MustFalse(R.PolygonBorder(PArr, 0, 10), 'PolygonBorder(count too big)');
  MustFalse(R.PolygonBorder(PArr, -1, 4), 'PolygonBorder(negative index)');
  MustTrue(R.PolygonBorder(PArr, 0, 0), 'PolygonBorder(empty)');

  // Huge polygon must be clipped to the viewport, not loop forever.
  SetLength(PArr, 4);
  PArr[0].Init(-1e30, -1e30);
  PArr[1].Init(1e30, -1e30);
  PArr[2].Init(1e30, 1e30);
  PArr[3].Init(-1e30, 1e30);
  MustTrue(R.FPPolygonFilled(PArr, 0, 4), 'FPPolygonFilled(huge)');
end;

end.
