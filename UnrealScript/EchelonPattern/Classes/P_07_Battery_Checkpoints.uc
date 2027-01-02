//=============================================================================
// P_07_Battery_Checkpoints
//=============================================================================
class P_07_Battery_Checkpoints extends EPattern;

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
SamInsideVolume:
    Log("This label flags a variable saying that Sam is inside the volume.");
    ChangeVariableValue(V07_Battery(Level.VarObject).SamInsideVolume, 1, PEDVMT_SetTo);
    End();
SamOutsideVolume:
    Log("This label flags a variable saying that Sam is outside the volume.");
    ChangeVariableValue(V07_Battery(Level.VarObject).SamInsideVolume, 0, PEDVMT_SetTo);
    End();
TimerCheckPoint:
    Log("This checkpoint is for Sam's extraction sequence. This checkpoint will trigger Lamberts final farewell.");
    CheckVariables(V07_Battery(Level.VarObject).TimerHasBegun, PEDOT_Equal, 0, 'EndThisPattern');
    ChangeVariableValue(V07_Battery(Level.VarObject).PassedThroughTimerCheckpoint, 1, PEDVMT_SetTo);
EndThisPattern:
    End();
PEDEnd:
    End();
}

