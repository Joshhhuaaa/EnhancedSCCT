//=============================================================================
// P_05_Displace01_InterroRDLounge
//=============================================================================
class P_05_Displace01_InterroRDLounge extends EPattern;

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
    Log("This pattern manages the interrogation of the RD lounge techs");
BeginInterroRDLounge:
    Log("Triggered if Sam grabs one of the infrasound techs");
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'LoopRandom');
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_010_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_010_01Fis', 0, , , 0, false);
INT_05_010_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_010_02Vac', 1, , , 0, false);
INT_05_010_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_010_03Fis', 0, , , 0, false);
INT_05_010_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_010_04Vac', 1, , , 0, false);
INT_05_010_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_010_05Fis', 0, , , 0, false);
INT_05_010_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_010_06Vac', 1, , , 0, false);
INT_05_010_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_010_07Fis', 0, , , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_InterroRDLounge", "Note_0016L");
    End();
LoopRandom:
    Log("Once the main interro is heard this dispactches to random lines");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
    End();
Alt1:
    Log("Alternative line 1");
INT_05_010_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_010_08Vac', 1, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternative line 3");
INT_05_010_09:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_010_09Vac', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

