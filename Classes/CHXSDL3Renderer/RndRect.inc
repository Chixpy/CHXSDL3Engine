{ Rounded Axix Aligned Rectangle methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  SPRndRectC[x]
}

function cCHXSDL3Renderer.SPRndRectC(const aRect : TSDL_FRect; const R : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := SPRndRectC(aRect.X, aRect.Y, aRect.W, aRect.H, R, BorderC, FillC);
end;

function cCHXSDL3Renderer.SPRndRectC(const X, Y, W, H, R : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := SPRndRectCFilled(X, Y, W, H, R)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := SPRndRectCFillOnly(X, Y, W, H, R)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and SPRndRectCBorder(X, Y, W, H, R)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.SPRndRectCBorder(const aRect : TSDL_FRect;
  const R : CFloat) : Boolean;
begin
  Result := SPRndRectCBorder(aRect.X, aRect.Y, aRect.W, aRect.H, R);
end;

function cCHXSDL3Renderer.SPRndRectCBorder(X, Y, W, H, R : CFloat) : Boolean;
// Jesko's method for corners + adaptation to Logical Presentation
var
  t1, t2, CurrX, CurrY : CFloat; // Circle algorithm vars
  CX, CY : CFloat; // Center of the rectangle
  W2, H2 : CFloat; // Half sides
  OffSetX, OffSetY : CFloat; // Offset of the center of the arcs
  MinX, MinY, MaxX, MaxY : CFloat;
begin
  // Normalizing rectangle coordinates
  if W < 0 then
    begin X += W - 1; W := -W + 2; end;
  if H < 0 then
    begin Y += H - 1; H := -H + 2; end;

  // Rectangle size check
  if (W < 2) or (H < 2) then
    Exit(SPRectFilled(X, Y, W, H));

  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + W < MinX) or (X > MaxX)
      or (Y + H < MinY) or (Y > MaxY)) then
    Exit(True); // Completely outside the visible area.

  // Radius check.
  CurrX := Abs(R);
  if CurrX < 1 then Exit(SPRectBorder(X, Y, W, H));

  // Checking if radius is too big and setting integer R.
  if Min(Min(CurrX, (H - 1) * 0.5), (W - 1) * 0.5)
    > MaxRasterIterations then
  begin
    SDL_SetError('%s(%s) %s: Radius is too big for rasterization',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;
  CurrX := Floor(Min(Min(CurrX, (H - 1) * 0.5), (W - 1) * 0.5));

  W2 := (W - 1) * 0.5; H2 := (H - 1) * 0.5;
  CX := X + W2; CY := Y + H2;
  OffSetX := W2 - CurrX; OffSetY := H2 - CurrX;

  // Rect sides
  Result := SPPointMirrorHFilled(OffSetX, Y, CX)
    and SPPointMirrorHFilled(OffSetX, Y + H - 1, CX)
    and SPPointMirrorVFilled(X, OffSetY, CY)
    and SPPointMirrorVFilled(X + W - 1, OffSetY, CY);

  // Little devil trick for negative radius
  if R < 0 then
    begin OffSetX := -W2 - 1; OffSetY := -H2 - 1; end;

  // Initial Jesko setup.
  CurrY := 1; t1 := 1 + (CurrX / 16); t2 := t1 - CurrX;

  while True do // CurrX > CurrY do
  begin
    if t2 >= 0 then
      begin t1 := t2; CurrX -= 1; end;

    // This way we don't repeat previous code
    if CurrX <= CurrY then Break;

    Result := SPPointMirrorHV(OffSetX + CurrX, OffSetY + CurrY, CX, CY)
          and SPPointMirrorHV(OffSetX + CurrY, OffSetY + CurrX, CX, CY)
          and Result;

    CurrY += 1; t1 += CurrY; t2 := t1 - CurrX;
  end;

  // Drawing 45°, etc. only once
  if SameValue(CurrX, CurrY) then
    Result := SPPointMirrorHV(OffSetX + CurrX, OffSetY + CurrY, CX, CY)
      and Result;
end;

function cCHXSDL3Renderer.SPRndRectCFilled(const aRect : TSDL_FRect;
  const R : CFloat) : Boolean;
begin
  Result := SPRndRectCFilled(aRect.X, aRect.Y, aRect.W, aRect.H, R);
end;

function cCHXSDL3Renderer.SPRndRectCFilled(X, Y, W, H, R : CFloat) : Boolean;
// Jesko's method for corners + adaptation to Logical Presentation
var
  t1, t2, CurrX, CurrY : CFloat; // Circle algorithm vars
  CX, CY : CFloat; // Center of the rectangle
  W2, H2 : CFloat; // Half sides
  OffSetX, OffSetY : CFloat; // Offset of the center of the arcs
  MinX, MinY, MaxX, MaxY : CFloat;
begin
  // Normalizing rectangle coordinates
  if W < 0 then
    begin X += W - 1; W := -W + 2; end;
  if H < 0 then
    begin Y += H - 1; H := -H + 2; end;

  // Rectangle size check
  if (W < 2) or (H < 2) then
    Exit(SPRectFilled(X, Y, W, H));

  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + W < MinX) or (X > MaxX)
      or (Y + H < MinY) or (Y > MaxY)) then
    Exit(True); // Completely outside the visible area.

  // Radius check.
  CurrX := Abs(R);
  if CurrX < 1 then Exit(SPRectFilled(X, Y, W, H));

  // Checking if radius is too big and setting integer R.
  if Min(Min(CurrX, (H - 1) * 0.5), (W - 1) * 0.5)
    > MaxRasterIterations then
  begin
    SDL_SetError('%s(%s) %s: Radius is too big for rasterization',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;
  CurrX := Floor(Min(Min(CurrX, (H - 1) * 0.5), (W - 1) * 0.5));

  W2 := (W - 1) * 0.5; H2 := (H - 1) * 0.5;
  CX := X + W2; CY := Y + H2;

  // I tried to combine them, but implies drawing at different moment.
  if R > 0 then // Filled Positive Radius
  begin
    // Rect sides
    Result := SPRectFilled(X, Y + CurrX, W, H - CurrX - CurrX);

    OffSetX := W2 - CurrX; OffSetY := H2 - CurrX;

    // Initial Jesko setup.
    CurrY := 1; t1 := 1 + (CurrX / 16); t2 := t1 - CurrX;
    while True do
    begin
      if t2 >= 0 then
      begin
        Result := SPPointMirrorHVFilled(OffSetX + CurrY - 1, OffSetY + CurrX,
            True, False, CX, CY)
          and Result;
        t1 := t2; CurrX -= 1;
      end;

      if CurrX <= CurrY then Break;

      Result := SPPointMirrorHVFilled(OffSetX + CurrX, OffSetY + CurrY,
          True, False, CX, CY)
        and Result;

      CurrY += 1; t1 += CurrY; t2 := t1 - CurrX;
    end;

    // Drawing 45°, etc. only once
    if SameValue(CurrX, CurrY) then
      Result := SPPointMirrorHVFilled(OffSetX + CurrX, OffSetY + CurrY,
        True, False, CX, CY)
        and Result;
  end
  else // Filled Negative Radius
  begin
    // Rect sides
    Result := SPRectFilled(X, Y + CurrX - 1, W, H - CurrX - CurrX + 2);

    OffSetX := -W2 - 1; OffSetY := -H2 - 1;

    // Initial Jesko setup.
    CurrY := 1; t1 := 1 + (CurrX / 16); t2 := t1 - CurrX;
    while CurrX > CurrY do
    begin
      if t2 >= 0 then
      begin
        t1 := t2; CurrX -= 1;
        Result := SPPointMirrorHVFilled(OffSetX + CurrY, OffSetY + CurrX,
            True, False, CX, CY)
          and Result;
      end;

      if CurrX <= CurrY then Break;

      Result := SPPointMirrorHVFilled(OffSetX + CurrX, OffSetY + CurrY,
          True, False, CX, CY)
        and Result;

      CurrY += 1; t1 += CurrY; t2 := t1 - CurrX;
    end;
  end;
end;

function cCHXSDL3Renderer.SPRndRectCFillOnly(const aRect : TSDL_FRect;
  const R : CFloat) : Boolean;
begin
  Result := SPRndRectCFillOnly(aRect.X, aRect.Y, aRect.W, aRect.H, R);
end;

function cCHXSDL3Renderer.SPRndRectCFillOnly(X, Y, W, H, R : CFloat) : Boolean;
// Jesko's method for corners + adaptation to Logical Presentation
var
  t1, t2, CurrX, CurrY : CFloat; // Circle algorithm vars
  CX, CY : CFloat; // Center of the rectangle
  W2, H2 : CFloat; // Half sides
  OffSetX, OffSetY : CFloat; // Offset of the center of the arcs
  MinX, MinY, MaxX, MaxY : CFloat;
begin
  // Normalizing rectangle coordinates
  if W < 0 then
    begin X += W - 1; W := -W + 2; end;
  if H < 0 then
    begin Y += H - 1; H := -H + 2; end;

  // Rectangle size check
  if (W < 3) or (H < 3) then
    Exit(SPRectFillOnly(X, Y, W, H));

  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + W < MinX) or (X > MaxX)
      or (Y + H < MinY) or (Y > MaxY)) then
    Exit(True); // Completely outside the visible area.

  // Radius check.
  CurrX := Abs(R);
  if CurrX < 1 then Exit(SPRectFillOnly(X, Y, W, H));

  // Checking if radius is too big and setting integer R.
  if Min(Min(CurrX, (H - 1) * 0.5), (W - 1) * 0.5)
    > MaxRasterIterations then
  begin
    SDL_SetError('%s(%s) %s: Radius is too big for rasterization',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;
  CurrX := Floor(Min(Min(CurrX, (H - 1) * 0.5), (W - 1) * 0.5));

  W2 := (W - 1) * 0.5; H2 := (H - 1) * 0.5;
  CX := X + W2; CY := Y + H2;

  // I tried to combine them, but implies drawing at different moment.
  if R > 0 then // Fill Only Positive Radius
  begin
    // Rect sides
    Result := SPRectFilled(X + 1, Y + CurrX, W - 2, H - CurrX - CurrX);

    OffSetX := W2 - CurrX; OffSetY := H2 - CurrX;

    // Initial Jesko setup.
    CurrY := 1; t1 := 1 + (CurrX / 16); t2 := t1 - CurrX;
    while CurrX > CurrY do
    begin
      if t2 >= 0 then
      begin
        t1 := t2; CurrX -= 1;
        Result := SPPointMirrorHVFilled(OffSetX + CurrY - 1, OffSetY + CurrX,
            True, False, CX, CY)
          and Result;
      end;

      if CurrX <= CurrY then Break;

      Result := SPPointMirrorHVFilled(OffSetX + CurrX - 1, OffSetY + CurrY,
          True, False, CX, CY)
        and Result;

      CurrY += 1; t1 += CurrY; t2 := t1 - CurrX;
    end;
  end
  else // Fill Only Negative Radius
  begin
    // Rect sides
    Result := SPRectFilled(X + 1, Y + CurrX, W - 2, H - CurrX - CurrX);

    OffSetX := -W2 - 1; OffSetY := -H2 - 1;

    // Initial Jesko setup.
    CurrY := 1; t1 := 1 + (CurrX / 16); t2 := t1 - CurrX;

    // Skip 1st step, its border
    if t2 >= 0 then
      begin t1 := t2; CurrX -= 1; end;
    CurrY += 1; t1 += CurrY; t2 := t1 - CurrX;

    while CurrX > CurrY do
    begin
      if t2 >= 0 then
      begin
        Result := SPPointMirrorHVFilled(OffSetX + CurrY, OffSetY + CurrX,
            True, False, CX, CY)
          and Result;
        t1 := t2; CurrX -= 1;
      end;

      //if CurrX <= CurrY then Break;

      Result := SPPointMirrorHVFilled(OffSetX + CurrX + 1, OffSetY + CurrY,
          True, False, CX, CY)
        and Result;

      CurrY += 1; t1 += CurrY; t2 := t1 - CurrX;
    end;

    // Drawing 45°, etc. only once
    if SameValue(CurrX, CurrY) then
      Result := SPPointMirrorHVFilled(OffSetX + CurrX, OffSetY + CurrY,
          True, False, CX, CY)
        and Result;
  end;
end;

{
  SPRndRectE[x]
}

function cCHXSDL3Renderer.SPRndRectE(const aRect : TSDL_FRect;
  const Rx, RY : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := SPRndRectE(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY,
    BorderC, FillC);
end;

function cCHXSDL3Renderer.SPRndRectE(const X, Y, W, H, RX, RY : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := SPRndRectEFilled(X, Y, W, H, RX, RY)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := SPRndRectEFillOnly(X, Y, W, H, RX, RY)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and SPRndRectEBorder(X, Y, W, H, RX, RY)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.SPRndRectEBorder(const aRect : TSDL_FRect;
  const RX, RY : CFloat) : Boolean;
begin
  Result := SPRndRectEBorder(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY);
end;

function cCHXSDL3Renderer.SPRndRectEBorder(X, Y, W, H, RX, RY : CFloat)
  : Boolean;
{ Modification of my modificaction of my modification of Alois Zingl's
  implementation (https://zingl.github.io) of Bresenham's algorithm:
}
var
  // Keep as Integer because Cfloat range with unit precision is 24bits
  //   instead 31bits of (Long) Integer.
  CurrX, CurrY, dX, dY, err, e2, RX2, RY2: Integer; // Algorithm variables
  CY, CX: CFloat; // Center of the Rect
  RectX, RectY: CFloat; // Half of Rects borders
  MinX, MinY, MaxX, MaxY: CFloat;
begin
  // Normalizing rectangle coordinates
  if W < 0 then
    begin X += W - 1; W := -W + 2; end;
  if H < 0 then
    begin Y += H - 1; H := -H + 2; end;

  // Rectangle size check
  if (W < 2) or (H < 2) then
    Exit(SPRectFilled(X, Y, W, H));

  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + W < MinX) or (X > MaxX)
      or (Y + H < MinY) or (Y > MaxY)) then
    Exit(True); // Completely outside the visible area.

  RectX := Abs(RX); RectY := Abs(RY); // Temp usage for absolute radii
  // Not rounded corners
  if (RectX < 1) or (RectY < 1) then
    Exit(SPRectBorder(X, Y, W, H));

  // Checking maximum posible radii
  RX := Min(RectX, W * 0.5);
  RY := Min(RectY, H * 0.5);

  if (RX > MaxRasterIterations) or (RY > MaxRasterIterations) then
  begin
    SDL_SetError('%s(%s) %s: Radius is too big for rasterization',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  // Integer radii for Logical Presentation
  RX2 := Floor(RX); RY2 := Floor(RY);

  // Precalculating coordinates
  W := 0.5 * (W - 1); H := 0.5 * (H - 1); // Half rect lenghts
  CX := X + W; CY := Y + H; // Center of the rect
  RectX := W - RX2; RectY := H - RY2; // Center ellipse offset

  try // Catch overflow exceptions
    RY2 := RY2 * RY2;

    // Initialization
    CurrX := -RX2; CurrY := 0;
    dX := (1 + CurrX * 2) * RY2; dY := RX2 * RX2; err := dX + dY;
    RX2 := dY * 2; RY2 := RY2 * 2;

    // 1st Iteration: Left and right rectangle borders
    if IsZero(RectY) then
      Result := SPPointMirrorH(W, CY, CX)
    else
      Result := SPRectFilled(CX - W, CY - RectY, 1, 2 * RectY + 1)
          and SPRectFilled(CX + W, CY - RectY, 1, 2 * RectY + 1);

    // Main Loop
    while CurrX < 0 do
    begin
      e2 := err * 2;
      if e2 >= dX then
      begin
        CurrX += 1; dX += RY2; err += dX;
      end;
      if e2 <= dY then
      begin
        CurrY += 1; dY += RX2; err += dY;
      end;

      if CurrX >= 0 then Break;

      Result := SPPointMirrorHV(CurrX - RectX, CurrY + RectY, CX, CY)
        and Result;
    end;

    // Finish vertical ellipse
    if CurrY < (RY - 1) then
      Result := SPLineMirrorHV(CurrX - RectX, CurrY + RectY,
        CurrX - RectX, H - 1, CX, CY) and Result;

    // Top and bottom rectangle borders
    Result := SPRectFilled(CX - RectX, CY - H, 2 * RectX + 1, 1)
      and SPRectFilled(CX - RectX, CY + H, 2 * RectX + 1, 1)
      and Result;

  except
    on e: Exception do
    begin
      SDL_SetError('%s(%s) %s: %s',
        [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%},
        PAnsiChar(e.ToString)]);
      Exit(False);
    end;
  end;
end;

function cCHXSDL3Renderer.SPRndRectEFilled(const aRect : TSDL_FRect;
  const RX, RY : CFloat) : Boolean;
begin
  Result := SPRndRectEFilled(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY);
end;

function cCHXSDL3Renderer.SPRndRectEFilled(X, Y, W, H, RX, RY : CFloat)
  : Boolean;
{ Modification of my modificaction of my modification of Alois Zingl's
  implementation (https://zingl.github.io) of Bresenham's algorithm:
}
var
  // Keep as Integer because Cfloat range with unit precision is 24bits
  //   instead 31bits of (Long) Integer.
  CurrX, CurrY, dX, dY, err, e2, RX2, RY2: Integer; // Algorithm variables
  CY, CX: CFloat; // Center of the Rect
  RectX, RectY: CFloat; // Half of Rects borders
  MinX, MinY, MaxX, MaxY: CFloat;
begin
  // Normalizing rectangle coordinates
  if W < 0 then
    begin X += W - 1; W := -W + 2; end;
  if H < 0 then
    begin Y += H - 1; H := -H + 2; end;

  // Rectangle size check
  if (W < 2) or (H < 2) then
    Exit(SPRectFilled(X, Y, W, H));

  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + W < MinX) or (X > MaxX)
      or (Y + H < MinY) or (Y > MaxY)) then
    Exit(True); // Completely outside the visible area.

  // Not rounded corners
  RectX := Abs(RX); RectY := Abs(RY); // Temp usage for absolute radii
  if (RectX < 1) or (RectY < 1) then
    Exit(SPRectFilled(X, Y, W, H));

  // Checking maximum posible radii
  RX := Min(RectX, W * 0.5);
  RY := Min(RectY, H * 0.5);

  if (RX > MaxRasterIterations) or (RY > MaxRasterIterations) then
  begin
    SDL_SetError('%s(%s) %s: Radius is too big for rasterization',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  // Integer radii for Logical Presentation
  RX2 := Floor(RX); RY2 := Floor(RY);

  // Precalculating coordinates
  W := 0.5 * (W - 1); H := 0.5 * (H - 1); // Half rect lenghts
  CX := X + W; CY := Y + H; // Center of the rect
  RectX := W - RX2; RectY := H - RY2; // Center ellipse offset

  try // Catch overflow exceptions
    RY2 := RY2 * RY2;

    // Initialization
    CurrX := -RX2; CurrY := 0;
    dX := (1 + CurrX * 2) * RY2; dY := RX2 * RX2; err := dX + dY;
    RX2 := dY * 2; RY2 := RY2 * 2;

    // 1st Iteration: Central rectangle
    if IsZero(RectY) then
      Result := SPPointMirrorHFilled(W, CY, CX)
    else
      Result := SPRectFilled(CX - W, CY - RectY, 2 * W + 1, 2 * RectY + 1);

    // Main Loop
    while CurrX < 0 do
    begin
      e2 := err * 2;
      if e2 >= dX then
      begin
        CurrX += 1; dX += RY2; err += dX;
      end;
      if e2 <= dY then
      begin
        CurrY += 1; dY += RX2; err += dY;
        Result := SPPointMirrorHVFilled(CurrX - RectX, CurrY + RectY,
          True, False, CX, CY)
          and Result;
      end;
    end;

    // Top and bottom on very thin
    if CurrY < (RY - 1) then
      Result := SPRectFilled(CX + CurrX - RectX, CY - H,
          (-CurrX + RectX) * 2 + 1, Floor(RY - CurrY))
        and SPRectFilled(CX + CurrX - RectX, CY + RectY + CurrY + 1,
          (-CurrX + RectX) * 2 + 1, Floor(RY - CurrY))
        and Result;

  except
    on e: Exception do
    begin
      SDL_SetError('%s(%s) %s: %s',
        [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%},
        PAnsiChar(e.ToString)]);
      Exit(False);
    end;
  end;
end;

function cCHXSDL3Renderer.SPRndRectEFillOnly(const aRect : TSDL_FRect;
  const RX, RY : CFloat) : Boolean;
begin
  Result := SPRndRectEFillOnly(aRect.X, aRect.Y, aRect.W, aRect.H, RX, RY);
end;

function cCHXSDL3Renderer.SPRndRectEFillOnly(X, Y, W, H, RX, RY : CFloat)
  : Boolean;
{ Modification of my modificaction of my modification of Alois Zingl's
  implementation (https://zingl.github.io) of Bresenham's algorithm:
}
var
  // Keep as Integer because Cfloat range with unit precision is 24bits
  //   instead 31bits of (Long) Integer.
  CurrX, CurrY, dX, dY, err, e2, RX2, RY2: Integer; // Algorithm variables
  CY, CX: CFloat; // Center of the Rect
  RectX, RectY: CFloat; // Half of Rects borders
  MinX, MinY, MaxX, MaxY: CFloat;
begin
  // Normalizing rectangle coordinates
  if W < 0 then
    begin X += W - 1; W := -W + 2; end;
  if H < 0 then
    begin Y += H - 1; H := -H + 2; end;

  // Rectangle size check
  if (W < 2) or (H < 2) then
    Exit(SPRectFilled(X, Y, W, H));

  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + W < MinX) or (X > MaxX)
      or (Y + H < MinY) or (Y > MaxY)) then
    Exit(True); // Completely outside the visible area.

  // Not rounded corners
  RectX := Abs(RX); RectY := Abs(RY); // Temp usage for absolute radii
  if (RectX < 1) or (RectY < 1) then
    Exit(SPRectFilled(X, Y, W, H));

  // Checking maximum posible radii
  RX := Min(RectX, W * 0.5);
  RY := Min(RectY, H * 0.5);

  if (RX > MaxRasterIterations) or (RY > MaxRasterIterations) then
  begin
    SDL_SetError('%s(%s) %s: Radius is too big for rasterization',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  // Integer radii for Logical Presentation
  RX2 := Floor(RX); RY2 := Floor(RY);

  // Precalculating coordinates
  W := 0.5 * (W - 1); H := 0.5 * (H - 1); // Half rect lenghts
  CX := X + W; CY := Y + H; // Center of the rect
  RectX := W - RX2; RectY := H - RY2; // Center ellipse offset

  try // Catch overflow exceptions
    RY2 := RY2 * RY2;

    // Initialization
    CurrX := -RX2; CurrY := 0;
    dX := (1 + CurrX * 2) * RY2; dY := RX2 * RX2; err := dX + dY;
    RX2 := dY * 2; RY2 := RY2 * 2;

    // Central rectangle
    Result := SPRectFilled(CX - W + 1, CY - RectY,
        2 * W - 1, 2 * RectY + 1);

    // Skip 1st iteration
    e2 := err * 2;
    if e2 >= dX then
    begin
      CurrX += 1; dX += RY2; err += dX;
    end;
    if e2 <= dY then
    begin
      CurrY += 1; dY += RX2; err += dY;
    end;

    // Main Loop
    while CurrX < 0 do
    begin
      e2 := err * 2;
      if e2 <= dY then
      begin
        Result := SPPointMirrorHVFilled(CurrX - RectX + 1, CurrY + RectY,
          True, False, CX, CY)
          and Result;
        CurrY += 1; dY += RX2; err += dY;
      end;
      if e2 >= dX then
      begin
        CurrX += 1; dX += RY2; err += dX;
      end;
    end;

  except
    on e: Exception do
    begin
      SDL_SetError('%s(%s) %s: %s',
        [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%},
        PAnsiChar(e.ToString)]);
      Exit(False);
    end;
  end;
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
