//=============================================================================
// P_10_Bathhouse_PoolChat
//=============================================================================
class P_10_Bathhouse_PoolChat extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FromLockers;
var int FromMainBath;
var int PatternPlayed;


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

    strOutput = strOutput @ "FromLockers =" @ FromLockers $ "LINE_BREAK";
    strOutput = strOutput @ "FromMainBath =" @ FromMainBath $ "LINE_BREAK";
    strOutput = strOutput @ "PatternPlayed =" @ PatternPlayed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier4')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier5')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    FromLockers = 0;
    FromMainBath = 0;
    PatternPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartPoolChatPatternFromMainBath:
    Log("This pattern handles the pool chat.");
    SendUnrealEvent('EAIVolume_Pool_PoolChat01_A');
    SendUnrealEvent('EAIVolume_Pool_PoolChat01_B');
    CheckNPCState(1, 'StopPoolChatPattern', NPCState_Dead);
    CheckNPCState(1, 'StopPoolChatPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopPoolChatPattern', NPCState_Grabbed);
    ChangeVariableValue(FromMainBath, 1, PEDVMT_SetTo);
    Jump('SetupConversation');
StartPoolChatPatternFromLockers:
    Log("This pattern handles the pool chat.");
    SendUnrealEvent('EAIVolume_Pool_PoolChat01_A');
    SendUnrealEvent('EAIVolume_Pool_PoolChat01_B');
    CheckNPCState(2, 'StopPoolChatPattern', NPCState_Dead);
    CheckNPCState(2, 'StopPoolChatPattern', NPCState_Unconscious);
    CheckNPCState(2, 'StopPoolChatPattern', NPCState_Grabbed);
    ChangeVariableValue(FromLockers, 1, PEDVMT_SetTo);
SetupConversation:
    Log("Setup Conversation");
    CheckVariables(PatternPlayed, PEDOT_Equal, 1, 'StopPoolChatPattern');
    ChangeVariableValue(PatternPlayed, 1, PEDVMT_SetTo);
    Goal_Default(1, GOAL_Patrol, 'Patrol_01', 9, , , , 'Pool_DG_Patrol_01');
    Goal_Default(2, GOAL_Patrol, 'Patrol_02', 9, , , , 'Pool_DG_Patrol_02');
CheckPlayerOrigin:
    CheckVariables(FromLockers, PEDOT_Equal, 1, 'FromLockers');
    Log("From main bath");
FromMainBath:
    Goal_Set(1, GOAL_Wait, 'MoveTo_Conv01_P01', 9, Vect(1876.062378, 5162.369629, -438.369995), , 'EInfoPoint_Pool_Conv01_P01_B', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Wait, 'Wait_Conv01_P01', 8, Vect(1876.062378, 5162.369629, -438.369995), , 'EInfoPoint_Pool_Conv01_P01_B', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'MoveTo_Conv01_P02', 9, Vect(1886.340454, 5328.885254, -438.369995), , 'EInfoPoint_Pool_Conv01_P02_B', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'Wait_Conv01_P02', 8, Vect(1886.340454, 5328.885254, -438.369995), , 'EInfoPoint_Pool_Conv01_P02_B', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MoveTo_Conv01_P01');
    WaitForGoal(GOAL_Wait, 2, , 'MoveTo_Conv01_P02');
    Jump('BeginConversation');
FromLockers:
    Goal_Set(1, GOAL_Wait, 'MoveTo_Conv01_P01', 9, Vect(3721.758545, 6066.360352, -438.000000), , 'EInfoPoint_Pool_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Log("From locker");
    Goal_Set(1, GOAL_Wait, 'Wait_Conv01_P01', 8, Vect(3721.758545, 6066.360352, -438.000000), , 'EInfoPoint_Pool_Conv01_P01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'MoveTo_Conv01_P02', 9, Vect(3532.867432, 6160.499512, -438.369995), , 'EInfoPoint_Pool_Conv01_P02', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'Wait_Conv01_P02', 8, Vect(3532.867432, 6160.499512, -438.369995), , 'EInfoPoint_Pool_Conv01_P02', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MoveTo_Conv01_P01');
    WaitForGoal(GOAL_Wait, 2, , 'MoveTo_Conv01_P02');
    Log("");
BeginConversation:
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim01', 2, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim02', 1, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim01', 1, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_040_01Phi', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim02', 3, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim03', 2, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim03', 2, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_040_02Tol', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim04', 4, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim05', 3, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim04', 3, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_040_03Phi', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim05', 5, , , , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim06', 4, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim06', 4, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_040_04Tol', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim07', 6, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim08', 5, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim07', 5, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_040_05Phi', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim08', 7, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim09', 6, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim09', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_040_06Tol', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim10', 8, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim11', 7, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim10', 7, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_040_07Phi', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DG01_Anim11', 9, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim12', 8, , , , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim12', 8, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_040_08Tol', 1, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Log("");
    Goal_Set(2, GOAL_Anim, 'DG02_Anim01', 2, , , , , 'TalkStNmFd2Talk04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DG02_Anim02', 1, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim01', 2, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DG01_Anim02', 1, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_040_09Phi', 2, , , 0, false);
    EndConversation(false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
StopPoolChatPattern:
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    End();
PEDEnd:
    End();
}

