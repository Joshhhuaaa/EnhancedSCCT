//=============================================================================
// P_10_Bathhouse_PrivateBathsChat01
//=============================================================================
class P_10_Bathhouse_PrivateBathsChat01 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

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
        if (P.name == 'EDisplaceSoldier1')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier2')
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
StartPrivateBathsChatPattern:
    Log("This pattern handles the conversation between the two guards at the reception desk in the private baths.");
    SendUnrealEvent('EAIVolume_PrivateBaths_ReceptionChat');
    Goal_Default(1, GOAL_Wait, 'DG01_WaitDefault', 9, Vect(4531.399414, 5990.762207, -408.000000), , 'EChair_PrivateBaths_EntranceChair01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Patrol, 'Patrol_02', 9, , , , 'PrivateBath_DG_Patrol_02');
    CheckNPCState(1, 'StopPrivateBathsChatPattern', NPCState_Dead);
    CheckNPCState(1, 'StopPrivateBathsChatPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopPrivateBathsChatPattern', NPCState_Grabbed);
    CheckNPCState(2, 'StopPrivateBathsChatPattern', NPCState_Dead);
    CheckNPCState(2, 'StopPrivateBathsChatPattern', NPCState_Unconscious);
    CheckNPCState(2, 'StopPrivateBathsChatPattern', NPCState_Grabbed);
    Goal_Set(2, GOAL_Wait, 'DG02_Wait01', 9, Vect(4321.374512, 6386.093262, -438.000000), , 'EInfoPoint_PrivateBaths_Conv01_P02', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Wait, 'DG01_Wait01', 9, Vect(4289.720215, 6196.503906, -438.000000), , 'EInfoPoint_PrivateBaths_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Wait, 'DG01_Wait02', 8, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 2, , 'DG02_Wait01');
    ResetGoals(1, '');
    ResetGoals(2, '');
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG02_Anim01', 2, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.5, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim02', 1, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.5, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim01', 1, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_080_01Jor', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG01_Anim02', 3, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim03', 2, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim03', 2, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_080_02Dam', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG02_Anim04', 4, , , , , 'ConvStNmLB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim05', 3, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim04', 3, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_080_03Jor', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG01_Anim05', 5, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim06', 4, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim06', 4, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_080_04Dam', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG02_Anim07', 6, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim08', 5, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim07', 5, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_080_05Jor', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG01_Anim08', 7, , , , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim09', 6, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim09', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_080_06Dam', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG02_Anim10', 8, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim11', 7, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim10', 7, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_080_07Jor', 1, , , 0, false);
    Log("");
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
StopPrivateBathsChatPattern:
    Log("");
    End();
PEDEnd:
    End();
}

