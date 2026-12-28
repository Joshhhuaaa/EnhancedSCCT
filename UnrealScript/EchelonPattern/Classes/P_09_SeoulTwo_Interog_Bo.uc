//=============================================================================
// P_09_SeoulTwo_Interog_Bo
//=============================================================================
class P_09_SeoulTwo_Interog_Bo extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier2')
            Members[1] = P.controller;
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
    Log("bo interrogation");
    CheckVariables(interog_done, PEDOT_Equal, 1, 'random');
    ChangeVariableValue(interog_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_02Bo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_04Bo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_06Bo', 1, , , 0, false);
    CheckVariables(V09_SeoulTwo(Level.VarObject).ammo_found, PEDOT_Equal, 0, 'thanks');
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_08Bo', 1, , , 0, false);
thanks:
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_09Fis', 0, , , 0, false);
    AddNote("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Interog_Bo", "Note_0015L");
    EndConversation(false);
    End();
random:
    Log("");
    JumpRandom('random1', 0.50, 'random3', 1.00, , , , , ,);
    End();
random1:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_10Bo', 1, , , 0, false);
    EndConversation(false);
    End();
random3:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_020_11Bo', 0, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

