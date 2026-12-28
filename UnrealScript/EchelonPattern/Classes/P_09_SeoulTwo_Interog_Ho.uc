//=============================================================================
// P_09_SeoulTwo_Interog_Ho
//=============================================================================
class P_09_SeoulTwo_Interog_Ho extends EPattern;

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
    Log("ho interogation");
    CheckVariables(interog_done, PEDOT_Equal, 1, 'random');
    ChangeVariableValue(interog_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , ,);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_090_01Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_090_02Ho', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_090_03Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_090_04Ho', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_090_05Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_090_06Ho', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_090_07Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_090_08Ho', 1, , , 0);
    EndConversation(false);
    End();
random:
    Log("");
    JumpRandom('random2', 0.50, 'random3', 1.00, , , , , ,);
    End();
random2:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_090_09Ho', 1, , , 0);
    EndConversation(false);
    End();
random3:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_090_10Ho', 1, , , 0);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

