//=============================================================================
// P_04_Penthouse_Emitters
//=============================================================================
class P_04_Penthouse_Emitters extends EPattern;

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
Helico:
    Log("*****************(label)**********************Helico*********************");
    SendUnrealEvent('Mover_Poids');
    Sleep(2);
    SendUnrealEvent('Paper');
    SendUnrealEvent('smoke');
    Sleep(30);
    SendUnrealEvent('smoke');
    End();
PEDEnd:
    End();
}

