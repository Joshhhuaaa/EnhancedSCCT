//=============================================================================
// P_10_Bathhouse_MassageServant
//=============================================================================
class P_10_Bathhouse_MassageServant extends EPattern;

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
        if (P.name == 'EJapaneseServant1')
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
StartMassageRoomServantPattern:
    Log("This pattern controls the behaviour of the servant in the massage room.");
CheckNPCState:
    Log("");
    CheckNPCState(1, 'StopMassageRoomServantPattern', NPCState_Dead);
    CheckNPCState(1, 'StopMassageRoomServantPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopMassageRoomServantPattern', NPCState_Grabbed);
SitAndWait:
    Goal_Default(1, GOAL_Wait, 'Guard01_Wait01', 9, Vect(544.000000, 7473.000000, -432.000000), , 'EChair_PublicBaths_MassageRoomServant', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(20 + FRand() * (30 - 20));
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Patrol, 'Guard01_Patrol01', 9, , , , 'PublicBaths_CMR_Patrol_01');
    End();
PatrolCompleted:
    Log("Guard 01 Patrol Completed");
    Jump('CheckNPCState');
StopMassageRoomServantPattern:
    Log("");
    End();
PEDEnd:
    End();
}

