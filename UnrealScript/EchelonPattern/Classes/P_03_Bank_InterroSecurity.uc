//=============================================================================
// P_03_Bank_InterroSecurity
//=============================================================================
class P_03_Bank_InterroSecurity extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int SecurityTalkedOnce;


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

    strOutput = strOutput @ "SecurityTalkedOnce =" @ SecurityTalkedOnce $ "LINE_BREAK";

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
    SecurityTalkedOnce = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the interrogation of one of the guards in the security booth near the stairs.");
MilestoneInterroSecurity:
    Log("Start of the interrogation pattern in the security booth A.");
    CheckVariables(SecurityTalkedOnce, PEDOT_Equal, 1, 'RandomBarksInterroSecurity');
    ChangeVariableValue(SecurityTalkedOnce, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_010_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_010_02Est', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_010_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_010_04Est', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_010_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_010_06Est', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_010_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_010_08Est', 1, , , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_03_Bank", "P_03_Bank_InterroSecurity", "Note_0026L");
    End();
RandomBarksInterroSecurity:
    Log("Where patterns are sent to give random barks if interro done.");
    JumpRandom('RandomAInterroSecurity', 0.50, 'RandomBInterroSecurity', 1.00, , , , , ,);
    End();
RandomAInterroSecurity:
    Log("First random bark for interro security guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_010_09Est', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBInterroSecurity:
    Log("Second random bark for interro security guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_010_10Est', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

