{%MainUnit ../ucCHXSDL3Renderer.pas}
{ Circular / elliptical sector methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Sector vertex helpers
}

procedure cCHXSDL3Renderer.SectorCVertices(var PArr : TSDLFPointDynArray;
  const X, Y, R, StartAngle, EndAngle : CFloat;
  const CounterClockwise : Boolean; const OctPoints : CInt);
var
  ArcPts : TSDLFPointDynArray;
  i : CInt;
begin
  SegmentCVertices(ArcPts, X, Y, R, StartAngle, EndAngle,
    CounterClockwise, OctPoints);
  if Length(ArcPts) = 0 then
  begin
    SetLength(PArr, 0);
    Exit;
  end;

  SetLength(PArr, Length(ArcPts) + 1);
  PArr[0].Init(X, Y);
  for i := 0 to High(ArcPts) do
    PArr[i + 1] := ArcPts[i];
end;

procedure cCHXSDL3Renderer.SectorEVertices(var PArr : TSDLFPointDynArray;
  const X, Y, RX, RY, StartAngle, EndAngle : CFloat;
  const CounterClockwise : Boolean; const QuadPoints : CInt);
var
  ArcPts : TSDLFPointDynArray;
  i : CInt;
begin
  SegmentEVertices(ArcPts, X, Y, RX, RY, StartAngle, EndAngle,
    CounterClockwise, QuadPoints);
  if Length(ArcPts) = 0 then
  begin
    SetLength(PArr, 0);
    Exit;
  end;

  SetLength(PArr, Length(ArcPts) + 1);
  PArr[0].Init(X, Y);
  for i := 0 to High(ArcPts) do
    PArr[i + 1] := ArcPts[i];
end;

{
  SectorC / SectorE
}

function cCHXSDL3Renderer.SectorCBorder(const X, Y, R, StartAngle,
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

  SectorCVertices(PArr, X, Y, RAbs, StartAngle, EndAngle,
    CounterClockwise, OctPoints);
  Result := PolygonBorder(PArr);
end;

function cCHXSDL3Renderer.SectorCFilled(const X, Y, R, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const OctPoints : CInt) : Boolean;
var
  RAbs, Sweep : CFloat;
  PArc : TSDLFPointDynArray;
  NumSegments : CInt;
  Skip : Boolean;
begin
  RAbs := Abs(R);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RAbs <= 0) or SameValue(Sweep, 0) then Exit(True);

  if not ArcShapeCanDraw(X, Y, RAbs, RAbs, Skip) then Exit(False);
  if Skip then Exit(True);

  if ArcIsFullSweep(Sweep) then
    Exit(CircleFilled(X, Y, RAbs, OctPoints));

  NumSegments := ArcCircleSegments(RAbs, Sweep, OctPoints);
  ArcRawVertices(PArc, X, Y, RAbs, RAbs, StartAngle, Sweep, NumSegments);
  Result := ArcFanFilled(PArc, X, Y);
end;

function cCHXSDL3Renderer.SectorCFillOnly(const X, Y, R, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const OctPoints : CInt) : Boolean;
var
  RAbs, Sweep : CFloat;
  PArc : TSDLFPointDynArray;
  NumSegments : CInt;
  Skip : Boolean;
begin
  RAbs := Abs(R);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RAbs <= 0) or SameValue(Sweep, 0) then Exit(True);

  if not ArcShapeCanDraw(X, Y, RAbs, RAbs, Skip) then Exit(False);
  if Skip then Exit(True);

  if ArcIsFullSweep(Sweep) then
    Exit(CircleFillOnly(X, Y, RAbs, OctPoints));

  NumSegments := ArcCircleSegments(RAbs, Sweep, OctPoints);
  ArcRawVertices(PArc, X, Y, RAbs, RAbs, StartAngle, Sweep, NumSegments);
  Result := ArcFanFilled(PArc, X, Y);
end;

function cCHXSDL3Renderer.SectorEBorder(const X, Y, RX, RY, StartAngle,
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

  SectorEVertices(PArr, X, Y, RXAbs, RYAbs, StartAngle, EndAngle,
    CounterClockwise, QuadPoints);
  Result := PolygonBorder(PArr);
end;

function cCHXSDL3Renderer.SectorEFilled(const X, Y, RX, RY, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const QuadPoints : CInt) : Boolean;
var
  RXAbs, RYAbs, Sweep : CFloat;
  PArc : TSDLFPointDynArray;
  NumSegments : CInt;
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

  NumSegments := ArcEllipseSegments(RXAbs, RYAbs, Sweep, QuadPoints);
  ArcRawVertices(PArc, X, Y, RXAbs, RYAbs, StartAngle, Sweep, NumSegments);
  Result := ArcFanFilled(PArc, X, Y);
end;

function cCHXSDL3Renderer.SectorEFillOnly(const X, Y, RX, RY, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const QuadPoints : CInt) : Boolean;
var
  RXAbs, RYAbs, Sweep : CFloat;
  PArc : TSDLFPointDynArray;
  NumSegments : CInt;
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

  NumSegments := ArcEllipseSegments(RXAbs, RYAbs, Sweep, QuadPoints);
  ArcRawVertices(PArc, X, Y, RXAbs, RYAbs, StartAngle, Sweep, NumSegments);
  Result := ArcFanFilled(PArc, X, Y);
end;

function cCHXSDL3Renderer.SectorC(const X, Y, R, StartAngle,
  EndAngle : CFloat; const BorderC, FillC : TSDL_FColor;
  const CounterClockwise : Boolean; const OctPoints : CInt) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := SectorCFilled(X, Y, R, StartAngle, EndAngle,
      CounterClockwise, OctPoints) and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := SectorCFillOnly(X, Y, R, StartAngle, EndAngle,
      CounterClockwise, OctPoints) and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and SectorCBorder(X, Y, R, StartAngle, EndAngle,
        CounterClockwise, OctPoints) and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.SectorE(const X, Y, RX, RY, StartAngle,
  EndAngle : CFloat; const BorderC, FillC : TSDL_FColor;
  const CounterClockwise : Boolean; const QuadPoints : CInt) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := SectorEFilled(X, Y, RX, RY, StartAngle, EndAngle,
      CounterClockwise, QuadPoints) and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := SectorEFillOnly(X, Y, RX, RY, StartAngle, EndAngle,
      CounterClockwise, QuadPoints) and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and SectorEBorder(X, Y, RX, RY, StartAngle, EndAngle,
        CounterClockwise, QuadPoints) and Result;

  Result := PopDrawColor and Result;
end;
