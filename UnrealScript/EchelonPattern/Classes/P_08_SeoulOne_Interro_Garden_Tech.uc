//=============================================================================
// P_08_SeoulOne_Interro_Garden_Tech
//=============================================================================
class P_08_SeoulOne_Interro_Garden_Tech extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Interro_MMC_closed_Played;
var int Interro_MMC_opened_Played;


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

    strOutput = strOutput @ "Interro_MMC_closed_Played =" @ Interro_MMC_closed_Played $ "LINE_BREAK";
    strOutput = strOutput @ "Interro_MMC_opened_Played =" @ Interro_MMC_opened_Played $ "LINE_BREAK";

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
    Interro_MMC_closed_Played = 0;
    Interro_MMC_opened_Played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Interrogation of one of the techs in the garden");
Garden_Tech_Interro_MCC_opened:
    Log("");
    Log("(Interro_Garden_Tech) => Triggered if the MCC is STILL accessible // Trigger once only");
    CheckVariables(Interro_MMC_opened_Played, PEDOT_Equal, 1, 'Garden_Tech_Interro_Random');
    ChangeVariableValue(Interro_MMC_opened_Played, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_020_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_020_02Qin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_020_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_020_04Qin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_020_05Fis', 0, , , 0, false);
    EndConversation(false);
    End();
    Log("Random Barks");
Garden_Tech_Interro_Random:
    JumpRandom('Garden_Tech_Interro_RND_01', 0.50, 'Garden_Tech_Interro_RND_02', 1.00, , , , , ,);
    End();
Garden_Tech_Interro_RND_01:
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_020_12Qin', 1, , , 0, false);
    EndConversation(false);
    End();
Garden_Tech_Interro_RND_02:
    Talk(Sound'SCX_Voice_08Seoul1.Play_INT_08_020_13Qin', 1, , , 0, false);
    EndConversation(false);
Garden_Tech_The_End:
    Log("(Interro_Garden_Tech) => The end");
    End();
PEDEnd:
    End();
}

