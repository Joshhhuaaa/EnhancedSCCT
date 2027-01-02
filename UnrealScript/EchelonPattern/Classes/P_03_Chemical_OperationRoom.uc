//=============================================================================
// P_03_Chemical_OperationRoom
//=============================================================================
class P_03_Chemical_OperationRoom extends EPattern;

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
StartOperationRoomPattern:
    Log("This pattern handles the various events related to the Operation Room area.");
    SendPatternEvent('P_03_Chemical_OperationRoom_Comp', 'StartOperationRoomCompPattern');
    End();
OperationRoomTrapActivation:
    Log("");
    SendUnrealEvent('ECoopInteractVolume_OperationRoomTrap');
    End();
DisableCamera:
    Log("");
    SendUnrealEvent('ECamera_OperationRoom_Camera01', 'Deactivate');
    End();
StopOperationRoomPattern:
    Log("");
    SendPatternEvent('P_03_Chemical_OperationRoom_Comp', 'StopOperationRoomCompPattern');
    End();
PEDEnd:
    End();
}

