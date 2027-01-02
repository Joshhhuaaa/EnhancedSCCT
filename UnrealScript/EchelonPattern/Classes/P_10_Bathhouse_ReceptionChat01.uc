//=============================================================================
// P_10_Bathhouse_ReceptionChat01
//=============================================================================
class P_10_Bathhouse_ReceptionChat01 extends EPattern;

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
        if (P.name == 'EDisplaceBodyguard4')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceBodyguard2')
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
StartReceptionChat01Pattern:
    Log("This pattern handles the conversation between the two guard at the Bathhouse reception.");
    Goal_Default(1, GOAL_Patrol, 'Patrol_01', 9, , , , 'Reception_DG_Patrol_02');
    Goal_Default(2, GOAL_Patrol, 'Patrol_02', 9, , , , 'Reception_DG_Patrol_01');
    SendUnrealEvent('EAIVolume_Reception_ReceptionChat01_A');
    SendUnrealEvent('EAIVolume_Reception_ReceptionChat01_B');
    CheckNPCState(1, 'StopReceptionChat01Pattern', NPCState_Dead);
    CheckNPCState(1, 'StopReceptionChat01Pattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopReceptionChat01Pattern', NPCState_Grabbed);
    CheckNPCState(2, 'StopReceptionChat01Pattern', NPCState_Dead);
    CheckNPCState(2, 'StopReceptionChat01Pattern', NPCState_Unconscious);
    CheckNPCState(2, 'StopReceptionChat01Pattern', NPCState_Grabbed);
    Goal_Set(1, GOAL_Wait, 'MoveTo_Conv01_P01', 9, Vect(2106.000000, 1334.000000, -432.000000), , 'EInfoPoint_Reception_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'Wait_Conv01_P01', 1, Vect(0.000000, 0.000000, 0.000000), , 'EInfoPoint_Reception_Conv01_P01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'MoveTo_Conv01_P02', 9, Vect(1886.541016, 1424.014771, -432.000000), , 'EInfoPoint_Reception_Conv01_P02', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'Wait_Conv01_P02', 1, Vect(3357.000000, 3142.000000, -790.000000), , 'EInfoPoint_Reception_Conv01_P02', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MoveTo_Conv01_P01');
    WaitForGoal(GOAL_Wait, 2, , 'MoveTo_Conv01_P02');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim01', 2, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim02', 1, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim01', 1, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_030_01Ana', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim01', 3, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim02', 2, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim03', 2, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_030_02Sta', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim04', 4, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim05', 3, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim03', 3, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_030_03Ana', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim05', 5, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim06', 4, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim06', 4, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_030_04Sta', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim07', 6, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim08', 5, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim07', 5, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_030_05Ana', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim08', 7, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim09', 6, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim09', 6, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_030_06Sta', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim10', 8, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim11', 7, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim10', 7, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_030_07Ana', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim11', 9, , , , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim12', 8, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim12', 8, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_030_08Sta', 1, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim01', 2, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim02', 1, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim01', 1, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_030_09Ana', 2, , , 0, false);
    EndConversation(false);
StopReceptionChat01Pattern:
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    End();
PEDEnd:
    End();
}

