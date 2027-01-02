//=============================================================================
// P_03_Chemical_Main
//=============================================================================
class P_03_Chemical_Main extends EPattern;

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
Main:
    Log("This pattern handles the main start logic of the map.");
    SendPatternEvent('P_03_Chemical_Objectives', 'StartMapInitialObjectives');
    SendPatternEvent('P_03_Chemical_Communications', 'COM_MapStart');
    SendPatternEvent('P_03_Chemical_AlarmCheck', 'NumberOneAlarmCheck');
    SendUnrealEvent('ECoopInteractVolume_OperationRoomTrap');
    SendUnrealEvent('EAIVolume_MissileBoat_ExtractionPoint');
    SendUnrealEvent('ESwitchObject_SiloB_SwitchUp', 'INTERACTION_Deactivate');
    SendUnrealEvent('ESwitchObject_SiloB_SwitchDown', 'INTERACTION_Deactivate');
    End();
PEDEnd:
    End();
}

