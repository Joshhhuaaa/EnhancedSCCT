//=============================================================================
// P_10_Bathhouse_MeetingSpying
//=============================================================================
class P_10_Bathhouse_MeetingSpying extends EPattern;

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
        if (P.name == 'EJapaneseSDFElite5')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFElite4')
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
StartMeetingSpyingPattern:
    Log("");
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).ISDF_Located, 1, PEDVMT_SetTo);
    SendUnrealEvent('Com_PrivateBaths_SpyingRoomNotFound');
    CheckVariables(V10_Bathhouse(Level.VarObject).SamKiller, PEDOT_Equal, 1, 'SkipAddSecondayObjective');
    CheckAlertLevel(3, 'SkipAddSecondayObjective');
AddSecondaryObjective:
    SendPatternEvent('P_10_Bathhouse_Objectives', 'AddSecondaryObjective');
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_SpyingRoom');
SkipAddSecondayObjective:
    Goal_Set(2, GOAL_Wait, 'WaitConv', 9, Vect(2442.995850, 2381.998291, 138.000000), , 'EInfoPoint_SpyingRoom_Conv01_StartPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 2, , 'WaitConv');
    Goal_Set(2, GOAL_Wait, 'WaitUntilEnd', 9, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Log("");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(2, GOAL_Anim, 'IG02_Anim01', 9, , , , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IG02_Anim02', 8, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'IG01_Anim01', 9, , , , , 'TalkSiRtEd0_ordi', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'IG01_Anim02', 8, , , , , 'TalkSiRtPs0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_010_01Hir', 2, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Anim, 'IG01_Anim01', 9, , , , , 'TalkSiRtEd0_ordi', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'IG01_Anim02', 8, , , , , 'TalkSiNmFd0_Ordi', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'IG01_Anim03', 7, , , , , 'TalkSiRtEd0_ordi', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'IG01_Anim04', 6, , , , , 'TalkSiRtPs0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IG02_Anim01', 9, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IG02_Anim02', 8, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IG02_Anim03', 7, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_010_02Tak', 1, , , 0, false);
    Log("");
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, 'IG02_Anim01', 9, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IG02_Anim02', 8, , , , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_010_03Hir', 2, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Anim, 'IG01_Anim01', 9, , , , , 'TalkSiRtSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'IG01_Anim02', 8, , , , , 'TalkSiRtPs0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IG02_Anim01', 9, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_010_04Tak', 1, , , 0, false);
    Log("");
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, 'IG02_Anim01', 9, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IG02_Anim02', 8, , , , , 'TalkStNmFd2Talk02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_010_05Hir', 2, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Anim, 'IG01_Anim01', 8, , , , , 'TalkSiRtSh0', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'IG01_Anim02', 7, , , , , 'TalkSiRtPs0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IG02_Anim01', 9, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_010_06Tak', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'IG01_Anim03', 9, , , , , 'TalkSiRtEd0_ordi', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    EndConversation(true);
    Log("");
    WaitForGoal(GOAL_Anim, 1, , 'IG01_Anim03');
    ResetGoals(1, '');
    ResetGoals(2, '');
StopMeetingSpyingPattern:
    Log("");
    End();
PEDEnd:
    End();
}

