//=============================================================================
// P_03_Bank_InterroReception
//=============================================================================
class P_03_Bank_InterroReception extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ReceptionTalkedOnce;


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

    strOutput = strOutput @ "ReceptionTalkedOnce =" @ ReceptionTalkedOnce $ "LINE_BREAK";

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
    ReceptionTalkedOnce = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the interrogation of the guard in the reception area.");
MilestoneInterroReception:
    Log("The start of the interrogation pattern for the lone guard patrolling the 2nd floor reception.");
    CheckVariables(ReceptionTalkedOnce, PEDOT_Equal, 1, 'RandomBarksInterroReception');
    ChangeVariableValue(ReceptionTalkedOnce, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_050_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_050_02Edu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_050_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_050_04Edu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_050_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_050_06Edu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_050_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarksInterroReception:
    Log("Where patterns are sent to give random barks if interro done.");
    JumpRandom('RandomAInterroReception', 0.50, 'RandomBInterroReception', 1.00, , , , , ,);
    End();
RandomAInterroReception:
    Log("First random bark for interro reception guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_050_08Edu', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBInterroReception:
    Log("Second random bark for interro reception guard.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_050_09Edu', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

