//=============================================================================
// P_11_KokuboSosho_Security
//=============================================================================
class P_11_KokuboSosho_Security extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Machine.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Electronic.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int LightPatternOn;
var int Sank;
var int SinkersHacked;
var int TurretCameOut;
var int WaterFallIsRunning;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "LightPatternOn =" @ LightPatternOn $ "LINE_BREAK";
    strOutput = strOutput @ "Sank =" @ Sank $ "LINE_BREAK";
    strOutput = strOutput @ "SinkersHacked =" @ SinkersHacked $ "LINE_BREAK";
    strOutput = strOutput @ "TurretCameOut =" @ TurretCameOut $ "LINE_BREAK";
    strOutput = strOutput @ "WaterFallIsRunning =" @ WaterFallIsRunning $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EJapaneseSDFTechnician1')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFTechnician2')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject81')
            SoundActors[0] = A;
        if (A.name == 'EGameplayObjectLight30')
            SoundActors[1] = A;
        if (A.name == 'Mover9')
            SoundActors[2] = A;
    }

    if (!bInit)
    {
		bInit = true;
    LightPatternOn = 1;
    Sank = 0;
    SinkersHacked = 0;
    TurretCameOut = 0;
    WaterFallIsRunning = 1;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern controls all security flags, like elevators being locked or not, doors, etc.");
GuardsNonLethal:
    Log("Default guards using non-lethal");
    SendUnrealEvent('Yasuo', 'NonLethalWeapon');
    SendUnrealEvent('Mamoru', 'NonLethalWeapon');
    SendUnrealEvent('Hoshi', 'NonLethalWeapon');
    SendUnrealEvent('Botan', 'NonLethalWeapon');
    SendUnrealEvent('Haru', 'NonLethalWeapon');
    SendUnrealEvent('Tetsuo', 'NonLethalWeapon');
    SendUnrealEvent('Akira', 'NonLethalWeapon');
    Jump('ISDFambushAI');
    End();
ISDFambushAI:
    Log("ISDF guys ambush AI set here");
    SendUnrealEvent('Jason', 'EyesClosed');
    SendUnrealEvent('Jason', 'IgnoreSearchRequest');
    SendUnrealEvent('Sebastien', 'EyesClosed');
    SendUnrealEvent('Sebastien', 'IgnoreSearchRequest');
    SendUnrealEvent('Yoshimitsu', 'IgnoreSearchRequest');
    SendUnrealEvent('Taro', 'IgnoreSearchRequest');
    SendUnrealEvent('Toyo', 'IgnoreSearchRequest');
    SendUnrealEvent('Sada', 'IgnoreSearchRequest');
    SendUnrealEvent('Toyo', 'EyesClosed');
    SendUnrealEvent('Toyo', 'NoHearing');
    SendUnrealEvent('Sada', 'EyesClosed');
    SendUnrealEvent('Sada', 'NoHearing');
    SendUnrealEvent('Otomo', 'EyesClosed');
    SendUnrealEvent('Otomo', 'NoHearing');
    SendUnrealEvent('Yukio', 'EyesClosed');
    SendUnrealEvent('Yukio', 'NoHearing');
    SendUnrealEvent('Ringo', 'EyesClosed');
    SendUnrealEvent('Ringo', 'NoHearing');
    SendUnrealEvent('Zen', 'EyesClosed');
    SendUnrealEvent('Zen', 'NoHearing');
    SendUnrealEvent('Tomo', 'EyesClosed');
    SendUnrealEvent('Tomo', 'NoHearing');
    SendUnrealEvent('Fujita', 'Unstressable');
    SendUnrealEvent('kim', 'Unstressable');
    End();
GuardsLethal:
    Log("After capture guards using lethal");
    SendUnrealEvent('Yasuo', 'LethalWeapon');
    SendUnrealEvent('Mamoru', 'LethalWeapon');
    SendUnrealEvent('Hoshi', 'LethalWeapon');
    SendUnrealEvent('Botan', 'LethalWeapon');
    SendUnrealEvent('Haru', 'LethalWeapon');
    SendUnrealEvent('Tetsuo', 'LethalWeapon');
    SendUnrealEvent('Akira', 'LethalWeapon');
    End();
GarageSecurity:
    Log("When Sam opens the garage door.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).GarageOpened, PEDOT_Equal, 1, 'TheEndSecurity');
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).GarageOpened, 1, PEDVMT_SetTo);
    SendUnrealEvent('GarageSesame', 'Toggle');
    SendUnrealEvent('CollGarage', 'Toggle');
    SendUnrealEvent('TagGarageLite', 'Toggle');
    SendUnrealEvent('FakeInvestig', 'Toggle');
    TriggerDynamicEvent('GarageDoorOpens');
    End();
ServersSinkSecurity:
    Log("When Sam gets detected in the central servers area.");
    CheckVariables(SinkersHacked, PEDOT_Equal, 1, 'TheEndSecurity');
    CheckVariables(Sank, PEDOT_Equal, 1, 'TheEndSecurity');
    ChangeVariableValue(Sank, 1, PEDVMT_SetTo);
    SendUnrealEvent('ServerMoverA', 'Toggle');
    SendUnrealEvent('ServerMoverB', 'Toggle');
    SendUnrealEvent('ServerMoverC', 'Toggle');
    TriggerDynamicEvent('ServersSink');
    End();
SinkHackSurface:
    Log("Sam hacks the retinal scanner.");
    CheckVariables(Sank, PEDOT_Equal, 0, 'SinkHackSurfaceCon');
    SendUnrealEvent('ServerMoverA', 'Toggle');
    SendUnrealEvent('ServerMoverB', 'Toggle');
    SendUnrealEvent('ServerMoverC', 'Toggle');
    ChangeVariableValue(Sank, 0, PEDVMT_SetTo);
    ChangeVariableValue(SinkersHacked, 1, PEDVMT_SetTo);
    TriggerDynamicEvent('ServersSurface');
    End();
SinkHackSurfaceCon:
    Log("Sam hacks the retinal scanner.");
    ChangeVariableValue(SinkersHacked, 1, PEDVMT_SetTo);
    End();
NormalSinkSurface:
    Log("Toggles surfacing the servers");
    CheckVariables(SinkersHacked, PEDOT_Equal, 1, 'TheEndSecurity');
    SendUnrealEvent('ServerMoverA', 'Toggle');
    SendUnrealEvent('ServerMoverB', 'Toggle');
    SendUnrealEvent('ServerMoverC', 'Toggle');
    CheckVariables(Sank, PEDOT_Equal, 0, 'NormalSinkSurfaceFlag');
    ChangeVariableValue(Sank, 0, PEDVMT_SetTo);
    TriggerDynamicEvent('ServersSurface');
    End();
NormalSinkSurfaceFlag:
    Log("Toggles the right flag");
    ChangeVariableValue(Sank, 1, PEDVMT_SetTo);
    End();
PressRoomBaseAlertAI:
    Log("Base Alert guys in press room AI call");
    SendUnrealEvent('Raidon', 'IgnoreSearchRequest');
    SendUnrealEvent('Masakazu', 'IgnoreSearchRequest');
    End();
PressCamOut:
    Log("When the press room cam gets turned off.");
    SendUnrealEvent('Presscam', 'Deactivate');
    End();
WaterfallToggle:
    Log("toggleWaterfall effect");
    CheckVariables(WaterFallIsRunning, PEDOT_Equal, 1, 'WaterfallToggleOff');
    ChangeVariableValue(WaterFallIsRunning, 1, PEDVMT_SetTo);
    SendUnrealEvent('WaterWallB', 'Toggle');
    Sleep(1);
    SendUnrealEvent('Emitter', 'Activate');
    SendUnrealEvent('EmitWaterFallC', 'Activate');
    SendUnrealEvent('EmitWaterFallD', 'Activate');
    End();
WaterfallToggleOff:
    Log("toggleWaterfall effect off");
    ChangeVariableValue(WaterFallIsRunning, 0, PEDVMT_SetTo);
    SendUnrealEvent('WaterWallB', 'Toggle');
    Sleep(1);
    SendUnrealEvent('Emitter', 'Deactivate');
    SendUnrealEvent('EmitWaterFallC', 'Deactivate');
    SendUnrealEvent('EmitWaterFallD', 'Deactivate');
    End();
LobbyLightsToggle:
    Log("When the lights pattern changes in the lobby.");
    CheckVariables(LightPatternOn, PEDOT_Equal, 1, 'LobbyLightsToggleB');
    SendUnrealEvent('LobbyNight', 'Toggle');
    ChangeVariableValue(LightPatternOn, 1, PEDVMT_SetTo);
    End();
LobbyLightsToggleB:
    Log("When the lights pattern changes in the lobby.");
    SendUnrealEvent('LobbyNight', 'Toggle');
    ChangeVariableValue(LightPatternOn, 0, PEDVMT_SetTo);
    End();
LobbyLightsToggleNight:
    Log("When the lights pattern changes in the lobby from pattern");
    CheckVariables(LightPatternOn, PEDOT_Equal, 0, 'TheEndSecurity');
    SendUnrealEvent('LobbyNight', 'Toggle');
    ChangeVariableValue(LightPatternOn, 0, PEDVMT_SetTo);
    End();
ServerCode:
    Log("When Sam gets the server code.");
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Security", "Note_0002L");
    SendUnrealEvent('ServerKeypad', 'event_ShowCode');
    End();
ServerInfo:
    Log("When Sam finds info about the servers.");
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Security", "Note_0005L");
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Security", "Note_0004L");
    End();
MedNote:
    Log("When Sam finds out where the medkit is placed.");
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Security", "Note_0003L");
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Security", "Note_0006L");
    End();
PowerToggleEsc:
    Log("Toggles the escalator going on or off");
    SendUnrealEvent('PowerEsc', 'Toggle');
    End();
WarRoomDoorsSecurity:
    Log("When Sam unlocks the war room access.");
    SendUnrealEvent('WarRoomMotionB', 'Activate');
    SendPatternEvent('SamGen', 'SamGenericsObjective');
    End();
ElevSecurity:
    Log("When Sam uses the elevator.");
    Sleep(45);
	SoundActors[0].PlaySound(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_050_01Shu', SLOT_SFX);
    Sleep(6);
	SoundActors[2].PlaySound(Sound'SCX_Machine.Play_Sfx_LightHouse_Off_1', SLOT_SFX);
    Sleep(1);
    SendUnrealEvent('BoxISDFElev', 'Deactivate');
    SendUnrealEvent('BottomElevGrate', 'UnCol');
    SendUnrealEvent('BottomElevGrate', 'Toggle');
    ShakeCamera(4000, 100000, 30000);
    SendPatternEvent('SamGen', 'SamGenericsFrustrated');
    End();
ElevDoorAccess:
    Log("When Sam has done all his objectives and is ready to go further down.");
    SendUnrealEvent('BoxISDFElev', 'Activate');
    End();
ISDFSurpriseSecurity:
    Log("Ceiling turret pop out.");
    CheckVariables(TurretCameOut, PEDOT_Equal, 1, 'TheEndSecurity');
    ChangeVariableValue(TurretCameOut, 1, PEDVMT_SetTo);
    SendUnrealEvent('SurpriseHatchA');
    SendUnrealEvent('SurpriseHatchB');
    SendUnrealEvent('SurpriseTurret', 'Activate');
    End();
TunnelLasersOff:
    Log("TunnelLasersOff");
    SendUnrealEvent('TunnelIRa', 'Deactivate');
    Sleep(0.1);
    SendUnrealEvent('TunnelIRb', 'Deactivate');
    Sleep(0.1);
    SendUnrealEvent('TunnelIRc', 'Deactivate');
    Sleep(0.1);
    SendUnrealEvent('TunnelIRd', 'Deactivate');
    Sleep(0.1);
    SendUnrealEvent('TunnelIRe', 'Deactivate');
    Sleep(0.1);
    SendUnrealEvent('TunnelIRf', 'Deactivate');
    Sleep(0.1);
    SendUnrealEvent('TunnelIRg', 'Deactivate');
    Sleep(0.1);
    SendUnrealEvent('TunnelIRh', 'Deactivate');
    End();
RadarBeepSec:
    Log("RadarBeepSec");
	SoundActors[1].PlaySound(Sound'SCX_Electronic.Play_Sfx_PortableRadar_1', SLOT_SFX);
    End();
ISDFLastDoorSecurity:
    Log("Door opening after C4 charge explodes.");
    SendPatternEvent('Mis', 'CancelMissile');
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).ISDFserversOUT, 1, PEDVMT_SetTo);
    SendUnrealEvent('Guide', 'Toggle');
    SendUnrealEvent('PanelEmitA', 'Deactivate');
    SendUnrealEvent('ISDFDisplayFakeLight', 'Deactivate');
	SoundActors[1].PlaySound(Sound'SCX_Electronic.Stop_Sfx_PortableRadar_1', SLOT_SFX);
    SendUnrealEvent('Sada', 'EyesOpened');
    SendUnrealEvent('Sada', 'NormalHearing');
    SendUnrealEvent('Toyo', 'EyesOpened');
    SendUnrealEvent('Toyo', 'NormalHearing');
    SendUnrealEvent('ISDFLASTDOORB', 'Toggle');
    SendUnrealEvent('ISDFLASTDOORA', 'Toggle');
    SendUnrealEvent('SurpriseTurret', 'Deactivate');
    SendUnrealEvent('TurretCeilingB', 'Deactivate');
    SendUnrealEvent('DeadItSensor', 'Deactivate');
    Sleep(0.50);
    SendPatternEvent('Rush', 'MilestoneEliteLastRush');
    End();
FinalGrateASecurity:
    Log("When Sam opens the grate near Otomo.");
    SendUnrealEvent('OtomoSensor', 'Activate');
    SendUnrealEvent('BackOtomoSensor', 'Activate');
    End();
TheEndSecurity:
    Log("Patterns are sent to end.");
    End();
PEDEnd:
    End();
}

