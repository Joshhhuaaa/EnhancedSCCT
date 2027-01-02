//=============================================================================
// P_10_Bathhouse_PrivateBathsChat02
//=============================================================================
class P_10_Bathhouse_PrivateBathsChat02 extends EPattern;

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
        if (P.name == 'EDisplaceSoldier0')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceTechnician0')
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
    Log("This pattern handles the conversation between the technician inspecting the vent and the guard inside the first big private bath.");
    SendUnrealEvent('EAIVolume_PrivateBaths_VentChat01_A');
    SendUnrealEvent('EAIVolume_PrivateBaths_VentChat01_B');
    Goal_Default(2, GOAL_Patrol, 'Patrol_Tech', 9, , , , 'PrivateBaths_DT_Patrol_01');
    CheckNPCState(1, 'StopPrivateBathsChatPattern', NPCState_Dead);
    CheckNPCState(1, 'StopPrivateBathsChatPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopPrivateBathsChatPattern', NPCState_Grabbed);
    CheckNPCState(2, 'StopPrivateBathsChatPattern', NPCState_Dead);
    CheckNPCState(2, 'StopPrivateBathsChatPattern', NPCState_Unconscious);
    CheckNPCState(2, 'StopPrivateBathsChatPattern', NPCState_Grabbed);
    Goal_Set(2, GOAL_Wait, 'DT01_WaitChair', 9, Vect(5017.000000, 4905.000000, -399.000000), , 'EChair_PrivateBaths_VentTechChair01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Wait, 'DG01_Wait01', 9, Vect(5214.189941, 4826.629883, -438.000000), , 'EInfoPoint_PrivateBaths_VentChat01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'DG01_Wait01');
    Goal_Set(1, GOAL_Wait, 'DG01_Wait02', 8, Vect(5214.189941, 4826.629883, -438.000000), , 'EInfoPoint_PrivateBaths_VentChat01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'DT01_Wait01', 9, Vect(5090.299316, 4903.173828, -436.000000), , 'EInfoPoint_PrivateBaths_VentChat01_TechStart', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 2, , 'DT01_Wait01');
    ResetGoals(2, '');
    ResetGoals(1, '');
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG02_Anim01', 2, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.5, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim02', 1, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.5, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim01', 1, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_060_01Lou', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG01_Anim02', 3, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim03', 2, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim03', 2, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_060_02Zac', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG02_Anim04', 4, , , , , 'ConvStNmLB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim05', 3, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim04', 3, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_060_03Lou', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG01_Anim05', 5, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim06', 4, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim06', 4, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_060_04Zac', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG02_Anim07', 6, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim08', 5, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim07', 5, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_060_05Lou', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG01_Anim08', 7, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG01_Anim09', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG02_Anim09', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_060_06Zac', 2, , , 0, false);
    Log("");
    EndConversation(false);
    ResetGoals(2, '');
    ResetGoals(1, '');
    Goal_Set(2, GOAL_MoveTo, 'MoveVent', 9, Vect(5148.000000, 3927.000000, -361.000000), , 'EInfoPoint_PrivateBaths_TechPatrol_P01', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
StopPrivateBathsChatPattern:
    Log("");
    End();
PEDEnd:
    End();
}

