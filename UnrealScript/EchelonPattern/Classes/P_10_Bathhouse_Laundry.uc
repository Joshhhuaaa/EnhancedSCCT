//=============================================================================
// P_10_Bathhouse_Laundry
//=============================================================================
class P_10_Bathhouse_Laundry extends EPattern;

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
StartPatterns_Laundry:
    Log("This pattern launches  and stops all the patterns related to the Laundry area.");
    SendPatternEvent('P_10_Bathhouse_LaundryGuard02', 'StartLaundryGuard02Pattern');
    End();
StopPatterns_Laundry:
    Log("This pattern launches  and stops all the patterns related to the Laundry area.");
    SendPatternEvent('P_10_Bathhouse_LaundryGuard02', 'Stop_Sitting');
    End();
PEDEnd:
    End();
}

