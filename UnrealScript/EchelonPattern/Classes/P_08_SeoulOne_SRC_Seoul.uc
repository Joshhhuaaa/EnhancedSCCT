//=============================================================================
// P_08_SeoulOne_SRC_Seoul
//=============================================================================
class P_08_SeoulOne_SRC_Seoul extends EPattern;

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
    Log("Two guards have a chat about Seoul");
Seoul_SRC:
    Log("[Seoul_SRC] => Start conversation");
    CheckVariables(Conv_played, PEDOT_Equal, 1, 'Seoul_SRC_END');
    CheckVariables(V08_SeoulOne(Level.VarObject).Elite_near_bomb, PEDOT_Equal, 0, 'Seoul_SRC_END');
    CheckNPCState(2, 'Seoul_SRC_END', NPCState_Grabbed);
    CheckNPCState(2, 'Seoul_SRC_END', NPCState_Unconscious);
    CheckNPCState(2, 'Seoul_SRC_END', NPCState_Dead);
    Sleep(3);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Log("[Seoul_SRC] => Starting");
    Log("");
    Goal_Set(1, GOAL_Anim, '100', 2, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '105', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_020_01Don', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_020_02Wan', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '110', 4, , , , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '115', 3, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_020_03Don', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_020_04Wan', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '110', 6, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '115', 5, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_020_05Don', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_020_06Wan', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '120', 8, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '125', 7, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_020_07Don', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_020_08Wan', 2, , , 0, false);
    Log("");
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, '130', 8, , , , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '135', 7, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_020_09Don', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Conv_played, 1, PEDVMT_SetTo);
    Sleep(2);
Seoul_SRC_END:
    Log("|SRC_Seoul] => Seoul_SRC_End reached (Elite_near_bomb = 0 or already played once)");
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Patrol, '999', 9, , , , 'PAT_Alley_Li');
    End();
PEDEnd:
    End();
}

