//=============================================================================
// P_09_SeoulTwo_NKGuard_StateCheck
//=============================================================================
class P_09_SeoulTwo_NKGuard_StateCheck extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int NK_GuardOut;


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

    strOutput = strOutput @ "NK_GuardOut =" @ NK_GuardOut $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanElite2')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite1')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    NK_GuardOut = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("this controls the convo at the crashsite");
Astro_Com:
    Log("");
    Sleep(1 + FRand() * (3 - 1));
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk', 2, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'listen', 2, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_01Phu', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'talk', 3, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen', 3, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_02Wan', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk', 4, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'listen', 4, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_03Phu', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'talk', 5, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen', 5, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_04Wan', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk', 6, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'listen', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_05Phu', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'talk', 7, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen', 7, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_06Wan', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk', 6, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'listen', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_07Phu', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'talk', 7, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen', 7, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_08Wan', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk', 6, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'listen', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_09Phu', 1, , , 0, false);
    EndConversation(true);
    End();
PEDEnd:
    End();
}

