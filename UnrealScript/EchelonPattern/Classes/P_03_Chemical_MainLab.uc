//=============================================================================
// P_03_Chemical_MainLab
//=============================================================================
class P_03_Chemical_MainLab extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int SendGuardToSleep;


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

    strOutput = strOutput @ "SendGuardToSleep =" @ SendGuardToSleep $ "LINE_BREAK";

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
    SendGuardToSleep = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartMainLabPatterns:
    Log("This pattern handles the start and stop of all the patterns related to the main lab area.");
    SendPatternEvent('P_03_Chemical_MainLabTech01', 'StartMainLabTech01Pattern');
    SendPatternEvent('P_03_Chemical_MainLabTech02', 'StartMainLabTech02Pattern');
    SendPatternEvent('P_03_Chemical_MainLabSleepGuard', 'StartMainLabSleepGuard');
    End();
StopMainLabPatterns:
    Log("Stop all EAIZone MainLab patterns.");
    SendPatternEvent('P_03_Chemical_MainLabTech01', 'StopMainLabTech01Pattern');
    SendPatternEvent('P_03_Chemical_MainLabTech02', 'StopMainLabTech02Pattern');
    End();
PEDEnd:
    End();
}

