//=============================================================================
// P_04_GCS_MainHallGuards
//=============================================================================
class P_04_GCS_MainHallGuards extends EPattern;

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
        if (P.name == 'ENorthKoreanElite0')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite1')
            Members[2] = P.controller;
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
HallGuardsMove:
    Log("Handles the 2 guards movig near the stairs when CHU answers the phone");
    Goal_Default(1, GOAL_Wait, '666', 9, Vect(5894.228027, -14482.363281, 1519.000000), , 'CHUGuardB', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 9, Vect(5897.048828, -15055.323242, 1518.000000), , 'CHUGuardA', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

