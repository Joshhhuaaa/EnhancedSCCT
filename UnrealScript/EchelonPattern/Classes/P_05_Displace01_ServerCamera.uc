//=============================================================================
// P_05_Displace01_ServerCamera
//=============================================================================
class P_05_Displace01_ServerCamera extends EPattern;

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
    Log("This pattern will deactivate the security cameras in the map");
ShutdownCam:
    Log("Shuts down cameras");
    SendUnrealEvent('ECameraLobby', 'Deactivate');
    SendUnrealEvent('ECameraMezz', 'Deactivate');
    End();
PEDEnd:
    End();
}

