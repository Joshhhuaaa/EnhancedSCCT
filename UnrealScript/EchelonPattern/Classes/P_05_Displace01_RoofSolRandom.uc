//=============================================================================
// P_05_Displace01_RoofSolRandom
//=============================================================================
class P_05_Displace01_RoofSolRandom extends EPattern;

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
        if (P.name == 'EDisplaceSoldier5')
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
    Log("This pattern adds random behavior to the soldier's patrol");
    Log("STAIRWELL");
StairwellRandom:
    Log("These events can take place when the soldier goes towards the stairwell");
    JumpRandom('StairSit', 0.40, 'StairPee', 0.80, 'AbortPeeing', 1.00, , , ,);
    End();
StairSit:
    Goal_Set(1, GOAL_Wait, 'Sit', 9, Vect(816.000000, -3846.000000, 438.000000), , 'RoofChairStair', , , , 90, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'AbortPeeing', '');
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'RoofPerimiterDefaultSoldier');
    End();
StairPee:
    Goal_Set(1, GOAL_MoveTo, 'GoPee', 9, Vect(899.000000, -3697.000000, 426.000000), , 'RoofPeePoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, 'AbortPeeing', 'GoPee');
    Goal_Default(1, GOAL_Wait, '', 1, Vect(899.000000, -3697.000000, 426.000000), , 'RoofPeePoint', , , , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Log("Guard go pee 1");
    Goal_Set(1, GOAL_Anim, 'StartPee', 8, , , , , 'PissStNmBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'AbortPeeing', 'StartPee');
    Goal_Default(1, GOAL_Wait, '666', 7, Vect(899.000000, -3697.000000, 426.000000), , 'RoofPeePoint', , 'PissStNmNt0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Log("Guard go pee 2");
    Sleep(60 + FRand() * (120 - 60));
    Goal_Set(1, GOAL_Anim, 'StopPee', 6, , , , , 'PissStNmEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'AbortPeeing', 'StopPee');
    ResetGoals(1, '');
AbortPeeing:
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'RoofPerimiterDefaultSoldier');
    Log("Guard go pee 4");
    End();
    Log("Vent Modules");
InventoryCheck:
    JumpRandom('MoveToPointA', 0.40, 'MoveToPointB', 0.80, 'GoPatrol', 1.00, , , ,);
MoveToPointA:
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(-429.752716, -4309.167480, 426.000000), 'VentModule', 'RoofSolPointA', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-429.752716, -4309.167480, 426.000000), 'VentModule', 'RoofSolPointA', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Jump('ThinkStand');
    End();
MoveToPointB:
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(-425.176147, -4469.244141, 426.000000), 'VentModule', 'RoofSolPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-425.176147, -4469.244141, 426.000000), 'VentModule', 'RoofSolPointB', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Jump('ThinkStand');
    End();
GoPatrol:
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'RoofPerimiterDefaultSoldier');
    End();
    Log("DECIDING FACTOR");
ThinkStand:
    JumpRandom('LookA', 0.20, 'LookB', 0.40, 'LookC', 0.60, 'LookD', 0.80, 'InventoryCheck', 1.00);
LookA:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'LookStGDFB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'GoPatrol', '');
    Jump('ThinkStand');
    End();
LookB:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'LookStNmFB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'GoPatrol', '');
    Jump('ThinkStand');
    End();
LookC:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'LookStNmFd1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'GoPatrol', '');
    Jump('ThinkStand');
    End();
LookD:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'LookStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'GoPatrol', '');
    Jump('ThinkStand');
    End();
PEDEnd:
    End();
}

