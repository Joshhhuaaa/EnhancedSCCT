//=============================================================================
// P_02_Seoulthree_cybercafe_conv
//=============================================================================
class P_02_Seoulthree_cybercafe_conv extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_52Seoul3.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int tele_bar;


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

    strOutput = strOutput @ "tele_bar =" @ tele_bar $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier20')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier21')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    tele_bar = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
cc_conv:
    Log("Conversation in the cyber cafe.");
    Goal_Set(2, GOAL_MoveTo, '101', 9, Vect(8427.137695, 12825.003906, -1014.000000), , 'conv_cc_outsidelook', , , , , MOVE_StandWalkSearchStressed, , , , , , , , , 0.650000, , , , , false);
    Goal_Set(1, GOAL_MoveTo, '201', 9, Vect(8233.426758, 12511.546875, -1016.000000), , 'cc_conv_officer', , , , , MOVE_StandWalkSearchStressed, , , , , , , , , 0.680000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, 'conv_failed', '101');
    WaitForGoal(GOAL_MoveTo, 1, 'conv_failed', '201');
    Goal_Set(2, GOAL_Wait, '102', 2, Vect(0.000000, 0.000000, 0.000000), 'look2_cc_conv', , , , , 30, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, '202', 2, Vect(0.000000, 0.000000, 0.000000), 'look_cc_conv', , , , , 30, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(2, GOAL_Anim, '203', 3, , 'look2_cc_conv', , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '103', 3, , 'look_cc_conv', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_030_01Jin', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, '204', 4, , 'look2_cc_conv', , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '104', 4, , 'look_cc_conv', , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_030_02Min', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '205', 5, , 'look2_cc_conv', , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '105', 5, , 'look_cc_conv', , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_030_03Jin', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, '206', 6, , 'look2_cc_conv', , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '106', 6, , 'look_cc_conv', , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 3, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_030_04Min', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '207', 7, , 'look2_cc_conv', , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '107', 7, , 'look_cc_conv', , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_030_05Jin', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, '208', 8, , 'look2_cc_conv', , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '108', 8, , 'look_cc_conv', , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_030_06Min', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    SendPatternEvent('Jong_crazy', 'jong_crazy');
    End();
conv_failed:
    Log("When the conversation failed, we still send the speeches to Jong");
    SendPatternEvent('Jong_crazy', 'jong_crazy');
    End();
PEDEnd:
    End();
}

