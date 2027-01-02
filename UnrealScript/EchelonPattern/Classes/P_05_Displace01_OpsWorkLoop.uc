//=============================================================================
// P_05_Displace01_OpsWorkLoop
//=============================================================================
class P_05_Displace01_OpsWorkLoop extends EPattern;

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
        if (P.name == 'EDisplaceTechnician5')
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
    Log("This pattern makes the walking and working npc randomly loop behaviors while moving about");
RandomMove:
    ResetGoals(1, '');
    CheckNPCState(1, 'OpsTechStressed', NPCState_Stressed);
    CheckVariables(V05_Displace01(Level.VarObject).OpsConvo, PEDOT_Equal, 1, 'OpsConvoNotComplete');
    JumpRandom('MoveToPointA', 0.25, 'MoveToPointB', 0.50, 'MoveToPointC', 0.75, 'MoveToPointD', 1.00, ,);
MoveToPointA:
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-545.122864, -2851.779541, -1171.000000), , 'ComputerSystemEPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Wait, '666', 9, Vect(-544.010498, -2827.929688, -1171.000000), 'EComputerMonitorE', 'ComputerSystemEPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 8, , 'EComputerMonitorE', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'think', 7, , 'EComputerMonitorE', , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'think');
    Jump('ABLoop');
CancelBehaviour:
    ResetGoals(1, '');
    End();
MoveToPointB:
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-1176.891724, -3079.050537, -1086.000000), , 'ComputerSystemDPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Wait, '666', 9, Vect(-1177.331421, -3050.929199, -1060.000000), 'EComputerMonitorD', 'ComputerSystemDPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 8, , 'EComputerMonitorD', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'think', 7, , 'EComputerMonitorD', , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'think');
    Jump('ABLoop');
    End();
MoveToPointC:
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-517.720276, -2650.588135, -1278.000000), , 'ComputerSystemGPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Wait, '666', 9, Vect(-517.720276, -2650.588135, -1247.000000), 'EComputerMonitorG', 'ComputerSystemGPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 8, , 'EComputerMonitorG', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'think', 7, , 'EComputerMonitorG', , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'think');
    Jump('CDLoop');
    End();
MoveToPointD:
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-723.517517, -2617.688721, -1278.000000), , 'ComputerSystemHPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Wait, '666', 9, Vect(-720.753540, -2617.504395, -1252.000000), 'EComputerMonitorH', 'ComputerSystemHPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 8, , 'EComputerMonitorH', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'think', 7, , 'EComputerMonitorH', , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'think');
    Jump('CDLoop');
    End();
    Log("Observing Animations computers CD");
CDLoop:
    JumpRandom('CDThinking', 0.40, 'CDWrite', 0.60, 'CDPoint', 0.80, 'CDLeave', 1.00, ,);
CDThinking:
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('CDLoop');
CDWrite:
    Goal_Set(1, GOAL_Anim, 'write', 6, , , , , 'InvStNmWr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'write');
    Jump('CDLoop');
CDPoint:
    Goal_Set(1, GOAL_Anim, 'point', 6, , , , , 'InvStNmMS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'point');
    Jump('CDLoop');
CDLeave:
    Goal_Set(1, GOAL_Anim, 'leave', 6, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'leave');
    Jump('RandomMove');
    End();
    Log("Observing Animations computers AB");
ABLoop:
    JumpRandom('ABThinking', 0.20, 'ABWrite', 0.40, 'ABPoint', 0.60, 'ABInteract', 0.80, 'ABLeave', 1.00);
ABThinking:
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ABLoop');
ABWrite:
    Goal_Set(1, GOAL_Anim, 'write', 6, , , , , 'InvStNmWr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'write');
    Jump('ABLoop');
ABPoint:
    Goal_Set(1, GOAL_Anim, 'point', 6, , , , , 'InvStNmMS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'point');
    Jump('ABLoop');
ABInteract:
    Goal_Set(1, GOAL_Anim, 'ThinkReset', 6, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'ThinkReset');
    Goal_Set(1, GOAL_Anim, 'Computer', 5, , , , , 'KbrdStNmFd1', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Computer');
    Goal_Set(1, GOAL_Anim, 'startthink', 4, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'startthink');
    Jump('ABLoop');
ABLeave:
    Goal_Set(1, GOAL_Anim, 'leave', 9, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'leave');
    Jump('RandomMove');
    End();
OpsConvoNotComplete:
    Log("The OpsConvo was interupted");
    SendPatternEvent('OfficeOpsConvo', 'Member3NonActiveConvo');
    End();
    Log("Tech stressed");
OpsTechStressed:
    Log("The Ops tech was stressed highly.");
    Goal_Set(1, GOAL_Wait, 'StressWait', 9, Vect(-672.000000, -3286.000000, -1005.000000), , 'OpsStressWait', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Default(1, GOAL_Wait, 'StressWait', 1, Vect(-672.000000, -3286.000000, -1005.000000), , 'OpsStressWait', , 'WaitCrGDFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

