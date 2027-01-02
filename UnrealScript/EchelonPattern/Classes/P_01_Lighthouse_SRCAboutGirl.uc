//=============================================================================
// P_01_Lighthouse_SRCAboutGirl
//=============================================================================
class P_01_Lighthouse_SRCAboutGirl extends EPattern;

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
    Log("Handles the conversation between two guards about a girl.");
StartAboutAGirl:
    Log("Play Conversation about a girl.");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gSRCAboutAGirl, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , , , , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Chiquita', 2, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Chiquita_listen', 2, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_010_01Lie', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'TheOne', 4, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HowCould', 3, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TheOne_listen', 3, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_010_02Ign', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'SheCalled', 5, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Dinner', 4, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'SheCalled_listen', 4, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_010_03Lie', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Ricks', 6, , , , , 'WhatStNmNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Expensive', 5, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Ricks_listen', 5, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_010_04Ign', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'HehHeh', 7, , , , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Baby', 6, , , , , 'WhatStNmNt0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HehHeh_listen', 6, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_010_05Lie', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_010_06Ign', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'YouThink', 8, , , , , 'WhatStNmNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Borrow', 7, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'YouThink_listen', 7, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_010_07Lie', 1, , , 0, false);
    Log("");
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    End();
PEDEnd:
    End();
}

