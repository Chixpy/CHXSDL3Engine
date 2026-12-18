program TestTypeHelpers;
{<
  Non-interactive tests for uCHXSDL3TypeHelpers, using CHXTests.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}
{$MODESWITCH AdvancedRecords}
{$MODESWITCH TypeHelpers}

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

const
  kEps = 1e-4;

type

  { cTypeHelpersTests }

  cTypeHelpersTests = class(cCHXTestGroup)
  private
    procedure CheckPoint(const aPoint : TSDL_FPoint;
      const aX, aY : CFloat; const aLabel : String);
    procedure CheckPointI(const aPoint : TSDL_Point;
      const aX, aY : Int64; const aLabel : String);
    procedure CheckColor(const aColor : TSDL_FColor;
      const aR, aG, aB, aA : CFloat; const aLabel : String);
    procedure CheckColorByte(const aColor : TSDL_Color;
      const aR, aG, aB, aA : Byte; const aLabel : String);
    procedure CheckRect(const aRect : TSDL_FRect;
      const aX, aY, aW, aH : CFloat; const aLabel : String);
    procedure CheckRectI(const aRect : TSDL_Rect;
      const aX, aY, aW, aH : Int64; const aLabel : String);
  published
    procedure TestColorFloat;
    procedure TestColorFloatHUE;
    procedure TestColorByte;
    procedure TestColorByteHUE;
    procedure TestColorConversions;
    procedure TestPointFloatBasics;
    procedure TestPointFloatOps;
    procedure TestPointFloatGeometry;
    procedure TestPointInt;
    procedure TestPointConversions;
    procedure TestRect;
    procedure TestVertex;
    procedure TestSegment;
    procedure TestLists;
    procedure TestPointListBatch;
  end;

{
  cTypeHelpersTests
}

procedure cTypeHelpersTests.CheckPoint(const aPoint : TSDL_FPoint;
  const aX, aY : CFloat; const aLabel : String);
begin
  MustEqual(aPoint.X, aX, kEps, aLabel + ' X');
  MustEqual(aPoint.Y, aY, kEps, aLabel + ' Y');
end;

procedure cTypeHelpersTests.CheckPointI(const aPoint : TSDL_Point;
  const aX, aY : Int64; const aLabel : String);
begin
  MustEqual(Int64(aPoint.X), aX, aLabel + ' X');
  MustEqual(Int64(aPoint.Y), aY, aLabel + ' Y');
end;

procedure cTypeHelpersTests.CheckColor(const aColor : TSDL_FColor;
  const aR, aG, aB, aA : CFloat; const aLabel : String);
begin
  MustEqual(aColor.R, aR, kEps, aLabel + ' R');
  MustEqual(aColor.G, aG, kEps, aLabel + ' G');
  MustEqual(aColor.B, aB, kEps, aLabel + ' B');
  MustEqual(aColor.A, aA, kEps, aLabel + ' A');
end;

procedure cTypeHelpersTests.CheckColorByte(const aColor : TSDL_Color;
  const aR, aG, aB, aA : Byte; const aLabel : String);
begin
  MustEqual(Int64(aColor.R), Int64(aR), aLabel + ' R');
  MustEqual(Int64(aColor.G), Int64(aG), aLabel + ' G');
  MustEqual(Int64(aColor.B), Int64(aB), aLabel + ' B');
  MustEqual(Int64(aColor.A), Int64(aA), aLabel + ' A');
end;

procedure cTypeHelpersTests.CheckRect(const aRect : TSDL_FRect;
  const aX, aY, aW, aH : CFloat; const aLabel : String);
begin
  MustEqual(aRect.X, aX, kEps, aLabel + ' X');
  MustEqual(aRect.Y, aY, kEps, aLabel + ' Y');
  MustEqual(aRect.W, aW, kEps, aLabel + ' W');
  MustEqual(aRect.H, aH, kEps, aLabel + ' H');
end;

procedure cTypeHelpersTests.CheckRectI(const aRect : TSDL_Rect;
  const aX, aY, aW, aH : Int64; const aLabel : String);
begin
  MustEqual(Int64(aRect.X), aX, aLabel + ' X');
  MustEqual(Int64(aRect.Y), aY, aLabel + ' Y');
  MustEqual(Int64(aRect.W), aW, aLabel + ' W');
  MustEqual(Int64(aRect.H), aH, aLabel + ' H');
end;

procedure cTypeHelpersTests.TestColorFloat;
var
  C, C2 : TSDL_FColor;
begin
  C.Init(0.1, 0.2, 0.3);
  CheckColor(C, 0.1, 0.2, 0.3, 1, 'Init RGB default alpha');
  C.Init(0.4, 0.5, 0.6, 0.7);
  CheckColor(C, 0.4, 0.5, 0.6, 0.7, 'Init RGBA');
  C.Init(0.25, 0.5);
  CheckColor(C, 0.25, 0.25, 0.25, 0.5, 'Init grey');
  C.InitByte(255, 128, 0, 64);
  CheckColor(C, 1, 128 * kInv255, 0, 64 * kInv255, 'InitByte RGBA');
  C.InitByte(51);
  CheckColor(C, 51 * kInv255, 51 * kInv255, 51 * kInv255, 1,
    'InitByte grey default alpha');

  C := SDLFColor(1, 0, 0, 0);
  C2 := SDLFColor(0, 1, 0, 0);
  MustTrue(C = C2, 'fully transparent colors are equal');
  MustTrue(C.IsEqual(C2), 'fully transparent IsEqual');
  C2 := SDLFColor(0, 1, 0, 0.5);
  MustFalse(C = C2, 'different alpha is not equal');
  MustTrue(SDLFColor(0.5, 0.5, 0.5) = SDLFColor(0.5 + 1e-6, 0.5, 0.5),
    'SameValue equality');
  MustFalse(SDLFColor(0.5, 0.5, 0.5) = SDLFColor(0.6, 0.5, 0.5),
    'different components are not equal');

  C := SDLFColor(0.5, 0.25, 0.125, 1);
  MustEqual(C.ToString('|'), '0.5|0.25|0.125|1', 'ToString delimiter');
  C2.FromString(C.ToString('|'), '|');
  CheckColor(C2, 0.5, 0.25, 0.125, 1, 'ToString/FromString round trip');
  C2.FromString('0.5;0.25', ';');
  CheckColor(C2, 0.5, 0.25, 0, 1, 'FromString partial keeps defaults');
  MustEqual(C.ToStringFmt('%.3f/%.3f/%.3f/%.3f'),
    '0.500/0.250/0.125/1.000', 'ToStringFmt');
end;

procedure cTypeHelpersTests.TestColorFloatHUE;
var
  C, C2 : TSDL_FColor;
  I : Integer;
  InRange : Boolean;
begin
  C.InitFastHUE(0);
  CheckColor(C, 1, 0, 0, 1, 'HUE 0');
  C.InitFastHUE(1 / 6, 0.5);
  CheckColor(C, 1, 1, 0, 0.5, 'HUE 1/6');
  C.InitFastHUE(2 / 6);
  CheckColor(C, 0, 1, 0, 1, 'HUE 2/6');
  C.InitFastHUE(0.5);
  CheckColor(C, 0, 1, 1, 1, 'HUE 0.5');
  C.InitFastHUE(4 / 6);
  CheckColor(C, 0, 0, 1, 1, 'HUE 4/6');
  C.InitFastHUE(5 / 6);
  CheckColor(C, 1, 0, 1, 1, 'HUE 5/6');

  C.InitFastHUE(-1 / 6);
  C2.InitFastHUE(5 / 6);
  MustTrue(C = C2, 'negative HUE wraps');
  C.InitFastHUE(1.25);
  C2.InitFastHUE(0.25);
  MustTrue(C = C2, 'HUE > 1 wraps');

  C.InitFastHUEByte(0);
  CheckColor(C, 1, 0, 0, 1, 'HUEByte 0');
  C.InitFastHUEByte(43);
  CheckColor(C, 1, 1, 0, 1, 'HUEByte 43');
  C.InitFastHUEByte(171, 128);
  CheckColor(C, 0, 0, 1, 128 * kInv255, 'HUEByte 171');
  C.InitFastHUEByte(214);
  CheckColor(C, 1, 0, 249 * kInv255, 1, 'HUEByte 214');
  C.InitFastHUEByte(255);
  CheckColor(C, 1, 0, 3 * kInv255, 1, 'HUEByte 255');

  InRange := True;
  for I := 0 to 255 do
  begin
    C.InitFastHUEByte(I);
    InRange := InRange and (C.R >= 0) and (C.R <= 1)
      and (C.G >= 0) and (C.G <= 1)
      and (C.B >= 0) and (C.B <= 1);
  end;
  MustTrue(InRange, 'HUEByte stays in [0..1] for all hues');
end;

procedure cTypeHelpersTests.TestColorByte;
var
  C, C2 : TSDL_Color;
begin
  C.Init(10, 20, 30);
  CheckColorByte(C, 10, 20, 30, 255, 'Init default alpha');
  C.Init(10, 20, 30, 40);
  CheckColorByte(C, 10, 20, 30, 40, 'Init RGBA');
  C.Init(50, 25);
  CheckColorByte(C, 50, 50, 50, 25, 'Init grey');

  C := SDLColor(1, 2, 3, 0);
  C2 := SDLColor(9, 8, 7, 0);
  MustTrue(C = C2, 'fully transparent colors are equal');
  MustTrue(C.IsEqual(C2), 'fully transparent IsEqual');
  C2 := SDLColor(9, 8, 7, 1);
  MustFalse(C = C2, 'different alpha is not equal');
  MustFalse(SDLColor(1, 2, 3) = SDLColor(1, 2, 4),
    'different components are not equal');

  C := SDLColor(10, 20, 30, 40);
  MustEqual(C.ToString(';'), '10;20;30;40', 'ToString delimiter');
  C2.FromString(C.ToString(';'), ';');
  CheckColorByte(C2, 10, 20, 30, 40, 'ToString/FromString round trip');
  C2.FromString('7|8', '|');
  CheckColorByte(C2, 7, 8, 0, 255, 'FromString partial keeps defaults');
  MustEqual(C.ToStringFmt('%d/%d/%d/%d'), '10/20/30/40', 'ToStringFmt');
end;

procedure cTypeHelpersTests.TestColorByteHUE;
var
  C : TSDL_Color;
begin
  C.InitFastHUE(0);
  CheckColorByte(C, 255, 0, 0, 255, 'HUE 0');
  C.InitFastHUE(43);
  CheckColorByte(C, 255, 255, 0, 255, 'HUE 43');
  C.InitFastHUE(86);
  CheckColorByte(C, 0, 255, 6, 255, 'HUE 86');
  C.InitFastHUE(128);
  CheckColorByte(C, 0, 255, 255, 255, 'HUE 128');
  C.InitFastHUE(171);
  CheckColorByte(C, 0, 0, 255, 255, 'HUE 171');
  C.InitFastHUE(214);
  CheckColorByte(C, 255, 0, 249, 255, 'HUE 214');
  C.InitFastHUE(255);
  CheckColorByte(C, 255, 0, 3, 255, 'HUE 255');
  C.InitFastHUE(128, 64);
  CheckColorByte(C, 0, 255, 255, 64, 'HUE alpha');
end;

procedure cTypeHelpersTests.TestColorConversions;
const
  kBytes : array[0..7] of Byte = (0, 1, 64, 127, 128, 129, 254, 255);
var
  CB, CB2 : TSDL_Color;
  CF, CF2 : TSDL_FColor;
  I, V : Integer;
begin
  for I := 0 to High(kBytes) do
  begin
    V := kBytes[I];
    CB := SDLColor(V, V, V, V);
    CF := CB;
    MustEqual(CF.R, V * kInv255, kEps,
      Format('byte %d to float', [V]));
    CB2 := CF;
    MustEqual(Int64(CB2.R), Int64(V), Format('byte %d round trip', [V]));
    MustEqual(Int64(CB2.A), Int64(V),
      Format('byte %d alpha round trip', [V]));
  end;

  CF := SDLFColor(-0.5, 0.5, 1.5, 2);
  CB := CF;
  CheckColorByte(CB, 0, 128, 255, 255, 'float to byte clamps');

  CB := SDLColor(255, 0, 0, 0);
  CF := CB;
  CF2 := SDLFColor(0, 255, 0, 0);
  MustTrue(CF = CF2, 'transparent stays equal after conversion');
end;

procedure cTypeHelpersTests.TestPointFloatBasics;
var
  P, Q : TSDL_FPoint;
  I : Integer;
begin
  P.Init(3, 4);
  CheckPoint(P, 3, 4, 'Init');
  P.InitPolar(5, 0);
  CheckPoint(P, 5, 0, 'InitPolar angle 0');
  P.InitPolar(5, Pi / 2);
  CheckPoint(P, 0, 5, 'InitPolar angle pi/2');
  MustEqual(P.GetMagnitude, 5, kEps, 'GetMagnitude');
  MustEqual(P.GetSqrMag, 25, kEps, 'GetSqrMag');
  MustEqual(P.GetAngle, Pi / 2, kEps, 'GetAngle');

  P.Init(3, 4);
  P.SetAngle(0);
  CheckPoint(P, 5, 0, 'SetAngle 0');
  MustEqual(P.GetMagnitude, 5, kEps, 'SetAngle keeps magnitude');
  P.SetAngle(Pi);
  CheckPoint(P, -5, 0, 'SetAngle pi');
  P.Init(0, 0);
  P.SetAngle(1);
  MustTrue(P.IsZero, 'SetAngle keeps zero at zero');

  P.Init(3, 4);
  P.SetMagnitude(10);
  MustEqual(P.GetMagnitude, 10, kEps, 'SetMagnitude');
  P.Init(0, 0);
  P.SetMagnitude(10);
  MustTrue(P.IsZero, 'SetMagnitude keeps zero at zero');

  P.Init(1, 0);
  Q.Init(0, 0);
  MustFalse(P.IsZero, 'IsZero false');
  MustTrue(Q.IsZero, 'IsZero true');
  MustTrue(P.IsEqual(SDLFPoint(1 + 1e-6, 0)), 'IsEqual SameValue');
  MustFalse(P.IsEqual(SDLFPoint(0, 1)), 'IsEqual different');
  MustTrue(P.IsOpposite(SDLFPoint(-1, 0)), 'IsOpposite');
  MustTrue(P.IsParallel(SDLFPoint(2, 0)), 'IsParallel');
  MustTrue(P.IsCoaligned(SDLFPoint(2, 0)), 'IsCoaligned');
  MustTrue(P.IsAntiParallel(SDLFPoint(-2, 0)), 'IsAntiParallel');
  MustTrue(P.IsPerpendicular(SDLFPoint(0, 5)), 'IsPerpendicular');

  // Random helpers: fixed seed, ranges only (not concrete values).
  RandSeed := 12345;
  for I := 0 to 19 do
  begin
    P.InitRandom(-2, 3, 4, 10);
    MustTrue((P.X >= -2) and (P.X < 3), 'InitRandom X range');
    MustTrue((P.Y >= 4) and (P.Y < 10), 'InitRandom Y range');
  end;
  for I := 0 to 19 do
  begin
    P.InitRandomPolar(7);
    MustEqual(P.GetMagnitude, 7, kEps, 'InitRandomPolar magnitude');
    MustTrue((P.GetAngle >= -Pi) and (P.GetAngle <= Pi),
      'InitRandomPolar angle range');
  end;
end;

procedure cTypeHelpersTests.TestPointFloatOps;
var
  P, Q : TSDL_FPoint;
begin
  P.Init(1, 2);
  P.Negate;
  CheckPoint(P, -1, -2, 'Negate');
  P.Add(SDLFPoint(3, 5));
  CheckPoint(P, 2, 3, 'Add');
  P.Subtract(SDLFPoint(1, 1));
  CheckPoint(P, 1, 2, 'Subtract');
  P.Multiply(3);
  CheckPoint(P, 3, 6, 'Multiply');
  P.CompScale(SDLFPoint(2, 0.5));
  CheckPoint(P, 6, 3, 'CompScale');
  P.Divide(3);
  CheckPoint(P, 2, 1, 'Divide');
  P.DivInv(10);
  CheckPoint(P, 5, 10, 'DivInv');

  P.Init(3, 4);
  P.Normalize;
  CheckPoint(P, 0.6, 0.8, 'Normalize');
  P.Init(0, 0);
  P.Normalize;
  MustTrue(P.IsZero, 'Normalize keeps zero');
  Q.Init(3, 4);
  P := Q.GetNormalized;
  CheckPoint(P, 0.6, 0.8, 'GetNormalized');

  P.Init(1, 2);
  P.Move(3, 4);
  CheckPoint(P, 4, 6, 'Move');
  P.Scale(0.5, 2);
  CheckPoint(P, 2, 12, 'Scale');
  P.Init(1, 0);
  P.Rotate(Pi / 2);
  CheckPoint(P, 0, 1, 'Rotate');
end;

procedure cTypeHelpersTests.TestPointFloatGeometry;
var
  P, Q : TSDL_FPoint;
begin
  P.Init(1, 2);
  Q.Init(3, 4);
  MustEqual(P.ScalProd(Q), 11, kEps, 'ScalProd');
  MustEqual(P.VectProd(Q), -2, kEps, 'VectProd');
  MustEqual(P.SqrDistance(Q), 8, kEps, 'SqrDistance');
  MustEqual(P.Distance(Q), SqRt(8), kEps, 'Distance');
  MustTrue(P.InDistance(Q, 3), 'InDistance less');
  MustFalse(P.InDistance(Q, 2.8), 'InDistance greater');
  MustTrue(P.InDistance(Q, 2.8284, True), 'InDistance equal');
  MustFalse(P.InDistance(Q, 2.8284, False), 'InDistance strict equal');
  MustTrue(P.InDistance(Q, -3), 'InDistance negative');
  MustTrue(P.InDistance(Q, -2.8284, True),
    'InDistance negative IncEqual');
  MustFalse(P.InDistance(Q, -2.8, True), 'InDistance negative far');

  Q.Init(3, 5);
  P := P.MidPoint(Q);
  CheckPoint(P, 2, 3.5, 'MidPoint');

  P.Init(2, 3);
  Q := P.Reflect(SDLFPoint(0, 1));
  CheckPoint(Q, 2, -3, 'Reflect');
  P.Init(1, -1);
  Q := P.Refract(SDLFPoint(0, 1), 1);
  CheckPoint(Q, 1, -1, 'Refract identity');
  P.Init(1, -0.1);
  Q := P.Refract(SDLFPoint(0, 1), 2);
  MustTrue(Q.IsZero, 'Refract total internal reflection');

  MustTrue(SDLFPoint(1, 2) = SDLFPoint(1, 2), 'operator =');
  P := SDLFPoint(1, 2) + SDLFPoint(3, 4);
  CheckPoint(P, 4, 6, 'operator +');
  P := -SDLFPoint(1, 2);
  CheckPoint(P, -1, -2, 'unary operator -');
  P := SDLFPoint(4, 6) - SDLFPoint(1, 2);
  CheckPoint(P, 3, 4, 'operator -');
  P := SDLFPoint(2, 3) * 2;
  CheckPoint(P, 4, 6, 'operator * factor');
  P := 2 * SDLFPoint(2, 3);
  CheckPoint(P, 4, 6, 'operator factor *');
  P := SDLFPoint(2, 3) * SDLFPoint(4, 5);
  CheckPoint(P, 8, 15, 'operator * components');
  P := SDLFPoint(4, 6) / 2;
  CheckPoint(P, 2, 3, 'operator / factor');
  P := 12 / SDLFPoint(3, 4);
  CheckPoint(P, 4, 3, 'operator factor /');
  P := SDLFPoint(12, 20) / SDLFPoint(3, 4);
  CheckPoint(P, 4, 5, 'operator / components');

  Q := SDLPoint(7, 8);
  P := Q;
  CheckPoint(P, 7, 8, 'TSDL_Point to TSDL_FPoint');
end;

procedure cTypeHelpersTests.TestPointInt;
var
  P, Q : TSDL_Point;
begin
  P.Init(3, 4);
  CheckPointI(P, 3, 4, 'Init');

  P.Init(1, 0);
  Q.Init(0, 0);
  MustFalse(P.IsZero, 'IsZero false');
  MustTrue(Q.IsZero, 'IsZero true');
  MustTrue(P.IsEqual(SDLPoint(1, 0)), 'IsEqual');
  MustFalse(P.IsEqual(SDLPoint(0, 1)), 'IsEqual different');
  MustTrue(P.IsOpposite(SDLPoint(-1, 0)), 'IsOpposite');
  MustTrue(P.IsParallel(SDLPoint(2, 0)), 'IsParallel');
  MustTrue(P.IsCoaligned(SDLPoint(2, 0)), 'IsCoaligned');
  MustTrue(P.IsAntiParallel(SDLPoint(-2, 0)), 'IsAntiParallel');
  MustTrue(P.IsPerpendicular(SDLPoint(0, 5)), 'IsPerpendicular');

  P.Init(1, 2);
  P.Negate;
  CheckPointI(P, -1, -2, 'Negate');
  P.Add(SDLPoint(3, 5));
  CheckPointI(P, 2, 3, 'Add');
  P.Subtract(SDLPoint(1, 1));
  CheckPointI(P, 1, 2, 'Subtract');
  P.Multiply(3);
  CheckPointI(P, 3, 6, 'Multiply');
  P.CompScale(SDLPoint(2, 3));
  CheckPointI(P, 6, 18, 'CompScale');
  P.Divide(3);
  CheckPointI(P, 2, 6, 'Divide');
  P.DivInv(12);
  CheckPointI(P, 6, 2, 'DivInv');
  P.Modulo(4);
  CheckPointI(P, 2, 2, 'Modulo');
  P.ModInv(5);
  CheckPointI(P, 1, 1, 'ModInv');

  P.Init(1, 2);
  P.Move(3, 4);
  CheckPointI(P, 4, 6, 'Move');
  P.Scale(2, 3);
  CheckPointI(P, 8, 18, 'Scale');
  P.ScaleDiv(2, 3);
  CheckPointI(P, 4, 6, 'ScaleDiv');

  P.Init(1, 0);
  P.Rotate90(True);
  CheckPointI(P, 0, -1, 'Rotate90 CW');
  P.Init(0, 1);
  P.Rotate90(True);
  CheckPointI(P, 1, 0, 'Rotate90 CW 90');
  P.Init(1, 0);
  P.Rotate90(False);
  CheckPointI(P, 0, 1, 'Rotate90 CCW');
  P.Init(0, 1);
  P.Rotate90(False);
  CheckPointI(P, -1, 0, 'Rotate90 CCW 90');
  P.Init(3, -7);
  Q := P;
  P.Rotate90(True);
  P.Rotate90(True);
  P.Rotate90(True);
  P.Rotate90(True);
  MustTrue(P.IsEqual(Q), 'four Rotate90 return to start');

  P.Init(1, 2);
  Q.Init(3, 4);
  MustEqual(P.ScalProd(Q), 11, kEps, 'ScalProd');
  MustEqual(P.VectProd(Q), -2, kEps, 'VectProd');
  MustEqual(P.SqrDistance(Q), 8, kEps, 'SqrDistance');
  MustEqual(P.Distance(Q), SqRt(8), kEps, 'Distance');
  MustTrue(P.InDistance(Q, 3), 'InDistance less');
  MustFalse(P.InDistance(Q, 2.8), 'InDistance greater');
  MustTrue(P.InDistance(Q, 2.8284, True), 'InDistance equal');
  MustTrue(P.InDistance(Q, -2.8284, True),
    'InDistance negative IncEqual');
  P.Init(1, 2);
  Q.Init(4, 6);
  P := P.MidPoint(Q);
  CheckPointI(P, 2, 4, 'MidPoint');

  P.Init(3, 4);
  MustEqual(P.ToString(';'), '3;4', 'ToString delimiter');
  P.FromString('7|8', '|');
  CheckPointI(P, 7, 8, 'FromString');
end;

procedure cTypeHelpersTests.TestPointConversions;
const
  kValues : array[0..7] of CFloat =
    (-2.3, 1.3, 2.5, -2.5, 0.5, -0.5, 0.4, -0.4);
var
  P : TSDL_FPoint;
  I : Integer;
  Label_ : String;
begin
  for I := 0 to High(kValues) do
  begin
    Label_ := Format('value %g', [kValues[I]]);
    P := SDLFPoint(kValues[I], -kValues[I]);

    MustEqual(P.CeilF.X, CFloat(P.Ceil.X), kEps, Label_ + ' CeilF X');
    MustEqual(P.CeilF.Y, CFloat(P.Ceil.Y), kEps, Label_ + ' CeilF Y');
    MustEqual(P.FloorF.X, CFloat(P.Floor.X), kEps, Label_ + ' FloorF X');
    MustEqual(P.FloorF.Y, CFloat(P.Floor.Y), kEps, Label_ + ' FloorF Y');
    MustEqual(P.TruncateF.X, CFloat(P.Truncate.X), kEps,
      Label_ + ' TruncateF X');
    MustEqual(P.TruncateF.Y, CFloat(P.Truncate.Y), kEps,
      Label_ + ' TruncateF Y');
    MustEqual(P.FracCeil.X, P.X - CFloat(P.Ceil.X), kEps,
      Label_ + ' FracCeil X');
    MustEqual(P.FracTrunc.Y, P.Y - CFloat(P.Truncate.Y), kEps,
      Label_ + ' FracTrunc Y');
    MustEqual(P.FracFloor.X, P.X - CFloat(P.Floor.X), kEps,
      Label_ + ' FracFloor X');
  end;

  P := SDLFPoint(-2.3, 1.3);
  CheckPoint(P.CeilF, -2, 2, 'CeilF');
  CheckPoint(P.FloorF, -3, 1, 'FloorF');
  CheckPoint(P.TruncateF, -2, 1, 'TruncateF');
  CheckPoint(P.RoundF, -2, 1, 'RoundF');

  P := SDLFPoint(2.5, -2.5);
  CheckPoint(P.RoundF, 2, -2, 'RoundF half to even');
  CheckPointI(P.Round, 2, -2, 'Round half to even');

  P := SDLFPoint(1.5, 3.5);
  CheckPoint(P.RoundF, 2, 4, 'RoundF half to even odd/even');

  P := SDLFPoint(0.5, -0.5);
  CheckPoint(P.RoundF, 0, 0, 'RoundF half to even zero');
end;

procedure cTypeHelpersTests.TestRect;
var
  R, R2 : TSDL_FRect;
  IR, IR2 : TSDL_Rect;
begin
  R.Init(10, 20, 30, 40);
  CheckRect(R, 10, 20, 30, 40, 'Init');

  R.Init(10, 20, -30, -40);
  R.Normalize;
  CheckRect(R, -20, -20, 30, 40, 'Normalize');

  R := SDLFRect(10, 20, -30, -40);
  R2 := R.Normalized;
  CheckRect(R, 10, 20, -30, -40, 'Normalized leaves source');
  CheckRect(R2, -20, -20, 30, 40, 'Normalized result');

  R := SDLFRect(10, 20, 0, -5);
  R.Normalize;
  CheckRect(R, 10, 15, 0, 5, 'Normalize zero width');

  R := SDLFRect(0, 0, 10, 10);
  R.Shrink(2);
  CheckRect(R, 2, 2, 6, 6, 'Shrink');

  MustTrue(SDLFRect(1, 2, 3, 4) = SDLFRect(1 + 1e-6, 2, 3, 4),
    'rect SameValue equality');
  MustFalse(SDLFRect(1, 2, 3, 4) = SDLFRect(1.1, 2, 3, 4),
    'rect different');

  R := SDLFRect(1, 2, 3, 4);
  MustEqual(R.ToString(';'), '1;2;3;4', 'rect ToString delimiter');
  R2.FromString(R.ToString(';'), ';');
  CheckRect(R2, 1, 2, 3, 4, 'rect FromString round trip');
  R2.FromString('1.5|2.5', '|');
  CheckRect(R2, 1.5, 2.5, 0, 0, 'rect FromString partial');

  R2 := RoundRect(SDLFRect(10.4, 20.6, 30.2, 40.8));
  CheckRect(R2, 10, 21, 31, 40, 'RoundRect');

  // TSDL_Rect helper.
  IR := SDLRect(10, 20, -30, -40);
  IR2 := IR.Normalized;
  CheckRectI(IR, 10, 20, -30, -40, 'rect Normalized leaves source');
  CheckRectI(IR2, -20, -20, 30, 40, 'rect Normalized result');
  IR.Normalize;
  CheckRectI(IR, -20, -20, 30, 40, 'rect Normalize');
  IR := SDLRect(10, 20, 0, -5);
  IR.Normalize;
  CheckRectI(IR, 10, 15, 0, 5, 'rect Normalize zero width');
  IR := SDLRect(0, 0, 10, 10);
  IR.Shrink(2);
  CheckRectI(IR, 2, 2, 6, 6, 'rect Shrink');
  MustTrue(SDLRect(1, 2, 3, 4) = SDLRect(1, 2, 3, 4), 'rect equality');
  MustFalse(SDLRect(1, 2, 3, 4) = SDLRect(1, 2, 3, 5), 'rect different');
  IR := SDLRect(1, 2, 3, 4);
  MustEqual(IR.ToString(';'), '1;2;3;4', 'rect ToString delimiter');
  MustEqual(IR.ToStringFmt('%d-%d-%d-%d'), '1-2-3-4', 'rect ToStringFmt');
  IR2.FromString(IR.ToString(';'), ';');
  CheckRectI(IR2, 1, 2, 3, 4, 'rect FromString round trip');
  IR2.FromString('7|8', '|');
  CheckRectI(IR2, 7, 8, 0, 0, 'rect FromString partial');

  // Implicit conversion Rect -> FRect only (the reverse is not provided).
  R := SDLRect(1, 2, 3, 4);
  CheckRect(R, 1, 2, 3, 4, 'rect to frect implicit');
end;

procedure cTypeHelpersTests.TestVertex;
var
  V, V2 : TSDL_Vertex;
begin
  V.Init(1, 2, 0.1, 0.2, 0.3, 0.4, 5, 6);
  CheckPoint(V.Position, 1, 2, 'vertex Position');
  CheckColor(V.Color, 0.1, 0.2, 0.3, 0.4, 'vertex Color');
  CheckPoint(V.Tex_Coord, 5, 6, 'vertex Tex_Coord');

  V2.Init(SDLFPoint(1, 2), SDLFColor(0.1, 0.2, 0.3, 0.4), SDLFPoint(5, 6));
  MustTrue(V = V2, 'vertex equality');

  V2.Init(SDLFPoint(1, 2), SDLFColor(0.1, 0.2, 0.3, 0.4));
  CheckPoint(V2.Tex_Coord, 0, 0, 'vertex default Tex_Coord');
  MustFalse(V = V2, 'vertex different Tex_Coord');

  V.Init(SDLFPoint(1, 1), SDLFColor(1, 0, 0, 0));
  V2.Init(SDLFPoint(1, 1), SDLFColor(0, 1, 0, 0));
  MustTrue(V = V2, 'vertex transparent colors are equal');
  V2.Init(SDLFPoint(2, 1), SDLFColor(0, 1, 0, 0));
  MustFalse(V = V2, 'vertex different position');
end;

procedure cTypeHelpersTests.TestSegment;
var
  FS : TCHXSDLFSegment;
  ISeg : TCHXSDLSegment;
begin
  FS.Init(1, 2, 3, 4);
  CheckPoint(FS.P1, 1, 2, 'FSegment P1');
  CheckPoint(FS.P2, 3, 4, 'FSegment P2');
  FS.Init(SDLFPoint(5, 6), SDLFPoint(7, 8));
  CheckPoint(FS.P1, 5, 6, 'FSegment Init points P1');
  CheckPoint(FS.P2, 7, 8, 'FSegment Init points P2');

  ISeg.Init(1, 2, 3, 4);
  CheckPointI(ISeg.P1, 1, 2, 'Segment P1');
  CheckPointI(ISeg.P2, 3, 4, 'Segment P2');
  ISeg.Init(SDLPoint(5, 6), SDLPoint(7, 8));
  CheckPointI(ISeg.P1, 5, 6, 'Segment Init points P1');
  CheckPointI(ISeg.P2, 7, 8, 'Segment Init points P2');

  FS := SDLFSegment(1, 2, 3, 4);
  CheckPoint(FS.P1, 1, 2, 'SDLFSegment coords P1');
  CheckPoint(FS.P2, 3, 4, 'SDLFSegment coords P2');
  FS := SDLFSegment(SDLFPoint(5, 6), SDLFPoint(7, 8));
  CheckPoint(FS.P1, 5, 6, 'SDLFSegment points P1');
  CheckPoint(FS.P2, 7, 8, 'SDLFSegment points P2');
end;

procedure cTypeHelpersTests.TestLists;
var
  CL : cSDLColorList;
  FL : cSDLFColorList;
  RL : cSDLFRectList;
  VL : cSDLVertexList;
  PL : cSDLFPointList;
  IL : cSDLPointList;
  IRL : cSDLRectList;
  C : TSDL_Color;
  FC : TSDL_FColor;
  R : TSDL_FRect;
  IR : TSDL_Rect;
  V : TSDL_Vertex;
  P : TSDL_FPoint;
  IP : TSDL_Point;
begin
  CL := cSDLColorList.Create;
  try
    MustEqual(Int64(CL.Count), 0, 'color list starts empty');
    CL.Add(SDLColor(1, 2, 3, 0));
    CL.Add(SDLColor(5, 6, 7, 255));
    C := SDLColor(9, 8, 7, 0);
    MustEqual(Int64(CL.IndexOf(C)), 0, 'color list IndexOf transparent');
    MustEqual(Int64(CL.LastIndexOf(C)), 0,
      'color list LastIndexOf transparent');
    MustTrue(CL.Contains(C), 'color list Contains');
    MustEqual(Int64(CL.Remove(C)), 0, 'color list Remove');
    MustEqual(Int64(CL.Count), 1, 'color list count after remove');
  finally
    CL.Free;
  end;

  FL := cSDLFColorList.Create;
  try
    FL.Add(SDLFColor(0.5, 0.5, 0.5, 1));
    FC := SDLFColor(0.5 + 1e-6, 0.5, 0.5, 1);
    MustEqual(Int64(FL.IndexOf(FC)), 0, 'float color list SameValue');
    FL.Add(SDLFColor(1, 0, 0, 0));
    FC := SDLFColor(0, 1, 0, 0);
    MustEqual(Int64(FL.IndexOf(FC)), 1,
      'float color list transparent equality');
  finally
    FL.Free;
  end;

  RL := cSDLFRectList.Create;
  try
    RL.Add(SDLFRect(1, 2, 3, 4));
    R := SDLFRect(1 + 1e-6, 2, 3, 4);
    MustEqual(Int64(RL.IndexOf(R)), 0, 'rect list SameValue');
  finally
    RL.Free;
  end;

  VL := cSDLVertexList.Create;
  try
    V.Init(SDLFPoint(1, 1), SDLFColor(1, 0, 0, 0));
    VL.Add(V);
    V.Init(SDLFPoint(1, 1), SDLFColor(0, 1, 0, 0));
    MustEqual(Int64(VL.IndexOf(V)), 0,
      'vertex list transparent equality');
  finally
    VL.Free;
  end;

  PL := cSDLFPointList.Create;
  try
    PL.Add(SDLFPoint(1, 2));
    P := SDLFPoint(1 + 1e-6, 2);
    MustEqual(Int64(PL.IndexOf(P)), 0, 'point list SameValue');
  finally
    PL.Free;
  end;

  IL := cSDLPointList.Create;
  try
    IL.Add(SDLPoint(1, 2));
    IL.Add(SDLPoint(3, 4));
    IP := SDLPoint(3, 4);
    MustEqual(Int64(IL.IndexOf(IP)), 1, 'int point list IndexOf');
    MustEqual(Int64(IL.LastIndexOf(IP)), 1, 'int point list LastIndexOf');
    MustTrue(IL.Contains(IP), 'int point list Contains');
    IP := SDLPoint(9, 9);
    MustEqual(Int64(IL.IndexOf(IP)), -1, 'int point list not found');
  finally
    IL.Free;
  end;

  IRL := cSDLRectList.Create;
  try
    IRL.Add(SDLRect(1, 2, 3, 4));
    IRL.Add(SDLRect(5, 6, 7, 8));
    IR := SDLRect(5, 6, 7, 8);
    MustEqual(Int64(IRL.IndexOf(IR)), 1, 'int rect list IndexOf');
    MustEqual(Int64(IRL.LastIndexOf(IR)), 1, 'int rect list LastIndexOf');
    MustTrue(IRL.Contains(IR), 'int rect list Contains');
    IR := SDLRect(0, 0, 0, 0);
    MustEqual(Int64(IRL.IndexOf(IR)), -1, 'int rect list not found');
  finally
    IRL.Free;
  end;
end;

procedure cTypeHelpersTests.TestPointListBatch;
var
  L, Expected : cSDLFPointList;
  P : TSDL_FPoint;
  I : Integer;
  A, MagBefore : CFloat;
begin
  L := cSDLFPointList.Create;
  Expected := cSDLFPointList.Create;
  try
    L.Add(SDLFPoint(1, 2));
    L.Add(SDLFPoint(-3, 4));
    L.Add(SDLFPoint(0, 0));

    L.Translate(1, -1);
    CheckPoint(L[0], 2, 1, 'batch Translate 0');
    CheckPoint(L[1], -2, 3, 'batch Translate 1');
    CheckPoint(L[2], 1, -1, 'batch Translate 2');

    L.Scale(2, 3);
    CheckPoint(L[0], 4, 3, 'batch Scale 0');
    CheckPoint(L[1], -4, 9, 'batch Scale 1');

    L.Clear;
    Expected.Clear;
    L.Add(SDLFPoint(1, 2));
    L.Add(SDLFPoint(-3, 4));
    L.Add(SDLFPoint(5, -12));
    for I := 0 to Pred(L.Count) do
      Expected.Add(L[I]);

    A := Pi / 3;
    MagBefore := L[0].GetMagnitude;
    L.Rotate(A);
    for I := 0 to Pred(Expected.Count) do
    begin
      P := Expected[I];
      P.Rotate(A);
      Expected[I] := P;
    end;
    for I := 0 to Pred(L.Count) do
    begin
      MustTrue(L[I].IsEqual(Expected[I], kEps),
        Format('batch Rotate %d matches per-point Rotate', [I]));
    end;
    MustEqual(L[0].GetMagnitude, MagBefore, kEps,
      'batch Rotate keeps magnitude');

    L.Clear;
    L.Add(SDLFPoint(3, 4));
    L.Add(SDLFPoint(0, 0));
    L.Normalize;
    CheckPoint(L[0], 0.6, 0.8, 'batch Normalize');
    MustTrue(L[1].IsZero, 'batch Normalize keeps zero');
  finally
    Expected.Free;
    L.Free;
  end;
end;

var
  MainTest : cTypeHelpersTests;
  JSONWriter : cCHXTWJSON;

begin
  MainTest := cTypeHelpersTests.Create('CHXSDL3 type helper tests');
  try
    MainTest.AddWriter(cCHXTWConsole);
    AddJSONWriter(MainTest, 'TestTypeHelpers', JSONWriter);
    ExitCode := MainTest.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    MainTest.Free;
  end;
end.
