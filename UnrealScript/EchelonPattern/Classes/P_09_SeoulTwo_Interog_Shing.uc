//=============================================================================
// P_09_SeoulTwo_Interog_Shing
//=============================================================================
class P_09_SeoulTwo_Interog_Shing extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int interog_done;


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

    strOutput = strOutput @ "interog_done =" @ interog_done $ "LINE_BREAK";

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
    interog_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("shing interog");
    AddNote("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Interog_Shing", "Note_0016L");
    CheckVariables(interog_done, PEDOT_Equal, 1, 'random');
    ChangeVariableValue(interog_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , ,);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_01Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_02Shi', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_03Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_04Shi', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_05Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_06Shi', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_07Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_08Shi', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_09Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_10Shi', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_11Fis', 0, , , 0);
    EndConversation(false);
    End();
random:
    Log("");
    JumpRandom('random1', 0.50, 'random2', 1.00, , , , , ,);
    End();
random1:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_12Shi', 1, , , 0);
    EndConversation(false);
    End();
random2:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_040_13Shi', 1, , , 0);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

