//=============================================================================
// P_09_SeoulTwo_interog_chung
//=============================================================================
class P_09_SeoulTwo_interog_chung extends EPattern;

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
    Log("chung interogation");
    CheckVariables(interog_done, PEDOT_Equal, 1, 'random');
    ChangeVariableValue(interog_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , ,);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_01Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_02Thu', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_03Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_04Thu', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_05Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_06Thu', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_07Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_08Thu', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_09Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_10Thu', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_11Fis', 0, , , 0);
    EndConversation(false);
    End();
random:
    Log("");
    JumpRandom('random1', 0.50, 'random2', 1.00, , , , , ,);
    End();
random1:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_12Thu', 1, , , 0);
    EndConversation(false);
    End();
random2:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_050_13Thu', 1, , , 0);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

