//=============================================================================
// P_08_SeoulOne_Conv_NDT_Elevator
//=============================================================================
class P_08_SeoulOne_Conv_NDT_Elevator extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Conv_played;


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

    strOutput = strOutput @ "Conv_played =" @ Conv_played $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier5')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier4')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Conv_played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Two soldiers come out of the elevator");
Elevator_opens:
    Log("");
    Log("Triggered when Sam back to the hallway // Trigger once only");
    CheckVariables(Conv_played, PEDOT_Equal, 1, 'THE_END');
    ChangeVariableValue(Conv_played, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Log("Elevator Door - <dings and opens>");
    Log("");
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_080_01Zwa', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '100', 2, , , , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_080_02Zun', 2, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_080_03Zwa', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_080_04Zun', 2, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_080_05Zwa', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '100', 3, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_080_06Zun', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '100', 4, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_080_07Zwa', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '100', 3, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_080_08Zun', 2, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_080_09Zwa', 1, , , 0, false);
    EndConversation(false);
THE_END:
    Log("(Conv_NDT_Elevator) => The end");
    End();
PEDEnd:
    End();
}

