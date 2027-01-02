//=============================================================================
// P_01_Panama_SecurityRoom02
//=============================================================================
class P_01_Panama_SecurityRoom02 extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_CHANGED_MALFUNCTIONING:
            EventJump('GoCheckOutSide');
            break;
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
        if (P.name == 'EPanamianSoldier3')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier6')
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
GoCheckOutSide:
    Log("GoCheckOutSide");
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(4454.116211, -9584.009766, 714.000000), , 'SecFloorGoLookOutSidePoint1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'LookStNmBB2_Left', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'LookStNmBB2_Left', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'FirstSeq', 5, , , , , 'LookStNmFB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'FirstSeq');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(4445.089844, -9859.136719, 714.000000), , 'SecFloorGoLookOutSidePoint2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'SecSeq', 8, , , , , 'ReacStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'SecSeq');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(4953.000000, -8036.000000, 714.000000), , 'MoveToPointBeforePatrol', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(1, GOAL_Anim, 'ThirdSeq', 1, , , , , 'ReacStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'ThirdSeq');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(4492.000000, -8974.000000, 714.000000), , 'SecFloorGoLookOutSidePoint4', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'WaitStNmFd2_Yawn', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    End();
SecutityMen2GoPatrolCorridor:
    Log("SecutityMen2GoPatrolCorridor");
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'BodyGuardPatrol2');
    Goal_Set(2, GOAL_MoveTo, 'MoveToBeforPatrol', 9, Vect(4953.000000, -8036.000000, 714.000000), , 'MoveToPointBeforePatrol', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 2, , 'MoveToBeforPatrol');
    End();
PEDEnd:
    End();
}

