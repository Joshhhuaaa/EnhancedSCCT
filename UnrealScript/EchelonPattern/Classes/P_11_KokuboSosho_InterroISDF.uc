//=============================================================================
// P_11_KokuboSosho_InterroISDF
//=============================================================================
class P_11_KokuboSosho_InterroISDF extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int TalkedOnceISDF;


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

    strOutput = strOutput @ "TalkedOnceISDF =" @ TalkedOnceISDF $ "LINE_BREAK";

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
    TalkedOnceISDF = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with Sam interrogating one of the guards of the ISDF. Sam inquires about either the onsite forces, or about Otomo, depending on when it happens.");
MilestoneAInterroISDF:
    Log("Start of the interro pattern of one of the ISDF soldiers.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).ISDFserversOUT, PEDOT_Equal, 1, 'MilestoneBInterroISDF');
    CheckVariables(TalkedOnceISDF, PEDOT_Equal, 1, 'JumpRandomAInterroISDF');
    ChangeVariableValue(TalkedOnceISDF, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_02Ryo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_04Ryo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_06Ryo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
JumpRandomAInterroISDF:
    Log("Where patterns are sent to jump to random line. A");
    JumpRandom('RandomAAInterroISDF', 0.50, 'RandomABInterroISDF', 1.00, , , , , ,);
    End();
RandomAAInterroISDF:
    Log("First random line for A interro ISDF.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_08Ryo', 1, , , 0, false);
    EndConversation(false);
    End();
RandomABInterroISDF:
    Log("Second random line for A interro ISDF.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_09Ryo', 1, , , 0, false);
    EndConversation(false);
    End();
MilestoneBInterroISDF:
    Log("Start of the interro pattern of one of the ISDF soldiers, after servers have been taken out.");
    CheckVariables(TalkedOnceISDF, PEDOT_Equal, 1, 'JumpRandomBInterroISDF');
    ChangeVariableValue(TalkedOnceISDF, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_10Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_070_11Ryo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_12Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_13Ryo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_14Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_15Ryo', 1, , , 0, false);
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_InterroISDF", "Note_0025L");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_16Fis', 0, , , 0, false);
    EndConversation(false);
    End();
JumpRandomBInterroISDF:
    Log("Where patterns are sent to jump to random line. B");
    JumpRandom('RandomBAInterroISDF', 0.50, 'RandomBCInterroISDF', 1.00, , , , , ,);
    End();
RandomBAInterroISDF:
    Log("First random line for B interro ISDF.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_17Ryo', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBCInterroISDF:
    Log("Third random line for B interro ISDF.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_INT_11_050_18Ryo', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

