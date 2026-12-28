//=============================================================================
// P_07_Battery_InteractiveObjects
//=============================================================================
class P_07_Battery_InteractiveObjects extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Mover.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ForkliftEastUp;
var int ForkliftWestUp;
var int SamHackedElevator;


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

    strOutput = strOutput @ "ForkliftEastUp =" @ ForkliftEastUp $ "LINE_BREAK";
    strOutput = strOutput @ "ForkliftWestUp =" @ ForkliftWestUp $ "LINE_BREAK";
    strOutput = strOutput @ "SamHackedElevator =" @ SamHackedElevator $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject75')
            SoundActors[0] = A;
        if (A.name == 'Mover0')
            SoundActors[1] = A;
        if (A.name == 'Mover12')
            SoundActors[2] = A;
        if (A.name == 'SM_EmergencyExit_BAT_1')
            SoundActors[3] = A;
    }

    if (!bInit)
    {
		bInit = true;
    ForkliftEastUp = 0;
    ForkliftWestUp = 0;
    SamHackedElevator = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("MECHNICAL OBJECTS");
ForkliftEast:
    Log("This pattern makes the forklift in the EAST BAY go up and down.");
    CheckVariables(ForkliftEastUp, PEDOT_Equal, 1, 'ForkliftEastDwn');
    ChangeVariableValue(ForkliftEastUp, 1, PEDVMT_SetTo);
    SendUnrealEvent('ForkliftEast');
    SendUnrealEvent('EastForkliftHack', 'Interaction_Deactivate');
    TriggerDynamicEvent('ForkliftEast');
    End();
ForkliftEastDwn:
    TriggerDynamicEvent('ForkliftEastDwn');
    SendUnrealEvent('ForkliftEast');
    TriggerDynamicEvent('ForkliftEastDisable');
    End();
ForkliftWest:
    Log("This pattern makes the forklift in the WEST BAY go up and down.");
    CheckVariables(ForkliftWestUp, PEDOT_Equal, 1, 'ForkliftWestDwn');
    ChangeVariableValue(ForkliftWestUp, 1, PEDVMT_SetTo);
    SendUnrealEvent('ForkliftWest');
    SendUnrealEvent('WestForkliftHack', 'Interaction_Deactivate');
    TriggerDynamicEvent('ForkliftWest');
    End();
ForkliftWestDwn:
    TriggerDynamicEvent('ForkliftWest');
    SendUnrealEvent('ForkliftWest');
    TriggerDynamicEvent('ForkliftWestDisable');
    End();
ElevatorUp:
    Log("This pattern makes the elevator go up.");
    CheckVariables(SamHackedElevator, PEDOT_Equal, 1, 'ElevatorGoUp');
    ChangeVariableValue(SamHackedElevator, 1, PEDVMT_SetTo);
    SendUnrealEvent('ElevatorPowerBox', 'Activate');
    SendUnrealEvent('ElevatorKeyPadPowerBox', 'Deactivate');
ElevatorGoUp:
    SendUnrealEvent('TopFloor', 'Activate');
    TriggerDynamicEvent('DeactivateElevLadder');
    SendPatternEvent('GPlayGuardPost', 'SearchElevator');
    End();
ElevatorDown:
    Log("This pattern makes the elevator go down.");
    SendUnrealEvent('EVolume', 'Deactivate');
    Sleep(2);
    SendUnrealEvent('BottomFloor', 'Activate');
    TriggerDynamicEvent('ActivateElevLadder');
    SendPatternEvent('GPlayGuardPost', 'TrappedInsideElevator');
    End();
EastBatteryGate:
    Log("This pattern makes the East Battery Blast Door go up and down.");
    SendUnrealEvent('MissileBayInterro', 'Deactivate');
    SendUnrealEvent('EastBatteryGate', 'Activate');
    SendUnrealEvent('Jason', 'Activate');
    Sleep(1);
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.Play_Sfx_07Missile_Launch_1', SLOT_SFX, 0.0f, FADE_LINEAR, 119.9f, true);
    Sleep(5);
    SendPatternEvent('Emitters', 'Missile');
    SendPatternEvent('Timers', 'HideMissileTimer');
    SendUnrealEvent('MissileAway');
    SendPatternEvent('Objectives', 'MissileLaunched');
    End();
LauncherPanel:
    Log("This pattern makes the launcher panel open.");
    ChangeVariableValue(V07_Battery(Level.VarObject).LauncherPanelOpen, 1, PEDVMT_SetTo);
    SendPatternEvent('Communications', 'PanelOpened');
    End();
MissileCrane:
    Log("This pattern makes the missile move.");
    SendPatternEvent('Timers', 'LoadingBayLedge');
    SendUnrealEvent('Missile');
	SoundActors[1].PlaySound(Sound'SCX_Mover.Play_Sfx_07_MissileSlide_Start', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Sleep(0.7);
	SoundActors[1].PlaySound(Sound'SCX_Mover.Start_07_MissileSlide', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Sleep(58);
	SoundActors[1].PlaySound(Sound'SCX_Mover.Stop_07_MissileSlide', SLOT_SFX);
    End();
MissileTransport:
    Log("This pattern makes the missile move.");
MaintenancePlate:
    Log("This pattern opens the maintenace plate on the launcher.");
    ChangeVariableValue(V07_Battery(Level.VarObject).LauncherPanelOpen, 1, PEDVMT_SetTo);
    SendUnrealEvent('MaintenancePlate');
    End();
LoadingBayLights:
    Log("This pattern turns off the lights in the missile loading bay.");
    SendUnrealEvent('LoadingBayPowerBox', 'Deactivate');
    End();
    Log("COMPUTER E-MAILS");
OfficeEMail:
    Log("This pattern sends a Player Note from the Office E-Mail.");
    AddNote("Localization\\P_07_Battery", "P_07_Battery_InteractiveObjects", "Note_0001L");
    End();
GuardPostEMail:
    Log("This pattern sends a Player Note from the Office E-Mail.");
    AddNote("Localization\\P_07_Battery", "P_07_Battery_InteractiveObjects", "Note_0002L");
    End();
PEDEnd:
    End();
}

