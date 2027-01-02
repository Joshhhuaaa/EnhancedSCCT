//=============================================================================
// P_03_Chemical_CryoTankDown
//=============================================================================
class P_03_Chemical_CryoTankDown extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier15')
            Members[1] = P.controller;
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
StartCryoTankUpPatterns:
    Log("This pattern handles the events related to the CryoTankUp area.");
ActivateIndustrialElevator:
    Log("");
    SendUnrealEvent('EPowerBox_BigElevator', 'Activate');
    Teleport(1, 'EInfoPoint_BigElevatorGuardSpawn', false, false,);
    Sleep(4);
    SendUnrealEvent('EElevatorButton_BigElevatorDown');
    End();
StopCryoTankUpPatterns:
    Log("");
    End();
PEDEnd:
    End();
}

