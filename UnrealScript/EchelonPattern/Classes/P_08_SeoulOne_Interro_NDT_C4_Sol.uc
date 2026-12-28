//=============================================================================
// P_08_SeoulOne_Interro_NDT_C4_Sol
//=============================================================================
class P_08_SeoulOne_Interro_NDT_C4_Sol extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Interro_Played;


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

    strOutput = strOutput @ "Interro_Played =" @ Interro_Played $ "LINE_BREAK";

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
    Interro_Played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Interrogation of one of the soldiers blowing the door");
NDT_Interro:
    Log("");
    CheckVariables(Interro_Played, PEDOT_Equal, 1, 'NDT_Interro_Random');
    ChangeVariableValue(Interro_Played, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_090_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_090_02Bon', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_090_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_090_04Bon', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_090_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_090_06Bon', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_090_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_090_08Bon', 1, , , 0, false);
    EndConversation(false);
    End();
    Log("Random Barks");
NDT_Interro_Random:
    JumpRandom('NDT_Interro_RND_01', 0.50, 'NDT_Interro_RND_02', 1.00, , , , , ,);
    End();
NDT_Interro_RND_01:
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_090_09Bon', 1, , , 0, false);
    EndConversation(false);
    End();
NDT_Interro_RND_02:
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_090_10Bon', 1, , , 0, false);
    EndConversation(false);
NDT_C4_Sol_The_End:
    Log("(Interro_NDT_C4_Sol) => The end");
    End();
PEDEnd:
    End();
}

