{ Line[s] methods.

  This file is part of ucCHXSDL3Renderer.

  ToDo:
  - Add width parameter to default methods, and draw it with 2 triangles.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  LineRaw
}

function cCHXSDL3Renderer.LineRaw(const X1, Y1, X2, Y2 : CFloat) : Boolean;
{
  Raw SDL/primitive line. No -0.5 offset is applied.
  Axis-aligned lines keep the RectFilled workaround to avoid SDL overlap.
}
begin
  if SameValue(X1, X2) then // Vertical Line
  begin
    if SameValue(Y1, Y2) then // Actually a Point
      Exit(PointRaw(X1, Y2));

    if Y1 < Y2 then
      Exit(RectFilled(X1, Y1, 1, Y2 - Y1 + 1))
    else
      Exit(RectFilled(X1, Y1 + 1, 1, Y2 - Y1 - 1));
  end;

  if SameValue(Y1, Y2) then // Horizontal Line
  begin
    if X1 < X2 then
      Exit(RectFilled(X1, Y1, X2 - X1 + 1, 1))
    else
      Exit(RectFilled(X1 + 1, Y1, X2 - X1 - 1, 1));
  end;

  // Diagonal line
  Result := SDL_RenderLine(SDLRenderer, X1, Y1, X2, Y2);
end;

function cCHXSDL3Renderer.LineRaw(const P1, P2 : TSDL_FPoint) : Boolean;
begin
  Result := LineRaw(P1.X, P1.Y, P2.X, P2.Y);
end;

function cCHXSDL3Renderer.LineRaw(const Seg : TCHXSDLFSegment) : Boolean;
begin
  Result := LineRaw(Seg.P1.X, Seg.P1.Y, Seg.P2.X, Seg.P2.Y);
end;

{
  Line
}

function cCHXSDL3Renderer.Line(const X1, Y1, X2, Y2 : CFloat) : Boolean;
begin
  Result := LineRaw(X1 - 0.5, Y1 - 0.5, X2 - 0.5, Y2 - 0.5);
end;

function cCHXSDL3Renderer.Line(const P1, P2 : TSDL_FPoint) : Boolean;
begin
  Result := Line(P1.X, P1.Y, P2.X, P2.Y);
end;

function cCHXSDL3Renderer.Line(const Seg : TCHXSDLFSegment) : Boolean;
begin
  Result := Line(Seg.P1.X, Seg.P1.Y, Seg.P2.X, Seg.P2.Y);
end;

{$PUSH}{$OPTIMIZATION OFF}
{
  TODO: Rework this algorithm (or update FPC). For some unknown reason `X1`
    value is lost and set to 0 when -O2/3 if optimizations are activated.
}
function cCHXSDL3Renderer.FPLine(const X1, Y1, X2, Y2 : CFloat;
  const SkipFirst : Boolean) : Boolean;
var
  RX1, RY1, RX2, RY2 : CFloat;
  dX, dY, aDX, aDY, MaxD, t : CFloat;
  RenderMinX, RenderMinY, RenderMaxX, RenderMaxY : CFloat;
  N, i, i0 : Integer;
  PX, PY, PrevX, PrevY : CFloat;
begin
  RX1 := RoundFloat(X1); RY1 := RoundFloat(Y1);
  RX2 := RoundFloat(X2); RY2 := RoundFloat(Y2);

  dX := RX2 - RX1; dY := RY2 - RY1;
  aDX := Abs(dX); aDY := Abs(dY);
  MaxD := Max(aDX, aDY);

  if MaxD > MaxRasterIterations then
  begin
    SDL_SetError('%s(%s) %s: Line length(%f) > %d',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%},
      MaxD, MaxRasterIterations]);
    Exit(False);
  end;

  // Reject invisible segments before integer rasterization. The margin
  // accounts for rounding and rasterized pixels touching the boundary.
  if GetRenderBounds(RenderMinX, RenderMinY, RenderMaxX, RenderMaxY)
    and ((Max(RX1, RX2) < (RenderMinX - 1))
      or (Min(RX1, RX2) > (RenderMaxX + 1))
      or (Max(RY1, RY2) < (RenderMinY - 1))
      or (Min(RY1, RY2) > (RenderMaxY + 1))) then
    Exit(True);

  if MaxD < 1 then
  begin
    if SkipFirst then Exit(True);
    Exit(FPPoint(RX1, RY1));
  end;

  // Axis-aligned lines keep the fast rect path.
  if SameValue(RX1, RX2) then
  begin
    if SkipFirst then
    begin
      if RY2 > RY1 then
        Exit(RectFilled(RX2, RY1 + 1, 1, RY2 - RY1))
      else
        Exit(RectFilled(RX2, RY2, 1, RY1 - RY2));
    end;
    if RY1 < RY2 then
      Exit(RectFilled(RX1, RY1, 1, RY2 - RY1 + 1))
    else
      Exit(RectFilled(RX1, RY1 + 1, 1, RY2 - RY1 - 1));
  end;

  if SameValue(RY1, RY2) then
  begin
    if SkipFirst then
    begin
      if RX2 > RX1 then
        Exit(RectFilled(RX1 + 1, RY2, RX2 - RX1, 1))
      else
        Exit(RectFilled(RX2, RY2, RX1 - RX2, 1));
    end;
    if RX1 < RX2 then
      Exit(RectFilled(RX1, RY1, RX2 - RX1 + 1, 1))
    else
      Exit(RectFilled(RX1 + 1, RY1, RX2 - RX1 - 1, 1));
  end;

  N := Trunc(MaxD);
  Result := True;
  if SkipFirst then
  begin
    i0 := 1;
    PrevX := RoundFloat(RX1);
    PrevY := RoundFloat(RY1);
  end
  else
  begin
    i0 := 0;
    PrevX := High(Integer);
    PrevY := High(Integer);
  end;
  for i := i0 to N do
  begin
    t := i / N;
    PX := RoundFloat(RX1 + dX * t);
    PY := RoundFloat(RY1 + dY * t);
    if (PX <> PrevX) or (PY <> PrevY) then
    begin
      Result := FPPoint(PX, PY) and Result;
      PrevX := PX;
      PrevY := PY;
    end;
  end;
end;
{$POP}

function cCHXSDL3Renderer.FPLine(const P1, P2 : TSDL_FPoint;
  const SkipFirst : Boolean) : Boolean;
begin
  Result := FPLine(P1.X, P1.Y, P2.X, P2.Y, SkipFirst);
end;

function cCHXSDL3Renderer.FPLine(const Seg : TCHXSDLFSegment;
  const SkipFirst : Boolean) : Boolean;
begin
  Result := FPLine(Seg.P1.X, Seg.P1.Y, Seg.P2.X, Seg.P2.Y, SkipFirst);
end;

{
  LinesRaw[Unsafe]
}

function cCHXSDL3Renderer.LinesRawUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
begin
  Result := SDL_RenderLines(SDLRenderer, @PArr[idxFirst], Count)
end;

function cCHXSDL3Renderer.LinesRaw(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count <= 0 then Exit;

  if Count = 1 then
    Exit(PointRaw(PArr[idxFirst]) and Result);

  Result := LinesRawUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  Lines[Unsafe]
}

function cCHXSDL3Renderer.LinesUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
var
  TmpArr : TSDLFPointDynArray;
  i : Integer;
begin
  SetLength(TmpArr, Count);
  for i := 0 to High(TmpArr) do
    TmpArr[i] := SDLFPoint(PArr[i + idxFirst].X - 0.5,
      PArr[i + idxFirst].Y - 0.5);

  Result := LinesRawUnsafe(TmpArr, 0, Count)
end;

function cCHXSDL3Renderer.Lines(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count <= 0 then Exit;

  if Count = 1 then
    Exit(Point(PArr[idxFirst]) and Result);

  Result := LinesUnsafe(PArr, idxFirst, Count) and Result;
end;

function cCHXSDL3Renderer.FPLinesUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
var
  i : Integer;
begin
  if Count <= 0 then Exit(True);
  if Count = 1 then Exit(FPPoint(PArr[idxFirst]));

  Result := FPLine(PArr[idxFirst].X, PArr[idxFirst].Y,
    PArr[idxFirst + 1].X, PArr[idxFirst + 1].Y, False);
  for i := idxFirst + 1 to idxFirst + Count - 2 do
    Result := FPLine(PArr[i].X, PArr[i].Y,
      PArr[i + 1].X, PArr[i + 1].Y, True) and Result;
end;

function cCHXSDL3Renderer.FPLines(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count <= 0 then Exit;

  if Count = 1 then
    Exit(FPPoint(PArr[idxFirst]) and Result);

  Result := FPLinesUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  LineMirrorH
}

function cCHXSDL3Renderer.LineMirrorH(const X1, Y1, X2, Y2, OffsetX : CFloat)
  : Boolean;
begin
  if SameValue(X1, X2) and SameValue(Y1, Y2) then
    Exit(PointMirrorH(X1, Y2, OffsetX));

  Result := Line(OffsetX - X1, Y1, OffsetX - X2, Y2)
        and Line(OffsetX + X1, Y1, OffsetX + X2, Y2);
end;

function cCHXSDL3Renderer.FPLineMirrorH(const X1, Y1, X2, Y2, OffsetX : CFloat)
  : Boolean;
var
  RX1, RY1, RX2, RY2, ROff : CFloat;
begin
  RX1 := RoundFloat(X1); RY1 := RoundFloat(Y1);
  RX2 := RoundFloat(X2); RY2 := RoundFloat(Y2);
  ROff := RoundFloat(OffsetX);

  if (RX1 = RX2) and (RY1 = RY2) then
    Exit(FPPointMirrorH(RX1, RY2, ROff));

  Result := FPLine(ROff - RX1, RY1, ROff - RX2, RY2)
        and FPLine(ROff + RX1, RY1, ROff + RX2, RY2);
end;

{
  LineMirrorV
}

function cCHXSDL3Renderer.LineMirrorV(const X1, Y1, X2, Y2, OffsetY : CFloat)
  : Boolean;
begin
  if SameValue(X1, X2) and SameValue(Y1, Y2) then
    Exit(PointMirrorV(X1, Y2, OffsetY));

  Result := Line(X1, OffsetY - Y1, X2, OffsetY - Y2)
      and Line(X1, OffsetY + Y1, X2, OffsetY + Y2);
end;

function cCHXSDL3Renderer.FPLineMirrorV(const X1, Y1, X2, Y2, OffsetY : CFloat)
  : Boolean;
var
  RX1, RY1, RX2, RY2, ROff : CFloat;
begin
  RX1 := RoundFloat(X1); RY1 := RoundFloat(Y1);
  RX2 := RoundFloat(X2); RY2 := RoundFloat(Y2);
  ROff := RoundFloat(OffsetY);

  if (RX1 = RX2) and (RY1 = RY2) then
    Exit(FPPointMirrorV(RX1, RY2, ROff));

  Result := FPLine(RX1, ROff - RY1, RX2, ROff - RY2)
      and FPLine(RX1, ROff + RY1, RX2, ROff + RY2);
end;

{
  LineMirrorHV
}

function cCHXSDL3Renderer.LineMirrorHV(
  const X1, Y1, X2, Y2, OffsetX, OffsetY : CFloat) : Boolean;
var
  P1XL, P1XR, P1YU, P1YD, P2XL, P2XR, P2YU, P2YD : CFloat;
begin
  if SameValue(X1, X2) and SameValue(Y1, Y2) then
    Exit(PointMirrorHV(X1, Y2, OffsetX, OffsetY));

  P1XL := OffsetX - X1; P1YU := OffsetY - Y1;
  P1XR := OffsetX + X1; P1YD := OffsetY + Y1;
  P2XL := OffsetX - X2; P2YU := OffsetY - Y2;
  P2XR := OffsetX + X2; P2YD := OffsetY + Y2;

  Result := Line(P1XL, P1YU, P2XL, P2YU) and Line(P1XR, P1YU, P2XR, P2YU)
        and Line(P1XL, P1YD, P2XL, P2YD) and Line(P1XR, P1YD, P2XR, P2YD);
end;

function cCHXSDL3Renderer.FPLineMirrorHV(
  const X1, Y1, X2, Y2, OffsetX, OffsetY : CFloat): Boolean;
var
  P1XL, P1XR, P1YU, P1YD, P2XL, P2XR, P2YU, P2YD : CFloat;
  RX1, RY1, RX2, RY2, ROffX, ROffY : CFloat;
begin
  RX1 := RoundFloat(X1); RY1 := RoundFloat(Y1);
  RX2 := RoundFloat(X2); RY2 := RoundFloat(Y2);
  ROffX := RoundFloat(OffsetX); ROffY := RoundFloat(OffsetY);

  if (RX1 = RX2) and (RY1 = RY2) then
    Exit(FPPointMirrorHV(RX1, RY2, ROffX, ROffY));

  P1XL := ROffX - RX1; P1YU := ROffY - RY1;
  P1XR := ROffX + RX1; P1YD := ROffY + RY1;
  P2XL := ROffX - RX2; P2YU := ROffY - RY2;
  P2XR := ROffX + RX2; P2YD := ROffY + RY2;

  Result := FPLine(P1XL, P1YU, P2XL, P2YU) and FPLine(P1XR, P1YU, P2XR, P2YU)
        and FPLine(P1XL, P1YD, P2XL, P2YD) and FPLine(P1XR, P1YD, P2XR, P2YD);
end;


{
  Segments[X]: For one segment use Line
}

function cCHXSDL3Renderer.SegmentsUnsafe(const SegArr : TSDLFSegmentDynArray;
  const idxFirst, Count : CInt) : Boolean;
var
  i : Integer;
begin
  Result := True;
  for i := idxFirst to (idxFirst + Count - 1) do
    Result := Line(SegArr[i]) and Result;
end;

function cCHXSDL3Renderer.SegmentsUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, PairCount : CInt) : Boolean;
var
  i : Integer;
begin
  Result := True;
  for i := 0 to (PairCount - 1) do
    Result := Line(PArr[idxFirst + i * 2], PArr[idxFirst + i * 2 + 1])
      and Result;
end;

function cCHXSDL3Renderer.Segments(const SegArr : TSDLFSegmentDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(SegArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count > 0 then
    Result := SegmentsUnsafe(SegArr, idxFirst, Count) and Result;
end;

function cCHXSDL3Renderer.Segments(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; PairCount : CInt) : Boolean;
begin
  Result := True;

  PairCount := PairCount + PairCount;
  Result := IsValidArrayRange(Length(PArr), idxFirst, PairCount, 2,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  PairCount := PairCount div 2;

  if PairCount > 0 then
    Result := SegmentsUnsafe(PArr, idxFirst, PairCount) and Result;
end;
{< This source is free software; you can redistribute it and/or modify it under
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
