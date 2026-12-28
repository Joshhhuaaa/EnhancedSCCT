//=============================================================================
// P_11_KokuboSosho_InterroCapturers
//=============================================================================
class P_11_KokuboSosho_InterroCapturers extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int TalkedOnceCapturers;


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

    strOutput = strOutput @ "TalkedOnceCapturers =" @ TalkedOnceCapturers $ "LINE_BREAK";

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
    TalkedOnceCapturers = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with Sam interrogating one of the guards who held him captive. Sam taunts them, gives back pain.");
MilestoneInterroCapturers:
    Log("Start of the interro pattern of one of the guard holding Sam captive.");
    CheckVariables(TalkedOnceCapturers, PEDOT_Equal, 1, 'JumpRandomInterroCapturers');
    ChangeVariableValue(TalkedOnceCapturers, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_060_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_060_02Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_060_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_060_04Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_060_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_060_06Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_060_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_060_08Fuj', 1, , , 0, false);
    EndConversation(false);
    End();
JumpRandomInterroCapturers:
    Log("Where patterns are sent to jump to random line.");
    JumpRandom('RandomBInterroCapturers', 0.50, 'RandomCInterroCapturers', 1.00, , , , , ,);
    End();
RandomBInterroCapturers:
    Log("Second random line of capturers interro.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_060_09Fuj', 1, , , 0, false);
    EndConversation(false);
    End();
RandomCInterroCapturers:
    Log("Third random line of capturers interro.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_060_10Fuj', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

