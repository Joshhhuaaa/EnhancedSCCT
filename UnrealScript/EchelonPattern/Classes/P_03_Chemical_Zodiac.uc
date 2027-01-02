//=============================================================================
// P_03_Chemical_Zodiac
//=============================================================================
class P_03_Chemical_Zodiac extends EPattern;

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
StartZodiacPattern:
    Log("Start Zodiac movement");
    SendUnrealEvent('Mover_Zodiac');
    Sleep(3);
    Jump('StartZodiacPattern');
StopZodiacPattern:
    Log("");
    End();
PEDEnd:
    End();
}

