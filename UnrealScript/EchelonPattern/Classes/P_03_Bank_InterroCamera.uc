//=============================================================================
// P_03_Bank_InterroCamera
//=============================================================================
class P_03_Bank_InterroCamera extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int CameraTalkedOnce;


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

    strOutput = strOutput @ "CameraTalkedOnce =" @ CameraTalkedOnce $ "LINE_BREAK";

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
    CameraTalkedOnce = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the interrogation of one of the 2 guards in the camera room.");
MilestoneInterroCamera:
    Log("When Sam interrogates the guard in the camera room.");
    CheckVariables(CameraTalkedOnce, PEDOT_Equal, 1, 'RandomBarksInterroCamera');
    ChangeVariableValue(CameraTalkedOnce, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_02Sal', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_04Sal', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_06Sal', 1, , , 0, false);
    ChangeObjectiveBeaconStatus("", false, , "Main_Security_Vent", true);
    AddNote("Localization\\P_03_Bank", "P_03_Bank_InterroCamera", "Note_0019L");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_08Sal', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_09Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarksInterroCamera:
    Log("Where patterns are sent to give random barks if interro done.");
    JumpRandom('RandomAInterroCamera', 0.50, 'RandomBInterroCamera', 1.00, , , , , ,);
    End();
RandomAInterroCamera:
    Log("First random bark for interro camera guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_10Sal', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBInterroCamera:
    Log("Second random bark for interro camera guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_000_11Sal', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

