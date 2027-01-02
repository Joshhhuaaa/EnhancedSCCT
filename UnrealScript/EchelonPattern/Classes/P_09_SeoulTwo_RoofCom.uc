//=============================================================================
// P_09_SeoulTwo_RoofCom
//=============================================================================
class P_09_SeoulTwo_RoofCom extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier1')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier2')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier3')
            Members[3] = P.controller;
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
Roof_Speech:
    Log("");
    Sleep(1 + FRand() * (3 - 1));
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 3, , , , true, false);
    Log("");
    Goal_Set(3, GOAL_Anim, 'talk', 1, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen', 1, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_000_01Bo', 3, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk', 2, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'listen', 2, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_000_02Don', 1, , , 0, false);
    Log("");
    Goal_Set(3, GOAL_Anim, 'talk', 3, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen', 3, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_000_03Bo', 3, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk', 4, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'listen', 4, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_000_04Don', 1, , , 0, false);
    Log("");
    Goal_Set(3, GOAL_Anim, 'talk', 5, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen', 5, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_000_05Bo', 3, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talk', 6, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'listen', 6, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_000_06Don', 1, , , 0, false);
    Log("");
    Goal_Set(3, GOAL_Anim, 'talk', 7, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen', 7, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_000_07Bo', 3, , , 0, false);
    EndConversation(true);
    Sleep(2);
    SendPatternEvent('NDT', 'Patrols');
    End();
PEDEnd:
    End();
}

