//=============================================================================
// P_03_Bank_LobbySecurity
//=============================================================================
class P_03_Bank_LobbySecurity extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int DoorsClosed;
var int FanWentOff;
var int KeypadGood;
var int VaultSprinklerOn;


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

    strOutput = strOutput @ "DoorsClosed =" @ DoorsClosed $ "LINE_BREAK";
    strOutput = strOutput @ "FanWentOff =" @ FanWentOff $ "LINE_BREAK";
    strOutput = strOutput @ "KeypadGood =" @ KeypadGood $ "LINE_BREAK";
    strOutput = strOutput @ "VaultSprinklerOn =" @ VaultSprinklerOn $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPanamianSoldier8')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier7')
            Members[2] = P.controller;
        if (P.name == 'EPanamianColonel1')
            Members[3] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'Mover0')
            SoundActors[0] = A;
        if (A.name == 'Mover1')
            SoundActors[1] = A;
    }

    if (!bInit)
    {
		bInit = true;
    DoorsClosed = 0;
    FanWentOff = 0;
    KeypadGood = 0;
    VaultSprinklerOn = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the lobby's security.");
BreakersOffLobbySecurity:
    Log("When the breakers have been switched off.");
    SendUnrealEvent('AutoOpenWindow', 'Toggle');
    SendPatternEvent('Comm', 'LockDoneCommunications');
    SendUnrealEvent('LobGrndLazzX', 'Activate');
    SendUnrealEvent('LobGrndLazzY', 'Activate');
    SendUnrealEvent('LobGrndLazzZ', 'Activate');
    SendUnrealEvent('LobGrndLazzAA', 'Activate');
    SendUnrealEvent('LobGrndLazzBB', 'Activate');
    SendUnrealEvent('LobGrndLazzCC', 'Activate');
    SendUnrealEvent('LobGrndLazzCCCC', 'Activate');
    SendUnrealEvent('LobGrndLazzBBBB', 'Activate');
    SendUnrealEvent('EEVRemindVol', 'Activate');
    End();
KeypadIsOnSecurity:
    Log("KeypadIsOnSecurity");
    CheckVariables(KeypadGood, PEDOT_Equal, 1, 'TheEndLobbySecurity');
    ChangeVariableValue(KeypadGood, 1, PEDVMT_SetTo);
    TriggerDynamicEvent('VPoffice');
    SendUnrealEvent('PowerBoxKeypad', 'Activate');
    SendUnrealEvent('SparkyA', 'Toggle');
    SendUnrealEvent('SparkyB', 'Toggle');
    End();
LasersOffLobbySecurity:
    Log("When Sam hacks the laptop to switch off the lobby lasers.");
    SendUnrealEvent('LobGrndLazzX', 'Deactivate');
    SendUnrealEvent('LobGrndLazzY', 'Deactivate');
    SendUnrealEvent('LobGrndLazzZ', 'Deactivate');
    SendUnrealEvent('LobGrndLazzAA', 'Deactivate');
    SendUnrealEvent('LobGrndLazzBB', 'Deactivate');
    SendUnrealEvent('LobGrndLazzCC', 'Deactivate');
    SendUnrealEvent('LobGrndLazzCCCC', 'Deactivate');
    SendUnrealEvent('LobGrndLazzBBBB', 'Deactivate');
    SendUnrealEvent('EEVRemindVol', 'Deactivate');
    End();
BreakerDoorGarden:
    Log("Door of breaker box opening");
    SendUnrealEvent('BrakerDoor', 'Toggle');
    End();
GoesToSleep:
    Log("Rodrigo is sleeping");
    SendUnrealEvent('Rodrigo', 'GoToSleep');
    End();
LobbyBaseAlertBarrAI:
    Log("When lobby goes on base alert, guys getting AI modif");
    SendUnrealEvent('Fonda', 'IgnoreSearchRequest');
    SendUnrealEvent('Gaspar', 'IgnoreSearchRequest');
    SendUnrealEvent('Rodrigo', 'IgnoreSearchRequest');
    SendUnrealEvent('Isidro', 'IgnoreSearchRequest');
    Jump('LobbyAccessDoors');
    End();
SecureBaseAlertBarrAI:
    Log("When secure goes on base alert, guys getting AI modif");
    SendUnrealEvent('Montegu', 'IgnoreSearchRequest');
    SendUnrealEvent('Salvador', 'IgnoreSearchRequest');
    End();
VaultBaseAlertBarrAI:
    Log("When vault goes on base alert, guys getting AI modif");
    SendUnrealEvent('Colon', 'IgnoreSearchRequest');
    SendUnrealEvent('Tajo', 'IgnoreSearchRequest');
    SendUnrealEvent('Hermano', 'IgnoreSearchRequest');
    CheckVariables(V03_Bank(Level.VarObject).AccessGranted, PEDOT_Equal, 0, 'TheEndLobbySecurity');
    SendUnrealEvent('ChargingVaultBarr', 'Toggle');
    End();
VaultSprinklers:
    Log("Vault Sprinklers Go On");
    CheckVariables(VaultSprinklerOn, PEDOT_Equal, 1, 'TheEndLobbySecurity');
    ChangeVariableValue(VaultSprinklerOn, 1, PEDVMT_SetTo);
    SendUnrealEvent('SprinkVa', 'Activate');
    End();
VaultSprinklersIsOn:
    Log("Vault Sprinklers Are On");
    ChangeVariableValue(VaultSprinklerOn, 1, PEDVMT_SetTo);
    End();
GotSecRoomCode:
    Log("Got the email, hence the code.");
    AddNote("Localization\\P_03_Bank", "P_03_Bank_LobbySecurity", "Note_0001L");
    SendUnrealEvent('GlassKeypad', 'event_ShowCode');
    End();
GotSecBoothsCode:
    Log("Got the email, so here's the code.");
    AddNote("Localization\\P_03_Bank", "P_03_Bank_LobbySecurity", "Note_0004L");
    SendUnrealEvent('BoothKeypad', 'event_ShowCode');
    SendUnrealEvent('SecKeypad', 'event_ShowCode');
    End();
GotMedicalLocation:
    Log("Got the info to where there are medkits.");
    AddNote("Localization\\P_03_Bank", "P_03_Bank_LobbySecurity", "Note_0003L");
    End();
CamShutDown:
    Log("Cameras shut down");
    SendUnrealEvent('CamSecretary', 'Deactivate');
    SendUnrealEvent('camside', 'Deactivate');
    SendUnrealEvent('camgarden', 'Deactivate');
    SendUnrealEvent('camreception', 'Deactivate');
    SendUnrealEvent('camsecbooth', 'Deactivate');
    SendUnrealEvent('camlobbyhall', 'Deactivate');
    SendUnrealEvent('camrear', 'Deactivate');
    SendUnrealEvent('camlounge', 'Deactivate');
    SendUnrealEvent('VaultCam', 'Deactivate');
    SendUnrealEvent('ScreenThangA', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangB', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangC', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangD', 'EVENT_Malfunction');
    SendUnrealEvent('monitorBB', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangE', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangF', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangG', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangH', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangI', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangJ', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangJJ', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangK', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangL', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangM', 'EVENT_Malfunction');
    SendUnrealEvent('MonitorAA', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangO', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangP', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangQ', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangR', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangS', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangT', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangU', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangV', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangW', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangX', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangY', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangZ', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangAA', 'EVENT_Malfunction');
    SendUnrealEvent('ScreenThangBB', 'EVENT_Malfunction');
    End();
OpenCageMoneySecurity:
    Log("Allows Sam to access the cash.");
    SendUnrealEvent('VaultMoneyCageGo', 'Toggle');
    SendUnrealEvent('MoneyDoorColl', 'Toggle');
    SendUnrealEvent('VaultSmalliDoor', 'Toggle');
    End();
LobbyAccessDoors:
    Log("When the lobby doors are getting closed after an alarm.");
    CheckVariables(DoorsClosed, PEDOT_Equal, 1, 'TheEndLobbySecurity');
    ChangeVariableValue(DoorsClosed, 1, PEDVMT_SetTo);
    SendUnrealEvent('BigLobbyDoorA');
    SendUnrealEvent('BigLobbyDoorB');
    ChangeObjectiveBeaconStatus("DoorsBeacon", false, , "", false);
    End();
SecurityFanOffSecurity:
    Log("When Sam deactivates the security fan.");
    CheckVariables(FanWentOff, PEDOT_Equal, 1, 'TheEndLobbySecurity');
    ChangeVariableValue(FanWentOff, 1, PEDVMT_SetTo);
    SendUnrealEvent('SecFan', 'Deactivate');
    SendPatternEvent('PresLasMic', 'FanOffPresOffLaserMic');
    SendUnrealEvent('FakeFanColl');
    End();
PresGoldSecurity:
    Log("When Sam opens the hidden safe.");
    SendUnrealEvent('PrezSafe');
    End();
DomeBreaks:
    Log("When the dome breaks");
    SendUnrealEvent('DomeOn', 'Toggle');
    SendUnrealEvent('DomeOff', 'Toggle');
    End();
CheeseAquired:
    Log("Sam found the cheese, so we give him a poutine recipe. That's right.");
    Log("GIVE OUT OF GAME RECIPE REWEARD HERE");
    End();
TheEndLobbySecurity:
    Log("Patterns end jump.");
    End();
PEDEnd:
    End();
}

