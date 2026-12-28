//=============================================================================
// P_09_SeoulTwo_NKGuard
//=============================================================================
class P_09_SeoulTwo_NKGuard extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Com_played;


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

    strOutput = strOutput @ "Com_played =" @ Com_played $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier11')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier13')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Com_played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("this controls the com in Market 2");
Boot_Com:
    Log("start boot speech");
    CheckVariables(Com_played, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(Com_played, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Wait, 'howait', 1, Vect(4291.291992, 4112.541992, 543.097412), 'NKSol_Yung', 'Prison', , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Sleep(1 + FRand() * (3 - 1));
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , false, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk1', 2, , 'NKSol_Yung', , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'listen1', 2, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_01Bae', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'talk2', 3, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen2', 3, , 'NKSol_Yung', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_02Chi', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk3', 4, , 'NKSol_Yung', , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'listen3', 4, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_03Bae', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'talk4', 5, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen4', 5, , 'NKSol_Yung', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_04Chi', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk5', 6, , 'NKSol_Yung', , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'listen5', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_05Bae', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'talk6', 7, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen6', 7, , 'NKSol_Yung', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_06Chi', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk7', 6, , 'NKSol_Yung', , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'listen7', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_07Bae', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'talk8', 7, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen8', 7, , 'NKSol_Yung', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_08Chi', 2, , , 0, false);
    ResetGoals(2, '');
    EndConversation(true);
    Sleep(1);
    Goal_Default(2, GOAL_Patrol, 'mccpatrol', 1, , , , 'MCC_Patrol');
    ResetGoals(1, '');
    Sleep(1);
    Goal_Default(1, GOAL_Patrol, 'hopatrol', 1, , , , 'Kim_Run2');
    End();
TheEndObjectives:
    Log("where boot com comes to end");
    End();
PEDEnd:
    End();
}

