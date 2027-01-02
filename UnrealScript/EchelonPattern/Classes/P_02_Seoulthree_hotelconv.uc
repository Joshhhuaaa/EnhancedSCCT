//=============================================================================
// P_02_Seoulthree_hotelconv
//=============================================================================
class P_02_Seoulthree_hotelconv extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_52Seoul3.uax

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
        if (P.name == 'ENorthKoreanSoldier3')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier5')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier35')
            Members[3] = P.controller;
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
convinside:
    Log("The NPCs in the hotel have a small conversation before going back to search the hotel.");
    Goal_Default(1, GOAL_Patrol, '102', 1, , , , 'hotel_outside');
    Goal_Default(2, GOAL_Patrol, '200', 1, , , , 'hotel_looker');
    Goal_Set(2, GOAL_MoveTo, '301', 4, Vect(4512.000000, 1456.000000, -781.000000), 'shouldbesomethingelse', 'shoot_outside', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(1, GOAL_MoveTo, '100', 5, Vect(4266.110352, 1110.372803, -788.000000), 'shouldbesomethingelse', 'fakeshoot', , 'WalkStGUBk2', , , MOVE_CrouchJog, , , , , , , , , 1.000000, , , , , false);
    Goal_Set(1, GOAL_Shoot, '101', 4, , , 'shouldbesomethingelse', , 'ShotCrGUNt2', , 2.5, MOVE_CrouchJog, , , , , , , true);
    WaitForGoal(GOAL_Shoot, 1, 'failed_conv', '101');
    Goal_Set(1, GOAL_MoveTo, '104', 3, Vect(4762.123047, 1374.396729, -779.000000), , 'conv_outside', , , , , MOVE_NotSpecified, , , , , , , , , 0.810000, , , , , true);
    Goal_Set(1, GOAL_Wait, '103', 2, Vect(0.000000, 0.000000, 0.000000), 'checkconv1', , , , , 50, MOVE_NotSpecified, , MOVE_StandWalkSearchStressed, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '201', 2, Vect(4770.305664, 1607.855835, -788.000000), 'checkconv2', 'conv_search', , , , 30, MOVE_StandJog, , MOVE_StandWalkSearchStressed, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(3, GOAL_Wait, '303', 2, Vect(4510.576172, 1511.476929, -358.000000), 'turret_focus', 'talk_2ndfloor', , , , 35, MOVE_NotSpecified, , MOVE_StandWalkSearchStressed, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_MoveTo, 1, 'failed_conv', '104');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, 3, , , true, false);
    Goal_Set(1, GOAL_Anim, '110', 2, , 'checkconv1', , , 'ConvStNmTD2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '210', 2, , 'checkconv2', , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_000_01Che', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, '111', 3, , 'checkconv1', , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '211', 3, , 'checkconv2', , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_000_02Fen', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '112', 4, , 'checkconv1', , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '212', 4, , 'checkconv2', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_000_03Che', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, '113', 5, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '213', 5, , , , , 'TalkStNmFd2Talk03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_000_04Fen', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '114', 6, , 'patrolsecondfloor', , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '214', 6, , 'patrolsecondfloor', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_000_05Che', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, '115', 7, , 'patrolsecondfloor', , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '215', 7, , 'patrolsecondfloor', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, '310', 2, , 'checkconv2', , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, '311', 3, , 'checkconv2', , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_000_06Xi', 3, , , 0, false);
    Goal_Set(1, GOAL_Anim, '116', 8, , 'checkconv1', , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '216', 8, , 'checkconv2', , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, '312', 4, , 'checkconv2', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_000_07Che', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    End();
failed_conv:
    Log("When the conversation fail, we reset the NPC's goals.");
    Goal_Default(1, GOAL_Patrol, '102', 1, , , , 'hotel_outside');
    Goal_Default(2, GOAL_Patrol, '200', 1, , , , 'hotel_looker');
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    End();
PEDEnd:
    End();
}

