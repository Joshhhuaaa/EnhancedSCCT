//=============================================================================
// P_08_SeoulOne_Emitters
//=============================================================================
class P_08_SeoulOne_Emitters extends EPattern;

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
    Log("Emitters on/off");
Bomb_emitters_OFF:
    Log("(Emitters) => bomb emitters OFF");
    SendUnrealEvent('hbhb', 'Deactivate');
    End();
Bomb_emitters_ON:
    Log("(Emitters) => Toggle bomb emitters ON");
    SendUnrealEvent('hbhb', 'Activate');
    End();
PEDEnd:
    End();
}

