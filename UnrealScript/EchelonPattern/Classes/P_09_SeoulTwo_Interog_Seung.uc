//=============================================================================
// P_09_SeoulTwo_Interog_Seung
//=============================================================================
class P_09_SeoulTwo_Interog_Seung extends EPattern;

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
    Log("seung interogation");
    CheckVariables(interog_done, PEDOT_Equal, 1, 'random');
    ChangeVariableValue(interog_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , ,);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_01Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_02Zeu', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_03Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_04Zeu', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_05Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_06Zeu', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_07Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_08Zeu', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_09Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_10Zeu', 1, , , 0);
    EndConversation(false);
    End();
random:
    Log("");
    JumpRandom('random2', 0.50, 'random3', 1.00, , , , , ,);
    End();
random2:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_11Zeu', 1, , , 0);
    EndConversation(false);
    End();
random3:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_120_12Zeu', 1, , , 0);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

