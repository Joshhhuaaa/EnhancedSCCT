//=============================================================================
// P_06_Hokkaido_NightingaleChat
//=============================================================================
class P_06_Hokkaido_NightingaleChat extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax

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
        if (P.name == 'EDisplaceSoldier4')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier3')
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
    Log("Handles the nightingale chat in the old shoin near the Jeeps");
NightingaleChat:
    Log("Start the conversation between the 2 soldiers about the traps");
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(5354.583008, -2914.618652, 949.000000), , 'NightingaleTalk', , , , , MOVE_StandWalk, , , , , , , , , 1.000000, , , , , false);
    Goal_Set(1, GOAL_Wait, '666', 2, Vect(5354.583008, -2914.618652, 949.000000), , 'NightingaleTalk', , , , , MOVE_StandWalk, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'OldShoin_Entrance');
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(2, GOAL_MoveTo, 'PaulMove', 9, Vect(5567.967773, -2912.641602, 937.000000), , 'PaulWhenChatting', , , , , MOVE_StandWalk, , , , , , , , , 1.000000, , , , , true);
    Goal_Set(2, GOAL_Wait, '666', 2, Vect(5567.967773, -2912.641602, 937.000000), , 'PaulWhenChatting', , , , , MOVE_StandWalk, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'Nightingale_patrol');
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Argh', 4, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'SoundsLike', 3, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_040_01Pau', 1, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Nightingales_listen', 4, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Nightingales', 4, , , , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Protection', 3, , , , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_040_02Jas', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Ninjas', 6, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'NoSuchThing', 5, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Ninjas_listen', 4, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_040_03Pau', 1, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Georgia_listen', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'BackIn2004', 6, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'AttackedBy', 5, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_040_04Jas', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'URCrazy', 7, , , , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'URCrazy_listen', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_040_05Pau', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'TellYouWhat', 8, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IllPatrol', 7, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_040_06Jas', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Fine', 9, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Post', 8, , , , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Fine_listen', 8, , , , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_040_07Pau', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_040_08Jas', 2, , , 0, false);
    Log("");
    ResetGoals(2, '');
    ResetGoals(1, '');
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_040_09Pau', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_040_10Jas', 2, , , 0, false);
    EndConversation(false);
End:
    End();
PEDEnd:
    End();
}

