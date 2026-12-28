//=============================================================================
// P_09_SeoulTwo_Interog_Pong
//=============================================================================
class P_09_SeoulTwo_Interog_Pong extends EPattern;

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
    Log("pong interogation");
    CheckVariables(interog_done, PEDOT_Equal, 1, 'random');
    ChangeVariableValue(interog_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , ,);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_080_01Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_080_02Pon', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_080_03Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_080_04Pon', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_080_05Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_080_06Pon', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_080_07Fis', 0, , , 0);
    EndConversation(false);
    End();
random:
    Log("");
    JumpRandom('random1', 0.50, 'random3', 1.00, , , , , ,);
    End();
random1:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_080_08Pon', 1, , , 0);
    EndConversation(false);
    End();
random3:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_080_09Pon', 1, , , 0);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

