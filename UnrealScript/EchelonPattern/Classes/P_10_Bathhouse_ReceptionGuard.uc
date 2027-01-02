//=============================================================================
// P_10_Bathhouse_ReceptionGuard
//=============================================================================
class P_10_Bathhouse_ReceptionGuard extends EPattern;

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
        if (P.name == 'EDisplaceBodyguard2')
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
StartReceptionGuardPattern:
    Log("This pattern handles the behaviour of the guard at the reception desk.");
    Goal_Set(1, GOAL_Wait, 'SitOnChair', 9, Vect(2248.154297, 1655.768311, -408.000000), , 'EChair_Reception_Chair_01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Sleep(15 + FRand() * (25 - 15));
    ResetGoals(1, '');
    JumpRandom('StartLongPatrol', 0.50, 'StartShortPatrol', 1.00, , , , , ,);
StartLongPatrol:
    Goal_Default(1, GOAL_Patrol, 'Patrol_01', 9, , , , 'Reception_DG_Patrol_01');
    End();
StartShortPatrol:
    Goal_Default(1, GOAL_Patrol, 'Patrol_02', 9, , , , 'Reception_DG_Patrol_03');
    End();
PEDEnd:
    End();
}

