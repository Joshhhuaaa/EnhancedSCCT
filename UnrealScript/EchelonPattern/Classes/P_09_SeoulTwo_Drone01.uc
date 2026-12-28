//=============================================================================
// P_09_SeoulTwo_Drone01
//=============================================================================
class P_09_SeoulTwo_Drone01 extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int drone2b_patrol;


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

    strOutput = strOutput @ "drone2b_patrol =" @ drone2b_patrol $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EUAVDrone0')
            Members[1] = P.controller;
        if (P.name == 'EUAVDrone1')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    drone2b_patrol = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
Start_Drone1b:
    Log("drone 1 goes to second patrol");
    Goal_Default(1, GOAL_Patrol, '123', 1, , , , 'drone01b_patrol');
    End();
TheEndObjectives:
    Log("where the drone pattern comes to end");
    End();
PEDEnd:
    End();
}

