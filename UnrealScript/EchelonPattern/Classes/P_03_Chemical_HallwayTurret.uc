//=============================================================================
// P_03_Chemical_HallwayTurret
//=============================================================================
class P_03_Chemical_HallwayTurret extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int DoorsOpened;
var int TurretSystemActive;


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

    strOutput = strOutput @ "DoorsOpened =" @ DoorsOpened $ "LINE_BREAK";
    strOutput = strOutput @ "TurretSystemActive =" @ TurretSystemActive $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    if (!bInit)
    {
		bInit = true;
    DoorsOpened = 0;
    TurretSystemActive = 1;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartHallwayTurretPattern:
    Log("This pattern control the open and close states of the turret.");
OpenTurretDoors:
    Log("");
    CheckVariables(DoorsOpened, PEDOT_Equal, 1, 'StopHallwayTurretPattern');
    ChangeVariableValue(DoorsOpened, 1, PEDVMT_SetTo);
    SendUnrealEvent('Mover_TurretCorridor_TurretDoors');
    End();
ToggleTurretActivation:
    Log("Toggle Turret Activation");
    CheckVariables(TurretSystemActive, PEDOT_Equal, 1, 'DectivateTurret');
    CheckVariables(TurretSystemActive, PEDOT_Equal, 0, 'ActivateTurret');
ActivateTurret:
    Log("Activate Turret");
    ChangeVariableValue(TurretSystemActive, 1, PEDVMT_SetTo);
    SendUnrealEvent('EIRSensor_Turret', 'Activate');
    SendUnrealEvent('Mover_TurretCorridor_TurretDoors');
    End();
DectivateTurret:
    Log("Deactivate Turret");
    ChangeVariableValue(TurretSystemActive, 0, PEDVMT_SetTo);
    SendUnrealEvent('EIRSensor_Turret', 'Deactivate');
    SendUnrealEvent('Mover_TurretCorridor_TurretDoors');
    End();
StopHallwayTurretPattern:
    Log("");
    End();
PEDEnd:
    End();
}

