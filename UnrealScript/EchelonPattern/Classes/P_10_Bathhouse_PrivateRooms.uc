//=============================================================================
// P_10_Bathhouse_PrivateRooms
//=============================================================================
class P_10_Bathhouse_PrivateRooms extends EPattern;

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
StartPatterns_PrivateRooms:
    Log("This pattern handles the start and stop of the patterns related to the Private Rooms area.");
StopPatterns_PrivateRooms:
    Log("This pattern handles the start and stop of the patterns related to the Restaurant area.");
PEDEnd:
    End();
}

