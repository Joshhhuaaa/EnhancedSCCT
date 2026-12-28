//=============================================================================
// P_03_Bank_InterroLobby
//=============================================================================
class P_03_Bank_InterroLobby extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int LobbyTalkedOnce;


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

    strOutput = strOutput @ "LobbyTalkedOnce =" @ LobbyTalkedOnce $ "LINE_BREAK";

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
    LobbyTalkedOnce = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the interrogation of the sleeping guard in the lobby.");
MilestoneInterroLobby:
    Log("Start of the lobby interrogation.");
    CheckVariables(LobbyTalkedOnce, PEDOT_Equal, 1, 'RandomBarksBInterroLobby');
    ChangeVariableValue(LobbyTalkedOnce, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_02Rod', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_04Rod', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_06Rod', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_08Rod', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_10Rod', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_11Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarksBInterroLobby:
    Log("Where patterns are sent to give random barks if interro done.");
    JumpRandom('RandomBAInterroLobby', 0.50, 'RandomBBInterroLobby', 1.00, , , , , ,);
    End();
RandomBAInterroLobby:
    Log("First random bark for interro B lobby guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_12Rod', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBBInterroLobby:
    Log("Second random bark for interro B lobby guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_040_13Rod', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

