unit uSmokeLine;
{< cSmokeLineTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeLineTests }

  cSmokeLineTests = class(cSmokeTestBase)
  published
    procedure TestPoint;
    procedure TestLine;
    procedure TestSegments;
  end;

implementation

procedure cSmokeLineTests.TestPoint;
begin
  MustTrue(R.Point(10, 10), 'Point');
end;

procedure cSmokeLineTests.TestLine;
begin
  MustTrue(R.Line(0, 0, 20, 20), 'Line');
end;

procedure cSmokeLineTests.TestSegments;
var
  SegArr: TSDLFSegmentDynArray;
begin
  // Segment array variant.
  SetLength(SegArr, 2);
  SegArr[0].P1.Init(0, 0); SegArr[0].P2.Init(10, 10);
  SegArr[1].P1.Init(10, 10); SegArr[1].P2.Init(20, 0);
  MustTrue(R.Segments(SegArr, 0, 0), 'Segments(array)');
  MustFalse(R.Segments(SegArr, 0, 5), 'Segments(array, bad count)');
end;

end.
