//=============================================================================
// P_03_Bank_InterroGarden
//=============================================================================
class P_03_Bank_InterroGarden extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int GardenTalkedOnce;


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

    strOutput = strOutput @ "GardenTalkedOnce =" @ GardenTalkedOnce $ "LINE_BREAK";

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
    GardenTalkedOnce = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the interrogation of one of the 3 guards in the garden area.");
MilestoneInterroGarden:
    Log("When Sam interrogates the guard in the garden area.");
    CheckVariables(GardenTalkedOnce, PEDOT_Equal, 1, 'RandomBarksInterroGarden');
    ChangeVariableValue(GardenTalkedOnce, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_020_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_020_02Emi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_020_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_020_04Emi', 1, , , 0, false);
    AddNote("Localization\\P_03_Bank", "P_03_Bank_InterroGarden", "Note_0017L");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_020_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_020_06Emi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_020_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarksInterroGarden:
    Log("Where patterns are sent to give random barks if interro done.");
    JumpRandom('RandomAInterroGarden', 0.50, 'RandomBInterroGarden', 1.00, , , , , ,);
    End();
RandomAInterroGarden:
    Log("First random bark for interro garden guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_020_08Emi', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBInterroGarden:
    Log("Second random bark for interro garden guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_020_09Emi', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

