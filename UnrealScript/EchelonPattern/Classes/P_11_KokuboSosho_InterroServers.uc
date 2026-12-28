//=============================================================================
// P_11_KokuboSosho_InterroServers
//=============================================================================
class P_11_KokuboSosho_InterroServers extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int TalkedOnceServers;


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

    strOutput = strOutput @ "TalkedOnceServers =" @ TalkedOnceServers $ "LINE_BREAK";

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
    TalkedOnceServers = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with Sam interrogating one of the guards of the servers. Sam inquires about general security.");
MilestoneInterroServers:
    Log("Start of the interro pattern of one of the servers npcs.");
    CheckVariables(TalkedOnceServers, PEDOT_Equal, 1, 'JumpRandomInterroServers');
    ChangeVariableValue(TalkedOnceServers, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_040_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_040_02Kis', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_040_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_040_04Kis', 1, , , 0, false);
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_InterroServers", "Note_0015L");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_040_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_040_08Kis', 1, , , 0, false);
    EndConversation(false);
    End();
JumpRandomInterroServers:
    Log("Where patterns are sent to jump to random line.");
    JumpRandom('RandomAInterroServers', 0.50, 'RandomBInterroServers', 1.00, , , , , ,);
    End();
RandomAInterroServers:
    Log("First random line of servers interro.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_040_09Kis', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBInterroServers:
    Log("Second random line of servers interro.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_040_10Kis', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

