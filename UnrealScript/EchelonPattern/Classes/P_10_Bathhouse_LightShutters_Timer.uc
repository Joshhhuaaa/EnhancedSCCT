//=============================================================================
// P_10_Bathhouse_LightShutters_Timer
//=============================================================================
class P_10_Bathhouse_LightShutters_Timer extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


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
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartLightShuttersTimerPattern:
    Log("This pattern handles the timer for the light shutters. It checks if Sam has been away long enough to justify a pattern change.");
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).UpdateLightShuttersPattern, 0, PEDVMT_SetTo);
    Sleep(260);
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).UpdateLightShuttersPattern, 1, PEDVMT_SetTo);
StopLightShuttersTimerPattern:
    Log("");
    End();
QuitCheckingPattern:
    Log("");
    SendUnrealEvent('X10_Shutters01', 'Activate');
    SendUnrealEvent('X10_Shutters02', 'Activate');
    SendUnrealEvent('X10_Shutters03', 'Activate');
    SendUnrealEvent('X10_Shutters04', 'Activate');
    End();
PEDEnd:
    End();
}

