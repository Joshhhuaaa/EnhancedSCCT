//=============================================================================
// P_08_SeoulOne_Check_Elevator
//=============================================================================
class P_08_SeoulOne_Check_Elevator extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier4')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier5')
            Members[2] = P.controller;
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
    Log("(Check_elevator) => Check if NPC are in elevator or not");
Kwan_IN:
    Log("(Check_elevator) => Kwan in the elevator");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Kwan_IN, 1, PEDVMT_SetTo);
    End();
Kwan_OUT:
    Log("(Check_elevator) => Kwan out of the elevator");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Kwan_IN, 0, PEDVMT_SetTo);
    End();
Sun_IN:
    Log("(Check_elevator) => Sun in the elevator");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Sun_IN, 1, PEDVMT_SetTo);
    End();
Sun_OUT:
    Log("(Check_elevator) =>Sun out of the elevator");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Sun_IN, 0, PEDVMT_SetTo);
    End();
Door_OPENED:
    Log("(Check_elevator) => Elevator door opened");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elev_door_opened, 1, PEDVMT_SetTo);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elev_door_first_opening, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

