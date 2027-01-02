//=============================================================================
// P_09_SeoulTwo_Switch
//=============================================================================
class P_09_SeoulTwo_Switch extends EPattern;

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
    Log("Cotrols flickering light at e6");
StartFlick:
    Log("Cotrols flickering light at e6");
jump:
    Sleep(1 + FRand() * (5 - 1));
    SendUnrealEvent('FlickerLightSwitch');
    Sleep(1 + FRand() * (12 - 1));
    Jump('jump');
    End();
PEDEnd:
    End();
}

