//=============================================================================
// P_08_SeoulOne_SRC_Astronauts
//=============================================================================
class P_08_SeoulOne_SRC_Astronauts extends EPattern;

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
    Log("Two guards have a SRC about the astronauts");
Astronauts_SRC:
    Log("");
    Log("Triggered between any two nearby guards as a SRA");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_010_01Ohu', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_010_02Wan', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_010_03Ohu', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_010_04Wan', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_010_05Ohu', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_010_06Wan', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_010_07Ohu', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_010_08Wan', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SRC_08_010_09Ohu', 0, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

