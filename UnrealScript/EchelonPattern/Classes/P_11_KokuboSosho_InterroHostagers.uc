//=============================================================================
// P_11_KokuboSosho_InterroHostagers
//=============================================================================
class P_11_KokuboSosho_InterroHostagers extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int TalkedOnceHostagers;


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

    strOutput = strOutput @ "TalkedOnceHostagers =" @ TalkedOnceHostagers $ "LINE_BREAK";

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
    TalkedOnceHostagers = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with Sam interrogating one of the guards holding the officers captive. Sam inquires about who gave the order to do so, dialog depends on after or before meeting the officers.");
MilestoneAInterroHostagers:
    Log("Start of the interro pattern for one of the hostagers.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).OfficersMet, PEDOT_Equal, 1, 'MilestoneBInterroHostagers');
    CheckVariables(TalkedOnceHostagers, PEDOT_Equal, 1, 'JumpRandomAInterroHostagers');
    ChangeVariableValue(TalkedOnceHostagers, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_02Rai', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_04Rai', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_06Rai', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_08Rai', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_10Rai', 1, , , 0, false);
    EndConversation(false);
    End();
JumpRandomAInterroHostagers:
    Log("Where patterns are sent to jump to random line. A");
    JumpRandom('RandomABInterroHostagers', 0.50, 'RandomACInterroHostagers', 1.00, , , , , ,);
    End();
RandomABInterroHostagers:
    Log("Second random line for A interro hostagers.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_11Rai', 1, , , 0, false);
    EndConversation(false);
    End();
RandomACInterroHostagers:
    Log("Third random line for A interro hostagers.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_12Rai', 1, , , 0, false);
    EndConversation(false);
    End();
MilestoneBInterroHostagers:
    Log("Start of the interro pattern for one of the hostagers if the officers have been met by Sam already.");
    CheckVariables(TalkedOnceHostagers, PEDOT_Equal, 1, 'JumpRandomBInterroHostagers');
    ChangeVariableValue(TalkedOnceHostagers, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_13Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_14Rai', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_15Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_16Rai', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_17Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_18Rai', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_19Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_20Rai', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_21Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_22Rai', 1, , , 0, false);
    EndConversation(false);
    End();
JumpRandomBInterroHostagers:
    Log("Where patterns are sent to jump to random line. B");
    JumpRandom('RandomBAInterroHostagers', 0.50, 'RandomBBInterroHostagers', 1.00, , , , , ,);
    End();
RandomBAInterroHostagers:
    Log("First random line for B interro hostagers.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_23Rai', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBBInterroHostagers:
    Log("Second random line for B interro hostagers.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_020_24Rai', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

