{ Frame[x] methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy

  ToDo:

  - FP methods.
}

{
  Frame[X]
}

function cCHXSDL3Renderer.Frame(const aRect: TSDL_FRect; const BWidth: CFloat;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := FrameFilled(aRect, BWidth)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := FrameFillOnly(aRect, BWidth)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and FrameBorder(aRect, BWidth)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.Frame(const X, Y, W, H, BWidth: CFloat;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := Frame(SDLFRect(X, Y, W, H), BWidth, BorderC, FillC);
end;

function cCHXSDL3Renderer.FrameBorder(const aRect: TSDL_FRect;
  const BWidth: CFloat): Boolean;
var
  Rect2: TSDL_FRect;
begin
  Rect2.X := aRect.X + BWidth;
  Rect2.Y := aRect.Y + BWidth;
  Rect2.W := aRect.W - BWidth - BWidth;
  Rect2.H := aRect.H - BWidth - BWidth;

  Result := RectBorder(aRect) and RectBorder(Rect2);
end;

function cCHXSDL3Renderer.FrameBorder(const X, Y, W, H, BWidth: CFloat)
  : Boolean;
begin
  Result := FrameBorder(SDLFRect(X, Y, W, H), BWidth);
end;

function cCHXSDL3Renderer.FrameFilled(const aRect: TSDL_FRect;
  BWidth: CFloat): Boolean;
var
  Rect2: TSDL_FRect;
  X, Y: CFloat;
begin
  BWidth := BWidth + 1; // Rect behavior.
  X := aRect.W - BWidth; Y := aRect.H - BWidth;
  // Top
  Rect2.X := aRect.X; Rect2.Y := aRect.Y;
  Rect2.W := X; Rect2.H := BWidth;
  Result := RectFilled (Rect2);
  // Bottom
  Rect2.X := aRect.X + BWidth; Rect2.Y := aRect.Y + Y;
  Rect2.W := X; Rect2.H := BWidth;
  Result := RectFilled (Rect2) and Result;
  // Left
  Rect2.X := aRect.X; Rect2.Y := aRect.Y + BWidth;
  Rect2.W := BWidth; Rect2.H := Y;
  Result := RectFilled (Rect2) and Result;
  // Right
  Rect2.X := aRect.X + X; Rect2.Y := aRect.Y;
  Rect2.W := BWidth; Rect2.H := Y;
  Result := RectFilled (Rect2) and Result;
end;

function cCHXSDL3Renderer.FrameFilled(const X, Y, W, H, BWidth: CFloat)
  : Boolean;
begin
  Result := FrameFilled(SDLFRect(X, Y, W, H), BWidth);
end;

function cCHXSDL3Renderer.FrameFillOnly(aRect: TSDL_FRect;
  const BWidth: CFloat): Boolean;
begin
  aRect.X += 1; aRect.Y += 1; aRect.W -= 2; aRect.H -= 2;
  Result := FrameFilled(aRect, BWidth - 2);
end;

function cCHXSDL3Renderer.FrameFillOnly(const X, Y, W, H, BWidth: CFloat)
  : Boolean;
begin
  Result := FrameFillOnly(SDLFRect(X, Y, W, H), BWidth);
end;

{
  SPFrame[X]
}

function cCHXSDL3Renderer.SPFrame(const aRect: TSDL_FRect; const BWidth: CFloat;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := SPFrameFilled(aRect, BWidth) and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := SPFrameFillOnly(aRect, BWidth) and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and SPFrameBorder(aRect, BWidth)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.SPFrame(const X, Y, W, H, BWidth: CFloat;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := SPFrame(SDLFRect(X, Y, W, H), BWidth, BorderC, FillC);
end;

function cCHXSDL3Renderer.SPFrameBorder(const aRect: TSDL_FRect;
  const BWidth: CFloat): Boolean;
var
  X, Y, W, H : CFloat;
  BW : Integer;
begin
  X := aRect.X; Y := aRect.Y; W := aRect.W; H := aRect.H;
  if W < 0 then begin X += W; W := -W; end;
  if H < 0 then begin Y += H; H := -H; end;
  if (W <= 0) or (H <= 0) then Exit(True);

  if BWidth >= 0 then BW := Trunc(BWidth + 0.5) else BW := -Trunc(-BWidth + 0.5);
  if BW = 0 then
    Exit(SPRectBorder(X, Y, W, H));

  if BW > 0 then
  begin
    if (BW >= W / 2) or (BW >= H / 2) then
      Exit(SPRectFilled(X, Y, W, H));
    Result := SPRectBorder(X, Y, W, H)
      and SPRectBorder(X + BW, Y + BW, W - 2 * BW, H - 2 * BW);
  end
  else
  begin
    // Outward: outer border on expanded rect, inner on given rect.
    Result := SPRectBorder(X + BW, Y + BW, W - 2 * BW, H - 2 * BW)
      and SPRectBorder(X, Y, W, H);
  end;
end;

function cCHXSDL3Renderer.SPFrameBorder(const X, Y, W, H, BWidth: CFloat)
  : Boolean;
begin
  Result := SPFrameBorder(SDLFRect(X, Y, W, H), BWidth);
end;

function cCHXSDL3Renderer.SPFrameFilled(const aRect: TSDL_FRect;
  BWidth: CFloat): Boolean;
var
  X, Y, W, H : CFloat;
  BW, EBW : Integer;
  R : TSDL_FRect;
  X2, Y2 : CFloat;
begin
  X := aRect.X; Y := aRect.Y; W := aRect.W; H := aRect.H;
  if W < 0 then begin X += W; W := -W; end;
  if H < 0 then begin Y += H; H := -H; end;
  if (W <= 0) or (H <= 0) then Exit(True);

  if BWidth >= 0 then BW := Trunc(BWidth + 0.5) else BW := -Trunc(-BWidth + 0.5);
  if BW = 0 then Exit(True);

  if BW < 0 then
  begin
    // Outward band: fill frame on the expanded rect.
    EBW := -BW;
    Exit(SPFrameFilled(SDLFRect(X - EBW, Y - EBW, W + 2 * EBW, H + 2 * EBW),
      CFloat(EBW)));
  end;

  if (BW >= W / 2) or (BW >= H / 2) then
    Exit(SPRectFilled(X, Y, W, H));

  // Four inner bands, same layout as FrameFilled but using SPRectFilled.
  EBW := BW + 1; // match Rect border behavior
  X2 := W - EBW;
  Y2 := H - EBW;
  // Top
  R := SDLFRect(X, Y, X2, EBW);
  Result := SPRectFilled(R);
  // Bottom
  R := SDLFRect(X + EBW, Y + Y2, X2, EBW);
  Result := SPRectFilled(R) and Result;
  // Left
  R := SDLFRect(X, Y + EBW, EBW, Y2);
  Result := SPRectFilled(R) and Result;
  // Right
  R := SDLFRect(X + X2, Y, EBW, Y2);
  Result := SPRectFilled(R) and Result;
end;

function cCHXSDL3Renderer.SPFrameFilled(const X, Y, W, H, BWidth: CFloat)
  : Boolean;
begin
  Result := SPFrameFilled(SDLFRect(X, Y, W, H), BWidth);
end;

function cCHXSDL3Renderer.SPFrameFillOnly(aRect: TSDL_FRect;
  const BWidth: CFloat): Boolean;
var
  X, Y, W, H : CFloat;
  BW : Integer;
begin
  X := aRect.X; Y := aRect.Y; W := aRect.W; H := aRect.H;
  if W < 0 then begin X += W; W := -W; end;
  if H < 0 then begin Y += H; H := -H; end;
  if (W <= 0) or (H <= 0) then Exit(True);

  if BWidth >= 0 then BW := Trunc(BWidth + 0.5) else BW := -Trunc(-BWidth + 0.5);
  if Abs(BW) <= 2 then Exit(True);

  if BW > 0 then
  begin
    // Inset 1px and reduce band by 2, same as default FrameFillOnly.
    Result := SPFrameFilled(SDLFRect(X + 1, Y + 1, W - 2, H - 2), BW - 2);
  end
  else
  begin
    // Outward band without 1px borders: fill-only on the expanded rect.
    Result := SPFrameFillOnly(SDLFRect(X + BW, Y + BW, W - 2 * BW, H - 2 * BW),
      -BW);
  end;
end;

function cCHXSDL3Renderer.SPFrameFillOnly(const X, Y, W, H, BWidth: CFloat)
  : Boolean;
begin
  Result := SPFrameFillOnly(SDLFRect(X, Y, W, H), BWidth);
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
