//=============================================================================
// P_10_Bathhouse_Meeting
//=============================================================================
class P_10_Bathhouse_Meeting extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Mus_Common.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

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

    strOutput = strOutput @ "PatternPlayed =" @ PatternPlayed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EJapaneseSDFElite7')
            Members[1] = P.controller;
        if (P.name == 'EPolitician0')
            Members[2] = P.controller;
        if (P.name == 'EShetland0')
            Members[3] = P.controller;
        if (P.name == 'EDisplaceElite0')
            Members[4] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger18')
            SoundActors[0] = A;
        if (A.name == 'EInfoPoint13')
            SoundActors[1] = A;
    }

    if (!bInit)
    {
		bInit = true;
    PatternPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
Meeting:
    Log("This pattern handles the meeting between Shetland and the I-SDF representative.");
CheckIfPatternAlreadyPlayed:
    CheckVariables(PatternPlayed, PEDOT_Equal, 1, 'StopMeeting');
CheckIfObjectiveCompleted:
    CheckVariables(V10_Bathhouse(Level.VarObject).OBJ_10_P_10, PEDOT_Equal, 0, 'End');
    ChangeVariableValue(PatternPlayed, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.Play_theme_Mus_Gen_SpyRoom_1', SLOT_Ambient);
    SendUnrealEvent('Mover_Meeting_Gate');
    SendUnrealEvent('EAIZone_PrivateBaths', 'DisableAlarmSystem');
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    ResetGoals(4, '');
    Teleport(1, 'EInfoPoint_Meeting_ISDF_Tetsuo_Spawn', false, false,);
    Teleport(2, 'EInfoPoint_Meeting_ISDF_Kaneda_Spawn', false, false,);
    Teleport(4, 'EInfoPoint_Meeting_EDG_Jack_Spawn', false, false,);
    Teleport(3, 'EInfoPoint_Meeting_Shetland_Spawn', false, false,);
    AttachObjectToBone(3, 'EGameplayObject_Shetland_MP7', 'OneHandAwayBone', false);
Tet_MoveTo_01:
    Goal_Set(1, GOAL_MoveTo, 'Tet_MoveTo_01', 9, Vect(5935.610352, 4718.888184, -436.000000), , 'EInfoPoint_Meeting_ISDF_Tetsuo_CheckPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Sleep(3);
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_MeetingPartA');
    WaitForGoal(GOAL_MoveTo, 1, , 'Tet_MoveTo_01');
Tet_Anim01:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim01', 9, , , , , 'LookStNmLt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Tet_Anim01');
Tet_Anim02:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim02', 9, , , , , 'LookStNmBB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_01Tet', 1, , , 0, false);
    EndConversation(false);
Kan_MoveTo_01:
    Goal_Set(2, GOAL_MoveTo, 'Kan_MoveTo_01', 9, Vect(5837.000000, 4605.000000, -400.000000), , , , , , , MOVE_StandWalkSlow, , , , , , , , , 0.460000, , , , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Tet_Anim02');
Tet_Anim03:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim03', 9, , , , , 'LookStNmBB2', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Tet_Anim03');
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_MeetingPartB');
Tet_MoveTo_02:
    Goal_Set(1, GOAL_MoveTo, 'Tet_MoveTo_02', 9, Vect(6010.395508, 4608.181641, -437.899994), , 'EInfoPoint_Meeting_ISDF_Tetsuo_StandPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'Tet_MoveTo_02');
Tet_Wait01:
    Goal_Set(1, GOAL_Wait, 'Tet_Wait01', 1, Vect(6010.395508, 4608.181641, -437.899994), , 'EInfoPoint_Meeting_ISDF_Tetsuo_StandPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'Tet_Wait01');
    ResetGoals(1, '');
Tet_Anim05:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim05', 9, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 500, , 0.2, , , false);
Jac_MoveTo_01:
    Goal_Set(4, GOAL_MoveTo, 'Jac_MoveTo_01', 9, Vect(6142.503418, 4784.819336, -437.899994), , 'EInfoPoint_Meeting_Jack_StandPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Sleep(1);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_05Kan', 2, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_MoveTo, 2, , 'Kan_MoveTo_01');
Kan_Anim06:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim06', 9, , , , , 'Lc10SDFwBg0R_KanedaSi', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Kan_Anim06');
She_MoveTo_01:
    Goal_Set(3, GOAL_MoveTo, 'She_MoveTo_01', 9, Vect(5790.579102, 4744.973633, -437.899994), , 'EInfoPoint_Shetland_Seat', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
Kan_Anim07:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim06', 9, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 500, , 0.2, , , false);
    WaitForGoal(GOAL_MoveTo, 4, , 'Jac_MoveTo_01');
Jac_Anim01:
    Goal_Set(4, GOAL_Anim, 'Jac_Anim01', 9, , , , , 'LookStNmBB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 4, , 'Jac_Anim01');
Jac_Anim02:
    Goal_Set(4, GOAL_Anim, 'Jac_Anim02', 9, , , , , 'LookStNmBB2', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_06She', 3, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 4, , 'Jac_Anim02');
Jac_Wait01:
    Goal_Set(4, GOAL_Wait, 'Jac_Wait01', 9, Vect(6142.503418, 4784.819336, -437.899994), , 'EInfoPoint_Meeting_Jack_StandPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 4, , 'Jac_Wait01');
    ResetGoals(4, '');
Jac_Anim03:
    Goal_Set(4, GOAL_Anim, 'Jac_Anim03', 9, , , , , 'waitStNmFd2', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
    WaitForGoal(GOAL_MoveTo, 3, , 'She_MoveTo_01');
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_MeetingPartC');
She_Anim01:
    Goal_Set(3, GOAL_Anim, 'She_Anim01', 9, , , , , 'Lc10SDNmPd0_ShetSit', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 3, , 'She_Anim01');
She_Anim04:
    Goal_Set(3, GOAL_Anim, 'She_Anim04', 9, , , , , 'Lc10SDFwNt0_shetLtop02', true, , , , , false, false, , false, , , , None, 20, , 0.2, , , false);
Kan_Anim01:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim01', 9, , , , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(2);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_09Kan', 2, , , 0, false);
    EndConversation(false);
She_Anim02:
    Goal_Set(3, GOAL_Anim, 'She_Anim02', 9, , , , , 'Lc10SDFwNt0_ShetLtop01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_10She', 3, , , 0, false);
    EndConversation(false);
She_Anim06:
    Goal_Set(3, GOAL_Anim, 'She_Anim02', 9, , , , , 'Lc10SDFwNt0_shetLtop02', false, , , , , false, false, , false, , , , None, 10, , 0.2, , , false);
Kan_Anim03:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim03', 9, , , , , 'Lc10SDNmfd0_TkSitKaneda', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_11Kan', 2, , , 0, false);
    EndConversation(false);
She_Anim03:
    Goal_Set(3, GOAL_Anim, 'She_Anim03', 9, , , , , 'Lc10SDFwNt0_ShetLtop01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_12She', 3, , , 0, false);
    EndConversation(false);
She_Anim05:
    Goal_Set(3, GOAL_Anim, 'She_Anim05', 9, , , , , 'Lc10SDFwNt0_shetLtop02', false, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
Kan_Anim04:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim04', 9, , , , , 'Lc10SUFwNm0_UpFast', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Kan_Anim04');
    ResetGoals(2, '');
Kan_Anim05:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim05', 9, , , , , 'Lc10StNmfd0_Talkaneda01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Kan_Anim16:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim16', 8, , , , , 'Lc10StNmfd0_KanedaWt', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
Tet_Anim11:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim11', 9, , , , , 'Lc10StNmFd2_TetsuoLook', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_13Kan', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
Tet_Anim12:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim12', 9, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
Jac_Anim07:
    Goal_Set(4, GOAL_Anim, 'Jac_Anim07', 9, , , , , 'Lc10StNmFd2_JackLook', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
She_Anim07:
    Goal_Set(3, GOAL_Anim, 'She_Anim07', 9, , , , , 'Lc10SDFwNt0_ShetLtop01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_14She', 3, , , 0, false);
    EndConversation(false);
Kan_Anim08:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim08', 9, , , , , 'Lc10StNmfd0_KanedaLk', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(0.3);
    ResetGoals(1, '');
    ResetGoals(4, '');
Tet_Anim04:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim04', 9, , , , , 'Lc10StGUFd2_TetsuoDraw', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Tet_Anim06:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim06', 8, , , , , 'Lc10StGUFd2_TetsuoWait', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Tet_Anim07:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim07', 7, , , , , 'WaitStGUFd2', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Sleep(0.7);
Jac_Anim04:
    Goal_Set(4, GOAL_Anim, 'Jac_Anim04', 9, , , , , 'Lc10StGUFd2_JackDraw', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Jac_Anim05:
    Goal_Set(4, GOAL_Anim, 'Jac_Anim05', 8, , , , , 'WaitStGUFd2', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
    Sleep(1);
    ResetGoals(3, '');
She_Anim08:
    Goal_Set(3, GOAL_Anim, 'She_Anim08', 9, , , , , 'Lc10SUFwNm0_UpFast01', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(0.5);
Kan_Anim15:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim15', 9, , , , , 'Lc10StNmfd0_KanedaMov', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
She_Anim09:
    Goal_Set(3, GOAL_Anim, 'She_Anim09', 8, , , , , 'Lc10StNmfd0_ShetLook', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_15She', 3, , , 0, false);
    EndConversation(false);
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_MeetingPartD');
    Sleep(1);
    ResetGoals(3, '');
She_Anim13:
    Goal_Set(3, GOAL_Anim, 'She_Anim13', 9, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
She_Anim10:
    Goal_Set(3, GOAL_Anim, 'She_Anim10', 8, , , , , 'Lc10StNmfd0_ShetMad', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Kan_Anim09:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim09', 8, , , , , 'Lc10StNmfd0_Talkaneda01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_18Kan', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(3, '');
She_Anim11:
    Goal_Set(3, GOAL_Anim, 'She_Anim11', 9, , , , , 'Lc10StNmfd0_TalkShet01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
She_Anim12:
    Goal_Set(3, GOAL_Anim, 'She_Anim12', 8, , , , , 'Lc10StNmfd0_TalkShet02', false, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_19She', 3, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_20Tet', 1, , , 0, false);
    EndConversation(false);
Tet_Anim08:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim08', 9, , , , , 'Lc10StGUFd2_TetsuoWait', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Kan_Anim11:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim11', 9, , , , , 'Lc10StNmfd0_KanedaLk', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_21Kan', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(4, '');
Tet_Anim09:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim09', 9, , , , , 'TetsuoShot', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
Jac_Anim06:
    Goal_Set(4, GOAL_Anim, 'Jac_Anim06', 9, , , , , 'Lc10StGUFd2_JackDie', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(0.7);
    KillNPC('Jack',);
    ResetGoals(3, '');
She_Anim14:
    Goal_Set(3, GOAL_Anim, 'She_Anim14', 9, , , 'EGameplayObject_Shetland_MP7', , 'Lc10StGUFd_ShetDrawFire', true, , , , , false, true, , true, , , , None, 1, 'OneHandWeaponBone', 0.2, , , false);
    Sleep(0.2);
Tet_Anim10:
    Goal_Set(1, GOAL_Anim, 'Tet_Anim10', 9, , , , , 'Lc10StGUFd2_TetsuoDie', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(0.8);
    KillNPC('Tetsuo',);
    WaitForGoal(GOAL_Anim, 3, , 'She_Anim14');
    ResetGoals(2, '');
Kan_Anim12:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim11', 9, , , , , 'Lc10StNmfd0_KanedaBg3', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Kan_Anim13:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim13', 8, , , , , 'Lc10StNmfd0_KanedaBg4', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_22Kan', 2, , , 0, false);
    EndConversation(false);
She_Anim15:
    Goal_Set(3, GOAL_Anim, 'She_Anim15', 9, , , , , 'Lc10StGUFd_ShetFire', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Kan_Anim14:
    Goal_Set(2, GOAL_Anim, 'Kan_Anim14', 8, , , , , 'Lc10StNmfd0_KanedaDie', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(0.3);
    KillNPC('Kaneda',);
She_Anim16:
    Goal_Set(3, GOAL_Anim, 'She_Anim16', 9, , , , , 'LC10StGUFd0_ShetDash', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 3, , 'She_Anim16');
EndMeeting:
    Log("This action ends the meeting and starts the fight in the private baths.");
    ResetGoals(3, '');
    Teleport(3, 'EInfoPoint_Shetland_HiddenBox', true, true,);
    AttachObjectToBone(3, 'EGameplayObject_Shetland_MP7', '', true);
    SendUnrealEvent('EGameplayObject_Shetland_MP7', 'Hide');
    SendUnrealEvent('Mover_PrivateBaths_ShowerAreaGating');
    TriggerDynamicEvent('PBaths_Barricades');
    SendPatternEvent('P_10_Bathhouse_Objectives', 'OBJ_10_P_20_Completed');
    SendPatternEvent('P_10_Bathhouse_Objectives', 'AddPrimaryObjective_OBJ_10_P_40');
    SendUnrealEvent('EAIVolume_BigFightSetup');
    ChangeObjectiveBeaconStatus("", false, , "Showers", true);
	LatentPlaySound(1, Sound'SCX_Voice_10Bathhouse.Play_CNV_10_090_01She', SLOT_SFX);
	LatentPlaySound(1, Sound'SCX_Voice_10Bathhouse.Play_CNV_10_090_02San', SLOT_SFX);
	LatentPlaySound(1, Sound'SCX_Voice_10Bathhouse.Play_CNV_10_090_03She', SLOT_SFX);
	LatentPlaySound(1, Sound'SCX_Voice_10Bathhouse.Play_CNV_10_090_04San', SLOT_SFX);
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_MeetingPartE');
    SendUnrealEvent('Mover_Meeting_Gate');
    SendPatternEvent('P_10_Bathhouse_FakeFight', 'StartFakeFightPattern');
    CheckVariables(V10_Bathhouse(Level.VarObject).BonusObjectiveCompleted, PEDOT_Equal, 0, 'StopMeeting');
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_HackShetlandLaptop');
StopMeeting:
    End();
PEDEnd:
    End();
}

