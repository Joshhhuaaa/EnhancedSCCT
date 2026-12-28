//=============================================================================
// P_09_SeoulTwo_SKAlley
//=============================================================================
class P_09_SeoulTwo_SKAlley extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int SKalley_on;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[2])
                EventJump('SKpatrol');
            else if (TriggerActor == Members[1])
                EventJump('NK_patrol');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[2])
                EventJump('SKpatrol');
            else if (TriggerActor == Members[1])
                EventJump('NK_patrol');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "SKalley_on =" @ SKalley_on $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ESouthKoreanSoldier0')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier7')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier5')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier6')
            Members[4] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger1')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    SKalley_on = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("this controls the SK in the resteraunt alley");
SK_Alley_on:
    Log("this turns on our SK friend in the alley");
    SendPatternEvent('SKSoundEFX', 'start_soundfight');
    SendUnrealEvent('Smoke2');
    SendUnrealEvent('SKSol_Jin', 'NormalHearing');
    SendUnrealEvent('SKSol_Jin', 'EyesOpened');
    Teleport(1, 'sk_telep', false, false,);
    Teleport(2, 'nk_teleport', false, false,);
    Goal_Default(1, GOAL_Wait, '111', 1, Vect(-1628.315552, 1789.958740, 738.000000), 'sk_look', 'skmove1', , , , 1, MOVE_StandWalkSearchStressed, , MOVE_CrouchWalk, 0.2);
    Goal_Default(2, GOAL_Wait, '656', 1, Vect(-1746.000000, 1387.000000, 732.000000), 'nk_look', 'nk_move', , , , , MOVE_StandJog, , MOVE_StandJog, 0.2);
    Goal_Set(2, GOAL_MoveTo, 'nkmove', 2, Vect(-1755.453857, 1381.590698, 732.000000), 'nk_look', 'nk_move', , , , , MOVE_StandJog, , , , , , , , , 1.000000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 2, 'enemy', 'nkmove');
    Log("goal waits reached");
    SetEnemy(1, 'NKtech_Chung');
enemy:
    SetEnemy(2, 'SKSol_Jin');
    Log("goals given  1");
    End();
SKpatrol:
    Log("starts sk patrol");
    ChangeNavigationMesh(1, 'Resteraunt_NavMesh', 'Sub_G3',);
    Log("SKSol Jin now on subg3 navmesh");
    Goal_Default(1, GOAL_Patrol, 'JinPatrol', 3, , , , 'sk_alley');
    End();
SKwait:
    Log("sends sk inside to drone");
    ChangeNavigationMesh(1, 'Resteraunt_NavMesh', 'Sub_G3',);
    Goal_Default(1, GOAL_Wait, 'MovingToSKGOAL', 4, Vect(-2136.996582, 908.359619, 722.000000), , 'skgoal', , , , 1, MOVE_StandWalkSearchStressed, , MOVE_StandWalkSearchStressed, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'MovingToSKGOAL');
    CheckVariables(V09_SeoulTwo(Level.VarObject).laptop_dead, PEDOT_Equal, 0, 'SKGoalAnim');
    Log("Everybody hates everybody (though Jung and Shing are lovers)");
SKGoalNoAnim:
    Goal_Default(1, GOAL_Wait, 'WaitNoAnim', 5, Vect(-2136.996582, 908.359619, 722.000000), , 'skgoal', , , , , MOVE_StandWalkSearchStressed, , MOVE_CrouchWalk, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'WaitNoAnim');
    End();
SKGoalAnim:
    Goal_Default(1, GOAL_Wait, 'WaitAnim', 5, Vect(-2136.996582, 908.359619, 722.000000), 'pc_focus', 'skgoal', , 'KbrdStNmFd2', , , MOVE_StandWalkSearchStressed, , MOVE_CrouchWalk, 0.7);
    End();
SKnewnav:
    Log("sets new nav mesh for sk");
    ChangeNavigationMesh(1, 'Resteraunt_NavMesh', 'Sub_G1',);
    End();
NK_patrol:
    Log("if SK is knocked out, NK patrols");
    Sleep(2 + FRand() * (4 - 2));
    ChangeNavigationMesh(2, 'Resteraunt_NavMesh', 'Sub_G3',);
    Goal_Default(2, GOAL_Patrol, 'nkpatrol', 1, , , , 'chung_patrol');
    End();
TheEndObjectives:
    Log("where patterns are sent to end");
    End();
PEDEnd:
    End();
}

