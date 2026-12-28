//=============================================================================
// P_03_Bank_InterroMainDesk
//=============================================================================
class P_03_Bank_InterroMainDesk extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int DeskTalkedOnce;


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

    strOutput = strOutput @ "DeskTalkedOnce =" @ DeskTalkedOnce $ "LINE_BREAK";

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
    DeskTalkedOnce = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the interrogation of the guard at the main desk.");
MilestoneInterroMainDesk:
    Log("Start of the interrogation pattern at the main desk.");
    CheckVariables(DeskTalkedOnce, PEDOT_Equal, 1, 'RandomBarksInterroMainDesk');
    ChangeVariableValue(DeskTalkedOnce, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_02Iag', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_04Iag', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_06Iag', 1, , , 0, false);
    AddNote("Localization\\P_03_Bank", "P_03_Bank_InterroMainDesk", "Note_0019L");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_08Iag', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_10Iag', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBarksInterroMainDesk:
    Log("Where patterns are sent to give random barks if interro done.");
    JumpRandom('RandomAInterroMainDesk', 0.50, 'RandomBInterroMainDesk', 1.00, , , , , ,);
    End();
RandomAInterroMainDesk:
    Log("First random bark for interro main desk guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_11Iag', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBInterroMainDesk:
    Log("Second random bark for interro main desk guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_030_12Iag', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

