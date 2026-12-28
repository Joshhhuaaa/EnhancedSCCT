//=============================================================================
// P_11_KokuboSosho_InterroFirstTunnel
//=============================================================================
class P_11_KokuboSosho_InterroFirstTunnel extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int TalkedOnceFirstTunnel;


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

    strOutput = strOutput @ "TalkedOnceFirstTunnel =" @ TalkedOnceFirstTunnel $ "LINE_BREAK";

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
    TalkedOnceFirstTunnel = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with Sam interrogating one of the guards in the first tunnel area. Sam inquires about a way in the building.");
MilestoneInterroFirstTunnel:
    Log("Start of the interro pattern for one of the first guards.");
    CheckVariables(TalkedOnceFirstTunnel, PEDOT_Equal, 1, 'JumpRandomInterroFirstTunnel');
    ChangeVariableValue(TalkedOnceFirstTunnel, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_000_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_000_02Ryo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_000_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_000_04Ryo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_000_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_000_06Ryo', 1, , , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_InterroFirstTunnel", "Note_0016L");
    ChangeObjectiveBeaconStatus("", false, , "Toilet_Vent", true);
    End();
JumpRandomInterroFirstTunnel:
    Log("Where patterns are sent to jump to random line.");
    JumpRandom('RandomAInterroFirstTunnel', 0.50, 'RandomBInterroFirstTunnel', 1.00, , , , , ,);
    End();
RandomAInterroFirstTunnel:
    Log("First random line of first group interro.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_000_07Ryo', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBInterroFirstTunnel:
    Log("Second random line of first group interro.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_000_08Ryo', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

