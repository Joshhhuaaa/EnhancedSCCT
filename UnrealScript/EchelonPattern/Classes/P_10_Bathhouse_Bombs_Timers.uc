//=============================================================================
// P_10_Bathhouse_Bombs_Timers
//=============================================================================
class P_10_Bathhouse_Bombs_Timers extends EPattern;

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
BombsTimersPattern:
    Log("This pattern handles the timers needed by the three bomb that Shetland is setting in the Furnace_B room.");
StartTimer_Bomb01:
    Log("");
    DisplaySleep(90);
    Sleep(90);
    SendPatternEvent('P_10_Bathhouse_Bomb_Explosions', 'BlowBombs');
    End();
StartTimer_Bomb02:
    Log("");
    DisplaySleep(90);
    Sleep(90);
    SendPatternEvent('P_10_Bathhouse_Bomb_Explosions', 'BlowBombs');
    End();
StartTimer_Bomb03:
    Log("");
    DisplaySleep(90);
    Sleep(90);
    SendPatternEvent('P_10_Bathhouse_Bomb_Explosions', 'BlowBombs');
    End();
StopBombTimerPattern:
    Log("");
    StopDisplayingSleep();
    End();
PEDEnd:
    End();
}

