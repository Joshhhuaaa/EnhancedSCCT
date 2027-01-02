//=============================================================================
// P_03_Chemical_CryoTankUp
//=============================================================================
class P_03_Chemical_CryoTankUp extends EPattern;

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
StartCryoTankUpPatterns:
    Log("This pattern handles the events related to the CryoTankUp area.");
    SendPatternEvent('P_03_Chemical_FlickeringLight', 'StartFlickeringLightPattern');
    End();
ToggleDeathArea:
    Log("");
    End();
StopCryoTankUpPatterns:
    Log("");
    SendPatternEvent('P_03_Chemical_FlickeringLight', 'StopFlickeringLightPattern');
    End();
PEDEnd:
    End();
}

