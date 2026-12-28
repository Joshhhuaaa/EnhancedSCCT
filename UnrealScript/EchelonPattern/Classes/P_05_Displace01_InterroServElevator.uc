//=============================================================================
// P_05_Displace01_InterroServElevator
//=============================================================================
class P_05_Displace01_InterroServElevator extends EPattern;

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
    Log("Interrogation of the electrical room elevator reactivating guard");
BeginInterro:
    Log("Triggered if Sam grabs the guard who turns on the elevator");
    CheckVariables(V05_Displace01(Level.VarObject).ElevatorPower, PEDOT_Equal, 1, 'RandomLoop');
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'RandomLoop');
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_100_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_100_01Fis', 0, , , 0, false);
INT_05_100_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_100_02Ale', 1, , , 0, false);
INT_05_100_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_100_03Fis', 0, , , 0, false);
INT_05_100_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_100_04Ale', 1, , , 0, false);
INT_05_100_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_100_05Fis', 0, , , 0, false);
INT_05_100_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_100_06Ale', 1, , , 0, false);
    EndConversation(false);
    End();
RandomLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
    End();
Alt1:
    Log("Alternative line 1");
INT_05_100_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_100_07Ale', 1, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternative line 2");
INT_05_100_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_100_08Ale', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

