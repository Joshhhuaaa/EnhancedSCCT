//=============================================================================
// P_08_SeoulOne_NK_Snippets
//=============================================================================
class P_08_SeoulOne_NK_Snippets extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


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
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("These news snippets can loop on radios or TVs in the map");
First_snippet:
    Log("");
    Speech(Localize("P_08_SeoulOne_NK_Snippets", "Speech_0001L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_SPC_08_000_01ODe', 0, 0, , 0, false);
    EndConversation(false);
    End();
Music:
    Log("FNW theme plays");
Second_snippet:
    Log("");
    Speech(Localize("P_08_SeoulOne_NK_Snippets", "Speech_0002L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_SPC_08_000_03ODe', 0, 0, , 0, false);
    EndConversation(false);
    End();
THE_END_Snippets:
    End();
PEDEnd:
    End();
}

