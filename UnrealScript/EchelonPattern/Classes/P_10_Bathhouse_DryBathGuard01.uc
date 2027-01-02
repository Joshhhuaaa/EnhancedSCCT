//=============================================================================
// P_10_Bathhouse_DryBathGuard01
//=============================================================================
class P_10_Bathhouse_DryBathGuard01 extends EPattern;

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
        if (P.name == 'EDisplaceSoldier7')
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
StartDryBathGuard01Pattern:
    Log("This pattern controls the behaviour of the guard01 in the Dry bath.");
SitAndWait:
    Goal_Default(1, GOAL_Wait, 'Guard01_Wait01', 9, Vect(1104.000000, 6243.000000, -411.000000), , 'EChair_PublicBaths_SmallBathChair01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(15 + FRand() * (20 - 15));
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Patrol, 'Guard01_Patrol01', 9, , , , 'PublicBaths_DG_Patrol_02');
    End();
PatrolCompleted:
    Log("Guard 01 Patrol Completed");
    Jump('SitAndWait');
    End();
PEDEnd:
    End();
}

