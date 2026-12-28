//=============================================================================
// P_09_SeoulTwo_E6fakefight
//=============================================================================
class P_09_SeoulTwo_E6fakefight extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int fight_begun;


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

    strOutput = strOutput @ "fight_begun =" @ fight_begun $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanElite1')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite0')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanElite2')
            Members[3] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    fight_begun = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
Fake_Fight:
    Log("this starts the fake fighting at the crashsite");
    CheckVariables(fight_begun, PEDOT_Equal, 1, 'TheEndObjectives');
    SendPatternEvent('NKSoundEFX', 'TheEndObjectives');
    SendPatternEvent('GilRun', 'GilRun');
    SendPatternEvent('Switch', 'StartFlick');
    Sleep(0.25);
    ChangeVariableValue(fight_begun, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Shoot, '666', 1, , , 'NK_target', , , , 14, MOVE_NotSpecified, , , , , , , true);
    Goal_Set(1, GOAL_Shoot, '333', 1, , , 'NK_target', , , , 13, MOVE_NotSpecified, , , , , , , true);
    WaitForGoal(GOAL_Shoot, 2, , '666');
    WaitForGoal(GOAL_Shoot, 1, , '333');
    End();
Look_Gil:
    Log("chil looks to gil");
    Goal_Set(1, GOAL_Wait, 'chilwait', 1, Vect(5605.474121, 1065.430664, 551.000000), 'chil_look', 'YoungChil_GuardPoint', , 'TalkStNmFd2List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.7, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'samlwait', 1, Vect(5605.474121, 1065.430664, 551.000000), 'chil_look', 'YoungChil_GuardPoint', , 'TalkStNmFd2List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.7, , 0.000000);
    End();
Look_Gil2:
    Log("chil looks to gil");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Wait, 'chilwait2', 1, Vect(5605.474121, 1065.430664, 551.000000), 'NK_target', 'YoungChil_GuardPoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.7);
    Goal_Default(2, GOAL_Wait, 'samlwait2', 1, Vect(5605.474121, 1065.430664, 551.000000), 'nk_stare', 'YoungChil_GuardPoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.7);
    End();
StationTwo:
    Log("gil and chil  moves to station two");
    Goal_Default(1, GOAL_Wait, 'chilmove', 1, Vect(5690.196777, 1705.248047, 559.000000), , 'bob', , , , , MOVE_CrouchWalk, , MOVE_CrouchWalk, 0.2);
    Goal_Default(3, GOAL_Wait, 'gilmove', 1, Vect(6167.607910, 1409.074585, 558.000000), , 'GilPointC', , , , , MOVE_StandWalkSearch, , MOVE_CrouchWalk, 0.2);
    End();
StationThree:
    Log("chil  moves to station three");
    Goal_Default(1, GOAL_Wait, 'chilmove', 1, Vect(6912.195313, 2000.947632, 559.000000), , 'ChilThree', , , , , MOVE_CrouchWalk, , MOVE_CrouchWalk, 0.2);
    End();
TheEndObjectives:
    Log("where fake_fight comes to end");
    End();
PEDEnd:
    End();
}

