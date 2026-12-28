//=============================================================================
// P_08_SeoulOne_Conv_Elite_Map
//=============================================================================
class P_08_SeoulOne_Conv_Elite_Map extends EPattern;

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
        if (P.name == 'ENorthKoreanElite0')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite1')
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
    Log("A couple of special forces argue about their map");
Map_Conv:
    Log("");
    Log("Triggered when Sam gets to the alley // Trigger once only");
    CheckVariables(Conv_played, PEDOT_Equal, 1, 'THE_END');
    ChangeVariableValue(Conv_played, 1, PEDVMT_SetTo);
    Sleep(0.5 + FRand() * (1.5 - 0.5));
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '400', 2, , , , , 'MappStNrNt0_1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '410', 1, Vect(-10207.586914, -3949.689453, 11.999390), , 'EInfoPoint_Li02', , 'MappStNrNt0', , , MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Anim, '500', 3, , , , , 'TalkStNmFd204', false, , , , , false, true, , false, , , , None, 10, , 0.2, , , false);
    Goal_Set(2, GOAL_Wait, '510', 1, Vect(-10221.072266, -3776.587646, 9.999390), 'EInfoPoint_map', 'EInfoPoint_Soo_01', , , , , MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_050_01Li', 1, , , 0, false);
    Log("");
    Log("");
    Goal_Set(1, GOAL_Wait, '420', 3, Vect(-10207.586914, -3949.689453, 11.999390), , 'EInfoPoint_Li02', , 'MappStNrNt0', , , MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Anim, '515', 4, , 'EInfoPoint_map', , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Wait, '520', 3, Vect(-10221.072266, -3776.587646, 9.999390), 'EInfoPoint_map', 'EInfoPoint_Soo_01', , , , , MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_050_04Soo', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '425', 5, , , , , 'TalkStNmFd203', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '430', 4, Vect(-10207.586914, -3949.689453, 11.999390), , 'EInfoPoint_Li02', , , , , MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '530', 4, Vect(-10221.072266, -3776.587646, 9.999390), 'EInfoPoint_map', 'EInfoPoint_Soo_01', , , , , MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_050_05Li', 1, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Wait, '440', 5, Vect(-10207.586914, -3949.689453, 11.999390), , 'EInfoPoint_Li02', , 'TalkStNmFd203', , , MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Anim, '535', 6, , 'EInfoPoint_map', , , 'ConvStNmLB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Wait, '540', 5, Vect(-10221.072266, -3776.587646, 9.999390), 'EInfoPoint_map', 'EInfoPoint_Soo_01', , , , , MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_050_06Soo', 2, , , 0, false);
    Log("NKElite_Soo - <goes to take a leak>");
    Goal_Set(2, GOAL_MoveTo, '545', 7, Vect(-12827.249023, -412.323364, -38.000610), 'EInfoPoint_manhole', 'EInfoPoint_Pee02', , , , , MOVE_StandWalk, , , , , , , , , 0.600000, , , , , false);
    Sleep(1);
    Log("");
    Goal_Set(1, GOAL_Anim, '445', 8, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Default(1, GOAL_Wait, '450', 7, Vect(0.000000, 0.000000, 0.000000), , , , 'MappStNrNt0', , , MOVE_StandWalk, , MOVE_StandWalk, 0.2);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_050_07Li', 1, , , 0, false);
    Log("");
    Goal_Default(1, GOAL_Wait, '460', 9, Vect(0.000000, 0.000000, 0.000000), , , , 'MappStNrNt0', , , MOVE_StandWalk, , MOVE_StandWalk, 0.2);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_050_08Soo', 2, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_MoveTo, 2, , '545');
    SendPatternEvent('P_08_SeoulOne_BackTh_Elite', 'BackTh_Pee');
THE_END:
    Log("(Conv_Elite_Map) => THE END");
    End();
PEDEnd:
    End();
}

