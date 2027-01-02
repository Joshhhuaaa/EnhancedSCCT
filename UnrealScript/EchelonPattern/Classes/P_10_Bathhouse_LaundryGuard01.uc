//=============================================================================
// P_10_Bathhouse_LaundryGuard01
//=============================================================================
class P_10_Bathhouse_LaundryGuard01 extends EPattern;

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
        if (P.name == 'EDisplaceBodyguard6')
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
StartLaundryGuard01Pattern:
    Log("This pattern controls the behaviour of the guard01 in the Laundry area.");
    CheckAlertLevel(3, 'StopLaundryGuard01Pattern');
SitAndWait:
    Goal_Default(1, GOAL_Wait, 'Guard01_Wait01', 9, Vect(1053.000000, 4378.000000, -775.000000), , 'EChair_Laundry_Chair01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(15 + FRand() * (20 - 15));
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Patrol, 'Guard01_Patrol01', 9, , , , 'Laundry_DG_Patrol_01');
    End();
PatrolCompleted:
    Log("Guard 01 Patrol Completed");
    Jump('SitAndWait');
StopLaundryGuard01Pattern:
    Log("");
    End();
PEDEnd:
    End();
}

