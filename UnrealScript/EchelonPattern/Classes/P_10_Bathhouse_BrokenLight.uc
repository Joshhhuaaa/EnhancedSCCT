//=============================================================================
// P_10_Bathhouse_BrokenLight
//=============================================================================
class P_10_Bathhouse_BrokenLight extends EPattern;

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
StartBrokenLightPattern:
    Log("This pattern handles the flashing of the broken light in the corridor where a fight occurs.");
    SendUnrealEvent('EGameplayObjectLight_PrivateBaths_CeilingLightFightDestroyed', 'Deactivate');
    Sleep(0 + FRand() * (0.3 - 0));
    SendUnrealEvent('EGameplayObjectLight_PrivateBaths_CeilingLightFightDestroyed', 'Activate');
    Sleep(0 + FRand() * (0.2 - 0));
    Jump('StartBrokenLightPattern');
StopBrokenLightPattern:
    Log("");
    End();
PEDEnd:
    End();
}

