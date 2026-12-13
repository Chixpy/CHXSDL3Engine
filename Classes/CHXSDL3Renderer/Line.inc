{%MainUnit ../ucCHXSDL3Renderer.pas}
{ Line[s] methods.

  This file is part of ucCHXSDL3Renderer.

  ToDo:
  - Add width parameter to default methods, and draw it with 2 triangles.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  SDLLine
}

function cCHXSDL3Renderer.SDLLine(const X1, Y1, X2, Y2 : CFloat) : Boolean;
{
  Axis-aligned lines keep the RectFilled workaround to avoid SDL overlap.
}
begin
  if SameValue(X1, X2) then // Vertical Line
  begin
    if SameValue(Y1, Y2) then // Actually a Point
      Exit(SDLPoint(X1, Y2));

    if Y1 < Y2 then
      Exit(SDLRectFilled(X1, Y1, 1, Y2 - Y1 + 1));

    Exit(SDLRectFilled(X1, Y1 + 1, 1, Y2 - Y1 - 1));
  end;

  if SameValue(Y1, Y2) then // Horizontal Line
  begin
    if X1 < X2 then
      Exit(SDLRectFilled(X1, Y1, X2 - X1 + 1, 1));

    Exit(SDLRectFilled(X1 + 1, Y1, X2 - X1 - 1, 1));
  end;

  // Diagonal line
  Result := SDL_RenderLine(SDLRenderer, X1, Y1, X2, Y2);
end;

function cCHXSDL3Renderer.SDLLine(const P1, P2 : TSDL_FPoint) : Boolean;
begin
  Result := SDLLine(P1.X, P1.Y, P2.X, P2.Y);
end;

function cCHXSDL3Renderer.SDLLine(const Seg : TCHXSDLFSegment) : Boolean;
begin
  Result := SDLLine(Seg.P1.X, Seg.P1.Y, Seg.P2.X, Seg.P2.Y);
end;

{
  SDLLines[Unsafe]
}

function cCHXSDL3Renderer.SDLLinesUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    if Count < 0 then Exit(False);
    if Count = 0 then Exit(True);

    Result := SDL_RenderLines(SDLRenderer, @PArr[idxFirst], Count);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.SDLLines(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count <= 0 then Exit;
  if Count = 1 then Exit(SDLPoint(PArr[idxFirst]) and Result);

  Result := SDLLinesUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  Line
}

function cCHXSDL3Renderer.Line(const X1, Y1, X2, Y2 : CFloat) : Boolean;
begin
  Result := SDLLine(X1 - 0.5, Y1 - 0.5, X2 - 0.5, Y2 - 0.5);
end;

function cCHXSDL3Renderer.Line(const P1, P2 : TSDL_FPoint) : Boolean;
begin
  Result := Line(P1.X, P1.Y, P2.X, P2.Y);
end;

function cCHXSDL3Renderer.Line(const Seg : TCHXSDLFSegment) : Boolean;
begin
  Result := Line(Seg.P1.X, Seg.P1.Y, Seg.P2.X, Seg.P2.Y);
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
{$IFDEF RELEASE}
  try
{$ENDIF}
    if Count < 0 then Exit(False);
    if Count = 0 then Exit(True);

    SetLength(TmpArr, Count);
    for i := 0 to High(TmpArr) do
    begin
      TmpArr[i].X := PArr[i + idxFirst].X - 0.5;
      TmpArr[i].Y := PArr[i + idxFirst].Y - 0.5;
    end;

    Result := SDLLinesUnsafe(TmpArr, 0, Count);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.Lines(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count <= 0 then Exit;
  if Count = 1 then Exit(Point(PArr[idxFirst]) and Result);

  Result := LinesUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  LineMirror[X]
}

function cCHXSDL3Renderer.LineMirrorH(const X1, Y1, X2, Y2, OffsetX : CFloat)
  : Boolean;
begin
  if SameValue(X1, X2) and SameValue(Y1, Y2) then
    Exit(PointMirrorH(X1, Y2, OffsetX));

  Result := Line(OffsetX - X1, Y1, OffsetX - X2, Y2)
        and Line(OffsetX + X1, Y1, OffsetX + X2, Y2);
end;

function cCHXSDL3Renderer.LineMirrorV(const X1, Y1, X2, Y2, OffsetY : CFloat)
  : Boolean;
begin
  if SameValue(X1, X2) and SameValue(Y1, Y2) then
    Exit(PointMirrorV(X1, Y2, OffsetY));

  Result := Line(X1, OffsetY - Y1, X2, OffsetY - Y2)
      and Line(X1, OffsetY + Y1, X2, OffsetY + Y2);
end;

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

{
  FPLine
}

{
  TODO: Test with -O2/3 optimizations.
}
function cCHXSDL3Renderer.FPLine(const X1, Y1, X2, Y2 : CFloat;
  const SkipFirst : Boolean) : Boolean;
{
  Zingl implementation modified.
}
var
  RX1, RY1, RX2, RY2, dX, dY, sX, sY, err, e2 : CFloat;
  MinX, MinY, MaxX, MaxY : CFloat;
begin
  // Note: Don't implement subpixel adaptation for polygon consistency.
  RX1:= RoundCFloat(X1); RY1:= RoundCFloat(Y1);
  RX2:= RoundCFloat(X2); RY2:= RoundCFloat(Y2);

  // Check the length before initializing the Bresenham error terms.
  dX := RX2 - RX1;
  dY := RY2 - RY1;
  if (Abs(dX) > MaxRasterIterations) or (Abs(dY) > MaxRasterIterations) then
  begin
    SDL_SetError('%s(%s) %s: Line size(%f, %f) > %d',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%},
      Abs(dX), Abs(dY), MaxRasterIterations]);
    Exit(False);
  end;

  // Skip segments completely outside the visible area.
  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((Max(RX1, RX2) < MinX) or (Min(RX1, RX2) > MaxX)
      or (Max(RY1, RY2) < MinY) or (Min(RY1, RY2) > MaxY)) then
    Exit(True);

  // Vertical lines
  //
  if SameValue(RX1, RX2) then
  begin
    if SkipFirst then
    begin
      if SameValue(RY1, RY2) then Exit(True);
      if RY2 > RY1 then Exit(SDLRectFilled(RX1, RY1 + 1, 1, RY2 - RY1));
      Exit(SDLRectFilled(RX2, RY2, 1, RY1 - RY2));
    end;
    if SameValue(RY1, RY2) then Exit(FPPoint(RX1, RY1));
    if RY2 > RY1 then Exit(SDLRectFilled(RX1, RY1, 1, RY2 - RY1 + 1));
    Exit(SDLRectFilled(RX2, RY2, 1, RY2 - RY1 + 1));
  end;

  // Horizontal lines
  if SameValue(RY1, RY2) then
  begin
    if SkipFirst then
    begin
      if RX2 > RX1 then Exit(SDLRectFilled(RX1 + 1, RY1, RX2 - RX1, 1));
      Exit(SDLRectFilled(RX2, RY2, RX1 - RX2, 1));
    end;
    if RX2 > RX1 then Exit(SDLRectFilled(RX1, RY1, RX2 - RX1 + 1, 1));
    Exit(SDLRectFilled(RX2, RY2, RX2 - RX1 + 1, 1));
  end;

  Result := True;

  dX := Int(dX);  dY := Int(dY);
  sX := Sign(dX); sY := Sign(dY);
  dX := Abs(dX);  dY := -Abs(dY); err := dX + dY;

  if SkipFirst then
  begin
    // Don't draw first point
    e2 := err + err;
    if e2 >= dY then
    begin
      if SameValue(RX1, RX2) then Exit;
      err += dY; RX1 += sX;
    end;
    if e2 <= dX then
    begin
      if SameValue(RY1, RY2) then Exit;
      err += dX; RY1 += sY;
    end;
  end;

  while True do
  begin
    Result := FPPoint(RX1, RY1) and Result;
    e2 := err + err;
    if e2 >= dY then
    begin
      if SameValue(RX1, RX2) then Exit;
      err += dY; RX1 += sX;
    end;
    if e2 <= dX then
    begin
      if SameValue(RY1, RY2) then Exit;
      err += dX; RY1 += sY;
    end;
  end;
end;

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
  FPLines[Unsafe]
}

function cCHXSDL3Renderer.FPLinesUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
var
  i : Integer;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    // Handle Count in (-inf, 1] range
    if Count < 0 then Exit(False);
    if Count = 0 then Exit(True);
    if Count = 1 then Exit(FPPoint(PArr[idxFirst]));

    Result := FPLine(PArr[idxFirst].X, PArr[idxFirst].Y,
      PArr[idxFirst + 1].X, PArr[idxFirst + 1].Y, False);
    for i := idxFirst + 1 to idxFirst + Count - 2 do
      Result := FPLine(PArr[i].X, PArr[i].Y,
        PArr[i + 1].X, PArr[i + 1].Y, True) and Result;
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False; // Don't halt the program
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.FPLines(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  // Count in (-inf, 1] range handle by FPLinesUnsafe
  Result := FPLinesUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  FPlineMirror[X]
}

function cCHXSDL3Renderer.FPLineMirrorH(const X1, Y1, X2, Y2, OffsetX : CFloat)
  : Boolean;
begin
  if SameValue(X1, X2) and SameValue(Y1, Y2) then
    Exit(FPPointMirrorH(X1, Y2, OffsetX));

  Result := FPLine(OffsetX - X1, Y1, OffsetX - X2, Y2)
        and FPLine(OffsetX + X1, Y1, OffsetX + X2, Y2);
end;

function cCHXSDL3Renderer.FPLineMirrorV(const X1, Y1, X2, Y2, OffsetY : CFloat)
  : Boolean;
begin
  if SameValue(X1, X2) and SameValue(Y1, Y2) then
    Exit(FPPointMirrorV(X1, Y2, OffsetY));

  Result := FPLine(X1, OffsetY - Y1, X2, OffsetY - Y2)
      and FPLine(X1, OffsetY + Y1, X2, OffsetY + Y2);
end;

function cCHXSDL3Renderer.FPLineMirrorHV(
  const X1, Y1, X2, Y2, OffsetX, OffsetY : CFloat): Boolean;
var
  P1XL, P1XR, P1YU, P1YD, P2XL, P2XR, P2YU, P2YD : CFloat;
begin
  if SameValue(X1, X2) and SameValue(Y1, Y2) then
    Exit(FPPointMirrorHV(X1, Y2, OffsetX, OffsetY));

  P1XL := OffsetX - X1; P1YU := OffsetY - Y1;
  P1XR := OffsetX + X1; P1YD := OffsetY + Y1;
  P2XL := OffsetX - X2; P2YU := OffsetY - Y2;
  P2XR := OffsetX + X2; P2YD := OffsetY + Y2;

  Result := FPLine(P1XL, P1YU, P2XL, P2YU) and FPLine(P1XR, P1YU, P2XR, P2YU)
        and FPLine(P1XL, P1YD, P2XL, P2YD) and FPLine(P1XR, P1YD, P2XR, P2YD);
end;

{
  Segments[X]

  @hint(For one segment use `Line`.)
}

function cCHXSDL3Renderer.SegmentsUnsafe(const SegArr : TSDLFSegmentDynArray;
  const idxFirst, Count : CInt) : Boolean;
var
  i : Integer;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    // Handle Count in (-inf, 0] range
    if Count < 0 then Exit(False);
    if Count = 0 then Exit(True);

    Result := True;
    for i := idxFirst to (idxFirst + Count - 1) do
      Result := Line(SegArr[i]) and Result;
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False; // Don't halt the program
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.SegmentsUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, PairCount : CInt) : Boolean;
var
  i, j : Integer;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    // Handle Count in (-inf, 1] range
    if PairCount < 0 then Exit(False);
    if PairCount = 0 then Exit(True);

    Result := True;
    for i := idxFirst to (idxFirst + PairCount - 1) do
    begin
      j := i + i;
      Result := Line(PArr[j], PArr[j + 1]) and Result;
    end;
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False; // Don't halt the program
  end;
{$ENDIF}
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
