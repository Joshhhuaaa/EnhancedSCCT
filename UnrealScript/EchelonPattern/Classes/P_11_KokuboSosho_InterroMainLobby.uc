//=============================================================================
// P_11_KokuboSosho_InterroMainLobby
//=============================================================================
class P_11_KokuboSosho_InterroMainLobby extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int TalkedOnceLobby;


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

    strOutput = strOutput @ "TalkedOnceLobby =" @ TalkedOnceLobby $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    if (!bInit)
    {
		bInit = true;
    TalkedOnceLobby = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with Sam interrogating one of the guards of the main lobby. Sam inquires about the general state of things.");
MilestoneInterroMainLobby:
    Log("Start of the interro pattern of one of the lobby npcs.");
    CheckVariables(TalkedOnceLobby, PEDOT_Equal, 1, 'JumpRandomInterroMainLobby');
    ChangeVariableValue(TalkedOnceLobby, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_010_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_010_02Yos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_010_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_010_04Yos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_010_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_010_06Yos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_010_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_010_08Yos', 1, , , 0, false);
    EndConversation(false);
    End();
JumpRandomInterroMainLobby:
    Log("Where patterns are sent to jump to random line.");
    JumpRandom('RandomAInterroMainLobby', 0.50, 'RandomBInterroMainLobby', 1.00, , , , , ,);
    End();
RandomAInterroMainLobby:
    Log("First random line of lobby interro.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_010_09Yos', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBInterroMainLobby:
    Log("Second random line of lobby interro.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_010_10Yos', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

