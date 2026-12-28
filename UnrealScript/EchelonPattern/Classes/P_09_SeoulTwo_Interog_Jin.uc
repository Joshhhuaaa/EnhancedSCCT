//=============================================================================
// P_09_SeoulTwo_Interog_Jin
//=============================================================================
class P_09_SeoulTwo_Interog_Jin extends EPattern;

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
    Log("jin interog");
    CheckVariables(interog_done, PEDOT_Equal, 1, 'random');
    ChangeVariableValue(interog_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , ,);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_01Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_02Xin', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_03Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_04Xin', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_05Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_06Xin', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_07Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_08Xin', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_09Fis', 0, , , 0);
    EndConversation(false);
    End();
random:
    Log("");
    JumpRandom('random2', 0.50, 'random3', 1.00, , , , , ,);
random2:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_10Xin', 1, , , 0);
    EndConversation(false);
    End();
random3:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_060_11Xin', 1, , , 0);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

