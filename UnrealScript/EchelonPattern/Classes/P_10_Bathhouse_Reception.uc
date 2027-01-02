//=============================================================================
// P_10_Bathhouse_Reception
//=============================================================================
class P_10_Bathhouse_Reception extends EPattern;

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
        if (P.name == 'EDisplaceBodyguard4')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceBodyguard2')
            Members[2] = P.controller;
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
StartReceptionPattern:
    Log("This pattern handles the patrol of the guard located at the Reception desk.");
    End();
DeactivatePrivateRoomsCamera:
    SendUnrealEvent('ECamera_PrivateRooms_Camera01', 'Deactivate');
    End();
StopReceptionPattern:
    Log("Gros check!!!");
    SendPatternEvent('P_10_Bathhouse_ReceptionChat01', 'StopReceptionChat01Pattern');
    ResetGoals(1, '');
    ResetGoals(2, '');
    End();
PEDEnd:
    End();
}

