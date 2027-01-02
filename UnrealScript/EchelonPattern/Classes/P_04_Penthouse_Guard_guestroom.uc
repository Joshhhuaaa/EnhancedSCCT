//=============================================================================
// P_04_Penthouse_Guard_guestroom
//=============================================================================
class P_04_Penthouse_Guard_guestroom extends EPattern;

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
        if (P.name == 'EDisplaceSoldier4')
            Members[1] = P.controller;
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
    Log("this pattern deals with all the actions of the guard in the guestroom");
    Log("This label deals with the reaction of the guard when the alarm in the fire escape has been triggered");
Alarm_FireEscape:
    Log("**********************************************************************Alarm of the FireEscape has been triggered************************************************");
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'end');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(1907.062378, 218.650543, 4752.000000), , 'EInfoPoint_alarm_fireescape', , , , 10, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
end:
    End();
PEDEnd:
    End();
}

