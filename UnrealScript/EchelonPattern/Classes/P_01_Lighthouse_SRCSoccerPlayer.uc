//=============================================================================
// P_01_Lighthouse_SRCSoccerPlayer
//=============================================================================
class P_01_Lighthouse_SRCSoccerPlayer extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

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
        if (P.name == 'EPeoplesVoiceSoldier6')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier3')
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
    Log("Handles the SRC between two guards about a soccer player.");
BeginSoccerPlayerConv:
    Log("Play Conversation about a soccer player.");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gSRCSoccerPlayer, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , , , , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Have', 3, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Papers', 2, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Have_listen', 2, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_01Ste', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'No', 3, , , , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_02Qui', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'ItsIts', 3, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_03Ste', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Hernandez', 3, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_04Qui', 2, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_05Ste', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'NoDead', 3, , , , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_06Qui', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'worse', 3, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_07Ste', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Traded', 4, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'NotHear', 3, , , , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_08Qui', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'ISwear', 3, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_09Ste', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'IfYou', 5, , , , , 'TalkStNmFd1_TkEg02', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Swear', 4, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'BowlingBall', 3, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'IfYou_listen', 4, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Swear_listen', 3, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_10Qui', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Itstrue', 4, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_11Ste', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Imgoing', 4, , , , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_030_12Qui', 2, , , 0, false);
    Log("");
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    End();
PEDEnd:
    End();
}

