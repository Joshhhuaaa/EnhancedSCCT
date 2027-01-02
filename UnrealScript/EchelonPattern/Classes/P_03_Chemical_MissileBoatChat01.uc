//=============================================================================
// P_03_Chemical_MissileBoatChat01
//=============================================================================
class P_03_Chemical_MissileBoatChat01 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_53Chemical.uax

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
        if (P.name == 'ENorthKoreanSoldier19')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier7')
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
StartMissileBoatChat01Pattern:
    Log("This pattern handles the chat in the missile boat area.");
    Goal_Set(1, GOAL_Wait, 'MoveTo_Conv01_P01', 9, Vect(-3797.565674, 2165.050293, -2064.000000), , 'EInfoPoint_MissileBoat_NKS01_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'MoveTo_Conv01_P02', 9, Vect(-3879.869385, 2237.544434, -2064.000000), , 'EInfoPoint_MissileBoat_NKS02_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'Wait_Conv01_P02', 1, Vect(-3879.869385, 2237.544434, -2064.000000), , 'EInfoPoint_MissileBoat_NKS02_Conv01_P01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Wait, 'Wait_Conv01_P01', 1, Vect(-3797.565674, 2165.050293, -2064.000000), , 'EInfoPoint_MissileBoat_NKS01_Conv01_P01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MoveTo_Conv01_P01');
    WaitForGoal(GOAL_Wait, 2, , 'MoveTo_Conv01_P02');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'TellMe', 3, , , , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'OutHere', 2, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TellMe_listen', 2, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_040_01Ho', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'BossNeeds', 4, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DSLFrequencies', 3, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Boss_listen', 4, , , , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DSL_listen', 3, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_040_02Zan', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'IDont', 5, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'BeQuick', 4, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IDont_listen', 4, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_040_03Ho', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'NoKidding', 6, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WorstPart', 5, , , , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'NoKidding_listen', 5, , , , , 'TalkStNmFd2List02', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_040_04Zan', 2, , , 0, false);
    Log("");
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
StopMissileBoatChat01Pattern:
    Log("");
    End();
PEDEnd:
    End();
}

