//=============================================================================
// P_06_Hokkaido_InteriorGardenChat
//=============================================================================
class P_06_Hokkaido_InteriorGardenChat extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadyStarted;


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

    strOutput = strOutput @ "AlreadyStarted =" @ AlreadyStarted $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier10')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier11')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadyStarted = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles the conversation about Milan in the garden just after the Old Shoin");
MilanChat:
    Log("Two guards talk about Milan.");
    End();
StartChat:
    Log("");
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'InteriorGarden_AllAround');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'InteriorGarden_Balcony');
    CheckVariables(AlreadyStarted, PEDOT_Equal, 1, 'DontTalk');
    ChangeVariableValue(AlreadyStarted, 1, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).MilanChatInAction, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Wait, 'TurnToWendell', 9, Vect(0.000000, 0.000000, 0.000000), 'ConversationStart', , , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'TurnToWendell');
    Goal_Set(2, GOAL_Wait, 'WaitForReaction', 9, Vect(0.000000, 0.000000, 0.000000), , , , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_MoveTo, 'ReactGotoMeet', 8, Vect(1173.416138, -3074.502441, 828.000000), , 'ChatPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(2, GOAL_Wait, 'WaitHere', 7, Vect(1173.480469, -3119.441406, 828.000000), , 'ChatPoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Anim, 'HeyWendell', 3, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'SeenMilan', 2, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_070_01Zar', 1, , , 0, false);
    Goal_Set(1, GOAL_MoveTo, 'GotoChat', 9, Vect(2046.558472, -3185.876465, 935.000000), , 'ChatPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Wait, 'ListenWait', 1, Vect(2046.558472, -3185.876465, 935.000000), 'ChatPoint', 'ChatPointB', , 'TalkStNmFd2Talk02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_MoveTo, 2, , 'ReactGotoMeet');
    Log("");
    Goal_Set(1, GOAL_Anim, 'Milan_listen', 3, , , , , 'TalkStNmFd2Talk02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'MilanYeah', 3, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'MeetingWhy', 2, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_070_02Wen', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'CarlLooking', 4, , , , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Carl_listen', 3, , , , , 'TalkStNmFd2Talk02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_070_03Zar', 1, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'CarlLooking_listen', 5, , , , , 'TalkStNmFd2Talk02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'CarlThought', 5, , , , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Microphones', 4, , , , , 'TalkStNmFd2Talk02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_070_04Wen', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'UNoCarl', 6, , , , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'UNO_Listen', 5, , , , , 'TalkStNmFd2Talk02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_070_05Zar', 1, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'GoodPoint_listen', 7, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Yeah', 7, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'GoodPoint', 6, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_070_06Wen', 2, , , 0, false);
    Log("");
    EndConversation(false);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).MilanChatInAction, 0, PEDVMT_SetTo);
    ResetGoals(1, '');
    CheckVariables(V06_Hokkaido(Level.VarObject).SprinklersGarden, PEDOT_Equal, 1, 'WaitForSprinklers');
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'InteriorGarden_AllAround');
    End();
WaitForSprinklers:
    Log("Gives a goal wait of 10 seconds if sprinklers in garden are activated then returns to patrol");
    Goal_Set(2, GOAL_Wait, 'WaitForSprinklers', 9, Vect(1799.677979, -4024.431396, 939.000000), , 'SprinklerHidePointB', , , , 10, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 2, , 'WaitForSprinklers');
    ResetGoals(2, '');
DontTalk:
    End();
PEDEnd:
    End();
}

