//=============================================================================
// P_09_SeoulTwo_Mrkt2_com
//=============================================================================
class P_09_SeoulTwo_Mrkt2_com extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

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
        if (P.name == 'ENorthKoreanSoldier12')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier13')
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
    Log("controls market 2 communications");
Propaganda:
    Log("controls propaganda communications");
    Goal_Default(2, GOAL_Wait, 'yung', 2, Vect(4492.686035, 4120.123047, 551.000000), , 'yung_GuardPoint', , , , , MOVE_StandWalk, , MOVE_NotSpecified, 0.2);
    Goal_Default(1, GOAL_Wait, 'sit', 2, Vect(4683.375000, 3624.858887, 564.000000), , 'EChair', , , , 4, MOVE_StandWalk, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'sit');
Propaganda_Random:
    JumpRandom('Propaganda_01', 0.25, 'Propaganda_02', 0.50, 'Propaganda_03', 0.75, 'Propaganda_04', 1.00, ,);
    End();
Propaganda_01:
    Log("");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(4681.375000, 3624.858887, 564.000000), , 'EChair', , 'MicrSiNmTk0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_030_02Zeu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_030_01Zeu', 1, , , 0, false);
    EndConversation(false);
    Goal_Set(1, GOAL_Wait, 'wait', 2, Vect(4681.375000, 3624.858887, 564.000000), , 'EChair', , 'MicrSiNmPs0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Sleep(2 + FRand() * (5 - 2));
    Jump('Propaganda_Random');
Propaganda_02:
    Log("");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, '222', 1, Vect(4681.375000, 3624.858887, 564.000000), , 'EChair', , 'MicrSiNmTk0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_030_04Zeu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_030_03Zeu', 1, , , 0, false);
    EndConversation(false);
    Goal_Set(1, GOAL_Wait, 'wait', 2, Vect(4681.375000, 3624.858887, 564.000000), , 'EChair', , 'MicrSiNmPs0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Sleep(2 + FRand() * (5 - 2));
    Jump('Propaganda_Random');
Propaganda_03:
    Log("");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, '333', 1, Vect(4681.375000, 3624.858887, 564.000000), , 'EChair', , 'MicrSiNmTk0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_030_06Zeu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_030_05Zeu', 1, , , 0, false);
    EndConversation(false);
    Goal_Set(1, GOAL_Wait, 'wait', 2, Vect(4681.375000, 3624.858887, 564.000000), , 'EChair', , 'MicrSiNmPs0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Sleep(2 + FRand() * (5 - 2));
    Jump('Propaganda_Random');
Propaganda_04:
    Log("");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, '444', 1, Vect(4681.375000, 3624.858887, 564.000000), , 'EChair', , 'MicrSiNmTk0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_030_08Zeu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_030_07Zeu', 1, , , 0, false);
    EndConversation(false);
    Goal_Set(1, GOAL_Wait, 'wait', 2, Vect(4681.375000, 3624.858887, 564.000000), , 'EChair', , 'MicrSiNmPs0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Sleep(2 + FRand() * (5 - 2));
    Jump('Propaganda_Random');
THE_END_Propaganda:
    End();
PEDEnd:
    End();
}

