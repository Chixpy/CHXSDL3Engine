{%MainUnit ../ucCHXSDL3Renderer.pas}
{ Triangle methods

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  SDLTriangleFilled (SDL_RenderGeometryRaw plain color)
}

function cCHXSDL3Renderer.SDLTriangleFilledUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  FColor : TSDL_FColor;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := GetDrawColor(FColor)
      and SDL_RenderGeometryRaw(SDLRenderer, nil, @PArr[idxFirst],
        SizeOf(TSDL_FPoint), @FColor, 0, nil, 0, 3, nil, 0, 0);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.SDLTriangleFilled(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  Count : CInt;
begin
  Count := 3;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 3,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 3 then Exit(False);

  Result := SDLTriangleFilledUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.SDLTriangleFilled(const P1, P2, P3 : TSDL_FPoint)
  : Boolean;
var
  PArr : Array[0..2] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3;

  Result := SDLTriangleFilledUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.SDLTriangleFilled(const X1, Y1, X2, Y2, X3, Y3 : CFloat)
  : Boolean;
var
  PArr : Array[0..2] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;

  Result := SDLTriangleFilledUnsafe(PArr, 0);
end;

{
  Triangle
}

function cCHXSDL3Renderer.TriangleUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
var
  Pushed : Boolean;
begin
  Pushed := False;
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := PushDrawColor(FillC);
    if not Result then Exit(False);
    Pushed := True;

    if BorderC = FillC then
    begin
      Result := TriangleFilledUnsafe(PArr, idxFirst)
        and Result;
      Exit(PopDrawColor and Result);
    end;

    if FillC.A > 0 then
      Result := TriangleFillOnlyUnsafe(PArr, idxFirst)
        and Result;

    if BorderC.A > 0 then
      Result := SetDrawColor(BorderC) // Don't Push
        and TriangleBorderUnsafe(PArr, idxFirst)
        and Result;

    Result := PopDrawColor and Result;
{$IFDEF RELEASE}
  except
    on E : Exception do
    begin
      if Pushed then PopDrawColor;
      Result := False;
    end;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.Triangle(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
var
  Count : CInt;
begin
  Count := 3;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 3,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 3 then Exit(False);

  Result := TriangleUnsafe(PArr, idxFirst, BorderC, FillC);
end;

function cCHXSDL3Renderer.Triangle(const PArr : TSDLFPointDynArray;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := Triangle(PArr, 0, BorderC, FillC);
end;

function cCHXSDL3Renderer.Triangle(const P1, P2, P3 : TSDL_FPoint;
  const BorderC, FillC : TSDL_FColor) : Boolean;
var
  PArr : Array[0..2] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3;

  Result := TriangleUnsafe(PArr, 0, BorderC, FillC);
end;

function cCHXSDL3Renderer.Triangle(const X1, Y1, X2, Y2, X3, Y3 : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
var
  PArr : Array[0..2] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;

  Result := TriangleUnsafe(PArr, 0, BorderC, FillC);
end;

{
  TriangleBorder
}

function cCHXSDL3Renderer.TriangleBorderUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := PolygonBorderUnsafe(PArr, idxFirst, 3);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.TriangleBorder(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  Count : CInt;
begin
  Count := 3;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 3,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 3 then Exit(False);

  Result := TriangleBorderUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.TriangleBorder(const P1, P2, P3 : TSDL_FPoint)
  : Boolean;
var
  PArr : array[0..2] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3;

  Result := TriangleBorderUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.TriangleBorder(const X1, Y1, X2, Y2, X3, Y3 : CFloat)
  : Boolean;
var
  PArr : array[0..2] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;

  Result := TriangleBorderUnsafe(PArr, 0);
end;

{
  TriangleFilled
}

function cCHXSDL3Renderer.TriangleFilledUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    // SDL fill (centered-stroke model): no +0.5 hack.
    Result := SDLTriangleFilledUnsafe(PArr, idxFirst);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.TriangleFilled(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  Count : CInt;
begin
  Count := 3;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 3,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 3 then Exit(False);

  Result := TriangleFilledUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.TriangleFilled(const P1, P2, P3 : TSDL_FPoint)
  : Boolean;
var
  PArr : Array[0..2] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3;

  Result := TriangleFilledUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.TriangleFilled(const X1, Y1, X2, Y2, X3, Y3 : CFloat)
  : Boolean;
var
  PArr : Array[0..2] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;

  Result := TriangleFilledUnsafe(PArr, 0);
end;

{
  TriangleFillOnly
}

function cCHXSDL3Renderer.TriangleFillOnlyUnsafe(
  const PArr : TSDLFPointDynArray; const idxFirst : CInt) : Boolean;

  function InsetVertex(const PPrev, P, PNext : TSDL_FPoint; const Inset : CFloat;
    out OutP : TSDL_FPoint) : Boolean;
  var
    V1x, V1y, V2x, V2y, L1, L2, Bx, By, BL, DotN, SinHalf, Dist : CFloat;
  begin
    Result := False;
    V1x := PPrev.X - P.X; V1y := PPrev.Y - P.Y;
    V2x := PNext.X - P.X; V2y := PNext.Y - P.Y;
    L1 := Sqrt(V1x * V1x + V1y * V1y);
    L2 := Sqrt(V2x * V2x + V2y * V2y);
    if (L1 <= 0) or (L2 <= 0) then Exit;

    V1x := V1x / L1; V1y := V1y / L1;
    V2x := V2x / L2; V2y := V2y / L2;

    Bx := V1x + V2x; By := V1y + V2y;
    BL := Sqrt(Bx * Bx + By * By);
    if BL <= 1e-6 then Exit; // Degenerate (near 180 degrees)

    DotN := V1x * V2x + V1y * V2y;
    if DotN > 1 then DotN := 1
    else if DotN < -1 then DotN := -1;
    SinHalf := Sqrt((1 - DotN) * 0.5);
    if SinHalf <= 1e-6 then Exit; // Degenerate (near 0 degrees)

    Dist := Inset / SinHalf;
    OutP.X := P.X + (Bx / BL) * Dist;
    OutP.Y := P.Y + (By / BL) * Dist;
    Result := True;
  end;

var
  FColor : TSDL_FColor;
  TempPArr : TSDLFPointDynArray;
  P0, P1, P2 : TSDL_FPoint;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
  P0 := PArr[idxFirst];
  P1 := PArr[idxFirst + 1];
  P2 := PArr[idxFirst + 2];

  SetLength(TempPArr, 3);
  if not InsetVertex(P2, P0, P1, 0.5, TempPArr[0]) then Exit(True);
  if not InsetVertex(P0, P1, P2, 0.5, TempPArr[1]) then Exit(True);
  if not InsetVertex(P1, P2, P0, 0.5, TempPArr[2]) then Exit(True);

  // Skip if inset triangle collapsed or inverted (very small/acute cases).
  if ((P1.X - P0.X) * (P2.Y - P0.Y) - (P1.Y - P0.Y) * (P2.X - P0.X)) *
     ((TempPArr[1].X - TempPArr[0].X) * (TempPArr[2].Y - TempPArr[0].Y) -
      (TempPArr[1].Y - TempPArr[0].Y) * (TempPArr[2].X - TempPArr[0].X)) <= 0 then
    Exit(True);

  Result := GetDrawColor(FColor)
    and SDL_RenderGeometryRaw(SDLRenderer, nil, @TempPArr[0],
      SizeOf(TSDL_FPoint), @FColor, 0, nil, 0, 3, nil, 0, 0);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.TriangleFillOnly(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt): Boolean;
var
  Count : CInt;
begin
  Count := 3;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 3,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 3 then Exit(False);

  Result := TriangleFillOnlyUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.TriangleFillOnly(const P1, P2, P3: TSDL_FPoint)
  : Boolean;
var
  PArr: Array[0..2] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3;

  Result := TriangleFillOnlyUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.TriangleFillOnly(
  const X1, Y1, X2, Y2, X3, Y3: CFloat) : Boolean;
var
  PArr: Array[0..2] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;

  Result := TriangleFillOnlyUnsafe(PArr, 0);
end;

{
  FPTriangle
}

function cCHXSDL3Renderer.FPTriangleUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
var
  Pushed : Boolean;
begin
  Pushed := False;
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := PushDrawColor(FillC);
    if not Result then Exit(False);
    Pushed := True;

    if BorderC = FillC then
    begin
      Result := FPTriangleFilledUnsafe(PArr, idxFirst)
        and Result;
      Exit(PopDrawColor and Result);
    end;

    if FillC.A > 0 then
      Result := FPTriangleFillOnlyUnsafe(PArr, idxFirst)
        and Result;

    if BorderC.A > 0 then
      Result := SetDrawColor(BorderC) // Don't Push
        and FPTriangleBorderUnsafe(PArr, idxFirst)
        and Result;

    Result := PopDrawColor and Result;
{$IFDEF RELEASE}
  except
    on E : Exception do
    begin
      if Pushed then PopDrawColor;
      Result := False;
    end;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.FPTriangle(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
var
  Count : CInt;
begin
  Count := 3;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 3,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 3 then Exit(False);

  Result := FPTriangleUnsafe(PArr, idxFirst, BorderC, FillC);
end;

function cCHXSDL3Renderer.FPTriangle(const PArr : TSDLFPointDynArray;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := FPTriangle(PArr, 0, BorderC, FillC);
end;

function cCHXSDL3Renderer.FPTriangle(const P1, P2, P3 : TSDL_FPoint;
  const BorderC, FillC : TSDL_FColor) : Boolean;
var
  PArr : Array[0..2] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3;

  Result := FPTriangleUnsafe(PArr, 0, BorderC, FillC);
end;

function cCHXSDL3Renderer.FPTriangle(const X1, Y1, X2, Y2, X3, Y3 : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
var
  PArr : Array[0..2] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;

  Result := FPTriangleUnsafe(PArr, 0, BorderC, FillC);
end;

{
  FPTriangleBorder
}

function cCHXSDL3Renderer.FPTriangleBorderUnsafe(
  const PArr : TSDLFPointDynArray; const idxFirst : CInt) : Boolean;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := FPPolygonBorderUnsafe(PArr, idxFirst, 3);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.FPTriangleBorder(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  Count : CInt;
begin
  Count := 3;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 3,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 3 then Exit(False);

  Result := FPTriangleBorderUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.FPTriangleBorder(const P1, P2, P3 : TSDL_FPoint)
  : Boolean;
var
  PArr : array[0..2] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3;

  Result := FPTriangleBorderUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.FPTriangleBorder(
  const X1, Y1, X2, Y2, X3, Y3 : CFloat) : Boolean;
var
  PArr : array[0..2] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;

  Result := FPTriangleBorderUnsafe(PArr, 0);
end;

{
  FPTriangleFilled
}

function cCHXSDL3Renderer.FPTriangleFilledUnsafe(
  const PArr : TSDLFPointDynArray; const idxFirst : CInt) : Boolean;
begin
  //  ToDo: Create an optimized method for triangles
  {
    It would split the triangle into two parts horizontally at the
    point that is vertically in the middle, so only the intersection
    points of two lines instead of three need to be found for each
    scanline.
  }
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := FPPolygonFilled(PArr, idxFirst, 3);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.FPTriangleFilled(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  Count : CInt;
begin
  Count := 3;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 3,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 3 then Exit(False);

  Result := FPTriangleFilledUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.FPTriangleFilled(const P1, P2, P3 : TSDL_FPoint)
  : Boolean;
var
  PArr : Array[0..2] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3;

  Result := FPTriangleFilledUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.FPTriangleFilled(
  const X1, Y1, X2, Y2, X3, Y3 : CFloat) : Boolean;
var
  PArr : Array[0..2] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;

  Result := FPTriangleFilledUnsafe(PArr, 0);
end;

{
  FPTriangleFillOnly
}

function cCHXSDL3Renderer.FPTriangleFillOnlyUnsafe(
  const PArr : TSDLFPointDynArray; const idxFirst : CInt) : Boolean;
begin
  //  ToDo: Create an optimized method for triangles
  {
    It would split the triangle into two parts horizontally at the
    point that is vertically in the middle, so only the intersection
    points of two lines instead of three need to be found for each
    scanline.
  }
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := FPPolygonFillOnlyUnsafe(PArr, idxFirst, 3);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.FPTriangleFillOnly(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt): Boolean;
var
  Count : CInt;
begin
  Count := 3;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 3,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 3 then Exit(False);

  Result := FPTriangleFillOnlyUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.FPTriangleFillOnly(const P1, P2, P3: TSDL_FPoint)
  : Boolean;
var
  PArr: Array[0..2] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3;

  Result := FPTriangleFillOnlyUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.FPTriangleFillOnly(
  const X1, Y1, X2, Y2, X3, Y3: CFloat) : Boolean;
var
  PArr: Array[0..2] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;

  Result := FPTriangleFillOnlyUnsafe(PArr, 0);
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
