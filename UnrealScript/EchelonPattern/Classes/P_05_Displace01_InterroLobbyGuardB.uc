//=============================================================================
// P_05_Displace01_InterroLobbyGuardB
//=============================================================================
class P_05_Displace01_InterroLobbyGuardB extends EPattern;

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
    Log("Interrogation of the another lobby guard");
BeginInterro:
    Log("Triggered if Sam grabs another guar in the lobby");
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'RandomLoop');
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_070_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_070_01Fis', 0, , , 0, false);
INT_05_070_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_070_02Lou', 1, , , 0, false);
INT_05_070_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_070_03Fis', 0, , , 0, false);
INT_05_070_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_070_04Lou', 1, , , 0, false);
INT_05_070_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_070_05Fis', 0, , , 0, false);
INT_05_070_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_070_06Lou', 1, , , 0, false);
INT_05_070_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_070_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
    End();
Alt1:
    Log("Alternative line 1");
INT_05_070_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_070_08Lou', 1, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternative line 2");
INT_05_070_09:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_070_09Lou', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

