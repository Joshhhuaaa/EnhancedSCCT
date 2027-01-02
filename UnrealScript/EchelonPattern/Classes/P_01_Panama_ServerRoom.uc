//=============================================================================
// P_01_Panama_ServerRoom
//=============================================================================
class P_01_Panama_ServerRoom extends EPattern;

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
ServerRoomBackUp:
    Log("P_ServerRoom*****************************************(Label)******ServerRoomBackUp**The guard behind this door will come out after the player will get the files inside the Archive Room.");
    End();
PEDEnd:
    End();
}

