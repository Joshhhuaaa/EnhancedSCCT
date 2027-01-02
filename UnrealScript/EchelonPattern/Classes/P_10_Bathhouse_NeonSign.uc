//=============================================================================
// P_10_Bathhouse_NeonSign
//=============================================================================
class P_10_Bathhouse_NeonSign extends EPattern;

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
StartNeonLightsPattern:
    Log("This pattern controls the light pattern of the neon sign located in the street area (infiltration).");
    SendUnrealEvent('ELightSwitch_Neon01');
    Sleep(2);
    SendUnrealEvent('ELightSwitch_Neon01');
    SendUnrealEvent('ELightSwitch_Neon02');
    Sleep(1);
    SendUnrealEvent('ELightSwitch_Neon02');
    SendUnrealEvent('ELightSwitch_Neon03');
    Sleep(2);
    SendUnrealEvent('ELightSwitch_Neon03');
    Sleep(5);
    Jump('StartNeonLightsPattern');
StopNeonSignPattern:
    End();
PEDEnd:
    End();
}

