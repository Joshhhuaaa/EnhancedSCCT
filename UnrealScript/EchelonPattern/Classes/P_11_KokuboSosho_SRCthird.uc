//=============================================================================
// P_11_KokuboSosho_SRCthird
//=============================================================================
class P_11_KokuboSosho_SRCthird extends EPattern;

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
        if (P.name == 'EJapaneseSDFSoldier13')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier14')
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
    Log("This pattern handles the third side routine conversation.");
MilestoneSRCthird:
    Log("Start of the third SRC.");
    Sleep(1 + FRand() * (2 - 1));
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'TheEnd');
    CheckVariables(Played, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(Played, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_030_01Yos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_030_02Yas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_030_03Yos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_030_04Yas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_030_05Yos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SRC_11_030_06Yas', 2, , , 0, false);
    EndConversation(false);
    End();
TheEnd:
    Log("Ends pattern");
    End();
PEDEnd:
    End();
}

