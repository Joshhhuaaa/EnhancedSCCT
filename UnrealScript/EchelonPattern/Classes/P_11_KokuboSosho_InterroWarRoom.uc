//=============================================================================
// P_11_KokuboSosho_InterroWarRoom
//=============================================================================
class P_11_KokuboSosho_InterroWarRoom extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int TalkedOnceWarRoom;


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

    strOutput = strOutput @ "TalkedOnceWarRoom =" @ TalkedOnceWarRoom $ "LINE_BREAK";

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
    TalkedOnceWarRoom = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with Sam interrogating one of the guards near the war room. Sam inquires about either a way in the room, or the ISDF elevator.");
MilestoneAInterroWarRoom:
    Log("Start of the interro pattern of one of the war room guards.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).MeetingStarted, PEDOT_Equal, 1, 'MilestoneBInterroWarRoom');
    CheckVariables(TalkedOnceWarRoom, PEDOT_Equal, 1, 'JumpRandomAInterroWarRoom');
    ChangeVariableValue(TalkedOnceWarRoom, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_02Tak', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_04Tak', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_06Tak', 1, , , 0, false);
    EndConversation(false);
    End();
JumpRandomAInterroWarRoom:
    Log("Where patterns are sent to jump to random line. A");
    JumpRandom('RandomABInterroWarRoom', 0.50, 'RandomACInterroWarRoom', 1.00, , , , , ,);
    End();
RandomABInterroWarRoom:
    Log("Second random line for A interro war room.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_07Tak', 1, , , 0, false);
    EndConversation(false);
    End();
RandomACInterroWarRoom:
    Log("Third random line for A interro war room.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_08Tak', 1, , , 0, false);
    EndConversation(false);
    End();
MilestoneBInterroWarRoom:
    Log("Start of the interro pattern of one of the war room guards, if war room meeting already done.");
    CheckVariables(TalkedOnceWarRoom, PEDOT_Equal, 1, 'JumpRandomBInterroWarRoom');
    ChangeVariableValue(TalkedOnceWarRoom, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_10Tak', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_11Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_12Tak', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_13Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_14Tak', 1, , , 0, false);
    EndConversation(false);
    End();
JumpRandomBInterroWarRoom:
    Log("Where patterns are sent to jump to random line. B");
    JumpRandom('RandomBAInterroWarRoom', 0.50, 'RandomBCInterroWarRoom', 1.00, , , , , ,);
    End();
RandomBAInterroWarRoom:
    Log("First random line for B interro war room.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_15Tak', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBCInterroWarRoom:
    Log("Third random line for B interro war room.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_16Tak', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

