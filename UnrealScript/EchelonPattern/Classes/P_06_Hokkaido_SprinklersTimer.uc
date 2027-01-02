//=============================================================================
// P_06_Hokkaido_SprinklersTimer
//=============================================================================
class P_06_Hokkaido_SprinklersTimer extends EPattern;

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
    Log("Handles the timer for the sprinklers");
CheckTimer:
    Log("Starts the timer when the sprinklers start");
    CheckVariables(V06_Hokkaido(Level.VarObject).Sprinklers, PEDOT_GreaterThenOrEqual, 1, 'EndTimer');
    Sleep(45);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).Sprinklers, 0, PEDVMT_SetTo);
EndTimer:
    End();
PEDEnd:
    End();
}

