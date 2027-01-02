//=============================================================================
// P_03_Chemical_MainLabTech02Timer
//=============================================================================
class P_03_Chemical_MainLabTech02Timer extends EPattern;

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
StartMainLabTech02TimerPattern:
    Log("This pattern handles the timer for the behaviour of the guard02 in the main lab.");
    ChangeVariableValue(V03_ChemBunker(Level.VarObject).MainLabGuard02ChangeComputer, 0, PEDVMT_SetTo);
    Sleep(20 + FRand() * (30 - 20));
    ChangeVariableValue(V03_ChemBunker(Level.VarObject).MainLabGuard02ChangeComputer, 1, PEDVMT_SetTo);
    End();
StopMainLabTech02TimerPattern:
    Log("");
PEDEnd:
    End();
}

