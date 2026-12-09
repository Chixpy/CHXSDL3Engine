{ Rounded Axix Aligned Rectangle methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  RndRect auxiliar methods
}

function cCHXSDL3Renderer.RndRectOutline(out PArr : TSDLFPointDynArray;
  const X, Y, W, H, RX, RY : CFloat) : Boolean;
var
  Right, Bottom, CRX, CRY : CFloat;
  Steps : CInt;
  dAngle, Angle, aSin, aCos : CFloat;

  function ArcSteps(const ARX, ARY : CFloat) : CInt;
  begin
    if (Abs(ARX) < 0.5) and (Abs(ARY) < 0.5) then
      Exit(0);

    Result := Round((Pi * 0.5) * Sqrt(Max(Abs(ARX), Abs(ARY))));
    if Result < 1 then Result := 1
    else if Result > 16 then Result := 16;
  end;

  procedure AddPoint(const PX, PY : CFloat);
  begin
    SetLength(PArr, Length(PArr) + 1);
    PArr[High(PArr)].X := PX;
    PArr[High(PArr)].Y := PY;
  end;

  procedure AddArc(const Cx, Cy, ARX, ARY, AStart, AEnd : CFloat);
  var
    k : CInt;
  begin
    Steps := ArcSteps(ARX, ARY);
    if Steps = 0 then
    begin
      AddPoint(Cx, Cy);
      Exit;
    end;

    dAngle := (AEnd - AStart) / Steps;
    Angle := AStart;
    for k := 0 to Steps do
    begin
      SinCos(Angle, aSin, aCos);
      AddPoint(Cx + ARX * aCos, Cy + ARY * aSin);
      Angle += dAngle;
    end;
  end;

begin
  Result := False;

  if (W < 1) or (H < 1) then Exit;

  Right := X + W;
  Bottom := Y + H;
  CRX := Min(Abs(RX), W * 0.5);
  CRY := Min(Abs(RY), H * 0.5);

  // Clockwise in screen coordinates. Straight edges are implicit between
  // consecutive arc endpoints.
  AddArc(Right - CRX, Y + CRY, CRX, CRY, -Pi * 0.5, 0); // Top right
  AddArc(Right - CRX, Bottom - CRY, CRX, CRY, 0, Pi * 0.5); // Bottom right
  AddArc(X + CRX, Bottom - CRY, CRX, CRY, Pi * 0.5, Pi); // Bottom left
  AddArc(X + CRX, Y + CRY, CRX, CRY, Pi, Pi * 1.5); // Top left

  Result := Length(PArr) >= 4;
end;

function cCHXSDL3Renderer.RndRectFilledGeometry(
  const X, Y, W, H, RX, RY : CFloat) : Boolean;
var
  PArr : TSDLFPointDynArray;
begin
  if not RndRectOutline(PArr, X, Y, W, H, RX, RY) then Exit(False);

  Result := RndRectFanFilled(PArr, X + W * 0.5, Y + H * 0.5);
end;

function cCHXSDL3Renderer.RndRectFanFilled(const PArr : TSDLFPointDynArray;
  const CX, CY : CFloat) : Boolean;
var
  Tmp : TSDLFPointDynArray;
  Indices : array of Cardinal;
  FColor : TSDL_FColor;
  i, j : CInt;
begin
  if Length(PArr) < 3 then Exit(False);

  Tmp := Copy(PArr, 0, Length(PArr));
  SetLength(Indices, Length(Tmp) * 3);

  // Adding the center for the triangle fan.
  SetLength(Tmp, Length(Tmp) + 1);
  Tmp[High(Tmp)] := SDLFPoint(CX, CY);

  for i := 0 to (High(Tmp) - 2) do
  begin
    j := i * 3;
    Indices[j] := Cardinal(High(Tmp));
    Indices[j + 1] := Cardinal(i);
    Indices[j + 2] := Cardinal(i + 1);
  end;
  j := (High(Tmp) - 1) * 3;
  Indices[j] := Cardinal(High(Tmp));
  Indices[j + 1] := Cardinal(High(Tmp) - 1);
  Indices[j + 2] := Cardinal(Low(Tmp));

  Result := GetDrawColor(FColor)
    and SDL_RenderGeometryRaw(SDLRenderer, nil,
      @Tmp[0], SizeOf(TSDL_FPoint), // Points
      @FColor, 0, // Colors
      nil, 0, // UV
      CInt(Length(Tmp)), @Indices[0], CInt(Length(Indices)),
      SizeOf(Cardinal)); // Indices
end;

{
  RndRectC[x]
}

function cCHXSDL3Renderer.RndRectCFilled(const aRect : TSDL_FRect;
  const R : CFloat) : Boolean;
begin
  Result := RndRectCFilled(aRect.X, aRect.Y, aRect.W, aRect.H, R);
end;

function cCHXSDL3Renderer.RndRectCFilled(X, Y, W, H, R : CFloat) : Boolean;
begin
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then
    Exit(RectFilled(X, Y, W, H));

  Result := RndRectFilledGeometry(X, Y, W, H, Abs(R), Abs(R));
end;

{
  RndRectE[x]
}

function cCHXSDL3Renderer.RndRectEFilled(const aRect : TSDL_FRect;
  const RX, RY : CFloat) : Boolean;
begin
  Result := RndRectEFilled(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY);
end;

function cCHXSDL3Renderer.RndRectEFilled(X, Y, W, H, RX, RY : CFloat)
  : Boolean;
begin
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then
    Exit(RectFilled(X, Y, W, H));

  Result := RndRectFilledGeometry(X, Y, W, H, Abs(RX), Abs(RY));
end;

{
  RndRectC[x] Border and FillOnly
}

function cCHXSDL3Renderer.RndRectCBorder(const aRect : TSDL_FRect;
  const R : CFloat) : Boolean;
begin
  Result := RndRectCBorder(aRect.X, aRect.Y, aRect.W, aRect.H, R);
end;

function cCHXSDL3Renderer.RndRectCBorder(X, Y, W, H, R : CFloat) : Boolean;
var
  PArr : TSDLFPointDynArray;
begin
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then
    Exit(RectBorder(X, Y, W, H));

  Result := RndRectOutline(PArr, X, Y, W, H, Abs(R), Abs(R))
    and PolygonBorder(PArr);
end;

function cCHXSDL3Renderer.RndRectCFillOnly(const aRect : TSDL_FRect;
  const R : CFloat) : Boolean;
begin
  Result := RndRectCFillOnly(aRect.X, aRect.Y, aRect.W, aRect.H, R);
end;

function cCHXSDL3Renderer.RndRectCFillOnly(X, Y, W, H, R : CFloat) : Boolean;
begin
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then
    Exit(RectFillOnly(X, Y, W, H));

  Result := RndRectFilledGeometry(X + 0.5, Y + 0.5, W - 1, H - 1,
    Max(Abs(R) - 0.5, 0), Max(Abs(R) - 0.5, 0));
end;

function cCHXSDL3Renderer.RndRectC(const aRect : TSDL_FRect; const R : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := RndRectC(aRect.X, aRect.Y, aRect.W, aRect.H, R, BorderC, FillC);
end;

function cCHXSDL3Renderer.RndRectC(X, Y, W, H, R : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := RndRectCFilled(X, Y, W, H, R) and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := RndRectCFillOnly(X, Y, W, H, R) and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and RndRectCBorder(X, Y, W, H, R) and Result;

  Result := PopDrawColor and Result;
end;

{
  RndRectE[x] Border and FillOnly
}

function cCHXSDL3Renderer.RndRectEBorder(const aRect : TSDL_FRect;
  const RX, RY : CFloat) : Boolean;
begin
  Result := RndRectEBorder(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY);
end;

function cCHXSDL3Renderer.RndRectEBorder(X, Y, W, H, RX, RY : CFloat)
  : Boolean;
var
  PArr : TSDLFPointDynArray;
begin
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then
    Exit(RectBorder(X, Y, W, H));

  Result := RndRectOutline(PArr, X, Y, W, H, Abs(RX), Abs(RY))
    and PolygonBorder(PArr);
end;

function cCHXSDL3Renderer.RndRectEFillOnly(const aRect : TSDL_FRect;
  const RX, RY : CFloat) : Boolean;
begin
  Result := RndRectEFillOnly(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY);
end;

function cCHXSDL3Renderer.RndRectEFillOnly(X, Y, W, H, RX, RY : CFloat)
  : Boolean;
begin
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then
    Exit(RectFillOnly(X, Y, W, H));

  Result := RndRectFilledGeometry(X + 0.5, Y + 0.5, W - 1, H - 1,
    Max(Abs(RX) - 0.5, 0), Max(Abs(RY) - 0.5, 0));
end;

function cCHXSDL3Renderer.RndRectE(const aRect : TSDL_FRect;
  const RX, RY : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := RndRectE(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY,
    BorderC, FillC);
end;

function cCHXSDL3Renderer.RndRectE(X, Y, W, H, RX, RY : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := RndRectEFilled(X, Y, W, H, RX, RY) and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := RndRectEFillOnly(X, Y, W, H, RX, RY) and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and RndRectEBorder(X, Y, W, H, RX, RY) and Result;

  Result := PopDrawColor and Result;
end;

{
  FPRndRectC[x]
}

function cCHXSDL3Renderer.FPRndRectC(const aRect : TSDL_FRect; const R : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := FPRndRectC(aRect.X, aRect.Y, aRect.W, aRect.H, R, BorderC, FillC);
end;

function cCHXSDL3Renderer.FPRndRectC(const X, Y, W, H, R : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := FPRndRectCFilled(X, Y, W, H, R)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := FPRndRectCFillOnly(X, Y, W, H, R)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and FPRndRectCBorder(X, Y, W, H, R)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.FPRndRectCBorder(const aRect : TSDL_FRect;
  const R : CFloat) : Boolean;
begin
  Result := FPRndRectCBorder(aRect.X, aRect.Y, aRect.W, aRect.H, R);
end;

function cCHXSDL3Renderer.FPRndRectCBorder(X, Y, W, H, R : CFloat) : Boolean;
var
  PArr : TSDLFPointDynArray;
  i : CInt;
begin
  X := RoundFloat(X); Y := RoundFloat(Y);
  W := RoundFloat(W); H := RoundFloat(H);
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then Exit(FPRectBorder(X, Y, W, H));

  if not RndRectOutline(PArr, X, Y, W - 1, H - 1,
    Abs(RoundFloat(R)), Abs(RoundFloat(R))) then Exit(False);

  for i := 0 to High(PArr) do
    PArr[i] := SDLFPoint(RoundFloat(PArr[i].X), RoundFloat(PArr[i].Y));

  Result := FPPolygonBorder(PArr);
end;

function cCHXSDL3Renderer.FPRndRectCFilled(const aRect : TSDL_FRect;
  const R : CFloat) : Boolean;
begin
  Result := FPRndRectCFilled(aRect.X, aRect.Y, aRect.W, aRect.H, R);
end;

function cCHXSDL3Renderer.FPRndRectCFilled(X, Y, W, H, R : CFloat) : Boolean;
var
  PArr : TSDLFPointDynArray;
  i : CInt;
begin
  X := RoundFloat(X); Y := RoundFloat(Y);
  W := RoundFloat(W); H := RoundFloat(H);
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then Exit(FPRectFilled(X, Y, W, H));

  if not RndRectOutline(PArr, X, Y, W - 1, H - 1,
    Abs(RoundFloat(R)), Abs(RoundFloat(R))) then Exit(False);

  for i := 0 to High(PArr) do
    PArr[i] := SDLFPoint(RoundFloat(PArr[i].X), RoundFloat(PArr[i].Y));

  Result := RndRectFanFilled(PArr, X + (W - 1) * 0.5, Y + (H - 1) * 0.5);
end;

function cCHXSDL3Renderer.FPRndRectCFillOnly(const aRect : TSDL_FRect;
  const R : CFloat) : Boolean;
begin
  Result := FPRndRectCFillOnly(aRect.X, aRect.Y, aRect.W, aRect.H, R);
end;

function cCHXSDL3Renderer.FPRndRectCFillOnly(X, Y, W, H, R : CFloat) : Boolean;
var
  PArr : TSDLFPointDynArray;
  i : CInt;
begin
  X := RoundFloat(X); Y := RoundFloat(Y);
  W := RoundFloat(W); H := RoundFloat(H);
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then Exit(FPRectFillOnly(X, Y, W, H));

  if not RndRectOutline(PArr, X, Y, W - 1, H - 1,
    Abs(RoundFloat(R)), Abs(RoundFloat(R))) then Exit(False);

  for i := 0 to High(PArr) do
    PArr[i] := SDLFPoint(RoundFloat(PArr[i].X), RoundFloat(PArr[i].Y));

  Result := FPPolygonFillOnly(PArr);
end;

{
  FPRndRectE[x]
}

function cCHXSDL3Renderer.FPRndRectE(const aRect : TSDL_FRect;
  const Rx, RY : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := FPRndRectE(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY,
    BorderC, FillC);
end;

function cCHXSDL3Renderer.FPRndRectE(const X, Y, W, H, RX, RY : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := FPRndRectEFilled(X, Y, W, H, RX, RY)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := FPRndRectEFillOnly(X, Y, W, H, RX, RY)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and FPRndRectEBorder(X, Y, W, H, RX, RY)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.FPRndRectEBorder(const aRect : TSDL_FRect;
  const RX, RY : CFloat) : Boolean;
begin
  Result := FPRndRectEBorder(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY);
end;

function cCHXSDL3Renderer.FPRndRectEBorder(X, Y, W, H, RX, RY : CFloat)
  : Boolean;
var
  PArr : TSDLFPointDynArray;
  i : CInt;
begin
  X := RoundFloat(X); Y := RoundFloat(Y);
  W := RoundFloat(W); H := RoundFloat(H);
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then Exit(FPRectBorder(X, Y, W, H));

  if not RndRectOutline(PArr, X, Y, W - 1, H - 1,
    Abs(RoundFloat(RX)), Abs(RoundFloat(RY))) then Exit(False);

  for i := 0 to High(PArr) do
    PArr[i] := SDLFPoint(RoundFloat(PArr[i].X), RoundFloat(PArr[i].Y));

  Result := FPPolygonBorder(PArr);
end;

function cCHXSDL3Renderer.FPRndRectEFilled(const aRect : TSDL_FRect;
  const RX, RY : CFloat) : Boolean;
begin
  Result := FPRndRectEFilled(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY);
end;

function cCHXSDL3Renderer.FPRndRectEFilled(X, Y, W, H, RX, RY : CFloat)
  : Boolean;
var
  PArr : TSDLFPointDynArray;
  i : CInt;
begin
  X := RoundFloat(X); Y := RoundFloat(Y);
  W := RoundFloat(W); H := RoundFloat(H);
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then Exit(FPRectFilled(X, Y, W, H));

  if not RndRectOutline(PArr, X, Y, W - 1, H - 1,
    Abs(RoundFloat(RX)), Abs(RoundFloat(RY))) then Exit(False);

  for i := 0 to High(PArr) do
    PArr[i] := SDLFPoint(RoundFloat(PArr[i].X), RoundFloat(PArr[i].Y));

  Result := RndRectFanFilled(PArr, X + (W - 1) * 0.5, Y + (H - 1) * 0.5);
end;

function cCHXSDL3Renderer.FPRndRectEFillOnly(const aRect : TSDL_FRect;
  const RX, RY : CFloat) : Boolean;
begin
  Result := FPRndRectEFillOnly(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY);
end;

function cCHXSDL3Renderer.FPRndRectEFillOnly(X, Y, W, H, RX, RY : CFloat)
  : Boolean;
var
  PArr : TSDLFPointDynArray;
  i : CInt;
begin
  X := RoundFloat(X); Y := RoundFloat(Y);
  W := RoundFloat(W); H := RoundFloat(H);
  if W < 0 then
    begin X += W; W := -W + 1; end;
  if H < 0 then
    begin Y += H; H := -H + 1; end;

  if (W < 2) or (H < 2) then Exit(FPRectFillOnly(X, Y, W, H));

  if not RndRectOutline(PArr, X, Y, W - 1, H - 1,
    Abs(RoundFloat(RX)), Abs(RoundFloat(RY))) then Exit(False);

  for i := 0 to High(PArr) do
    PArr[i] := SDLFPoint(RoundFloat(PArr[i].X), RoundFloat(PArr[i].Y));

  Result := FPPolygonFillOnly(PArr);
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
