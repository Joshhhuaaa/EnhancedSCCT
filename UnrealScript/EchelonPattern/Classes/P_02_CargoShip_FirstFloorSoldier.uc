//=============================================================================
// P_02_CargoShip_FirstFloorSoldier
//=============================================================================
class P_02_CargoShip_FirstFloorSoldier extends EPattern;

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
        if (P.name == 'EPeoplesVoiceSoldier8')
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
StartPatrolFirstFloor:
    Log("P_FirstFloorSoldiers********************************(Label)*****StartPatrolFirstFloor");
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'FirstFloorPatrol');
    Goal_Set(1, GOAL_MoveTo, 'MoveTo', 9, Vect(-12162.257813, 2585.991455, -3454.000000), , 'FirstFloorMoveToPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    End();
PEDEnd:
    End();
}

