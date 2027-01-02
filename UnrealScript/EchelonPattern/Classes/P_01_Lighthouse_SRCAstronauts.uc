//=============================================================================
// P_01_Lighthouse_SRCAstronauts
//=============================================================================
class P_01_Lighthouse_SRCAstronauts extends EPattern;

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
    Log("Handles the SRC between two guards about the astronauts.");
AstronautsStart:
    Log("Play Conversation about the International Space Station");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gSRCAstronauts, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , , , , , , true, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'TooBad', 3, , , , , 'LookStNmUp1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Overcast', 2, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TooBad_listen', 2, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_020_01Rub', 2, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_020_02Hec', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'TheySay', 4, , , , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Debris', 3, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TheySay_listen', 4, , , , , 'LookStNmUp1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Debris_listen', 3, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_020_03Rub', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Debris_what', 5, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'AreYou', 4, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Debris_listen', 4, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_020_04Hec', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Madre', 6, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Accident', 5, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Madre_listen', 6, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Accident_listen', 5, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_020_05Rub', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Hmmm', 7, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Error', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Hmmm_listen', 6, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_020_06Hec', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Him', 8, , , , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Flaming', 7, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Him_listen', 7, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_020_07Rub', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Ay', 8, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_020_08Hec', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Education', 9, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Difference', 8, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TheOne_listen', 8, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_SRC_01_020_09Rub', 2, , , 0, false);
    Log("");
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    End();
PEDEnd:
    End();
}

