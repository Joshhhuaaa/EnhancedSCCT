//=============================================================================
// P_04_Penthouse_NGPilot
//=============================================================================
class P_04_Penthouse_NGPilot extends EPattern;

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
        if (P.name == 'EUSNationalGuardHelicopterPilot0')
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
    Log("This Pattern deals with the NG Pilot Behaviors");
    Log("This Label is sent when Sam has been spotted");
cover:
    Log("******************************* NG Pilot is looking for cover ! **********************");
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(8006.000000, 1844.000000, 5078.000000), , 'EInfoPoint', , 'WaitCrPkFd1', , 4, MOVE_CrouchJog, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '666');
    End();
PEDEnd:
    End();
}

