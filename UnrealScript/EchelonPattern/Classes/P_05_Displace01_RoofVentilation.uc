//=============================================================================
// P_05_Displace01_RoofVentilation
//=============================================================================
class P_05_Displace01_RoofVentilation extends EPattern;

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
    Log("This pattern manages the deactivation process of the roof's ventilation system.");
RoofVentilation:
    Log("This will shut down the fan and activate the trap door interaction");
    ChangeVariableValue(V05_Displace01(Level.VarObject).FanOff, 1, PEDVMT_SetTo);
    SendUnrealEvent('ERoofInterro', 'Deactivate');
    SendUnrealEvent('FanBlade', 'Deactivate');
    SendUnrealEvent('VentRoofTrap', 'Activate');
    End();
ActivateRappel:
    Log("This will activate the rappeling object trigger");
    SendUnrealEvent('RappelActivationTrig', 'Activate');
    SendUnrealEvent('RappelPipe', 'Activate');
    End();
RappelOn:
    Log("This will activate the rappeling object");
    SendUnrealEvent('RappelPipe', 'Activate');
    End();
RappelOff:
    Log("This will deactivate the rappeling object");
    SendUnrealEvent('RappelPipe', 'Deactivate');
    End();
PEDEnd:
    End();
}

