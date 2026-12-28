//=============================================================================
// P_06_Hokkaido_JeepChat
//=============================================================================
class P_06_Hokkaido_JeepChat extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadyTriggered;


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

    strOutput = strOutput @ "AlreadyTriggered =" @ AlreadyTriggered $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier2')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier1')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadyTriggered = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles the conversation of the 2 guys around the Jeeps");
JeepChat:
    Log("When the NPC leaves the Dojo and lits the candle");
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'Around_The_JeepsB');
    Goal_Set(2, GOAL_MoveTo, '666', 9, Vect(6772.283203, -417.939392, 862.000000), , 'LightCandle', , , , , MOVE_StandWalk, , , , , , , , , 0.460000, , , , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , 'CandleDojo', , 'CandleDojo', 'ZippStNmLt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    End();
StartConversation:
    Log("Two guards in the first courtyard talk about their cool trucks");
    CheckVariables(AlreadyTriggered, PEDOT_Equal, 1, 'DontTrigger');
    ChangeVariableValue(AlreadyTriggered, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_MoveTo, '666', 9, Vect(6464.439941, -1477.496948, 830.000000), , 'JeepChatPointB', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_Wait, '666', 8, Vect(6464.439941, -1477.496948, 830.000000), , 'JeepChatPointB', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_MoveTo, 2, , '');
    Goal_Set(1, GOAL_MoveTo, 'Lean', 9, Vect(6303.114746, -1512.294556, 829.000000), , 'MiroslavLeanPoint', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(1, GOAL_Wait, '666', 8, Vect(6303.114746, -1512.294556, 829.000000), , 'MiroslavLeanPoint', , 'LeanStNmCC2', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_MoveTo, 1, , 'Lean');
    CheckNPCState(1, 'donttrigger2', NPCState_Moving);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , false, false);
    Goal_Set(2, GOAL_Anim, 'Talk', 7, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_030_01Mir', 1, , , 0, false);
    ResetGoals(2, 'Talk');
    Goal_Set(2, GOAL_Anim, 'Talk', 9, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_030_02Max', 2, , , 0, false);
    ResetGoals(2, 'Talk');
    Goal_Set(2, GOAL_Anim, 'Talk', 9, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_030_03Mir', 1, , , 0, false);
    ResetGoals(2, 'Talk');
    Goal_Set(2, GOAL_Anim, 'Talk', 9, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_030_04Max', 2, , , 0, false);
    ResetGoals(2, 'Talk');
    Goal_Set(2, GOAL_Anim, 'Talk', 9, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_030_05Mir', 1, , , 0, false);
    ResetGoals(2, 'Talk');
    Goal_Set(2, GOAL_Anim, 'Talk', 9, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_030_06Max', 2, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_030_07Mir', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_030_08Max', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'LeanStNmBg2', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Patrol, '666', 8, , , , 'Around_The_Jeeps');
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_030_09Mir', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_030_10Max', 2, , , 0, false);
    EndConversation(false);
donttrigger2:
    ResetGoals(2, '');
DontTrigger:
    End();
PEDEnd:
    End();
}

