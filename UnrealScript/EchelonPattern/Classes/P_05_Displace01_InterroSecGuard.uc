//=============================================================================
// P_05_Displace01_InterroSecGuard
//=============================================================================
class P_05_Displace01_InterroSecGuard extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int GuardPeeing;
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

    strOutput = strOutput @ "GuardPeeing =" @ GuardPeeing $ "LINE_BREAK";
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
    GuardPeeing = 0;
    InterroComplete = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Interrogation of the security desk guard");
BeginInterro:
    Log("Triggered if Sam grabs the security desk guard while he's peeing.");
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'RandomLoop');
    CheckVariables(V05_Displace01(Level.VarObject).GuardPeeing, PEDOT_Equal, 0, 'BeginInterroNOTPeeing');
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V05_Displace01(Level.VarObject).BathroomFlag, V05_Displace01(Level.VarObject).GuardPeeing, 0, 0, 0, 1, 0, 0, 'BeginInterroNOTPeeing');
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_080_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_01Fis', 0, , , 0, false);
INT_05_080_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_02Tim', 1, , , 0, false);
INT_05_080_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_03Fis', 0, , , 0, false);
INT_05_080_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_04Tim', 1, , , 0, false);
INT_05_080_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_05Fis', 0, , , 0, false);
INT_05_080_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_06Tim', 1, , , 0, false);
INT_05_080_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
BeginInterroNOTPeeing:
    Log("Triggered if Sam grabs the security desk guard while not peeing.");
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    ChangeVariableValue(V05_Displace01(Level.VarObject).GuardPeeing, 0, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_080_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_08Fis', 0, , , 0, false);
INT_05_080_09:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_09Tim', 1, , , 0, false);
INT_05_080_10:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_10Fis', 0, , , 0, false);
INT_05_080_11:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_11Tim', 1, , , 0, false);
INT_05_080_12:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_12Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
    End();
Alt1:
    Log("Alternative line 1");
INT_05_080_13:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_13Tim', 1, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternative line 2");
INT_05_080_14:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_080_14Tim', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

