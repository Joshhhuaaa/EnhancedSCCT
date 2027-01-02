//=============================================================================
// P_08_SeoulOne_NDT_Toilets
//=============================================================================
class P_08_SeoulOne_NDT_Toilets extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier3')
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
    Log("Describes the behavior of the soldier in the bathroom of NDT");
Wash_Check:
    Log("(NDT_Toilets) => Check if P10 completed");
    CheckVariables(V08_SeoulOne(Level.VarObject).P10_completed, PEDOT_Equal, 1, 'Wash_move');
    End();
Wash_move:
    Log("(NDT_Toilets) => Soldier moves toward sink");
    Goal_Set(1, GOAL_MoveTo, '50', 1, Vect(-6084.534180, -3573.601318, 108.000000), , , , , , , MOVE_StandWalk, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, 'Wash_start', '50');
Wash_start:
    Log("(NDT_Toilets) => Soldier starts washing his hands");
    Goal_Set(1, GOAL_Anim, '100', 1, , , , , 'Wash_StNmFd2_Debut', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'Wash_stop', '100');
    Goal_Set(1, GOAL_Wait, '110', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'Wash_StNmFd2_Cycle', , 15, MOVE_NotSpecified, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Anim, 1, 'Wash_stop', '110');
Wash_stop:
    Log("(NDT_Toilets) => Soldier stops washing his hands");
    Goal_Set(1, GOAL_Anim, '120', 1, , , , , 'Wash_StNmFd2_Fin', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'Wash_Mirror', '120');
Wash_Mirror:
    Log("(NDT_Toilets) => Soldier looks himself in mirror");
    Goal_Set(1, GOAL_Wait, '130', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'LookStNmFd1', , 5, MOVE_NotSpecified, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Anim, 1, 'Wash_Patrol', '130');
Wash_Patrol:
    Log("(NDT_Toilets) => Soldier starts patrolling");
    Goal_Set(1, GOAL_Patrol, '200', 1, , , , 'PAT_NDT_02');
    WaitForGoal(GOAL_Patrol, 1, 'THE_END_NDT_Toilets', '200');
    Goal_Set(1, GOAL_Patrol, '210', 1, , , , 'PAT_NDT_04');
    WaitForGoal(GOAL_Patrol, 1, 'THE_END_NDT_Toilets', '210');
    Goal_Default(1, GOAL_Wait, '220', 1, Vect(-4896.000000, -4024.000000, 108.000000), , , , , , , MOVE_StandWalk, , MOVE_StandWalk, 0.2);
THE_END_NDT_Toilets:
    Log("(NDT_Toilets) => THE END");
    End();
PEDEnd:
    End();
}

