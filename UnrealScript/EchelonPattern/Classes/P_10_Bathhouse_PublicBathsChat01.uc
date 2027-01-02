//=============================================================================
// P_10_Bathhouse_PublicBathsChat01
//=============================================================================
class P_10_Bathhouse_PublicBathsChat01 extends EPattern;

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
        if (P.name == 'EDisplaceSoldier8')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier9')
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
StartPublicBathsChat01Pattern:
    Log("This pattern handles the conversation between the two Displace guards in the main public bath.");
    SendUnrealEvent('EAIVolume_PublicBaths_Chat01_A');
    SendUnrealEvent('EAIVolume_PublicBaths_Chat01_B');
    SendUnrealEvent('EAIVolume_PublicBaths_Chat01_C');
    Goal_Default(1, GOAL_Patrol, 'DG_Patrol01', 9, , , , 'PublicBaths_DG_Patrol_03');
    Goal_Default(2, GOAL_Patrol, 'DG_Patrol02', 9, , , , 'PublicBaths_DG_Patrol_04');
    CheckNPCState(1, 'StopPublicBathsChat01Pattern', NPCState_Dead);
    CheckNPCState(1, 'StopPublicBathsChat01Pattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopPublicBathsChat01Pattern', NPCState_Grabbed);
    CheckNPCState(2, 'StopPublicBathsChat01Pattern', NPCState_Dead);
    CheckNPCState(2, 'StopPublicBathsChat01Pattern', NPCState_Unconscious);
    CheckNPCState(2, 'StopPublicBathsChat01Pattern', NPCState_Grabbed);
    Goal_Set(2, GOAL_Wait, 'MoveTo_Conv01_P02', 9, Vect(2480.604248, 7155.932129, -438.000000), , 'EInfoPoint_PublicBaths_Conv01_P03', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'Wait_Conv01_P02', 1, Vect(2463.554932, 7580.267578, -438.000000), , 'EInfoPoint_PublicBaths_Conv01_P03', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 2, , 'MoveTo_Conv01_P02');
    Goal_Set(1, GOAL_Wait, 'MoveTo_Conv01_P01', 9, Vect(2403.000000, 7819.000000, -438.000000), , 'EInfoPoint_PublicBaths_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Wait, 'Wait_Conv01_P01', 1, Vect(2403.000000, 7819.000000, -438.000000), , 'EInfoPoint_PublicBaths_Conv01_P01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MoveTo_Conv01_P01');
    Log("");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim01', 4, , , , , 'ReacStGUBk2', true, , , , , false, true, , false, , , , None, 1, , 0.1, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim02', 3, , , , , 'ReacStGDfast2', false, , , , , true, true, , false, , , , None, 1, , 0.1, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim03', 2, , , , , 'ReacStGDFd2', false, , , , , true, true, , false, , , , None, 1, , 0.1, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim04', 1, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim01', 1, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Sleep(1);
    WaitForGoal(GOAL_Anim, 1, , 'DG02_Anim04');
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_050_01Igo', 2, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim02', 3, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim03', 2, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim03', 2, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_050_02Ric', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim04', 4, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim05', 3, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim04', 3, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_050_03Igo', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim05', 5, , , , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim06', 4, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim06', 4, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_050_04Ric', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim07', 6, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim08', 5, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim07', 5, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_050_05Igo', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim08', 7, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim09', 6, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim09', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_050_06Ric', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim10', 8, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim11', 7, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim10', 7, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_050_07Igo', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim11', 9, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim12', 8, , , , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim12', 8, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_050_08Ric', 1, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim01', 2, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim02', 1, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim02', 1, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_050_09Igo', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim02', 2, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim03', 2, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_050_10Ric', 1, , , 0, false);
    Log("");
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
StopPublicBathsChat01Pattern:
    Log("");
    End();
PEDEnd:
    End();
}

