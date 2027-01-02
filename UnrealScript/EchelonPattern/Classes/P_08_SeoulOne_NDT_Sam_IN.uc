//=============================================================================
// P_08_SeoulOne_NDT_Sam_IN
//=============================================================================
class P_08_SeoulOne_NDT_Sam_IN extends EPattern;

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
    Log("Is Sam IN or OUT");
C4_Sam_IN:
    Log("(NDT_Sam_IN) => Sam is IN the communication room");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Sam_IN, 1, PEDVMT_SetTo);
    End();
C4_Sam_OUT:
    Log("(NDT_Sam_IN) => Sam is OUT of the communication room");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Sam_IN, 0, PEDVMT_SetTo);
    End();
Elevator_Sam_IN:
    Log("(NDT_Sam_IN) => Sam is IN the elevator");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Sam_IN_elevator, 1, PEDVMT_SetTo);
    End();
Elevator_Sam_OUT:
    Log("(NDT_Sam_IN) => Sam is OUT of the elevator");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Sam_IN_elevator, 0, PEDVMT_SetTo);
    End();
C4_door_opened:
    Log("(NDT_Sam_IN) => C4 door opened !");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).C4_door_opened, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

