//=============================================================================
// P_09_SeoulTwo_NDTroof
//=============================================================================
class P_09_SeoulTwo_NDTroof extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier1')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier2')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier3')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier0')
            Members[4] = P.controller;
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
Start:
    Log("this controls office roof start");
    CheckVariables(V09_SeoulTwo(Level.VarObject).office_roof_start, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).office_roof_start, 1, PEDVMT_SetTo);
    SendPatternEvent('RoofCom', 'Roof_Speech');
    SendPatternEvent('drone1', 'Start_Drone1b');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-4738.924316, -45.438255, 2716.000000), , 'Bo_GuardPoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Patrols:
    Log("this controls rthe roof patrols");
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    Goal_Default(1, GOAL_Patrol, '23', 1, , , , 'rooftop');
    Goal_Default(3, GOAL_Patrol, '12', 1, , , , 'lee_patrol');
    Goal_Default(2, GOAL_Patrol, '12', 1, , , , 'roof_bo_patrol');
    End();
bo_radar:
    Log("this is the animation for the radar tech on NDT");
    Goal_Set(2, GOAL_MoveTo, 'bo_go', 1, Vect(-4572.128418, 241.462372, 2716.000000), 'focus1', 'bo_go_here', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , 'bo_go');
    Goal_Set(2, GOAL_Anim, 'animone', 9, , 'focus1', , , 'KbrdStNmFd2', false, , , , , false, true, , false, , , , None, 10, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'animone');
    Goal_Set(2, GOAL_Anim, 'animtwo', 5, , 'focus1', , , 'PrsoStNmDD2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'animtwo');
    Goal_Set(2, GOAL_Anim, 'animthree', 3, , 'focus1', , , 'KbrdStNmFd2', false, , , , , false, true, , false, , , , None, 30, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '');
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'roof_bo_patrol');
    End();
wall_mine:
    Log("test for planting wallmine");
TheEndObjectives:
    Log("where patterns come to end");
    End();
PEDEnd:
    End();
}

