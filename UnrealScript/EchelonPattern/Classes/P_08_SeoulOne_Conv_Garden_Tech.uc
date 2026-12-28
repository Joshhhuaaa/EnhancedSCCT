//=============================================================================
// P_08_SeoulOne_Conv_Garden_Tech
//=============================================================================
class P_08_SeoulOne_Conv_Garden_Tech extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Conv_played;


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

    strOutput = strOutput @ "Conv_played =" @ Conv_played $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier6')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanTechnician0')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Conv_played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Two technicians talk near the MCC.");
    Log("Triggered when Sam gets to the water // Trigger once only");
Garden_Tech:
    Log("First part");
    CheckVariables(Conv_played, PEDOT_Equal, 1, 'THE_END_Gdn_Tech_Conv');
    ChangeVariableValue(Conv_played, 1, PEDVMT_SetTo);
    Sleep(1 + FRand() * (5 - 1));
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 2, 1, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Wait, '100', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '200', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_010_03Qin', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Wait, '105', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '205', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_010_04Hon', 1, , , 0, false);
    EndConversation(false);
    Log("NKTech_Ming - <walks to door of truck>");
    Goal_Set(2, GOAL_MoveTo, '250', 3, Vect(-14730.424805, -2547.697021, 64.931580), , 'EInfoPoint_MCC_02', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_MoveTo, '180', 4, Vect(-14836.008789, -2774.944092, -31.068420), 'EInfoPoint_MCC1_inside', 'EInfoPoint_Ming_Talk', , , , , MOVE_StandWalk, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , '250');
    Goal_Set(2, GOAL_Wait, '280', 5, Vect(-14737.971680, -2553.970947, 59.931580), 'EInfoPoint_MCC1_outside', 'EInfoPoint_MCC_02', , , , 18, MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    Log("Goal wait guy inside");
    Log("Goal Move to guy outside");
    WaitForGoal(GOAL_MoveTo, 1, , '180');
    Log("Goal Wait outside 10 sec");
Garden_Tech_2:
    Log("Second part");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , , , , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Wait, '110', 6, Vect(-14836.008789, -2774.944092, -31.068420), , 'EInfoPoint_Ming_Talk', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '210', 6, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_010_05Qin', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '114', 8, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '115', 7, Vect(-14836.008789, -2774.944092, -31.068420), 'EInfoPoint_MCC1_inside', 'EInfoPoint_Ming_Talk', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '215', 7, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_010_06Hon', 1, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Wait, '120', 8, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Anim, '219', 9, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Wait, '220', 8, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_010_07Qin', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Wait, '125', 9, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '225', 9, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_010_08Hon', 1, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '130', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '230', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_010_09Qin', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '134', 3, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Default(1, GOAL_Wait, '135', 2, Vect(-14667.971680, -2491.970947, 59.931580), 'EInfoPoint_MCC1_outside', 'EInfoPoint_MCC', , , , , MOVE_StandWalk, , MOVE_StandWalk, 0.2);
    Goal_Set(2, GOAL_Wait, '235', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_010_10Hon', 1, , , 0, false);
    EndConversation(false);
    Goal_Set(2, GOAL_MoveTo, '290', 3, Vect(-14631.920898, -2461.197510, 59.931580), 'EInfoPoint_MCC1_inside2', 'EInfoPoint_MCC', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , '290');
    ResetGoals(1, '');
    ResetGoals(2, '');
    SendPatternEvent('P_08_SeoulOne_MCC_work', 'InventoryCheck');
Garden_Soldier_Patrol:
    Log("NKTech_Yong (and Ming) - <Go Patrol 01> (also for post behavior)");
    Goal_Default(1, GOAL_Patrol, '199', 4, , , , 'PAT_Market_Place_01');
    End();
    Log("NKTech_Ming - Erase lines above this point");
Garden_Tech_3:
    Log("Third part");
    Log("NKTech_Ming - <Outside and inside truck>");
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Wait, '500', 1, Vect(-14672.163086, -2497.748291, 59.931580), , 'EInfoPoint_MCC', , , , 5, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 2, , '500');
    Goal_Set(2, GOAL_Anim, '510', 2, , , , , 'FixxStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '510');
    Goal_Set(2, GOAL_Anim, '515', 3, , , , , 'TalkStNrFd1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '515');
    Goal_Set(2, GOAL_Wait, '520', 4, Vect(-14672.163086, -2497.748291, 59.931580), , 'EInfoPoint_MCC', , , , 15, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 2, , '520');
    Goal_Set(2, GOAL_Wait, '530', 5, Vect(-14594.134766, -2663.816162, -31.068420), , 'EInfoPoint_MCC1_Ming_Work', , , , 10, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 2, , '530');
    Sleep(1 + FRand() * (4 - 1));
    Jump('Garden_Tech_3');
THE_END_Gdn_Tech_Conv:
    End();
PEDEnd:
    End();
}

