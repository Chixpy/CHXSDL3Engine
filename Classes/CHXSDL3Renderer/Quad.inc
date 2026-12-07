{ Quadrilateral methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy

  ToDo:

  - Default OnlyFill because it's SP/FP one.
  - SP and FP Border because it's default one.
}

{
  Quad
}

function cCHXSDL3Renderer.QuadUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := QuadFilledUnsafe(PArr, idxFirst)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := QuadFillOnlyUnsafe(PArr, idxFirst)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and QuadBorderUnsafe(PArr, idxFirst)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.Quad(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
var
  Count : CInt;
begin
  Count := 4;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 4,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 4 then Exit(False);

  Result := QuadUnsafe(PArr, idxFirst, BorderC, FillC);
end;

function cCHXSDL3Renderer.Quad(const PArr : TSDLFPointDynArray;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := Quad(PArr, 0, BorderC, FillC);
end;

function cCHXSDL3Renderer.Quad(const P1, P2, P3, P4 : TSDL_FPoint;
  const BorderC, FillC : TSDL_FColor) : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3; PArr[3] := P4;

  Result := QuadUnsafe(PArr, 0, BorderC, FillC);
end;

function cCHXSDL3Renderer.Quad(const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;
  PArr[3].X := X4; PArr[3].Y := Y4;

  Result := QuadUnsafe(PArr, 0, BorderC, FillC);
end;

{
  FPQuad
}

function cCHXSDL3Renderer.FPQuadUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := FPQuadFilledUnsafe(PArr, idxFirst)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := FPQuadFillOnlyUnsafe(PArr, idxFirst)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and FPQuadBorderUnsafe(PArr, idxFirst)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.FPQuad(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; const BorderC, FillC : TSDL_FColor) : Boolean;
var
  Count : CInt;
begin
  Count := 4;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 4,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 4 then Exit(False);

  Result := FPQuadUnsafe(PArr, idxFirst, BorderC, FillC);
end;

function cCHXSDL3Renderer.FPQuad(const PArr : TSDLFPointDynArray;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := FPQuad(PArr, 0, BorderC, FillC);
end;

function cCHXSDL3Renderer.FPQuad(const P1, P2, P3, P4 : TSDL_FPoint;
  const BorderC, FillC : TSDL_FColor) : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3; PArr[3] := P4;

  Result := FPQuadUnsafe(PArr, 0, BorderC, FillC);
end;

function cCHXSDL3Renderer.FPQuad(const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1;
  PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3;
  PArr[3].X := X4; PArr[3].Y := Y4;

  Result := FPQuadUnsafe(PArr, 0, BorderC, FillC);
end;


{
  QuadBorder
}

function cCHXSDL3Renderer.QuadBorderUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
  Result := PolygonBorderUnsafe(PArr, idxFirst, 4);
end;

function cCHXSDL3Renderer.QuadBorder(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  Count : CInt;
begin
  Count := 4;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 4,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 4 then Exit(False);

  Result := QuadBorderUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.QuadBorder(const P1, P2, P3, P4 : TSDL_FPoint) : Boolean;
var
  PArr : array[0..3] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3; PArr[3] := P4;

  Result := QuadBorderUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.QuadBorder(
  const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat) : Boolean;
var
  PArr : array[0..3] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1; PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3; PArr[3].X := X4; PArr[3].Y := Y4;

  Result := QuadBorderUnsafe(PArr, 0);
end;

{
  FPQuadBorder
}

function cCHXSDL3Renderer.FPQuadBorderUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
  Result := FPPolygonBorderUnsafe(PArr, idxFirst, 4);
end;

function cCHXSDL3Renderer.FPQuadBorder(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  Count : CInt;
begin
  Count := 4;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 4,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 4 then Exit(False);

  Result := FPQuadBorderUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.FPQuadBorder(const P1, P2, P3, P4 : TSDL_FPoint) : Boolean;
var
  PArr : array[0..3] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3; PArr[3] := P4;

  Result := FPQuadBorderUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.FPQuadBorder(
  const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat) : Boolean;
var
  PArr : array[0..3] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1; PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3; PArr[3].X := X4; PArr[3].Y := Y4;

  Result := FPQuadBorderUnsafe(PArr, 0);
end;

{
  QuadFilled
}

function cCHXSDL3Renderer.QuadFilledUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
  Result := PolygonFilledUnsafe(PArr, idxFirst, 4);
end;

function cCHXSDL3Renderer.QuadFilled(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  Count : CInt;
begin
  Count := 4;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 4,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 4 then Exit(False);

  Result := QuadFilledUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.QuadFilled(const P1, P2, P3, P4 : TSDL_FPoint)
  : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3; PArr[3] := P4;

  Result := QuadFilledUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.QuadFilled(
  const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat) : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1; PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3; PArr[3].X := X4; PArr[3].Y := Y4;

  Result := QuadFilledUnsafe(PArr, 0);
end;

{
  FPQuadFilled
}

function cCHXSDL3Renderer.FPQuadFilledUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
  Result := FPPolygonFilledUnsafe(PArr, idxFirst, 4);
end;

function cCHXSDL3Renderer.FPQuadFilled(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  Count : CInt;
begin
  Count := 4;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 4,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 4 then Exit(False);

  Result := FPQuadFilledUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.FPQuadFilled(const P1, P2, P3, P4 : TSDL_FPoint)
  : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3; PArr[3] := P4;

  Result := FPQuadFilledUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.FPQuadFilled(
  const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat) : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1; PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3; PArr[3].X := X4; PArr[3].Y := Y4;

  Result := FPQuadFilledUnsafe(PArr, 0);
end;

{
  QuadFillOnly
}

function cCHXSDL3Renderer.QuadFillOnlyUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
  Result := PolygonFillOnlyUnsafe(PArr, idxFirst, 4);
end;

function cCHXSDL3Renderer.QuadFillOnly(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt = 0) : Boolean;
var
  Count : CInt;
begin
  Count := 4;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 4,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 4 then Exit(False);

  Result := QuadFillOnlyUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.QuadFillOnly(const P1, P2, P3, P4 : TSDL_FPoint)
  : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3; PArr[3] := P4;

  Result := QuadFillOnlyUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.QuadFillOnly(
  const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat) : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1; PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3; PArr[3].X := X4; PArr[3].Y := Y4;

  Result := QuadFillOnlyUnsafe(PArr, 0);
end;

{
  FPQuadFillOnly
}

function cCHXSDL3Renderer.FPQuadFillOnlyUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
  Result := FPPolygonFillOnlyUnsafe(PArr, idxFirst, 4);
end;

function cCHXSDL3Renderer.FPQuadFillOnly(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt = 0) : Boolean;
var
  Count : CInt;
begin
  Count := 4;

  IsValidArrayRange(Length(PArr), idxFirst, Count, 4,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count < 4 then Exit(False);

  Result := FPQuadFillOnlyUnsafe(PArr, idxFirst);
end;

function cCHXSDL3Renderer.FPQuadFillOnly(const P1, P2, P3, P4 : TSDL_FPoint)
  : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0] := P1; PArr[1] := P2; PArr[2] := P3; PArr[3] := P4;

  Result := FPQuadFillOnlyUnsafe(PArr, 0);
end;

function cCHXSDL3Renderer.FPQuadFillOnly(
  const X1, Y1, X2, Y2, X3, Y3, X4, Y4 : CFloat) : Boolean;
var
  PArr : Array[0..3] of TSDL_FPoint;
begin
  PArr[0].X := X1; PArr[0].Y := Y1; PArr[1].X := X2; PArr[1].Y := Y2;
  PArr[2].X := X3; PArr[2].Y := Y3; PArr[3].X := X4; PArr[3].Y := Y4;

  Result := FPQuadFillOnlyUnsafe(PArr, 0);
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
