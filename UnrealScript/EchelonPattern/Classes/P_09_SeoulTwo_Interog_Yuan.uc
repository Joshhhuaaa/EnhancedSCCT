//=============================================================================
// P_09_SeoulTwo_Interog_Yuan
//=============================================================================
class P_09_SeoulTwo_Interog_Yuan extends EPattern;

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
    Log("controls Yuna interogation");
    CheckVariables(interog_done, PEDOT_Equal, 1, 'random');
    ChangeVariableValue(interog_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , ,);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_010_01Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_010_02Yua', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_010_03Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_010_04Yua', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_010_05Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_010_06Yua', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_010_07Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_010_08Yua', 1, , , 0);
    EndConversation(false);
    End();
random:
    Log("");
    JumpRandom('random1', 0.50, 'random2', 1.00, , , , , ,);
    End();
random1:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_010_09Yua', 1, , , 0);
    EndConversation(false);
    End();
random2:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_010_10Yua', 1, , , 0);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

