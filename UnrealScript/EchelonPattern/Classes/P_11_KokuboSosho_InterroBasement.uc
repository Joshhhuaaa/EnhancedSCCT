//=============================================================================
// P_11_KokuboSosho_InterroBasement
//=============================================================================
class P_11_KokuboSosho_InterroBasement extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int TalkedOnceBasement;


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

    strOutput = strOutput @ "TalkedOnceBasement =" @ TalkedOnceBasement $ "LINE_BREAK";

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
    TalkedOnceBasement = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with Sam interrogating one of the guards in the central basement area. Sam inquires about the non-lethal ammo they use.");
MilestoneInterroBasement:
    Log("Start of the interro pattern for a basement guard.");
    CheckVariables(TalkedOnceBasement, PEDOT_Equal, 1, 'JumpRandomInterroBasement');
    ChangeVariableValue(TalkedOnceBasement, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_030_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_030_02Hos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_030_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_030_04Hos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_030_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_030_06Hos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_030_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_030_08Hos', 1, , , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_InterroBasement", "Note_0016L");
    SendPatternEvent('Comm', 'KOWeaponsCommunications');
    End();
JumpRandomInterroBasement:
    Log("Where patterns are sent to jump to random line.");
    JumpRandom('RandomAInterroBasement', 0.50, 'RandomBInterroBasement', 1.00, , , , , ,);
    End();
RandomAInterroBasement:
    Log("First random line for interro basement.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_030_09Hos', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBInterroBasement:
    Log("Second random line for interro basement.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_030_10Hos', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

