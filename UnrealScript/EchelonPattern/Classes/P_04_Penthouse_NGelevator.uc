//=============================================================================
// P_04_Penthouse_NGelevator
//=============================================================================
class P_04_Penthouse_NGelevator extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int First_Check;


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

    strOutput = strOutput @ "First_Check =" @ First_Check $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EUSNationalGuardSoldier5')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    First_Check = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with the National Guard standing in front of the elevator in the Helipad");
    Log("This label is launched when the elevator door is opened");
GetIn:
    Log("***************************** The NG goes inside the elevator *********************");
    End();
    CheckVariables(First_Check, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(First_Check, 1, PEDVMT_SetTo);
    Goal_Default(1, GOAL_Wait, '1', 8, Vect(9340.861328, 2461.870605, 4776.000000), , 'EInfoPoint_BA_Peter', , 'FixxStNmTh0', , 3, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , '1');
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Patrol, '666', 9, , , , 'Local_elevator');
End:
    End();
PEDEnd:
    End();
}

