program TestComponentsSetup;
{<
  Non-interactive tests for cCHXSDL3Engine component initialization and
  lifecycle, using CHXTests. Setup/Finish must be balanced for every
  component cycle.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}

uses
  SysUtils, CTypes, IniFiles, SDL3,
  ucCHXSDL3Engine, ucCHXSDL3Config, ucCHXSDL3Renderer,
  ucaCHXSDL3Component,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

const
  kRenderW = 320;
  kRenderH = 240;

type

  { cCountingComponent }

  cCountingComponent = class(caCHXSDL3Component)
  private
    FSetupCount : Integer;
    FFinishCount : Integer;
    FSetupBG, FSetupBD, FSetupHL : TSDL_FColor;
    FSetupLogPresW, FSetupLogPresH : CInt;
    FSetupLogPresMode : TSDL_RendererLogicalPresentation;
    FFinishCounter : PInteger;
    FKeyCount : Integer;
    FSwallowKey : Boolean;
  public
    OnComputeCB : TComponentCB;
    OnDrawCB : TComponentCB;
    OnEventCB : TComponentCB;
    constructor Create(const aFinishCounter : PInteger = nil);
    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(const FrameTime : CUInt32;
      var ExitProg : Boolean); override;
    procedure Draw(const Render : cCHXSDL3Renderer); override;
    procedure HandleEvent(const aEvent : TSDL_Event;
      var Handled, ExitProg : Boolean); override;

    property SetupCount : Integer read FSetupCount;
    property FinishCount : Integer read FFinishCount;
    property SetupBG : TSDL_FColor read FSetupBG;
    property SetupBD : TSDL_FColor read FSetupBD;
    property SetupHL : TSDL_FColor read FSetupHL;
    property SetupLogPresW : CInt read FSetupLogPresW;
    property SetupLogPresH : CInt read FSetupLogPresH;
    property SetupLogPresMode : TSDL_RendererLogicalPresentation
      read FSetupLogPresMode;
    property KeyCount : Integer read FKeyCount;
    property SwallowKey : Boolean read FSwallowKey write FSwallowKey;
  end;

  { cSetupTestEngine }

  cSetupTestEngine = class(cCHXSDL3Engine)
  private
    FAddInSetup : Boolean;
    FSetupCount : Integer;
    FCreatedComp : cCountingComponent;
    FReentrantRun : Boolean;
    FComputeCalls : Integer;
  protected
    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(var ExitProg : Boolean); override;
    procedure Draw; override;
  public
    constructor Create(const aAddInSetup : Boolean);
    constructor CreateFromIni(const aIniFile : String;
      const AutoInit : Boolean);
    function ExposeAddComponent(
      const aComp : caCHXSDL3Component) : caCHXSDL3Component;
    function ExposeRemoveComponent(
      const aComp : caCHXSDL3Component) : Boolean;
    procedure ExposeClearComponents;
    function ExposeFontCount : Integer;
    property SetupCount : Integer read FSetupCount;
    property CreatedComp : cCountingComponent read FCreatedComp;
    property ReentrantRun : Boolean read FReentrantRun write FReentrantRun;
    property ComputeCalls : Integer read FComputeCalls;
  end;

  { cComponentSetupTests }

  {$PUSH}
  {$M+}
  cComponentSetupTests = class(cCHXTestGroup)
  private
    FCallbackEngine : cSetupTestEngine;
    procedure CheckColor(const aColor : TSDL_FColor;
      const aR, aG, aB, aA : Single; const aLabel : String);
    procedure CheckComponent(const aComp : cCountingComponent;
      const aLabel : String);
    procedure CheckSingleCase(const aAddInSetup : Boolean);
    procedure RemoveOnCallback(const Sender : caCHXSDL3Component);
    procedure ClearOnCallback(const Sender : caCHXSDL3Component);
  published
    procedure TestAddBeforeRun;
    procedure TestAddFromEngineSetup;
    procedure TestMouseFocusHandled;
    procedure TestFocusedKeyCapture;
    procedure TestRemoveComponent;
    procedure TestClearComponents;
    procedure TestAutoInitFromIni;
    procedure TestSaveConfigAndAutoSave;
    procedure TestRepeatedInit;
    procedure TestRepeatedRun;
    procedure TestReentrantRun;
    procedure TestRemoveDuringCompute;
    procedure TestClearDuringDraw;
    procedure TestRemoveDuringEvent;
    procedure TestRemoveAfterRun;
    procedure TestFailedInit;
  end;
  {$POP}

{
  cCountingComponent
}

constructor cCountingComponent.Create(const aFinishCounter : PInteger);
begin
  inherited Create('Counter', 0, 0, 10, 10);
  FSetupCount := 0;
  FFinishCount := 0;
  FFinishCounter := aFinishCounter;
  OnComputeCB := nil;
  OnDrawCB := nil;
  OnEventCB := nil;
end;

procedure cCountingComponent.Setup;
begin
  Inc(FSetupCount);
  FSetupBG := BGColor;
  FSetupBD := BDColor;
  FSetupHL := HLColor;
  FSetupLogPresW := LogPresW;
  FSetupLogPresH := LogPresH;
  FSetupLogPresMode := LogPresMode;
end;

procedure cCountingComponent.Finish;
begin
  Inc(FFinishCount);
  if Assigned(FFinishCounter) then
    Inc(FFinishCounter^);
end;

procedure cCountingComponent.Compute(const FrameTime : CUInt32;
  var ExitProg : Boolean);
begin
  if Assigned(OnComputeCB) then
    OnComputeCB(Self);
end;

procedure cCountingComponent.Draw(const Render : cCHXSDL3Renderer);
begin
  if Assigned(OnDrawCB) then
    OnDrawCB(Self);
end;

procedure cCountingComponent.HandleEvent(const aEvent : TSDL_Event;
  var Handled, ExitProg : Boolean);
begin
  inherited HandleEvent(aEvent, Handled, ExitProg);
  if aEvent.type_ = SDL_EVENT_KEY_DOWN then
  begin
    Inc(FKeyCount);
    if FSwallowKey then
      Handled := True;
  end;
  if Assigned(OnEventCB) then
    OnEventCB(Self);
end;

{
  cSetupTestEngine
}

constructor cSetupTestEngine.Create(const aAddInSetup : Boolean);
begin
  inherited Create(False, 'ComponentSetup', kRenderW, kRenderH, 1, False,
    'software');
  FAddInSetup := aAddInSetup;
  FSetupCount := 0;
  FCreatedComp := nil;
  FReentrantRun := False;
  FComputeCalls := 0;
end;

constructor cSetupTestEngine.CreateFromIni(const aIniFile : String;
  const AutoInit : Boolean);
begin
  inherited Create('ComponentSetup', aIniFile, AutoInit);
  FAddInSetup := False;
  FSetupCount := 0;
  FCreatedComp := nil;
  FReentrantRun := False;
  FComputeCalls := 0;
end;

procedure cSetupTestEngine.Setup;
begin
  Inc(FSetupCount);
  if FAddInSetup then
  begin
    FCreatedComp := cCountingComponent.Create;
    ExposeAddComponent(FCreatedComp);
  end;
end;

procedure cSetupTestEngine.Finish;
begin
end;

procedure cSetupTestEngine.Compute(var ExitProg : Boolean);
begin
  Inc(FComputeCalls);
  if FReentrantRun then
  begin
    FReentrantRun := False;
    Self.Run;
  end;
  ExitProg := True;
end;

procedure cSetupTestEngine.Draw;
begin
end;

function cSetupTestEngine.ExposeAddComponent(
  const aComp : caCHXSDL3Component) : caCHXSDL3Component;
begin
  Result := AddComponent(aComp);
end;

function cSetupTestEngine.ExposeRemoveComponent(
  const aComp : caCHXSDL3Component) : Boolean;
begin
  Result := RemoveComponent(aComp);
end;

procedure cSetupTestEngine.ExposeClearComponents;
begin
  ClearComponents;
end;

function cSetupTestEngine.ExposeFontCount : Integer;
begin
  Result := FFontList.Count;
end;

{
  cComponentSetupTests
}

procedure cComponentSetupTests.RemoveOnCallback(
  const Sender : caCHXSDL3Component);
begin
  FCallbackEngine.ExposeRemoveComponent(Sender);
end;

procedure cComponentSetupTests.ClearOnCallback(
  const Sender : caCHXSDL3Component);
begin
  FCallbackEngine.ExposeClearComponents;
end;

procedure cComponentSetupTests.CheckColor(const aColor : TSDL_FColor;
  const aR, aG, aB, aA : Single; const aLabel : String);
begin
  MustEqual(aColor.R, aR, 0.001, aLabel + ' R');
  MustEqual(aColor.G, aG, 0.001, aLabel + ' G');
  MustEqual(aColor.B, aB, 0.001, aLabel + ' B');
  MustEqual(aColor.A, aA, 0.001, aLabel + ' A');
end;

procedure cComponentSetupTests.CheckComponent(
  const aComp : cCountingComponent; const aLabel : String);
begin
  MustTrue(Assigned(aComp), aLabel + ' exists');
  if not Assigned(aComp) then Exit;

  MustEqual(aComp.SetupCount, 1, aLabel + ' Setup calls');
  MustEqual(aComp.FinishCount, 1, aLabel + ' Finish calls');

  CheckColor(aComp.SetupBG, 0.5, 0.5, 0.5, 1.0, aLabel + ' BGColor');
  CheckColor(aComp.SetupBD, 0.25, 0.25, 0.25, 1.0, aLabel + ' BDColor');
  CheckColor(aComp.SetupHL, 1.0, 1.0, 0.0, 1.0, aLabel + ' HLColor');

  MustEqual(aComp.SetupLogPresW, kRenderW,
    aLabel + ' LogPresW');
  MustEqual(aComp.SetupLogPresH, kRenderH,
    aLabel + ' LogPresH');
  MustTrue(aComp.SetupLogPresMode = SDL_LOGICAL_PRESENTATION_LETTERBOX,
    aLabel + ' LogPresMode');
end;

procedure cComponentSetupTests.CheckSingleCase(const aAddInSetup : Boolean);
var
  Engine : cSetupTestEngine;
  BeforeComp : cCountingComponent;
begin
  Engine := cSetupTestEngine.Create(aAddInSetup);
  try
    Engine.Init;
    BeforeComp := cCountingComponent.Create;
    MustTrue(Engine.ExposeAddComponent(BeforeComp) = BeforeComp,
      'AddComponent returns the component');

    Engine.Run;

    MustEqual(Engine.SetupCount, 1, 'engine Setup calls');
    CheckComponent(BeforeComp, 'component added before Run');
    if aAddInSetup then
      CheckComponent(Engine.CreatedComp, 'component added from Setup');
  finally
    // The engine owns the components and frees them on destruction.
    Engine.Free;
  end;
end;

procedure cComponentSetupTests.TestAddBeforeRun;
begin
  CheckSingleCase(False);
end;

procedure cComponentSetupTests.TestAddFromEngineSetup;
begin
  CheckSingleCase(True);
end;

procedure cComponentSetupTests.TestMouseFocusHandled;
var
  Comp : cCountingComponent;
  Ev : TSDL_Event;
  Handled, ExitProg : Boolean;
begin
  Comp := cCountingComponent.Create;
  try
    FillChar(Ev, SizeOf(Ev), 0);
    Ev.type_ := SDL_EVENT_MOUSE_BUTTON_DOWN;
    Ev.button.x := 5;
    Ev.button.y := 5;

    Handled := False;
    ExitProg := False;
    Comp.HandleEvent(Ev, Handled, ExitProg);
    MustTrue(Comp.Focused, 'mouse click inside focuses component');
    MustTrue(Handled, 'mouse click inside is handled');

    Ev.button.x := 50;
    Ev.button.y := 50;
    Handled := False;
    Comp.HandleEvent(Ev, Handled, ExitProg);
    MustFalse(Comp.Focused, 'mouse click outside unfocuses component');
    MustTrue(Handled, 'mouse click outside is handled');

    Handled := False;
    Comp.HandleEvent(Ev, Handled, ExitProg);
    MustFalse(Comp.Focused, 'click outside keeps component unfocused');
    MustFalse(Handled, 'unfocused outside click is not handled');
  finally
    Comp.Free;
  end;
end;

procedure cComponentSetupTests.TestFocusedKeyCapture;
var
  Engine : cSetupTestEngine;
  FirstComp, OtherComp : cCountingComponent;
  Ev : TSDL_Event;
begin
  Engine := cSetupTestEngine.Create(False);
  try
    Engine.Init;
    FirstComp := cCountingComponent.Create;
    OtherComp := cCountingComponent.Create;
    Engine.ExposeAddComponent(FirstComp);
    Engine.ExposeAddComponent(OtherComp);
    FirstComp.SetFocus;
    FirstComp.SwallowKey := True;

    FillChar(Ev, SizeOf(Ev), 0);
    Ev.type_ := SDL_EVENT_KEY_DOWN;
    Ev.key.key := SDLK_a;
    MustTrue(SDL_PushEvent(@Ev), 'push captured key');
    Engine.Run;
    MustEqual(FirstComp.KeyCount, 1, 'first component got the key');
    MustEqual(OtherComp.KeyCount, 0, 'handled key not dispatched');

    // Without capture the key reaches every component.
    FirstComp.SwallowKey := False;
    FillChar(Ev, SizeOf(Ev), 0);
    Ev.type_ := SDL_EVENT_KEY_DOWN;
    Ev.key.key := SDLK_b;
    MustTrue(SDL_PushEvent(@Ev), 'push normal key');
    Engine.Run;
    MustEqual(FirstComp.KeyCount, 2, 'first component got second key');
    MustEqual(OtherComp.KeyCount, 1, 'unhandled key dispatched');
  finally
    Engine.Free;
  end;
end;

procedure cComponentSetupTests.TestRemoveComponent;
var
  Engine : cSetupTestEngine;
  Comp1, Comp2, Other : cCountingComponent;
  FinishCount : Integer;
begin
  FinishCount := 0;
  Engine := cSetupTestEngine.Create(False);
  try
    Engine.Init;
    Comp1 := cCountingComponent.Create(@FinishCount);
    Comp2 := cCountingComponent.Create(@FinishCount);
    Other := cCountingComponent.Create(@FinishCount);
    try
      MustTrue(Engine.ExposeAddComponent(Comp1) = Comp1,
        'RemoveComponent setup comp1');
      MustTrue(Engine.ExposeAddComponent(Comp2) = Comp2,
        'RemoveComponent setup comp2');

      MustTrue(Engine.ExposeRemoveComponent(Comp1),
        'RemoveComponent returns True for present component');
      MustEqual(FinishCount, 1, 'RemoveComponent calls Finish');
      MustFalse(Engine.ExposeRemoveComponent(Other),
        'RemoveComponent returns False for missing component');
      MustFalse(Engine.ExposeRemoveComponent(nil),
        'RemoveComponent returns False for nil');

      Engine.Run;
      MustEqual(FinishCount, 2, 'remaining component finished on Run');
      MustEqual(Comp2.FinishCount, 1, 'remaining component Finish calls');
    finally
      Other.Free;
    end;
  finally
    Engine.Free;
  end;
end;

procedure cComponentSetupTests.TestClearComponents;
var
  Engine : cSetupTestEngine;
  Comp1, Comp2 : cCountingComponent;
  FinishCount : Integer;
begin
  FinishCount := 0;
  Engine := cSetupTestEngine.Create(False);
  try
    Engine.Init;
    Comp1 := cCountingComponent.Create(@FinishCount);
    Comp2 := cCountingComponent.Create(@FinishCount);
    Engine.ExposeAddComponent(Comp1);
    Engine.ExposeAddComponent(Comp2);

    Engine.ExposeClearComponents;
    MustEqual(FinishCount, 2, 'ClearComponents calls Finish on all components');

    Engine.Run;
    MustEqual(FinishCount, 2, 'ClearComponents leaves no component to finish');
  finally
    Engine.Free;
  end;
end;

procedure cComponentSetupTests.TestAutoInitFromIni;
const
  kIniName = 'chxsdl3_test_engine_autoinit.ini';
var
  FileName : String;
  C : cCHXSDL3Config;
  Engine : cSetupTestEngine;
begin
  FileName := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
    kIniName;
  DeleteFile(FileName);

  C := cCHXSDL3Config.Create;
  try
    C.Width := 160;
    C.Height := 120;
    C.Render := 'software';
    C.FPS := 25;
    C.SaveToFile(FileName, True);
  finally
    C.Free;
  end;

  try
    Engine := cSetupTestEngine.CreateFromIni(FileName, False);
    try
      MustTrue(Engine.Window = nil, 'AutoInit False does not create window');
      MustEqual(Int64(Engine.Config.Width), 160, 'AutoInit False loads Width');
      MustEqual(Int64(Engine.Config.Height), 120,
        'AutoInit False loads Height');
      MustEqual(Int64(Engine.Config.FPS), 25, 'AutoInit False loads FPS');

      Engine.Init;
      MustTrue(Engine.Window <> nil, 'manual Init creates window');
    finally
      Engine.Free;
    end;
  finally
    DeleteFile(FileName);
  end;
end;

procedure cComponentSetupTests.TestSaveConfigAndAutoSave;
const
  kIniName = 'chxsdl3_test_engine_autosave.ini';
var
  FileName : String;
  C : cCHXSDL3Config;
  Engine : cSetupTestEngine;
  Ini : TMemIniFile;
begin
  FileName := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
    kIniName;
  DeleteFile(FileName);

  C := cCHXSDL3Config.Create;
  try
    C.Width := 160;
    C.Height := 120;
    C.Render := 'software';
    C.FPS := 25;
    C.SaveToFile(FileName, True);
  finally
    C.Free;
  end;

  try
    Engine := cSetupTestEngine.CreateFromIni(FileName, False);
    try
      Engine.Config.FPS := 77;
      Engine.SaveConfig;

      Ini := TMemIniFile.Create(FileName);
      try
        MustEqual(Ini.ReadInteger(krsIniSectionSDL3Engine, krsIniKeyFPS, 0),
          77, 'SaveConfig writes current config');
      finally
        Ini.Free;
      end;

      Engine.Config.FPS := 88;
      Engine.Config.AutoSave := True;
      Engine.Init;
      Engine.Run;

      Ini := TMemIniFile.Create(FileName);
      try
        MustEqual(Ini.ReadInteger(krsIniSectionSDL3Engine, krsIniKeyFPS, 0),
          77, 'Run does not auto-save config');
        MustFalse(Ini.ReadBool(krsIniSectionSDL3Engine, krsIniKeyAutoSave,
          False), 'AutoSave key not saved during Run');
      finally
        Ini.Free;
      end;
    finally
      Engine.Free;
    end;

    Ini := TMemIniFile.Create(FileName);
    try
      MustEqual(Ini.ReadInteger(krsIniSectionSDL3Engine, krsIniKeyFPS, 0),
        88, 'AutoSave writes config on Destroy');
      MustTrue(Ini.ReadBool(krsIniSectionSDL3Engine, krsIniKeyAutoSave,
        False), 'AutoSave key saved on Destroy');
    finally
      Ini.Free;
    end;
  finally
    DeleteFile(FileName);
  end;
end;

procedure cComponentSetupTests.TestRepeatedInit;
var
  Engine : cSetupTestEngine;
  Comp : cCountingComponent;
  FinishCount : Integer;
begin
  FinishCount := 0;
  Engine := cSetupTestEngine.Create(False);
  try
    Engine.Init;
    MustEqual(Engine.ExposeFontCount, 1, 'first Init debug font count');

    Comp := cCountingComponent.Create(@FinishCount);
    Engine.ExposeAddComponent(Comp);

    Engine.Init;
    MustEqual(FinishCount, 1, 'repeated Init finishes existing components');
    MustEqual(Engine.ExposeFontCount, 1, 'second Init debug font count');
    MustTrue(Engine.Window <> nil, 'second Init creates window');

    Engine.Init;
    MustEqual(Engine.ExposeFontCount, 1, 'third Init debug font count');
    MustEqual(FinishCount, 1, 'repeated Init does not finish old components');
  finally
    Engine.Free;
  end;
  MustEqual(FinishCount, 1, 'Destroy does not refinalize freed components');
end;

procedure cComponentSetupTests.TestRepeatedRun;
var
  Engine : cSetupTestEngine;
  Comp : cCountingComponent;
  FinishCount : Integer;
begin
  FinishCount := 0;
  Engine := cSetupTestEngine.Create(False);
  try
    Engine.Init;
    Comp := cCountingComponent.Create(@FinishCount);
    Engine.ExposeAddComponent(Comp);

    Engine.Run;
    MustEqual(Engine.SetupCount, 1, 'first Run engine Setup');
    MustEqual(Comp.SetupCount, 1, 'first Run component Setup');
    MustEqual(Comp.FinishCount, 1, 'first Run component Finish');
    MustEqual(FinishCount, 1, 'first Run finish count');

    Engine.Run;
    MustEqual(Engine.SetupCount, 2, 'second Run engine Setup');
    MustEqual(Comp.SetupCount, 2, 'second Run reactivates component');
    MustEqual(Comp.FinishCount, 2, 'second Run finishes component again');
    MustEqual(FinishCount, 2, 'second Run finish count');
  finally
    Engine.Free;
  end;
  MustEqual(FinishCount, 2, 'Destroy does not finish component again');
end;

procedure cComponentSetupTests.TestReentrantRun;
var
  Engine : cSetupTestEngine;
begin
  Engine := cSetupTestEngine.Create(False);
  try
    Engine.Init;
    Engine.ReentrantRun := True;
    Engine.Run;
    MustEqual(Engine.SetupCount, 1, 'reentrant Run does not rerun Setup');
    MustEqual(Engine.ComputeCalls, 1, 'reentrant Run does not rerun Compute');
  finally
    Engine.Free;
  end;
end;

procedure cComponentSetupTests.TestRemoveDuringCompute;
var
  Engine : cSetupTestEngine;
  Comp1, Comp2 : cCountingComponent;
  FinishCount : Integer;
begin
  FinishCount := 0;
  Engine := cSetupTestEngine.Create(False);
  FCallbackEngine := Engine;
  try
    Engine.Init;
    Comp1 := cCountingComponent.Create(@FinishCount);
    Comp2 := cCountingComponent.Create(@FinishCount);
    Comp1.OnComputeCB := @RemoveOnCallback;
    Engine.ExposeAddComponent(Comp1);
    Engine.ExposeAddComponent(Comp2);

    Engine.Run;
    MustEqual(FinishCount, 2,
      'removing during Compute finalizes removed and remaining components');
  finally
    FCallbackEngine := nil;
    Engine.Free;
  end;
  MustEqual(FinishCount, 2, 'no double Finish after removing during Compute');
end;

procedure cComponentSetupTests.TestClearDuringDraw;
var
  Engine : cSetupTestEngine;
  Comp1, Comp2 : cCountingComponent;
  FinishCount : Integer;
begin
  FinishCount := 0;
  Engine := cSetupTestEngine.Create(False);
  FCallbackEngine := Engine;
  try
    Engine.Init;
    Comp1 := cCountingComponent.Create(@FinishCount);
    Comp2 := cCountingComponent.Create(@FinishCount);
    Comp1.OnDrawCB := @ClearOnCallback;
    Engine.ExposeAddComponent(Comp1);
    Engine.ExposeAddComponent(Comp2);

    Engine.Run;
    MustEqual(FinishCount, 2, 'clearing during Draw finalizes all components');
  finally
    FCallbackEngine := nil;
    Engine.Free;
  end;
  MustEqual(FinishCount, 2, 'no double Finish after clearing during Draw');
end;

procedure cComponentSetupTests.TestRemoveDuringEvent;
var
  Engine : cSetupTestEngine;
  Comp1, Comp2 : cCountingComponent;
  FinishCount : Integer;
  Ev : TSDL_Event;
begin
  FinishCount := 0;
  Engine := cSetupTestEngine.Create(False);
  FCallbackEngine := Engine;
  try
    Engine.Init;
    Comp1 := cCountingComponent.Create(@FinishCount);
    Comp2 := cCountingComponent.Create(@FinishCount);
    Comp1.OnEventCB := @RemoveOnCallback;
    Engine.ExposeAddComponent(Comp1);
    Engine.ExposeAddComponent(Comp2);

    FillChar(Ev, SizeOf(Ev), 0);
    Ev.type_ := SDL_EVENT_USER;
    MustTrue(SDL_PushEvent(@Ev), 'push test event');

    Engine.Run;
    MustEqual(FinishCount, 2,
      'removing during event finalizes removed and remaining components');
  finally
    FCallbackEngine := nil;
    Engine.Free;
  end;
  MustEqual(FinishCount, 2, 'no double Finish after removing during event');
end;

procedure cComponentSetupTests.TestRemoveAfterRun;
var
  Engine : cSetupTestEngine;
  Comp1, Comp2 : cCountingComponent;
  FinishCount : Integer;
begin
  FinishCount := 0;
  Engine := cSetupTestEngine.Create(False);
  try
    Engine.Init;
    Comp1 := cCountingComponent.Create(@FinishCount);
    Comp2 := cCountingComponent.Create(@FinishCount);
    Engine.ExposeAddComponent(Comp1);
    Engine.ExposeAddComponent(Comp2);

    Engine.Run;
    MustEqual(FinishCount, 2, 'Run finishes both components');

    MustTrue(Engine.ExposeRemoveComponent(Comp1),
      'removing finished component succeeds');
    MustEqual(FinishCount, 2,
      'removing finished component does not call Finish again');
    Engine.ExposeClearComponents;
    MustEqual(FinishCount, 2,
      'clearing finished components does not call Finish again');
  finally
    Engine.Free;
  end;
  MustEqual(FinishCount, 2, 'Destroy does not finalize removed components');
end;

procedure cComponentSetupTests.TestFailedInit;
var
  Engine : cSetupTestEngine;
  Failed : Boolean;
begin
  Engine := cSetupTestEngine.Create(False);
  try
    Engine.Config.Render := 'no_such_renderer_chxsdl3';
    Failed := False;
    try
      Engine.Init;
    except
      Failed := True;
    end;
    MustTrue(Failed, 'invalid renderer makes Init fail');
    MustTrue(Engine.Window = nil, 'failed Init clears Window');
    MustTrue(Engine.Render = nil, 'failed Init clears Render');
    MustEqual(Engine.ExposeFontCount, 0, 'failed Init leaves no debug fonts');

    Engine.Config.Render := 'software';
    Engine.Init;
    MustTrue(Engine.Window <> nil, 'Init works after a failed Init');
    MustEqual(Engine.ExposeFontCount, 1, 'debug font recreated after failure');
  finally
    Engine.Free;
  end;
end;

var
  MainTest : cComponentSetupTests;
  JSONWriter : cCHXTWJSON;

begin
  MainTest := cComponentSetupTests.Create;
  try
    MainTest.AddWriter(cCHXTWConsole);
    AddJSONWriter(MainTest, 'TestComponentsSetup', JSONWriter);
    ExitCode := MainTest.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    MainTest.Free;
  end;
end.
