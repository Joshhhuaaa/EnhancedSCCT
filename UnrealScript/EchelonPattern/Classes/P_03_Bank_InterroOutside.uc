//=============================================================================
// P_03_Bank_InterroOutside
//=============================================================================
class P_03_Bank_InterroOutside extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int OutsideTalkedOnce;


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

    strOutput = strOutput @ "OutsideTalkedOnce =" @ OutsideTalkedOnce $ "LINE_BREAK";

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
    OutsideTalkedOnce = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the interrogation of the guard outside.");
MilestoneInterroOutside:
    Log("Start of the interrogation pattern at the outside area.");
    CheckVariables(OutsideTalkedOnce, PEDOT_Equal, 1, 'RandomBarksInterroOutside');
    ChangeVariableValue(OutsideTalkedOnce, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_070_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_070_02Ado', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_070_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_070_04Ado', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_070_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_070_06Ado', 1, , , 0, false);
    AddNote("Localization\\P_03_Bank", "P_03_Bank_InterroOutside", "Note_0015L");
    SendUnrealEvent('BackKeypad', 'event_ShowCode');
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_070_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarksInterroOutside:
    Log("Where patterns are sent to give random barks if interro done.");
    JumpRandom('RandomAInterroOutside', 0.50, 'RandomBInterroOutside', 1.00, , , , , ,);
    End();
RandomAInterroOutside:
    Log("First random bark for interro outside guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_070_08Ado', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBInterroOutside:
    Log("Second random bark for interro outside guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_070_09Ado', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

