//=============================================================================
// P_11_KokuboSosho_SRCfirst
//=============================================================================
class P_11_KokuboSosho_SRCfirst extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Counter;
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

    strOutput = strOutput @ "Counter =" @ Counter $ "LINE_BREAK";
    strOutput = strOutput @ "Played =" @ Played $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EJapaneseSDFSoldier1')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier0')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Counter = 0;
    Played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the first side routine conversation.");
MilestoneSRCfirst:
    Log("Start of the first SRC.");
    CheckVariables(Counter, PEDOT_Equal, 0, 'TheEnd');
    CheckVariables(Played, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(Played, 1, PEDVMT_SetTo);
    Sleep(8 + FRand() * (10 - 8));
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_010_01Yas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_010_02Mam', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_010_03Yas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_010_04Mam', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_010_05Yas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_010_06Mam', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_010_07Yas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_010_08Mam', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_010_09Yas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_010_10Mam', 2, , , 0, false);
    EndConversation(false);
    End();
TheEnd:
    Log("Ends conversation");
    ChangeVariableValue(Counter, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

