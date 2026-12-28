//=============================================================================
// P_10_Bathhouse_LightShutters_Patrol
//=============================================================================
class P_10_Bathhouse_LightShutters_Patrol extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int CurrentAction_Patrol;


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

    strOutput = strOutput @ "CurrentAction_Patrol =" @ CurrentAction_Patrol $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceBodyguard1')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    CurrentAction_Patrol = 12;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartLightShuttersPatrolPattern:
    Log("This pattern handles the behaviour of the guard patrolling under the opened windows.");
CheckCurrentState:
    Log("Check the current patrol state of the guard.");
    CheckVariables(CurrentAction_Patrol, PEDOT_Equal, 12, 'SetAction_Patrol_12');
    CheckVariables(CurrentAction_Patrol, PEDOT_Equal, 34, 'SetAction_Patrol_23');
    End();
SetAction_Patrol_12:
    Goal_Default(1, GOAL_Patrol, 'Patrol_12', 9, , , , 'Restaurant_DG_Patrol_12');
    ChangeVariableValue(CurrentAction_Patrol, 12, PEDVMT_SetTo);
    End();
SetAction_Patrol_34:
    Goal_Default(1, GOAL_Patrol, 'Patrol_23', 9, , , , 'Restaurant_DG_Patrol_34');
    ChangeVariableValue(CurrentAction_Patrol, 34, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

