{%MainUnit ../ucCHXSDL3Renderer.pas}
{ Circular / elliptical segment methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Segment vertex helpers
}

procedure cCHXSDL3Renderer.SegmentCVertices(var PArr : TSDLFPointDynArray;
  const X, Y, R, StartAngle, EndAngle : CFloat;
  const CounterClockwise : Boolean; const OctPoints : CInt);
var
  RAbs, Sweep : CFloat;
  NumSegments : CInt;
begin
  RAbs := Abs(R);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RAbs <= 0) or SameValue(Sweep, 0) then
  begin
    SetLength(PArr, 0);
    Exit;
  end;

  NumSegments := ArcCircleSegments(RAbs, Sweep, OctPoints);
  ArcRawVertices(PArr, X, Y, RAbs, RAbs, StartAngle, Sweep, NumSegments);
  if (ArcIsFullSweep(Sweep)) and (Length(PArr) > 1) then
    SetLength(PArr, Length(PArr) - 1);
end;

procedure cCHXSDL3Renderer.SegmentEVertices(var PArr : TSDLFPointDynArray;
  const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
  const CounterClockwise : Boolean; const QuadPoints : CInt);
var
  RXAbs, RYAbs, Sweep : CFloat;
  NumSegments : CInt;
begin
  RXAbs := Abs(RX);
  RYAbs := Abs(RY);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RXAbs <= 0) or (RYAbs <= 0) or SameValue(Sweep, 0) then
  begin
    SetLength(PArr, 0);
    Exit;
  end;

  NumSegments := ArcEllipseSegments(RXAbs, RYAbs, Sweep, QuadPoints);
  ArcRawVertices(PArr, X, Y, RXAbs, RYAbs, StartAngle, Sweep, NumSegments);
  if (ArcIsFullSweep(Sweep)) and (Length(PArr) > 1) then
    SetLength(PArr, Length(PArr) - 1);
end;

{
  SegmentC / SegmentE
}

function cCHXSDL3Renderer.SegmentCBorder(const X, Y, R, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const OctPoints : CInt) : Boolean;
var
  RAbs, Sweep : CFloat;
  PArr : TSDLFPointDynArray;
  Skip : Boolean;
begin
  RAbs := Abs(R);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RAbs <= 0) or SameValue(Sweep, 0) then Exit(True);

  if not ArcShapeCanDraw(X, Y, RAbs, RAbs, Skip) then Exit(False);
  if Skip then Exit(True);

  if ArcIsFullSweep(Sweep) then
    Exit(CircleBorder(X, Y, RAbs, OctPoints));

  SegmentCVertices(PArr, X, Y, RAbs, StartAngle, EndAngle,
    CounterClockwise, OctPoints);
  Result := PolygonBorder(PArr);
end;

function cCHXSDL3Renderer.SegmentCFilled(const X, Y, R, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const OctPoints : CInt) : Boolean;
var
  RAbs, Sweep : CFloat;
  PArr : TSDLFPointDynArray;
  Skip : Boolean;
begin
  RAbs := Abs(R);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RAbs <= 0) or SameValue(Sweep, 0) then Exit(True);

  if not ArcShapeCanDraw(X, Y, RAbs, RAbs, Skip) then Exit(False);
  if Skip then Exit(True);

  if ArcIsFullSweep(Sweep) then
    Exit(CircleFilled(X, Y, RAbs, OctPoints));

  SegmentCVertices(PArr, X, Y, RAbs, StartAngle, EndAngle,
    CounterClockwise, OctPoints);
  Result := PolygonFilled(PArr);
end;

function cCHXSDL3Renderer.SegmentCFillOnly(const X, Y, R, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const OctPoints : CInt) : Boolean;
var
  RAbs, Sweep, ApexX, ApexY : CFloat;
  PArr : TSDLFPointDynArray;
  Skip : Boolean;
begin
  RAbs := Abs(R);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RAbs <= 0) or SameValue(Sweep, 0) then Exit(True);

  if not ArcShapeCanDraw(X, Y, RAbs, RAbs, Skip) then Exit(False);
  if Skip then Exit(True);

  if ArcIsFullSweep(Sweep) then
    Exit(CircleFillOnly(X, Y, RAbs, OctPoints));

  SegmentCVertices(PArr, X, Y, RAbs, StartAngle, EndAngle,
    CounterClockwise, OctPoints);
  if Length(PArr) < 2 then Exit(True);

  // A segment is convex: fan from its chord midpoint covers it without
  // overlapping triangles.
  ApexX := (PArr[0].X + PArr[High(PArr)].X) * 0.5;
  ApexY := (PArr[0].Y + PArr[High(PArr)].Y) * 0.5;
  Result := ArcFanFilled(PArr, ApexX, ApexY);
end;

function cCHXSDL3Renderer.SegmentEBorder(const X, Y, RX, RY, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const QuadPoints : CInt) : Boolean;
var
  RXAbs, RYAbs, Sweep : CFloat;
  PArr : TSDLFPointDynArray;
  Skip : Boolean;
begin
  RXAbs := Abs(RX);
  RYAbs := Abs(RY);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RXAbs <= 0) or (RYAbs <= 0) or SameValue(Sweep, 0) then Exit(True);

  if not ArcShapeCanDraw(X, Y, RXAbs, RYAbs, Skip) then Exit(False);
  if Skip then Exit(True);

  if ArcIsFullSweep(Sweep) then
    Exit(EllipseBorder(X, Y, RXAbs, RYAbs, QuadPoints));

  SegmentEVertices(PArr, X, Y, RXAbs, RYAbs, StartAngle, EndAngle,
    CounterClockwise, QuadPoints);
  Result := PolygonBorder(PArr);
end;

function cCHXSDL3Renderer.SegmentEFilled(const X, Y, RX, RY, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const QuadPoints : CInt) : Boolean;
var
  RXAbs, RYAbs, Sweep : CFloat;
  PArr : TSDLFPointDynArray;
  Skip : Boolean;
begin
  RXAbs := Abs(RX);
  RYAbs := Abs(RY);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RXAbs <= 0) or (RYAbs <= 0) or SameValue(Sweep, 0) then Exit(True);

  if not ArcShapeCanDraw(X, Y, RXAbs, RYAbs, Skip) then Exit(False);
  if Skip then Exit(True);

  if ArcIsFullSweep(Sweep) then
    Exit(EllipseFilled(X, Y, RXAbs, RYAbs, QuadPoints));

  SegmentEVertices(PArr, X, Y, RXAbs, RYAbs, StartAngle, EndAngle,
    CounterClockwise, QuadPoints);
  Result := PolygonFilled(PArr);
end;

function cCHXSDL3Renderer.SegmentEFillOnly(const X, Y, RX, RY, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const QuadPoints : CInt) : Boolean;
var
  RXAbs, RYAbs, Sweep, ApexX, ApexY : CFloat;
  PArr : TSDLFPointDynArray;
  Skip : Boolean;
begin
  RXAbs := Abs(RX);
  RYAbs := Abs(RY);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RXAbs <= 0) or (RYAbs <= 0) or SameValue(Sweep, 0) then Exit(True);

  if not ArcShapeCanDraw(X, Y, RXAbs, RYAbs, Skip) then Exit(False);
  if Skip then Exit(True);

  if ArcIsFullSweep(Sweep) then
    Exit(EllipseFillOnly(X, Y, RXAbs, RYAbs, QuadPoints));

  SegmentEVertices(PArr, X, Y, RXAbs, RYAbs, StartAngle, EndAngle,
    CounterClockwise, QuadPoints);
  if Length(PArr) < 2 then Exit(True);

  // A segment is convex: fan from its chord midpoint covers it without
  // overlapping triangles.
  ApexX := (PArr[0].X + PArr[High(PArr)].X) * 0.5;
  ApexY := (PArr[0].Y + PArr[High(PArr)].Y) * 0.5;
  Result := ArcFanFilled(PArr, ApexX, ApexY);
end;

function cCHXSDL3Renderer.SegmentC(const X, Y, R, StartAngle,
  EndAngle : CFloat; const BorderC, FillC : TSDL_FColor;
  const CounterClockwise : Boolean; const OctPoints : CInt) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := SegmentCFilled(X, Y, R, StartAngle, EndAngle,
      CounterClockwise, OctPoints) and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := SegmentCFillOnly(X, Y, R, StartAngle, EndAngle,
      CounterClockwise, OctPoints) and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and SegmentCBorder(X, Y, R, StartAngle, EndAngle,
        CounterClockwise, OctPoints) and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.SegmentE(const X, Y, RX, RY, StartAngle,
  EndAngle : CFloat; const BorderC, FillC : TSDL_FColor;
  const CounterClockwise : Boolean; const QuadPoints : CInt) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := SegmentEFilled(X, Y, RX, RY, StartAngle, EndAngle,
      CounterClockwise, QuadPoints) and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := SegmentEFillOnly(X, Y, RX, RY, StartAngle, EndAngle,
      CounterClockwise, QuadPoints) and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and SegmentEBorder(X, Y, RX, RY, StartAngle, EndAngle,
        CounterClockwise, QuadPoints) and Result;

  Result := PopDrawColor and Result;
end;
