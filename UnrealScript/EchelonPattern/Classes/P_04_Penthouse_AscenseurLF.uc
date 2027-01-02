//=============================================================================
// P_04_Penthouse_AscenseurLF
//=============================================================================
class P_04_Penthouse_AscenseurLF extends EPattern;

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
        if (P.name == 'EAIGenericNPC15')
            Members[1] = P.controller;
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
    Log("this pattern deals with the elevator of the penthouse");
Elevator_Status:
    Log("********************************************************************Check if the elevator is repaired or not*****************************************************");
    CheckVariables(V04_Penthouse(Level.VarObject).elevator_repaired, PEDOT_Equal, 1, 'Elevator_open');
Elevator_closed:
    Log("******************************************************Elevator not repaired : Doors are closed****************************************************************************");
    End();
Elevator_open:
    Log("****************************************************Elevator has been repaired : Doors are open********************************************************************");
    SendUnrealEvent('portes2');
    End();
    Log("This label deals with the elevator status ");
Elevator_repaired:
    Log("*********************************************************************the employe has finished his work*********************************************************************");
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(4811.000000, -285.000000, 4362.000000), 'EGameplayObjectPattern', 'Rob_Rest', , 'LeanStNmAA1', , 1000000, MOVE_NotSpecified, , MOVE_NotSpecified);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).elevator_repaired, 1, PEDVMT_SetTo);
    WaitForGoal(GOAL_Wait, 1, , '1');
    End();
PEDEnd:
    End();
}

