//=============================================================================
// P_07_Battery_TimersMissile
//=============================================================================
class P_07_Battery_TimersMissile extends EPattern;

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
AbortMissileTimer:
    Log("This is the timer in which Sam must stop the missile.");
    DisplaySleep(180);
    Sleep(180);
    EndMission(false, 0);
    End();
EndPatternHere:
    StopDisplayingSleep();
    End();
PEDEnd:
    End();
}

