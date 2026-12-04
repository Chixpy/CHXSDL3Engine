{ Auxiliar methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Array auxiliar methods
}

function cCHXSDL3Renderer.IsValidArrayRange(const ArrLength, idxFirst : CInt;
  var Count : CInt; const Divisor : CInt;
  const FileName, LineNumber, FuncName : String) : Boolean;
var
  MaxCount : CInt;
begin
  if ArrLength <= 0 then
  begin
    if Count = 0 then
      Exit(True) // Empty array, but Count is 0 too. It's OK.
    else
    begin
      SDL_SetError(PChar(rsArrayEmptyFmt),
        [PAnsiChar(FileName), PAnsiChar(LineNumber), PAnsiChar(FuncName)]);
      Count := -1;
      Exit(False);
    end;
  end;

  if (idxFirst < 0) or (idxFirst >= ArrLength) or (Count < 0) then
  begin
    SDL_SetError(PChar(rsArrayIndexFmt),
      [PAnsiChar(FileName), PAnsiChar(LineNumber), PAnsiChar(FuncName),
      idxFirst, ArrLength - 1, Count]);
    Count := -1;
    Exit(False);
  end;

  MaxCount := ArrLength - idxFirst; // It's at least 1

  if Count = 0 then // 0 means until array last position.
    Count := MaxCount
  else if Count > MaxCount then
  begin
    SDL_SetError(PChar(rsArrayRangeFmt),
      [PAnsiChar(FileName), PAnsiChar(LineNumber), PAnsiChar(FuncName),
      idxFirst, Count, ArrLength]);
    Count := MaxCount - (MaxCount mod Divisor);
    Exit(False);
  end;

  if (Count mod Divisor) <> 0 then
  begin
    SDL_SetError(PChar(rsArrayCountDivisorFmt),
      [PAnsiChar(FileName), PAnsiChar(LineNumber), PAnsiChar(FuncName),
      Count, Divisor]);
    Count := MaxCount - (MaxCount mod Divisor);
    Exit(False);
  end;

  Result := True;
end;

{
  Array auxiliar methods
}

function cCHXSDL3Renderer.GetRenderBounds(
  out MinX, MinY, MaxX, MaxY : CFloat) : Boolean;
{
  ToDo: AI created function :
    - MinX & MinY always return 0.
    - ¿Is not better return current drawing viewport Rect?
}
var
  W, H : CInt;
  Mode : TSDL_RendererLogicalPresentation;
begin
  MinX := 0; MinY := 0; MaxX := 0; MaxY := 0;

  // Logical coordinates are the natural drawing space.
  W := 0; H := 0;
  if SDL_GetRenderLogicalPresentation(SDLRenderer, @W, @H, @Mode)
    and (W > 0) and (H > 0) then
  begin
    MaxX := W; MaxY := H;
    Exit(True);
  end;

  // When logical presentation is disabled SDL reports 0x0. Fall back to the
  // real output size, which is the coordinate space in that case.
  W := 0; H := 0;
  if SDL_GetRenderOutputSize(SDLRenderer, @W, @H)
    and (W > 0) and (H > 0) then
  begin
    MaxX := W; MaxY := H;
    Exit(True);
  end;

  Result := False;
end;

{
  Rect auxiliar methods
}

function cCHXSDL3Renderer.RoundRect(const aRect : TSDL_FRect) : TSDL_FRect;
begin
  Result.X := RoundFloat(aRect.X);
  Result.Y := RoundFloat(aRect.Y);
  Result.W := RoundFloat(aRect.X + aRect.W) - Result.X;
  Result.H := RoundFloat(aRect.Y + aRect.H) - Result.Y;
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
