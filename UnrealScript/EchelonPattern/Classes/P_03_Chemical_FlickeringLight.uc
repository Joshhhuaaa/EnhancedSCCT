//=============================================================================
// P_03_Chemical_FlickeringLight
//=============================================================================
class P_03_Chemical_FlickeringLight extends EPattern;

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
StartFlickeringLightPattern:
    Log("THis pattern handles the electricity effect on top of the Cryotank.");
FlickerFlight:
    SendUnrealEvent('EGameplayObjectLight_CryoTankElectricity', 'Deactivate');
    Sleep(0 + FRand() * (0.3 - 0));
    SendUnrealEvent('EGameplayObjectLight_CryoTankElectricity', 'Activate');
    Sleep(0 + FRand() * (0.1 - 0));
    Jump('FlickerFlight');
StopFlickeringLightPattern:
    Log("");
    End();
PEDEnd:
    End();
}

