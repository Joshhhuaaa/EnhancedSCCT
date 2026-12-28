//=============================================================================
// P_05_Displace01_InterroVIPSol
//=============================================================================
class P_05_Displace01_InterroVIPSol extends EPattern;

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
    Log("Interrogation of an upper floor guard");
BeginInterro:
    Log("Triggered if Sam grabs one of the guards in the upper floor halls");
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'RandomLoop');
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_110_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_01Fis', 0, , , 0, false);
INT_05_110_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_02Pau', 1, , , 0, false);
INT_05_110_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_03Fis', 0, , , 0, false);
INT_05_110_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_04Pau', 1, , , 0, false);
INT_05_110_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_05Fis', 0, , , 0, false);
INT_05_110_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_06Pau', 1, , , 0, false);
INT_05_110_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_07Fis', 0, , , 0, false);
INT_05_110_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_08Pau', 1, , , 0, false);
INT_05_110_09:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_09Fis', 0, , , 0, false);
INT_05_110_10:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_10Pau', 1, , , 0, false);
    EndConversation(false);
    SendUnrealEvent('EKeyPadCEOMeeting', 'event_ShowCode');
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_InterroVIPSol", "Note_0017L");
    End();
RandomLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
    End();
Alt1:
    Log("Alternative line 1");
INT_05_110_11:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_11Pau', 1, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternative line 2");
INT_05_110_12:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_110_12Pau', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

