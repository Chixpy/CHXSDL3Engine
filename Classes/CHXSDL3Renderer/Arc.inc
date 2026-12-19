{%MainUnit ../ucCHXSDL3Renderer.pas}
{ Arc methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Arc auxiliar methods
}

function cCHXSDL3Renderer.ArcSweepAngle(const StartAngle, EndAngle : CFloat;
  const CounterClockwise : Boolean) : CFloat;
var
  Raw, TwoPi : CFloat;
begin
  Raw := EndAngle - StartAngle;
  if SameValue(Raw, 0) then Exit(0);

  TwoPi := 2 * Pi;
  if CounterClockwise then
  begin
    Raw -= Floor(Raw / TwoPi) * TwoPi;
    if SameValue(Raw, 0) or SameValue(Raw, TwoPi) then Raw := TwoPi;
    Result := Raw;
  end
  else
  begin
    Raw -= Ceil(Raw / TwoPi) * TwoPi;
    if SameValue(Raw, 0) or SameValue(Raw, -TwoPi) then Raw := -TwoPi;
    Result := Raw;
  end;
end;

procedure cCHXSDL3Renderer.ArcRawVertices(var PArr : TSDLFPointDynArray;
  const X, Y, RX, RY, StartAngle, Sweep : CFloat;
  const Segments : CInt);
var
  i : CInt;
  Angle, aSin, aCos : CFloat;
begin
  if Segments < 1 then
  begin
    SetLength(PArr, 0);
    Exit;
  end;

  SetLength(PArr, Segments + 1);
  for i := 0 to Segments do
  begin
    Angle := StartAngle + Sweep * CFloat(i) / Segments;
    SinCos(Angle, aSin, aCos);
    PArr[i].Init(X + RX * aCos, Y - RY * aSin);
  end;
end;

function cCHXSDL3Renderer.ArcCircleSegments(const R, Sweep : CFloat;
  const OctPoints : CInt) : CInt;
var
  ExtraPoints : CInt;
begin
  ExtraPoints := OctPoints;
  if ExtraPoints < MinOctCircleVertices then
  begin
    if Abs(R) < 1e9 then
      ExtraPoints := Round(AutoOctCircleVerticesRatio * SqRt(Abs(R)))
    else
      ExtraPoints := MaxOctCircleVertices;
  end;

  ExtraPoints := EnsureRange(ExtraPoints, MinOctCircleVertices,
    MaxOctCircleVertices);
  Result := Round((ExtraPoints + 1) * 8 * Abs(Sweep) / (2 * Pi));
  if Result < 1 then Result := 1;
end;

function cCHXSDL3Renderer.ArcEllipseSegments(const RX, RY, Sweep : CFloat;
  const QuadPoints : CInt) : CInt;
const
  kMinQuadPoints = 0;
  kMaxQuadPoints = 16;
  kQuadPointsRatio = {2 * } Pi / 2;
var
  ExtraPoints : CInt;
  MinR : CFloat;
begin
  ExtraPoints := QuadPoints;
  if ExtraPoints < kMinQuadPoints then
  begin
    MinR := Abs(Min(RX, RY));
    if MinR < 1e9 then
      ExtraPoints := Round(kQuadPointsRatio * SqRt(MinR))
    else
      ExtraPoints := kMaxQuadPoints;
  end;

  ExtraPoints := EnsureRange(ExtraPoints, kMinQuadPoints, kMaxQuadPoints);
  Result := Round((ExtraPoints + 1) * 4 * Abs(Sweep) / (2 * Pi));
  if Result < 1 then Result := 1;
end;

function cCHXSDL3Renderer.ArcBandFilled(const X, Y, RX, RY, StartAngle,
  Sweep, Thickness : CFloat; const Segments : CInt) : Boolean;
var
  PArr : TSDLFPointDynArray;
  Indices : array of Cardinal;
  FColor : TSDL_FColor;
  MinX, MinY, MaxX, MaxY, Margin : CFloat;
  Angle, aSin, aCos, PX, PY, NX, NY, Len, HalfT : CFloat;
  i, j : CInt;
  O0, I0, O1, I1 : Cardinal;
begin
  Margin := Abs(Thickness) * 0.5;
  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + RX + Margin < MinX) or (X - RX - Margin > MaxX)
      or (Y + RY + Margin < MinY) or (Y - RY - Margin > MaxY)) then
    Exit(True); // Completely outside the visible area.

  if (RX > MaxRasterIterations) or (RY > MaxRasterIterations) then
  begin
    SDL_SetError('%s(%s) %s: Radius(%f, %f) > %d',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%},
      RX, RY, MaxRasterIterations]);
    Exit(False);
  end;

  HalfT := Thickness * 0.5;
  SetLength(PArr, (Segments + 1) * 2);
  SetLength(Indices, Segments * 6);

  for i := 0 to Segments do
  begin
    Angle := StartAngle + Sweep * CFloat(i) / Segments;
    SinCos(Angle, aSin, aCos);

    PX := X + RX * aCos;
    PY := Y - RY * aSin;

    // Ellipse normal at the sampled angle.
    NX := RY * aCos;
    NY := -RX * aSin;
    Len := SqRt(NX * NX + NY * NY);
    if Len > 0 then
    begin
      NX /= Len;
      NY /= Len;
    end
    else
    begin
      NX := 0;
      NY := -1;
    end;

    PArr[i * 2].Init(PX + NX * HalfT, PY + NY * HalfT);
    PArr[i * 2 + 1].Init(PX - NX * HalfT, PY - NY * HalfT);
  end;

  for i := 0 to Segments - 1 do
  begin
    O0 := Cardinal(i * 2);
    I0 := Cardinal(i * 2 + 1);
    O1 := Cardinal(i * 2 + 2);
    I1 := Cardinal(i * 2 + 3);

    j := i * 6;
    Indices[j] := O0;
    Indices[j + 1] := I0;
    Indices[j + 2] := O1;
    Indices[j + 3] := O1;
    Indices[j + 4] := I0;
    Indices[j + 5] := I1;
  end;

  Result := GetDrawColor(FColor)
    and SDL_RenderGeometryRaw(SDLRenderer, nil,
      @PArr[0], SizeOf(TSDL_FPoint), // Points
      @FColor, 0, // Colors
      nil, 0, // UV
      CInt(Length(PArr)), @Indices[0], CInt(Length(Indices)),
      SizeOf(Cardinal)); // Indices
end;

function cCHXSDL3Renderer.ArcIsFullSweep(const Sweep : CFloat) : Boolean;
begin
  Result := Abs(Sweep) > (2 * Pi - 1e-3);
end;

function cCHXSDL3Renderer.ArcShapeCanDraw(const X, Y, RX, RY : CFloat;
  out Skip : Boolean) : Boolean;
var
  MinX, MinY, MaxX, MaxY : CFloat;
begin
  Skip := False;
  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + RX < MinX) or (X - RX > MaxX)
      or (Y + RY < MinY) or (Y - RY > MaxY)) then
  begin
    Skip := True;
    Exit(True); // Completely outside the visible area.
  end;

  if (RX > MaxRasterIterations) or (RY > MaxRasterIterations) then
  begin
    SDL_SetError('%s(%s) %s: Radius(%f, %f) > %d',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%},
      RX, RY, MaxRasterIterations]);
    Exit(False);
  end;

  Result := True;
end;

function cCHXSDL3Renderer.ArcFanFilled(const PArc : TSDLFPointDynArray;
  const CX, CY : CFloat) : Boolean;
var
  PArr : TSDLFPointDynArray;
  Indices : array of Cardinal;
  FColor : TSDL_FColor;
  NumSegments, i, j : CInt;
  CenterIdx : Cardinal;
begin
  NumSegments := Length(PArc) - 1;
  if NumSegments < 1 then Exit(False);

  SetLength(PArr, Length(PArc) + 1);
  for i := 0 to High(PArc) do
    PArr[i] := PArc[i];
  CenterIdx := Cardinal(High(PArr));
  PArr[High(PArr)].Init(CX, CY);

  SetLength(Indices, NumSegments * 3);
  for i := 0 to NumSegments - 1 do
  begin
    j := i * 3;
    Indices[j] := CenterIdx;
    Indices[j + 1] := Cardinal(i);
    Indices[j + 2] := Cardinal(i + 1);
  end;

  Result := GetDrawColor(FColor)
    and SDL_RenderGeometryRaw(SDLRenderer, nil,
      @PArr[0], SizeOf(TSDL_FPoint), // Points
      @FColor, 0, // Colors
      nil, 0, // UV
      CInt(Length(PArr)), @Indices[0], CInt(Length(Indices)),
      SizeOf(Cardinal)); // Indices
end;

{
  Arc vertex helpers
}

procedure cCHXSDL3Renderer.ArcCVertices(var PArr : TSDLFPointDynArray;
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
end;

procedure cCHXSDL3Renderer.ArcEVertices(var PArr : TSDLFPointDynArray;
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
end;

{
  ArcC / ArcE
}

function cCHXSDL3Renderer.ArcC(const X, Y, R, StartAngle, EndAngle : CFloat;
  const CounterClockwise : Boolean; const Thickness : CFloat;
  const OctPoints : CInt) : Boolean;
var
  RAbs, Sweep : CFloat;
  NumSegments : CInt;
begin
  RAbs := Abs(R);
  if (RAbs <= 0) or (Thickness <= 0) then Exit(True);

  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if SameValue(Sweep, 0) then Exit(True);

  NumSegments := ArcCircleSegments(RAbs, Sweep, OctPoints);
  Result := ArcBandFilled(X, Y, RAbs, RAbs, StartAngle, Sweep, Thickness,
    NumSegments);
end;

function cCHXSDL3Renderer.ArcE(const X, Y, RX, RY, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean;
  const Thickness : CFloat; const QuadPoints : CInt) : Boolean;
var
  RXAbs, RYAbs, Sweep : CFloat;
  NumSegments : CInt;
begin
  RXAbs := Abs(RX);
  RYAbs := Abs(RY);
  if (RXAbs <= 0) or (RYAbs <= 0) or (Thickness <= 0) then Exit(True);

  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if SameValue(Sweep, 0) then Exit(True);

  NumSegments := ArcEllipseSegments(RXAbs, RYAbs, Sweep, QuadPoints);
  Result := ArcBandFilled(X, Y, RXAbs, RYAbs, StartAngle, Sweep, Thickness,
    NumSegments);
end;

{
  FP Arc helpers
}

function cCHXSDL3Renderer.FPArcAngleInSweep(const X, Y : CFloat;
  const Filter : TFPArcFilter) : Boolean;
var
  PAngle, Offset : CFloat;
begin
  if not Filter.Enabled then Exit(True);

  // Screen Y grows down: negate it to get the math angle used by Arc*.
  PAngle := ArcTan2(Filter.CY - Y, X - Filter.CX);

  // Offset from the start angle in the sweep direction, in [0, 2*Pi).
  // SameValue handles the endpoint tolerance for the CFloat type.
  if Filter.Sweep >= 0 then
  begin
    Offset := PAngle - Filter.StartAngle;
    Offset := Offset - Floor(Offset / (2 * Pi)) * (2 * Pi);
    Result := (Offset < Filter.Sweep) or SameValue(Offset, Filter.Sweep);
  end
  else
  begin
    Offset := Filter.StartAngle - PAngle;
    Offset := Offset - Floor(Offset / (2 * Pi)) * (2 * Pi);
    Result := (Offset < -Filter.Sweep) or SameValue(Offset, -Filter.Sweep);
  end;
end;

function cCHXSDL3Renderer.FPArcPoint(const X, Y : CFloat;
  const Filter : TFPArcFilter) : Boolean;
begin
  if not FPArcAngleInSweep(X, Y, Filter) then Exit(True);
  Result := FPPoint(X, Y);
end;

function cCHXSDL3Renderer.FPArcRect(const aRect : TSDL_FRect;
  const Filter : TFPArcFilter) : Boolean;
var
  Row, Rows : CInt;
  RowRect : TSDL_FRect;
begin
  if not Filter.Enabled then Exit(RectFilled(aRect));

  // Split the rect in 1 px rows and keep the rows inside the sweep.
  Rows := Ceil(aRect.H);
  Result := True;
  for Row := 0 to Rows - 1 do
  begin
    RowRect := aRect;
    RowRect.Y := aRect.Y + Row;
    RowRect.H := Min(1, aRect.H - Row);
    if FPArcAngleInSweep(RowRect.X + RowRect.W * 0.5, RowRect.Y + 0.5,
      Filter) then
      Result := RectFilled(RowRect) and Result;
  end;
end;

function cCHXSDL3Renderer.FPMirrorHFiltered(const X, Y, OffsetX : CFloat;
  const Filter : TFPArcFilter) : Boolean;
var
  AbsX : CFloat;
begin
  if not Filter.Enabled then Exit(FPPointMirrorH(X, Y, OffsetX));

  AbsX := Abs(X);
  if AbsX <= 0.5 then
    Exit(FPArcRect(SDLFRect(OffsetX - AbsX, Y, AbsX + AbsX + 1, 1), Filter));

  Result := FPArcPoint(OffsetX - AbsX, Y, Filter)
    and FPArcPoint(OffsetX + AbsX, Y, Filter);
end;

function cCHXSDL3Renderer.FPMirrorVFiltered(const X, Y, OffsetY : CFloat;
  const Filter : TFPArcFilter) : Boolean;
var
  AbsY : CFloat;
begin
  if not Filter.Enabled then Exit(FPPointMirrorV(X, Y, OffsetY));

  AbsY := Abs(Y);
  if AbsY <= 0.5 then
    Exit(FPArcRect(SDLFRect(X, OffsetY - AbsY, 1, AbsY + AbsY + 1), Filter));

  Result := FPArcPoint(X, OffsetY - AbsY, Filter)
    and FPArcPoint(X, OffsetY + AbsY, Filter);
end;

function cCHXSDL3Renderer.FPMirrorHVFiltered(const X, Y, OffsetX,
  OffsetY : CFloat; const Filter : TFPArcFilter) : Boolean;
var
  AbsX, AbsY : CFloat;
begin
  if not Filter.Enabled then Exit(FPPointMirrorHV(X, Y, OffsetX, OffsetY));

  AbsX := Abs(X); AbsY := Abs(Y);

  if AbsX <= 0.5 then
  begin
    if AbsY <= 0.5 then
      Exit(FPArcRect(SDLFRect(OffsetX - AbsX, OffsetY - AbsY,
        AbsX + AbsX + 1, AbsY + AbsY + 1), Filter));
    Exit(FPArcRect(SDLFRect(OffsetX - AbsX, OffsetY - AbsY,
        AbsX + AbsX + 1, 1), Filter)
      and FPArcRect(SDLFRect(OffsetX - AbsX, OffsetY + AbsY,
        AbsX + AbsX + 1, 1), Filter));
  end;

  if AbsY <= 0.5 then
    Exit(FPArcRect(SDLFRect(OffsetX - AbsX, OffsetY - AbsY, 1,
        AbsY + AbsY + 1), Filter)
      and FPArcRect(SDLFRect(OffsetX + AbsX, OffsetY - AbsY, 1,
        AbsY + AbsY + 1), Filter));

  Result := FPArcPoint(OffsetX - AbsX, OffsetY - AbsY, Filter)
    and FPArcPoint(OffsetX + AbsX, OffsetY - AbsY, Filter)
    and FPArcPoint(OffsetX - AbsX, OffsetY + AbsY, Filter)
    and FPArcPoint(OffsetX + AbsX, OffsetY + AbsY, Filter);
end;

{
  FP ArcC / ArcE
}

function cCHXSDL3Renderer.FPArcC(const X, Y, R, StartAngle, EndAngle : CFloat;
  const CounterClockwise : Boolean) : Boolean;
var
  RAbs, Sweep : CFloat;
  Filter : TFPArcFilter;
  Skip : Boolean;
begin
  RAbs := Abs(R);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RAbs < 1) or SameValue(Sweep, 0) then Exit(True);

  if ArcIsFullSweep(Sweep) then Exit(FPCircleBorder(X, Y, RAbs));

  if not ArcShapeCanDraw(X, Y, RAbs, RAbs, Skip) then Exit(False);
  if Skip then Exit(True);

  Filter.Enabled := True;
  Filter.CX := X; Filter.CY := Y;
  Filter.StartAngle := StartAngle; Filter.Sweep := Sweep;
  Result := FPCircleBorderRaster(X, Y, RAbs, Filter);
end;

function cCHXSDL3Renderer.FPArcE(const X, Y, RX, RY, StartAngle,
  EndAngle : CFloat; const CounterClockwise : Boolean) : Boolean;
var
  RXAbs, RYAbs, Sweep : CFloat;
  Filter : TFPArcFilter;
  Skip : Boolean;
begin
  RXAbs := Abs(RX); RYAbs := Abs(RY);
  Sweep := ArcSweepAngle(StartAngle, EndAngle, CounterClockwise);
  if (RXAbs < 1) or (RYAbs < 1) or SameValue(Sweep, 0) then Exit(True);

  if ArcIsFullSweep(Sweep) then Exit(FPEllipseBorder(X, Y, RXAbs, RYAbs));

  if not ArcShapeCanDraw(X, Y, RXAbs, RYAbs, Skip) then Exit(False);
  if Skip then Exit(True);

  Filter.Enabled := True;
  Filter.CX := X; Filter.CY := Y;
  Filter.StartAngle := StartAngle; Filter.Sweep := Sweep;
  Result := FPEllipseBorderRaster(X, Y, RXAbs, RYAbs, Filter);
end;
{
  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 3 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 59 Temple Place - Suite 330, Boston,
  MA 02111-1307, USA.
}
