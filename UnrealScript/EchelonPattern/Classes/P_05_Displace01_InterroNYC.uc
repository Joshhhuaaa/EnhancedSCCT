//=============================================================================
// P_05_Displace01_InterroNYC
//=============================================================================
class P_05_Displace01_InterroNYC extends EPattern;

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
    Log("Interrogation of the NYC Councilman");
BeginInterro:
    Log("Triggered if Sam grabs the councilman");
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'RandomLoop');
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_040_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_01Fis', 0, , , 0, false);
INT_05_040_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_02Tom', 1, , , 0, false);
INT_05_040_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_03Fis', 0, , , 0, false);
INT_05_040_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_04Tom', 1, , , 0, false);
INT_05_040_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_05Fis', 0, , , 0, false);
INT_05_040_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_06Tom', 1, , , 0, false);
INT_05_040_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_07Fis', 0, , , 0, false);
INT_05_040_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_08Tom', 1, , , 0, false);
INT_05_040_09:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_09Fis', 0, , , 0, false);
INT_05_040_10:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_10Tom', 1, , , 0, false);
INT_05_040_11:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_11Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomLoop:
    Log("These lines randomly loop at the end of the above interrogation if continued");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
    End();
Alt1:
    Log("Alternative line 1");
INT_05_040_12:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_12Tom', 1, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternative line 3");
INT_05_040_13:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_040_13Tom', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

