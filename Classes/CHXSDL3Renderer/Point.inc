{%MainUnit ../ucCHXSDL3Renderer.pas}
{ Point[s] drawing methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Point[s]
}

function cCHXSDL3Renderer.SDLPoint(const X, Y : CFloat) : Boolean;
begin
  Result := SDL_RenderPoint(SDLRenderer, X, Y);
end;

function cCHXSDL3Renderer.SDLPoint(const P : TSDL_FPoint) : Boolean;
begin
  Result := SDL_RenderPoints(SDLRenderer, @P, 1);
end;

function cCHXSDL3Renderer.SDLPointsUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
{ Notes about SDL_RenderPoints:

  - It doesn't draw anything with `Count <= 0`.
  - No error with negative `Count`.
  - If `Count` exceeds array end, it doesn't care and draw points with
    invalid data (usually 0,0). No error is set.
}
begin
// Unsafe method and doesn't halt on errors.
{$IFDEF RELEASE}
  try
{$ENDIF}
  if Count < 0 then Exit(False);
  if Count = 0 then Exit(True);
  Result := SDL_RenderPoints(SDLRenderer, @PArr[idxFirst], Count)
{$IFDEF RELEASE}
  except
     on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.SDLPoints(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count > 0 then
    Result := SDLPointsUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  Point[s]
}

function cCHXSDL3Renderer.Point(const X, Y : CFloat) : Boolean;
begin
  Result := SDLPoint(X - 0.5, Y - 0.5);
end;

function cCHXSDL3Renderer.Point(const P : TSDL_FPoint) : Boolean;
begin
  Result := SDLPoint(P.X - 0.5, P.Y - 0.5);
end;

function cCHXSDL3Renderer.PointsUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
var
  TmpArr : TSDLFPointDynArray;
  i : Integer;
begin
// Unsafe method and doesn't halt on errors.
{$IFDEF RELEASE}
  try
{$ENDIF}
    // Handle Count in (-inf, 1] range
    if Count < 0 then Exit(False);
    if Count = 0 then Exit(True);
    if Count = 1 then Exit(Point(PArr[idxFirst]));

    SetLength(TmpArr, Count);
    for i := 0 to High(TmpArr) do
    begin
      TmpArr[i].X := PArr[i + idxFirst].X - 0.5;
      TmpArr[i].Y := PArr[i + idxFirst].Y - 0.5;
    end;

    Result := SDLPointsUnsafe(TmpArr, 0, Count)

{$IFDEF RELEASE}
  except
     on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.Points(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt) : Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count > 0 then
    Result := PointsUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  PointMirror[X]
}

function cCHXSDL3Renderer.PointMirrorH(const X, Y, OffsetX : CFloat) : Boolean;
var
  PArr : array[0..1] of TSDL_FPoint;
  AbsX : CFloat;
begin
  AbsX := Abs(X);
  if AbsX <= 0.5 then
    Exit(SDLRectFilled(OffsetX - AbsX - 0.5, Y - 0.5, AbsX + AbsX + 1, 1));

  // Point offset included, so SDLPointsUnsafe
  PArr[0].X := OffsetX - AbsX - 0.5; PArr[0].Y := Y - 0.5;
  PArr[1].X := OffsetX + AbsX - 0.5; PArr[1].Y := PArr[0].Y;
  Result := SDLPointsUnsafe(PArr, 0, 2);
end;

function cCHXSDL3Renderer.PointMirrorHFilled(const X, Y, OffsetX : CFloat)
  : Boolean;
begin
  Result := Line(OffsetX - X, Y, OffsetX + X, Y);
end;

function cCHXSDL3Renderer.PointMirrorV(const X, Y, OffsetY : CFloat) : Boolean;
var
  PArr : array[0..1] of TSDL_FPoint;
  AbsY : CFloat;
begin
  AbsY := Abs(Y);
  if AbsY <= 0.5 then
    Exit(SDLRectFilled(X - 0.5, OffsetY - AbsY - 0.5, 1, AbsY + AbsY + 1));

  // Point offset included, so SDLPointsUnsafe
  PArr[0].X := X - 0.5;   PArr[0].Y := OffsetY - AbsY - 0.5;
  PArr[1].X := PArr[0].X; PArr[1].Y := OffsetY + AbsY - 0.5;
  Result := SDLPointsUnsafe(PArr, 0, 2);
end;

function cCHXSDL3Renderer.PointMirrorVFilled(const X, Y, OffsetY : CFloat)
  : Boolean;
begin
  Result := Line(X, OffsetY - Y, X, OffsetY + Y);
end;

function cCHXSDL3Renderer.PointMirrorHV(const X, Y, OffsetX, OffsetY : CFloat)
  : Boolean;
var
  PArr : array[0..3] of TSDL_FPoint;
  AbsX, AbsY : CFloat;
begin
  AbsX := Abs(X); AbsY := Abs(Y);
  if (AbsX <= 0.5) then
  begin
    if (AbsY > 0.5) then
      Exit(LineMirrorV(OffsetX - AbsX, Y, OffsetX + AbsX, Y, OffsetY));
    Exit(SDLRectFilled(OffsetX - AbsX - 0.5, OffsetY - AbsY - 0.5,
      AbsX + AbsX + 1, AbsY + AbsY + 1));
  end;

  if (AbsY <= 0.5) then
    Exit(LineMirrorH(X, OffsetY - AbsY, X, OffsetY + AbsY, OffsetX));

  // Point offset included,, so SDLPointsUnsafe
  PArr[0].X := OffsetX - AbsX - 0.5; PArr[0].Y := OffsetY - AbsY - 0.5; // '+
  PArr[1].X := OffsetX + AbsX - 0.5; PArr[1].Y := PArr[0].Y;            //  +'
  PArr[2].X := PArr[0].X;            PArr[2].Y := OffsetY + AbsY - 0.5; // .+
  PArr[3].X := PArr[1].X;            PArr[3].Y := PArr[2].Y;            //  +.
  Result := SDLPointsUnsafe(PArr, 0, 4);
end;

function cCHXSDL3Renderer.PointMirrorHVFilled(const X, Y : CFloat;
  const FillH, FillV : Boolean; const OffsetX, OffsetY : CFloat) : Boolean;
var
  AbsX, AbsY : CFloat;
begin
  // Just to be sure to send RectBorder normalized params.
  AbsX := Abs(X); AbsY := Abs(Y);

  if FillH then
  begin
    // LineMirrorV overdraws with AbsY < 0.5, as it mirrors any line.
    if FillV or (AbsY <= 0.5) then
      Exit(RectBorder(OffsetX - AbsX, OffsetY - AbsY, AbsX + AbsX, AbsY + AbsY));
    Exit(LineMirrorV(OffsetX - AbsX, AbsY, OffsetX + AbsX, AbsY, OffsetY));
  end;
  if FillV then
  begin
    // LineMirrorH overdraws with AbsX < 0.5, as it mirrors any line.
    if (AbsX <= 0.5) then
      Exit(RectBorder(OffsetX - AbsX, OffsetY - AbsY, AbsX + AbsX, AbsY + AbsY));
    Exit(LineMirrorH(AbsX, OffsetY - AbsY, AbsX, OffsetY + AbsY, OffsetX));
  end;
  Result := PointMirrorHV(AbsX, AbsY, OffsetX, OffsetY);
end;

{
  FPPoint
}

function cCHXSDL3Renderer.FPPoint(const X, Y : CFloat) : Boolean;
begin
  Result := SDLPoint(X, Y);
end;

function cCHXSDL3Renderer.FPPoint(const P : TSDL_FPoint) : Boolean;
begin
  Result := SDLPoint(P);
end;

function cCHXSDL3Renderer.FPPointsUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst, Count : CInt) : Boolean;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := SDLPointsUnsafe(PArr, idxFirst, Count);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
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
  FPPointMirror[X]
}

function cCHXSDL3Renderer.FPPointMirrorH(const X, Y, OffsetX : CFloat)
  : Boolean;
var
  PArr : array[0..1] of TSDL_FPoint;
  AbsX : CFloat;
begin
  AbsX := Abs(X);
  if AbsX <= 0.5 then
    Exit(FPRectFilled(OffsetX - AbsX, Y, AbsX + AbsX + 1, 1));

  PArr[0].X := OffsetX - AbsX; PArr[0].Y := Y;
  PArr[1].X := OffsetX + AbsX; PArr[1].Y := Y;
  Result := FPPointsUnsafe(PArr, 0, 2);
end;

function cCHXSDL3Renderer.FPPointMirrorHFilled(const X, Y, OffsetX : CFloat)
  : Boolean;
begin
  // FPLine rounds coordinates, so SDLLine.
  Result := SDLLine(OffsetX - X, Y, OffsetX + X, Y);
end;

function cCHXSDL3Renderer.FPPointMirrorV(const X, Y, OffsetY : CFloat) : Boolean;
var
  PArr : array[0..1] of TSDL_FPoint;
  AbsY : CFloat;
begin
  AbsY := Abs(Y);
  if AbsY <= 0.5 then
    Exit(FPRectFilled(X, OffsetY - AbsY, 1, AbsY + AbsY + 1));

  PArr[0].X := X; PArr[0].Y := OffsetY - AbsY;
  PArr[1].X := X; PArr[1].Y := OffsetY + AbsY;
  Result := FPPointsUnsafe(PArr, 0, 2);
end;

function cCHXSDL3Renderer.FPPointMirrorVFilled(const X, Y, OffsetY : CFloat)
  : Boolean;
begin
  // FPLine rounds coordinates, so SDLLine.
  Result := SDLLine(X, OffsetY - Y, X, OffsetY + Y);
end;

function cCHXSDL3Renderer.FPPointMirrorHV(const X, Y, OffsetX, OffsetY : CFloat)
  : Boolean;
var
  PArr : array[0..3] of TSDL_FPoint;
  AbsX, AbsY : CFloat;
begin
  AbsX := Abs(X); AbsY := Abs(Y);

  if (AbsX <= 0.5) then
  begin
    if (AbsY <= 0.5) then
      Exit(FPRectFilled(OffsetX - AbsX, OffsetY - AbsY,
        AbsX + AbsX + 1, AbsY + AbsY + 1));
    // LineMirrorV substracts 0.5, FPLineMirrorV rounds coords and
    // (AbsX + AbsX) < 1.
    Exit(FPRectFilled(OffsetX - AbsX, OffsetY - AbsY, AbsX + AbsX + 1 , 1)
      and FPRectFilled(OffsetX - AbsX, OffsetY + AbsY, AbsX + AbsX + 1 , 1));
  end;

  if (AbsY <= 0.5) then
    // LineMirrorH substracts 0.5, FPLineMirrorH rounds coords and
    // (AbsY + AbsY) < 1.
    Exit(FPRectFilled(OffsetX - AbsX, OffsetY - AbsY, 1, AbsY + AbsY + 1)
      and FPRectFilled(OffsetX + AbsX, OffsetY - AbsY, 1, AbsY + AbsY + 1));

  PArr[0].X := OffsetX - AbsX; PArr[0].Y := OffsetY - AbsY; // '+
  PArr[1].X := OffsetX + AbsX; PArr[1].Y := PArr[0].Y;      //  +'
  PArr[2].X := PArr[0].X;      PArr[2].Y := OffsetY + AbsY; // .+
  PArr[3].X := PArr[1].X;      PArr[3].Y := PArr[2].Y;      //  +.
  Result := SDLPointsUnsafe(PArr, 0, 4);
end;

function cCHXSDL3Renderer.FPPointMirrorHVFilled(const X, Y : CFloat;
  const FillH, FillV : Boolean; const OffsetX, OffsetY : CFloat) : Boolean;
var
  AbsX, AbsY : CFloat;
begin
  AbsX := Abs(X); AbsY := Abs(Y);

  if FillH then
  begin
    if FillV or (AbsY <= 0.5) then
      Exit(FPRectBorder(OffsetX - AbsX, OffsetY - AbsY,
        AbsX + AbsX + 1, AbsY + AbsY + 1));
    // LineMirrorV substracts 0.5, FPLineMirrorV rounds coords.
    Exit(FPRectFilled(OffsetX - AbsX, OffsetY - AbsY, AbsX + AbsX + 1, 1)
      and FPRectFilled(OffsetX - AbsX, OffsetY + AbsY, AbsX + AbsX + 1, 1));
  end;
  if FillV then
  begin
    if (AbsX <= 0.5) then
      Exit(FPRectBorder(OffsetX - AbsX, OffsetY - AbsY,
        AbsX + AbsX + 1, AbsY + AbsY + 1));
    // LineMirrorH substracts 0.5, FPLineMirrorH rounds coords.
    Exit(FPRectFilled(OffsetX - AbsX, OffsetY - AbsY, 1, AbsY + AbsY + 1)
      and FPRectFilled(OffsetX + AbsX, OffsetY - AbsY, 1, AbsY + AbsY + 1));
  end;
  Result := FPPointMirrorHV(X, Y, OffsetX, OffsetY);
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
