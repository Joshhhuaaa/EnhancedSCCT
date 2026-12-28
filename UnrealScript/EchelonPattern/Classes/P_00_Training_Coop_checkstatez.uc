//=============================================================================
// P_00_Training_Coop_checkstatez
//=============================================================================
class P_00_Training_Coop_checkstatez extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int lightoff;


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

    strOutput = strOutput @ "lightoff =" @ lightoff $ "LINE_BREAK";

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
    lightoff = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartMapCloseLasers:
    Log("Closes the lasers at the dual rappelling section at the start of the map");
    End();
EnableLasers:
    Log("Opens the lasers at the dual rappelling section");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_07');
    End();
CloseLaser:
    Log("We close the lasers when the players use the switch on the wall after the Tomoe Nage");
    SendUnrealEvent('EIRSensor4', 'deactivate');
    SendUnrealEvent('EIRSensor5', 'deactivate');
    Sleep(0.2);
    SendUnrealEvent('EIRSensor6', 'deactivate');
    SendUnrealEvent('EIRSensor7', 'deactivate');
    Sleep(0.2);
    SendUnrealEvent('EIRSensor8', 'deactivate');
    SendUnrealEvent('EIRSensor9', 'deactivate');
    Sleep(0.2);
    SendUnrealEvent('EIRSensor11', 'deactivate');
    SendUnrealEvent('EIRSensor10', 'deactivate');
    Sleep(0.2);
    SendUnrealEvent('EIRSensor', 'deactivate');
    SendUnrealEvent('SensorI', 'deactivate');
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_04_Check');
    End();
DeactivateLasers:
    Log("Deactivate the lasers in the small room");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_05_Done');
    SendUnrealEvent('SensorA', 'deactivate');
    SendUnrealEvent('SensorB', 'deactivate');
    SendUnrealEvent('SensorC', 'deactivate');
    SendUnrealEvent('SensorF', 'deactivate');
    SendUnrealEvent('SensorE', 'deactivate');
    SendUnrealEvent('SensorD', 'deactivate');
    SendUnrealEvent('SensorL', 'deactivate');
    SendUnrealEvent('SensorK', 'deactivate');
    SendUnrealEvent('SensorJ', 'deactivate');
    SendUnrealEvent('SensorG', 'deactivate');
    SendUnrealEvent('SensorH', 'deactivate');
    SendUnrealEvent('SensorI', 'deactivate');
StopPattern:
    End();
PEDEnd:
    End();
}

