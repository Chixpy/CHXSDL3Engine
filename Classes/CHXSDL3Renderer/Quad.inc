{%MainUnit ../ucCHXSDL3Renderer.pas}
{ Quadrilateral methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Quad auxiliar methods
}

function cCHXSDL3Renderer.QuadFillTriangles(
  const PArr : array of TSDL_FPoint; const idxFirst : CInt;
  out Tri1, Tri2 : TCHXTrianglePoints;
  out Kind : TCHXQuadFillKind) : CInt;

  function Cross3(const A, B, C : TSDL_FPoint) : CFloat; inline;
  begin
    Result := (B.X - A.X) * (C.Y - B.Y) - (B.Y - A.Y) * (C.X - B.X);
  end;

  function SegmentsCross(const A, B, C, D : TSDL_FPoint;
    out X : TSDL_FPoint) : Boolean;
  var
    Rx, Ry, Sx, Sy, Qx, Qy, Den, T, U : CFloat;
  begin
    Result := False;
    Rx := B.X - A.X;
    Ry := B.Y - A.Y;
    Sx := D.X - C.X;
    Sy := D.Y - C.Y;
    Den := Rx * Sy - Ry * Sx;
    if SameValue(Den, 0) then Exit; // Parallel or collinear.
    Qx := C.X - A.X;
    Qy := C.Y - A.Y;
    T := (Qx * Sy - Qy * Sx) / Den;
    U := (Qx * Ry - Qy * Rx) / Den;
    if (T < 0) or (T > 1) or (U < 0) or (U > 1) then Exit;
    X.X := A.X + T * Rx;
    X.Y := A.Y + T * Ry;
    Result := True;
  end;

var
  V : array[0..3] of TSDL_FPoint;
  Z : array[0..3] of CFloat;
  X : TSDL_FPoint;
  Area2 : CFloat;
  i, aIndex, PosCount, NegCount, PosIdx, NegIdx, OddIdx : CInt;
begin
  Result := 0;
  Kind := qfkDegenerate;
  FillChar(Tri1, SizeOf(Tri1), 0);
  FillChar(Tri2, SizeOf(Tri2), 0);

  for i := 0 to 3 do
    V[i] := PArr[idxFirst + i];

  // Opposite edges crossing: bow-tie shaped quad. Checked before the
  // signed area because the two lobes of a symmetric bow-tie cancel out.
  if SegmentsCross(V[0], V[1], V[2], V[3], X) then
  begin
    Kind := qfkCrossed;
    Tri1[0] := X; Tri1[1] := V[1]; Tri1[2] := V[2];
    Tri2[0] := X; Tri2[1] := V[3]; Tri2[2] := V[0];
    Exit(2);
  end;

  if SegmentsCross(V[1], V[2], V[3], V[0], X) then
  begin
    Kind := qfkCrossed;
    Tri1[0] := X; Tri1[1] := V[2]; Tri1[2] := V[3];
    Tri2[0] := X; Tri2[1] := V[0]; Tri2[2] := V[1];
    Exit(2);
  end;

  // Signed area; zero means a degenerate quadrilateral.
  Area2 := 0;
  for i := 0 to 3 do
    Area2 += V[i].X * V[(i + 1) mod 4].Y
      - V[(i + 1) mod 4].X * V[i].Y;
  if SameValue(Area2, 0) then Exit;

  // Sign of the cross product at every vertex: all equal is convex,
  // one different is concave (reflex vertex in the middle of that corner)
  // and two of each is a self-touching or degenerate quad.
  PosCount := 0;
  NegCount := 0;
  PosIdx := -1;
  NegIdx := -1;
  for i := 0 to 3 do
  begin
    Z[i] := Cross3(V[i], V[(i + 1) mod 4], V[(i + 2) mod 4]);
    if SameValue(Z[i], 0) then Continue;
    if Z[i] > 0 then
    begin
      Inc(PosCount);
      PosIdx := i;
    end
    else
    begin
      Inc(NegCount);
      NegIdx := i;
    end;
  end;

  if (PosCount = 0) or (NegCount = 0) then
  begin
    Kind := qfkConvex;
    Tri1[0] := V[0]; Tri1[1] := V[1]; Tri1[2] := V[2];
    Tri2[0] := V[0]; Tri2[1] := V[2]; Tri2[2] := V[3];
    Exit(2);
  end;

  if PosCount < NegCount then
    OddIdx := PosIdx
  else if NegCount < PosCount then
    OddIdx := NegIdx
  else
    Exit; // Self-touching quad: the caller can fall back to polygon fill.

  // Reflex vertex: the diagonal from it splits the quad without overlap.
  Kind := qfkConcave;
  aIndex := (OddIdx + 1) mod 4;
  Tri1[0] := V[aIndex];
  Tri1[1] := V[(aIndex + 1) mod 4];
  Tri1[2] := V[(aIndex + 2) mod 4];
  Tri2[0] := V[aIndex];
  Tri2[1] := V[(aIndex + 2) mod 4];
  Tri2[2] := V[(aIndex + 3) mod 4];
  Result := 2;
end;

{
  Quad
}

function cCHXSDL3Renderer.QuadUnsafe(const PArr : TSDLFPointDynArray;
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
  QuadBorder
}

function cCHXSDL3Renderer.QuadBorderUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := PolygonBorderUnsafe(PArr, idxFirst, 4);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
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
  QuadFilled
}

function cCHXSDL3Renderer.QuadFilledUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
var
  Tri1, Tri2 : TCHXTrianglePoints;
  Kind : TCHXQuadFillKind;
  TriCount : CInt;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    TriCount := QuadFillTriangles(PArr, idxFirst, Tri1, Tri2, Kind);
    if TriCount = 0 then Exit(True); // Degenerate quad: nothing to fill.

    Result := SDLTriangleFilled(Tri1[0], Tri1[1], Tri1[2]);
    if TriCount > 1 then
      Result := SDLTriangleFilled(Tri2[0], Tri2[1], Tri2[2]) and Result;
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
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
  QuadFillOnly
}

function cCHXSDL3Renderer.QuadFillOnlyUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;

  function PointInQuad(const P : TSDL_FPoint;
    const Q : array of TSDL_FPoint) : Boolean;
  var
    i, j : CInt;
  begin
    Result := False;
    j := High(Q);
    for i := 0 to High(Q) do
    begin
      if ((Q[i].Y > P.Y) <> (Q[j].Y > P.Y))
        and (P.X < (Q[j].X - Q[i].X) * (P.Y - Q[i].Y)
          / (Q[j].Y - Q[i].Y) + Q[i].X) then
        Result := not Result;
      j := i;
    end;
  end;

var
  Tri1, Tri2 : TCHXTrianglePoints;
  Kind : TCHXQuadFillKind;
  TriCount : CInt;
  V, InV : array[0..3] of TSDL_FPoint;
  OffP, OffD : array[0..3] of TSDL_FPoint;
  Area2, InArea2, Len, Den, T : CFloat;
  i, aPrev : CInt;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
  TriCount := QuadFillTriangles(PArr, idxFirst, Tri1, Tri2, Kind);

  // Crossed quad: the two lobes only share the crossing point, so each
  // triangle can be inset independently.
  if Kind = qfkCrossed then
  begin
    Result := TriangleFillOnly(Tri1[0], Tri1[1], Tri1[2]);
    Result := TriangleFillOnly(Tri2[0], Tri2[1], Tri2[2]) and Result;
    Exit;
  end;

  if TriCount = 0 then Exit(True);

  for i := 0 to 3 do
    V[i] := PArr[idxFirst + i];

  Area2 := 0;
  for i := 0 to 3 do
    Area2 += V[i].X * V[(i + 1) mod 4].Y
      - V[(i + 1) mod 4].X * V[i].Y;

  // Offset every edge 0.5 towards the interior.
  for i := 0 to 3 do
  begin
    OffD[i].X := V[(i + 1) mod 4].X - V[i].X;
    OffD[i].Y := V[(i + 1) mod 4].Y - V[i].Y;
    Len := Sqrt(OffD[i].X * OffD[i].X + OffD[i].Y * OffD[i].Y);
    if SameValue(Len, 0) then
      Exit(FPPolygonFillOnlyUnsafe(PArr, idxFirst, 4));
    if Area2 > 0 then
    begin
      // Interior is on the left of the edge.
      OffP[i].X := V[i].X - OffD[i].Y / Len * 0.5;
      OffP[i].Y := V[i].Y + OffD[i].X / Len * 0.5;
    end
    else
    begin
      OffP[i].X := V[i].X + OffD[i].Y / Len * 0.5;
      OffP[i].Y := V[i].Y - OffD[i].X / Len * 0.5;
    end;
  end;

  // Inset vertex: intersection of two adjacent offset lines.
  for i := 0 to 3 do
  begin
    aPrev := (i + 3) mod 4;
    Den := OffD[aPrev].X * OffD[i].Y - OffD[aPrev].Y * OffD[i].X;
    if SameValue(Den, 0) then
      Exit(FPPolygonFillOnlyUnsafe(PArr, idxFirst, 4));
    T := ((OffP[i].X - OffP[aPrev].X) * OffD[i].Y
      - (OffP[i].Y - OffP[aPrev].Y) * OffD[i].X) / Den;
    InV[i].X := OffP[aPrev].X + T * OffD[aPrev].X;
    InV[i].Y := OffP[aPrev].Y + T * OffD[aPrev].Y;
  end;

  // The inset must keep orientation, area and stay inside the quad.
  InArea2 := 0;
  for i := 0 to 3 do
    InArea2 += InV[i].X * InV[(i + 1) mod 4].Y
      - InV[(i + 1) mod 4].X * InV[i].Y;

  if SameValue(InArea2, 0)
    or ((InArea2 > 0) <> (Area2 > 0)) then
    Exit(FPPolygonFillOnlyUnsafe(PArr, idxFirst, 4));

  for i := 0 to 3 do
    if not PointInQuad(InV[i], V) then
      Exit(FPPolygonFillOnlyUnsafe(PArr, idxFirst, 4));

  TriCount := QuadFillTriangles(InV, 0, Tri1, Tri2, Kind);
  if (TriCount = 0) or (Kind = qfkCrossed) then
    Exit(FPPolygonFillOnlyUnsafe(PArr, idxFirst, 4));

  Result := SDLTriangleFilled(Tri1[0], Tri1[1], Tri1[2]);
  if TriCount > 1 then
    Result := SDLTriangleFilled(Tri2[0], Tri2[1], Tri2[2]) and Result;
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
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
  FPQuad
}

function cCHXSDL3Renderer.FPQuadUnsafe(const PArr : TSDLFPointDynArray;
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
  FPQuadBorder
}

function cCHXSDL3Renderer.FPQuadBorderUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := FPPolygonBorderUnsafe(PArr, idxFirst, 4);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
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
  FPQuadFilled
}

function cCHXSDL3Renderer.FPQuadFilledUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := FPPolygonFilledUnsafe(PArr, idxFirst, 4);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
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
  FPQuadFillOnly
}

function cCHXSDL3Renderer.FPQuadFillOnlyUnsafe(const PArr : TSDLFPointDynArray;
  const idxFirst : CInt) : Boolean;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := FPPolygonFillOnlyUnsafe(PArr, idxFirst, 4);
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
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
