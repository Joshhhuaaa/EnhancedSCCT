//=============================================================================
// P_03_Bank_InterroBalcony
//=============================================================================
class P_03_Bank_InterroBalcony extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int TalkedOnceBalcony;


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

    strOutput = strOutput @ "TalkedOnceBalcony =" @ TalkedOnceBalcony $ "LINE_BREAK";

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
    TalkedOnceBalcony = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the interrogation of the alerted guard on the balcony.");
MilestoneInterroBalcony:
    Log("Start of the interro pattern on the balcony.");
    CheckVariables(TalkedOnceBalcony, PEDOT_Equal, 1, 'JumpRandomInterroBalcony');
    ChangeVariableValue(TalkedOnceBalcony, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_080_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_080_02Isi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_080_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_080_04Isi', 1, , , 0, false);
    EndConversation(false);
    End();
JumpRandomInterroBalcony:
    Log("Where interro jumps to for random lines.");
    JumpRandom('RandomBInterroBalcony', 0.50, 'RandomCInterroBalcony', 1.00, , , , , ,);
    End();
RandomBInterroBalcony:
    Log("Second random line for balcony interro.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_080_11Isi', 1, , , 0, false);
    EndConversation(false);
    End();
RandomCInterroBalcony:
    Log("Third random line for balcony interro.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_080_12Isi', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

