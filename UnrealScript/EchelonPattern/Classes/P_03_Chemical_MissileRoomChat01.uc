//=============================================================================
// P_03_Chemical_MissileRoomChat01
//=============================================================================
class P_03_Chemical_MissileRoomChat01 extends EPattern;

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
        if (P.name == 'ENorthKoreanScientist5')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanScientist4')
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
StartMissileRoomChat01Pattern:
    Log("This pattern handles the two tech talking about the launch.");
    SendPatternEvent('P_03_Chemical_Objectives', 'OBJ_InfiltrateBunker_Completed');
    ChangeVariableValue(V03_ChemBunker(Level.VarObject).MiisileRoomConversationPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Goal_Set(1, GOAL_Wait, 'MoveTo_Conv01_P01', 9, Vect(-2826.177734, -697.364807, -2056.000000), , 'EInfoPoint_MissileRoom_Tech01_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'MoveTo_Conv01_P02', 9, Vect(-2681.279785, -806.543579, -2062.000000), , 'EInfoPoint_MissileRoom_Tech02_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'Wait_Conv01_P02', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'Wait_Conv01_P01', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'MoveTo_Conv01_P01');
    WaitForGoal(GOAL_Wait, 2, , 'MoveTo_Conv01_P02');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'TellMe', 3, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'OutHere', 2, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TellMe_listen', 2, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_000_01:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_000_01Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'BossNeeds', 4, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DSLFrequencies', 3, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Boss_listen', 4, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DSL_listen', 3, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
CNV_53_000_02:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_000_02Buc', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'IDont', 5, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'BeQuick', 4, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IDont_listen', 4, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
CNV_53_000_03:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_000_03Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'NoKidding', 6, , , , , 'WaitStNmFd1_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WorstPart', 5, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'NoKidding_listen', 5, , , , , 'TalkStNmFd1List02', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_000_04:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_000_04Buc', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'What', 9, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
CNV_53_000_05:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_000_05Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Yeah', 7, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Foundation', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Yeah_listen', 6, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_000_06:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_000_06Buc', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Tokyo', 8, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Airport', 7, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Tokyo_listen', 7, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_000_07:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_000_07Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Yeah', 7, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Foundation', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Yeah_listen', 6, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_000_08:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_000_08Buc', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Tokyo', 8, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Airport', 7, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Tokyo_listen', 7, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_010_01:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_010_01Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Yeah', 7, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Foundation', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Yeah_listen', 6, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_010_02:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_010_02Buc', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Tokyo', 8, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Airport', 7, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Tokyo_listen', 7, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_010_03:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_010_03Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Yeah', 7, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Foundation', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Yeah_listen', 6, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_010_04:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_010_04Buc', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Tokyo', 8, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Airport', 7, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Tokyo_listen', 7, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_010_05:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_010_05Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Yeah', 7, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Foundation', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Yeah_listen', 6, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_010_06:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_010_06Buc', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Tokyo', 8, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Airport', 7, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Tokyo_listen', 7, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_010_07:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_010_07Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Yeah', 7, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Foundation', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Yeah_listen', 6, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_53_010_08:
    Talk(Sound'SCX_Voice_53Chemical.Play_CNV_53_010_08Buc', 2, , , 0, false);
    Log("");
StopMissileRoomChat01Pattern:
    Log("");
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, 'Tech01_Teleport', 9, Vect(-3743.279785, -1044.543579, -2062.000000), , 'EInfoPoint_MissileRoom_Tech01_Conv01_P02', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'Tech02_Teleport', 9, Vect(-2681.279785, -806.543579, -2062.000000), , 'EInfoPoint_MissileRoom_Tech02_Conv01_P02', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Tech01_Teleport');
    Teleport(1, 'EInfoPoint_MissileRoom_Technician01_Hide', true, true,);
    WaitForGoal(GOAL_Wait, 1, , 'Tech02_Teleport');
    Teleport(2, 'EInfoPoint_MissileRoom_Technician02_Hide', true, true,);
    End();
PEDEnd:
    End();
}

