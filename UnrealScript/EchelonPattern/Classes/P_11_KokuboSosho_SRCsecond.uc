//=============================================================================
// P_11_KokuboSosho_SRCsecond
//=============================================================================
class P_11_KokuboSosho_SRCsecond extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Played;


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

    strOutput = strOutput @ "Played =" @ Played $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EJapaneseSDFSoldier2')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier4')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the second side routine conversation.");
MilestoneSRCsecond:
    Log("Start of the second SRC.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).LoobyConversationPlayed, PEDOT_Equal, 0, 'TheEnd');
    CheckVariables(Played, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(Played, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_MoveTo, '1', 1, Vect(5315.283203, -7981.509277, -2120.000000), 'Shigekazu', 'SRCBpoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '1');
    Goal_Set(1, GOAL_Wait, '2', 2, Vect(5315.283203, -7981.509277, -2120.000000), 'Shigekazu', 'SRCBpoint', , , , 200, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_020_01Ryo', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '3', 1, , 'Zinan', , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_020_02Rai', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_020_03Ryo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_020_04Rai', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_020_05Ryo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_020_06Rai', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '4', 1, , , , , 'TalkStNmFd2Talk03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_020_07Ryo', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    End();
TheEnd:
    Log("Ends pattenr");
    End();
PEDEnd:
    End();
}

