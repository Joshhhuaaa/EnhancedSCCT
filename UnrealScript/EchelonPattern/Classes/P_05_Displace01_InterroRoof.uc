//=============================================================================
// P_05_Displace01_InterroRoof
//=============================================================================
class P_05_Displace01_InterroRoof extends EPattern;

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
    Log("Interrogation of a guy on the roof");
BeginInterro:
    Log("Triggered if Sam interrogates anyone on the roof before switching the fan off");
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'RandomLoop');
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_050_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_01Fis', 0, , , 0, false);
INT_05_050_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_02Wal', 1, , , 0, false);
INT_05_050_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_03Fis', 0, , , 0, false);
INT_05_050_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_04Wal', 1, , , 0, false);
INT_05_050_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_05Fis', 0, , , 0, false);
INT_05_050_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_06Wal', 1, , , 0, false);
INT_05_050_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_07Fis', 0, , , 0, false);
INT_05_050_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_08Wal', 1, , , 0, false);
INT_05_050_09:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_09Fis', 0, , , 0, false);
INT_05_050_10:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_10Wal', 1, , , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_InterroRoof", "Note_0014L");
PowerOff:
    End();
RandomLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
    End();
Alt1:
    Log("Alternative line 1");
INT_05_050_11:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_11Wal', 1, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternative line 2");
INT_05_050_12:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_050_12Wal', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

