//=============================================================================
// P_05_Displace01_InterroLobbyGuardA
//=============================================================================
class P_05_Displace01_InterroLobbyGuardA extends EPattern;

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
    Log("Interrogation of a lobby guard");
BeginInterro:
    Log("Triggered if Sam grabs a lobby guard after finding the code to Security");
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'RandomLoop');
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_NotEqual, 1, 'BeginInterroWOCode');
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_InterroLobbyGuardA", "Note_0021L");
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_060_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_01Fis', 0, , , 0, false);
INT_05_060_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_02Jor', 0, , , 0, false);
INT_05_060_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_03Fis', 0, , , 0, false);
INT_05_060_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_04Jor', 0, , , 0, false);
INT_05_060_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_05Fis', 0, , , 0, false);
    EndConversation(false);
    End();
BeginInterroWOCode:
    Log("Triggered if Sam grabs before finding the code to Security");
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_060_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_06Fis', 0, , , 0, false);
INT_05_060_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_07Jor', 0, , , 0, false);
INT_05_060_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_08Fis', 0, , , 0, false);
INT_05_060_09:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_09Jor', 0, , , 0, false);
INT_05_060_10:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_10Fis', 0, , , 0, false);
INT_05_060_11:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_11Jor', 0, , , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_InterroLobbyGuardA", "Note_0022L");
    SendUnrealEvent('EKeyPadServer', 'event_ShowCode');
    End();
RandomLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
    End();
Alt1:
    Log("Alternative line 1");
INT_05_060_12:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_12Jor', 0, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternative line 2");
INT_05_060_13:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_060_13Jor', 0, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

