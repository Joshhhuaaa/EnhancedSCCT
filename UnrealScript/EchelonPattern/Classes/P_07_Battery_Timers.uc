//=============================================================================
// P_07_Battery_Timers
//=============================================================================
class P_07_Battery_Timers extends EPattern;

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
HideMissileTimer:
    Log("This hides the FX after the missile is launched and dissappears in the distance.");
    Sleep(11.5);
    SendUnrealEvent('RightMissile', 'Hide');
    SendUnrealEvent('miseafeu4');
    SendUnrealEvent('Fire');
    SendUnrealEvent('miseafeu4');
    SendUnrealEvent('MiseaFeu6');
    SendUnrealEvent('Smoke_Air');
    SendUnrealEvent('Emitter');
    End();
ActivateElavatorBlocker:
    Log("This activates a collision near the elevator door for a limited period of time.");
    SendUnrealEvent('Elevatorblocker', 'Activate');
    Sleep(2.5);
    SendUnrealEvent('Elevatorblocker', 'Deactivate');
    End();
GoIntoWarRoom:
    Log("This timer tells the NPC to go from the guard room into the war room.");
    Sleep(30);
    Log("Go to the war room.");
    SendPatternEvent('GPlayGuardPost', 'MoveToWarRoom');
    End();
LoadingBayLedge:
    Log("This activates the GEO over the entrance to the missile bay.");
    Sleep(39);
    TriggerDynamicEvent('MissilePortal');
    End();
PEDEnd:
    End();
}

