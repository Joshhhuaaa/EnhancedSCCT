//=============================================================================
// P_10_Bathhouse_RestaurantDesk
//=============================================================================
class P_10_Bathhouse_RestaurantDesk extends EPattern;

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
        if (P.name == 'EDisplaceBodyguard0')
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
StartRestaurantDeskPattern:
    Log("This pattern controls the behaviour of the guard at the restaurant front desk.");
SitAndWait:
    Goal_Default(1, GOAL_Wait, 'Guard01_Wait01', 9, Vect(777.058228, 2348.921387, -438.000000), , 'EGameplayObject_Reception_Chair_01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(15 + FRand() * (20 - 15));
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Patrol, 'Guard01_Patrol01', 9, , , , 'Restaurant_DG_Patrol_Desk');
    End();
PatrolCompleted:
    Log("Guard 01 Patrol Completed");
    Jump('SitAndWait');
    End();
PEDEnd:
    End();
}

