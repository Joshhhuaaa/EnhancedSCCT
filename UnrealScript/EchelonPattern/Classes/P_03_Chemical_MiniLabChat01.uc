//=============================================================================
// P_03_Chemical_MiniLabChat01
//=============================================================================
class P_03_Chemical_MiniLabChat01 extends EPattern;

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
        if (P.name == 'ENorthKoreanScientist0')
            Members[1] = P.controller;
        if (P.name == 'EAIGenericNPC1')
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
StartMiniLabChat01Pattern:
    Log("This pattern handles the conversation of the technician talking to the monkey.");
    ChangeVariableValue(V03_ChemBunker(Level.VarObject).MonkeyConversationPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Goal_Set(1, GOAL_Wait, 'Tech_Wait01', 9, Vect(-2787.058594, -1117.505981, -765.000000), , 'EInfoPoint_MiniLab_MiniLabChat01_P01', , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Tech_Wait01');
    Goal_Set(1, GOAL_Anim, 'Tech_Anim01', 9, , , , , 'ScanStNmBg1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech_Anim02', 8, , , , , 'ScanStNmNt1', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Monkey_Anim01', 9, , , , , 'CoopLc03StNmFd0_Peek', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Monkey_Anim02', 8, , , , , 'CoopLc03StNmFd0_Rock', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_020_01:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_020_01Pwa', 1, , , 0, false);
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, 'Monkey_Anim01', 9, , , , , 'CoopLc03StNmFd0_LookR', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Monkey_Anim02', 8, , , , , 'CoopLc03StNmFd0_Breath', false, , , , , false, true, , false, , , , None, 10, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Monkey_Anim03', 8, , , , , 'CoopLc03StNmFd0_Rock', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_020_02:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_020_02Mon', 2, , , 0, false);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, 'Tech_Anim01', 9, , , , , 'ScanStNmBg1', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech_Anim02', 8, , , , , 'TalkStNmFd1_TkEg04', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech_Anim03', 7, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech_Anim04', 7, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech_Anim05', 6, , , , , 'TalkStNrFd2Nt_1', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_020_03:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_020_03Pwa', 1, , , 0, false);
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, 'Monkey_Anim01', 9, , , , , 'CoopLc03StNmFd0_Wave', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Monkey_Anim02', 8, , , , , 'CoopLc03StNmFd0_Breath', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_020_04:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_020_04Mon', 2, , , 0, false);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, 'Tech_Anim01', 9, , , , , 'LookStNmFB1', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech_Anim02', 8, , , , , 'WaitStNmFd1_scratch', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech_Anim03', 7, , , , , 'ScanStNmBg1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech_Anim04', 6, , , , , 'ScanStNmNt1', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_020_05:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_020_05Pwa', 1, , , 0, false);
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, 'Monkey_Anim01', 9, , , , , 'CoopLc03StNmFd0_Rock', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_020_06:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_020_06Mon', 2, , , 0, false);
CNV_53_020_07:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_020_07Pwa', 1, , , 0, false);
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, 'Monkey_Anim01', 9, , , , , 'CoopLc03StNmFd0_Wave', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Monkey_Anim02', 8, , , , , 'CoopLc03StNmFd0_Breath', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_020_08:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_020_08Mon', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    EndConversation(false);
    SendPatternEvent('P_03_Chemical_MonkeyTechnician', 'StartMonkeyTechnicianPattern');
StopMiniLabChat01Pattern:
    Log("");
    End();
PEDEnd:
    End();
}

