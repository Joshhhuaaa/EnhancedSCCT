//=============================================================================
// P_09_SeoulTwo_SamGenerics
//=============================================================================
class P_09_SeoulTwo_SamGenerics extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Sam.uax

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
    Log("This pattern handles all scripted Sam comments");
SamGenericsObjective:
    Log("Sam objective comment");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsDark:
    Log("Sam dark comment");
    Sleep(1);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , false, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Env_Dark', 0, , , 0, true);
    EndConversation(false);
    End();
TheEnd:
    Log("Ends pattern");
PEDEnd:
    End();
}

