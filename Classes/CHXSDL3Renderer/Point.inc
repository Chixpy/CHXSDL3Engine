{ Point[s] drawing methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  PointRaw
}

function cCHXSDL3Renderer.PointRaw(const X, Y : CFloat) : Boolean;
begin
  Result := SDL_RenderPoint(SDLRenderer, X, Y);
end;

function cCHXSDL3Renderer.PointRaw(const P : TSDL_FPoint) : Boolean;
begin
  Result := SDL_RenderPoints(SDLRenderer, @P, 1);
end;

{
  Point
}

function cCHXSDL3Renderer.Point(const X, Y : CFloat) : Boolean;
begin
  Result := PointRaw(X - 0.5, Y - 0.5);
end;

function cCHXSDL3Renderer.Point(const P : TSDL_FPoint) : Boolean;
begin
  Result := PointRaw(P.X - 0.5, P.Y - 0.5);
end;


function cCHXSDL3Renderer.FPPoint(const X, Y : CFloat) : Boolean;
begin
  // FP semantics pending decision; keep old pixel-grid behavior for now.
  Result := PointRaw(RoundFloat(X), RoundFloat(Y));
end;

function cCHXSDL3Renderer.FPPoint(const P : TSDL_FPoint) : Boolean;
begin
  // FP semantics pending decision; keep old pixel-grid behavior for now.
  Result := PointRaw(P.RoundF.X, P.RoundF.Y);
end;

{
  PointsRaw[Unsafe]
}

function cCHXSDL3Renderer.PointsRawUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
{ Notes about SDL_RenderPoints:

  - It doesn't draw anything with `Count <= 0`.
  - No error with negative `Count`.
  - If `Count` exceeds array end, it doesn't care and draw points with
    "invalid" data (usually 0,0). No error is set.
}
begin
  Result := SDL_RenderPoints(SDLRenderer, @PArr[idxFirst], Count)
end;

function cCHXSDL3Renderer.PointsRaw(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count > 0 then
    Result := PointsRawUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  Points[Unsafe]
}

function cCHXSDL3Renderer.PointsUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
var
  TmpArr : TSDLFPointDynArray;
  i : Integer;
begin
  SetLength(TmpArr, Count);
  for i := 0 to High(TmpArr) do
    TmpArr[i] := SDLFPoint(PArr[i + idxFirst].X - 0.5,
      PArr[i + idxFirst].Y - 0.5);

  Result := PointsRawUnsafe(TmpArr, 0, Count)
end;

function cCHXSDL3Renderer.Points(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count > 0 then
    Result := PointsUnsafe(PArr, idxFirst, Count) and Result;
end;


function cCHXSDL3Renderer.FPPointsUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
var
  TmpArr : TSDLFPointDynArray;
  i : Integer;
begin
  SetLength(TmpArr, Count);

  for i := 0 to High(TmpArr) do
    TmpArr[i] := PArr[i + idxFirst].RoundF;

  // Keep FP behavior unchanged for now (no -0.5 offset).
  Result := PointsRawUnsafe(TmpArr, 0, Count)
end;

function cCHXSDL3Renderer.FPPoints(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count > 0 then
    Result := FPPointsUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  PointMirrorH
}

function cCHXSDL3Renderer.PointMirrorH(const X, Y, OffsetX : CFloat) : Boolean;
var
  PArr : array[0..1] of TSDL_FPoint;
begin
  if (Abs(X) <= 0.5) then
      Exit(RectFilled(OffsetX - Abs(X) - 0.5, Y - 0.5, Abs(X) * 2 + 1, 1));

  PArr[0].X := OffsetX - X - 0.5; PArr[0].Y := Y - 0.5;
  PArr[1].X := OffsetX + X - 0.5; PArr[1].Y := Y - 0.5;
  Result := PointsRawUnsafe(PArr, 0, 2);
end;


function cCHXSDL3Renderer.FPPointMirrorH(const X, Y, OffsetX : CFloat)
  : Boolean;
var
  PArr : array[0..1] of TSDL_FPoint;
  RX, RY, ROff : CFloat;
begin
  RX := RoundFloat(X); RY := RoundFloat(Y); ROff := RoundFloat(OffsetX);

  if Abs(RX) <= 0.5 then
    Exit(RectFilled(ROff, RY, 1, 1));

  PArr[0].X := ROff - RX; PArr[0].Y := RY;
  PArr[1].X := ROff + RX; PArr[1].Y := RY;
  Result := PointsRawUnsafe(PArr, 0, 2);
end;

{
  PointMirrorHFilled
}

function cCHXSDL3Renderer.PointMirrorHFilled(const X, Y, OffsetX : CFloat)
  : Boolean;
begin
  Result := Line(OffsetX - X, Y, OffsetX + X, Y);
end;


function cCHXSDL3Renderer.FPPointMirrorHFilled(const X, Y, OffsetX : CFloat)
  : Boolean;
var
  RX, RY, ROff : CFloat;
begin
  RX := RoundFloat(X); RY := RoundFloat(Y); ROff := RoundFloat(OffsetX);

  Result := FPLine(ROff - RX, RY, ROff + RX, RY);
end;

{
  PointMirrorV
}

function cCHXSDL3Renderer.PointMirrorV(const X, Y, OffsetY : CFloat) : Boolean;
var
  PArr : array[0..1] of TSDL_FPoint;
begin
  if (Abs(Y) <= 0.5) then
    Exit(RectFilled(X - 0.5, OffsetY - Abs(Y) - 0.5, 1, Abs(Y) * 2 + 1));

  PArr[0].X := X - 0.5; PArr[0].Y := OffsetY - Y - 0.5;
  PArr[1].X := X - 0.5; PArr[1].Y := OffsetY + Y - 0.5;
  Result := PointsRawUnsafe(PArr, 0, 2);
end;


function cCHXSDL3Renderer.FPPointMirrorV(const X, Y, OffsetY : CFloat) : Boolean;
var
  PArr : array[0..1] of TSDL_FPoint;
  RX, RY, ROff : CFloat;
begin
  RX := RoundFloat(X); RY := RoundFloat(Y); ROff := RoundFloat(OffsetY);

  if Abs(RY) <= 0.5 then
    Exit(RectFilled(RX, ROff, 1, 1));

  PArr[0].X := RX; PArr[0].Y := ROff - RY;
  PArr[1].X := RX; PArr[1].Y := ROff + RY;
  Result := PointsRawUnsafe(PArr, 0, 2);
end;

{
  PointMirrorVFilled
}

function cCHXSDL3Renderer.PointMirrorVFilled(const X, Y, OffsetY : CFloat)
  : Boolean;
begin
  Result := Line(X, OffsetY - Y, X, OffsetY + Y);
end;


function cCHXSDL3Renderer.FPPointMirrorVFilled(const X, Y, OffsetY : CFloat)
  : Boolean;
var
  RX, RY, ROff : CFloat;
begin
  RX := RoundFloat(X); RY := RoundFloat(Y); ROff := RoundFloat(OffsetY);

  Result := FPLine(RX, ROff - RY, RX, ROff + RY);
end;

{
  PointMirrorHV
}

function cCHXSDL3Renderer.PointMirrorHV(const X, Y, OffsetX, OffsetY : CFloat)
  : Boolean;
var
  PArr : array[0..3] of TSDL_FPoint;
begin
  if (Abs(X) <= 0.5) then
    if (Abs(Y) <= 0.5) then
      Exit(RectFilled(OffsetX - Abs(X) - 0.5, OffsetY - Abs(Y) - 0.5,
        Abs(X) * 2 + 1, Abs(Y) * 2 + 1))
    else
      Exit(LineMirrorV(OffsetX - X, Y, OffsetX + X, Y, OffsetY));
  if (Abs(Y) <= 0.5) then
    Exit(LineMirrorH(X, OffsetY - Y, X, OffsetY + Y, OffsetX));

  PArr[0].X := OffsetX - X - 0.5; PArr[0].Y := OffsetY - Y - 0.5; // '+
  PArr[1].X := OffsetX + X - 0.5; PArr[1].Y := PArr[0].Y;          //  +'
  PArr[2].X := PArr[0].X;         PArr[2].Y := OffsetY + Y - 0.5;  // .+
  PArr[3].X := PArr[1].X;         PArr[3].Y := PArr[2].Y;          //  +.

  Result := PointsRawUnsafe(PArr, 0, 4);
end;


function cCHXSDL3Renderer.FPPointMirrorHV(const X, Y, OffsetX, OffsetY : CFloat)
  : Boolean;
var
  PArr : array[0..3] of TSDL_FPoint;
  RX, RY, ROffX, ROffY : CFloat;
begin
  RX := RoundFloat(X); RY := RoundFloat(Y);
  ROffX := RoundFloat(OffsetX); ROffY := RoundFloat(OffsetY);

  if Abs(RX) <= 0.5 then
  begin
    if Abs(RY) <= 0.5 then
      Exit(RectFilled(ROffX, ROffY, 1, 1));
    Exit(FPPointMirrorV(ROffX, RY, ROffY));
  end;

  if Abs(RY) <= 0.5 then
    Exit(FPPointMirrorH(RX, ROffY, ROffX));

  PArr[0].X := ROffX - RX; PArr[0].Y := ROffY - RY;
  PArr[1].X := ROffX + RX; PArr[1].Y := ROffY - RY;
  PArr[2].X := ROffX - RX; PArr[2].Y := ROffY + RY;
  PArr[3].X := ROffX + RX; PArr[3].Y := ROffY + RY;
  Result := PointsRawUnsafe(PArr, 0, 4);
end;

{
  PointMirrorHVFilled
}

function cCHXSDL3Renderer.PointMirrorHVFilled(const X, Y : CFloat;
  const FillH, FillV : Boolean; const OffsetX, OffsetY : CFloat) : Boolean;
var
  PArr : array[0..4] of TSDL_FPoint;
begin
  { Todo: We can simplify this? }
  if (Abs(X) <= 0.5) then
    if not ((Abs(Y) <= 0.5) or (FillV)) then
    // if (not (Abs(Y) <= 0.5)) and (not FillV) then
      Exit(LineMirrorV(OffsetX - X, Y, OffsetX + X, Y, OffsetY))
    else
      Exit(RectFilled(OffsetX - Abs(X) - 0.5, OffsetY - Abs(Y) - 0.5,
        Abs(X) * 2 + 1, Abs(Y) * 2 + 1));
  if (Abs(Y) <= 0.5) then
    if FillH then
      Exit(RectFilled(OffsetX - Abs(X) - 0.5, OffsetY - Abs(Y) - 0.5,
        Abs(X) * 2 + 1, Abs(Y) * 2 + 1))
    else
      Exit(LineMirrorH(X, OffsetY - Y, X, OffsetY + Y, OffsetX));

  // Sorted this way is better
  PArr[0].X := OffsetX - X - 0.5; PArr[0].Y := OffsetY - Y - 0.5; // '+
  PArr[1].X := OffsetX + X - 0.5; PArr[1].Y := PArr[0].Y;          //  +'
  PArr[2].X := PArr[1].X;         PArr[2].Y := OffsetY + Y - 0.5;  //  +.
  PArr[3].X := PArr[0].X;         PArr[3].Y := PArr[2].Y;          // .+

  if FillV then
  begin
    PArr[4] := PArr[0];
    if FillH then // HV
      Result := LinesRawUnsafe(PArr, 0, 5)
    else // V
      Result := LinesRawUnsafe(PArr, 1, 2)
        and LinesRawUnsafe(PArr, 3, 2);
  end
  else
  begin
    if FillH then // H
      Result := LinesRawUnsafe(PArr, 0, 2)
        and LinesRawUnsafe(PArr, 2, 2)
    else // No Fill
      Result := PointsRawUnsafe(PArr, 0, 4)
  end;
end;


function cCHXSDL3Renderer.FPPointMirrorHVFilled(const X, Y : CFloat;
  const FillH, FillV : Boolean; const OffsetX, OffsetY : CFloat) : Boolean;
var
  XL, XR, YT, YB : CFloat;
  RX, RY, ROffX, ROffY : CFloat;
  PArr : array[0..3] of TSDL_FPoint;
begin
  RX := RoundFloat(X); RY := RoundFloat(Y);
  ROffX := RoundFloat(OffsetX); ROffY := RoundFloat(OffsetY);

  XL := ROffX - RX; XR := ROffX + RX;
  YT := ROffY - RY; YB := ROffY + RY;

  if Abs(RX) <= 0.5 then
  begin
    if Abs(RY) <= 0.5 then
      Exit(RectFilled(ROffX, ROffY, 1, 1));
    if FillV then
      Exit(RectFilled(ROffX, YT, 1, YB - YT + 1));
    Exit(FPPointMirrorV(ROffX, RY, ROffY));
  end;

  if Abs(RY) <= 0.5 then
  begin
    if FillH then
      Exit(RectFilled(XL, ROffY, XR - XL + 1, 1));
    Exit(FPPointMirrorH(RX, ROffY, ROffX));
  end;

  if FillV then
  begin
    Result := FPLine(XL, YT, XL, YB) and FPLine(XR, YT, XR, YB);
    if FillH then
      Result := FPLine(XL, YT, XR, YT, True)
        and FPLine(XL, YB, XR, YB, True) and Result;
    Exit;
  end;

  if FillH then
    Exit(FPLine(XL, YT, XR, YT) and FPLine(XL, YB, XR, YB));

  PArr[0].X := XL; PArr[0].Y := YT;
  PArr[1].X := XR; PArr[1].Y := YT;
  PArr[2].X := XL; PArr[2].Y := YB;
  PArr[3].X := XR; PArr[3].Y := YB;
  Result := PointsRawUnsafe(PArr, 0, 4);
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
