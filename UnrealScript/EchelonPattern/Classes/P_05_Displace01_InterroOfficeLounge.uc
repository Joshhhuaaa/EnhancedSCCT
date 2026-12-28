//=============================================================================
// P_05_Displace01_InterroOfficeLounge
//=============================================================================
class P_05_Displace01_InterroOfficeLounge extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int InterroComplete;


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

    strOutput = strOutput @ "InterroComplete =" @ InterroComplete $ "LINE_BREAK";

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
    InterroComplete = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern manages the interrogation of the executive in the office lounge");
BeginInterro:
    Log("Sam grabbed the exec and starts the interrogation");
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'AltRandom');
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_000_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_000_01Fis', 0, , , 0, false);
INT_05_000_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_000_02Rob', 1, , , 0, false);
INT_05_000_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_000_03Fis', 0, , , 0, false);
INT_05_000_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_000_04Rob', 1, , , 0, false);
INT_05_000_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_000_05Fis', 0, , , 0, false);
INT_05_000_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_000_06Rob', 1, , , 0, false);
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_InterroOfficeLounge", "Note_0016L");
INT_05_000_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_000_07Fis', 0, , , 0, false);
INT_05_000_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_000_08Rob', 1, , , 0, false);
    EndConversation(false);
    SendUnrealEvent('EKeyPadOffice', 'event_ShowCode');
    End();
AltRandom:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
Alt1:
    Log("Alternate response no2 after main interrogation");
INT_05_000_09:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_000_09Rob', 1, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternate response no3 after main interrogation");
INT_05_000_10:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_000_10Rob', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

