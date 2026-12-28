//=============================================================================
// P_08_SeoulOne_Interro_Garden_Sol
//=============================================================================
class P_08_SeoulOne_Interro_Garden_Sol extends EPattern;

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
    Log("Interrogation of one of the soldiers in the garden");
Garden_Soldier_Interro:
    Log("(Interro_Garden_soldier) => Start");
    CheckVariables(Interro_Played, PEDOT_Equal, 1, 'Garden_Soldier_Random');
    ChangeVariableValue(Interro_Played, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_010_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_010_02Chi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_010_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_010_04Chi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_010_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_010_06Chi', 1, , , 0, false);
    EndConversation(false);
    End();
    Log("NO random barks because one of the two line doesn't fit anymore...");
Garden_Soldier_Random:
    JumpRandom('Garden_Soldier_RND_02', 1.00, , , , , , , ,);
    End();
Garden_Soldier_RND_02:
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_010_08Chi', 1, , , 0, false);
    EndConversation(false);
Garden_Soldier_The_End:
    Log("(Interro_Garden_soldier) => The end");
    End();
PEDEnd:
    End();
}

