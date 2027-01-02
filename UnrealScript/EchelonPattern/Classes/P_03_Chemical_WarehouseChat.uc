//=============================================================================
// P_03_Chemical_WarehouseChat
//=============================================================================
class P_03_Chemical_WarehouseChat extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier17')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier16')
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
StartWarehouseChat01Pattern:
    Log("This pattern handles the chat in the warehouse.");
    Goal_Set(1, GOAL_Wait, 'MoveTo_Conv01_P01', 9, Vect(-4946.000000, 957.000000, -854.000000), , 'EInfoPoint_Warehouse_NKS01_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'MoveTo_Conv01_P02', 9, Vect(-4832.000000, 882.000000, -854.000000), , 'EInfoPoint_Warehouse_NKS02_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'Wait_Conv01_P02', 1, Vect(-4832.000000, 882.000000, -854.000000), , 'EInfoPoint_Warehouse_NKS02_Conv01_P01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Wait, 'Wait_Conv01_P01', 1, Vect(-4946.000000, 957.000000, -854.000000), , 'EInfoPoint_Warehouse_NKS01_Conv01_P01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MoveTo_Conv01_P01');
    WaitForGoal(GOAL_Wait, 2, , 'MoveTo_Conv01_P02');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'TellMe', 3, , , , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'OutHere', 2, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TellMe_listen', 2, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_030_01:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_030_01Wan', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'BossNeeds', 4, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DSLFrequencies', 3, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Boss_listen', 4, , , , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DSL_listen', 3, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
CNV_53_030_02:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_030_02Cha', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'IDont', 5, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'BeQuick', 4, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IDont_listen', 4, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
CNV_53_030_03:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_030_03Wan', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'NoKidding', 6, , , , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WorstPart', 5, , , , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'NoKidding_listen', 5, , , , , 'TalkStNmFd2List02', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_030_04:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_030_04Cha', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'What', 9, , , , , 'WaitStNmFd2_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
CNV_53_030_05:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_030_05Wan', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Yeah', 7, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Foundation', 6, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Yeah_listen', 6, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_030_06:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_030_06Cha', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Tokyo', 8, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Airport', 7, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Tokyo_listen', 7, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_030_07:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_030_07Wan', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Patrol, 'Patrol_01', 9, , , , 'Warehouse_NKS01_Patrol01');
    Goal_Default(2, GOAL_Patrol, 'Patrol_02', 9, , , , 'Warehouse_NKS02_Patrol01');
StopSewerChatPattern:
    Log("This pattern handles the conversation between the two guards in the sreet sewer area.");
    End();
PEDEnd:
    End();
}

