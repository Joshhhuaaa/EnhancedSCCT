//=============================================================================
// P_05_Displace01_RDDerekRandom
//=============================================================================
class P_05_Displace01_RDDerekRandom extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_UNCONSCIOUS:
            EventJump('CancelBehavior');
            break;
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
        if (P.name == 'EDisplaceTechnician1')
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
    Log("This pattern manages the random behaviour of Derek the turret tech");
InventoryCheck:
    ResetGoals(1, '');
    CheckNPCState(1, 'CancelBehavior', NPCState_Unconscious);
    JumpRandom('MoveToPointA', 0.30, 'MoveToPointB', 0.70, 'MoveToPointC', 1.00, , , ,);
CancelBehavior:
    End();
MoveToPointA:
    Goal_Set(1, GOAL_Wait, 'MovePC', 9, Vect(-4342.444336, -6445.459961, -998.000000), 'PCScreenTurret', 'RDTurretTestPost', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'MovePC');
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'KbrdStBgFd1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Keyboard:
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-4342.444336, -6445.459961, -998.000000), 'PCScreenTurret', 'RDTurretTestPost', , 'KbrdStNmFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(3);
    JumpRandom('Keyboard', 0.75, 'ComputerInventoryCheck', 1.00, , , , , ,);
ComputerInventoryCheck:
    Goal_Set(1, GOAL_Anim, 'StopPC', 7, , , , , 'KbrdStBgFd1', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'StopPC');
    Jump('InventoryCheck');
    End();
BeginInventoryCheck:
    Goal_Set(1, GOAL_Anim, 'StopThink', 7, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'StopThink');
    Jump('InventoryCheck');
    End();
MoveToPointB:
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-4576.000000, -6446.000000, -998.000000), , 'RDConsolePoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(-4576.000000, -6446.000000, -998.000000), , 'RDConsolePoint', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '');
    Jump('ThinkStand');
    End();
MoveToPointC:
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(-5264.000000, -6815.019043, -1012.000000), , 'RDTurretConsolePoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    JumpRandom('TurretInspect', 0.50, 'TurretInteract', 1.00, , , , , ,);
TurretInspect:
    Goal_Set(1, GOAL_Anim, '666', 1, , 'RDTurretConsole', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('TurretStandToCrouch');
    End();
ThinkStand:
    Goal_Set(1, GOAL_Anim, 'StartThink', 9, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'StartThink');
Thinking:
    Goal_Set(1, GOAL_Anim, 'Think', 8, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 3, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Think');
    JumpRandom('BeginInventoryCheck', 0.40, 'Stay', 1.00, , , , , ,);
Stay:
    JumpRandom('StandToCrouch', 0.20, 'CheckMiddleStand', 0.40, 'CheckRightStand', 0.60, 'CheckLeftStand', 0.80, 'WriteStanding', 1.00);
CancelBehaviour:
    End();
    Log("STANDING ANIMATIONS");
CheckMiddleStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmMS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('Thinking');
CheckRightStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('Thinking');
CheckLeftStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmLS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('Thinking');
WriteStanding:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmWr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('Thinking');
    Log("CROUCH ANIMATIONS");
StandToCrouch:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmCr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
ThinkCrouch:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    JumpRandom('CrouchScan', 0.25, 'WriteCrouch', 0.50, 'ThinkCrouch', 0.75, 'CrouchToStand', 1.00, ,);
CrouchScan:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkCrouch');
WriteCrouch:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmWr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkCrouch');
CrouchToStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmSt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('Thinking');
    Log("Turret CROUCH ANIMATIONS");
TurretStandToCrouch:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmCr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
TurretThinkCrouch:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    JumpRandom('TurretCrouchScan', 0.25, 'TurretWriteCrouch', 0.50, 'TurretThinkCrouch', 0.75, 'TurretCrouchToStand', 1.00, ,);
TurretCrouchScan:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmCS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('TurretThinkCrouch');
TurretWriteCrouch:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmWr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('TurretThinkCrouch');
TurretCrouchToStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmSt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('InventoryCheck');
    Log("Turret Interact");
TurretInteract:
    Goal_Set(1, GOAL_Anim, 'Activate', 9, , 'RDTurretConsole', , , 'LC05_ActivateTurret', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Activate');
    SendUnrealEvent('ETurretRDRange', 'Activate');
    Goal_Set(1, GOAL_Wait, 'TurretPC', 8, Vect(-4342.444336, -6445.459961, -998.000000), , 'RDTurretTestPost', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'TurretPC');
    Goal_Set(1, GOAL_Anim, '666', 8, , 'PCScreenTurret', , , 'KbrdStBgFd1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
TurretKeyboard:
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-4342.444336, -6445.459961, -998.000000), 'PCScreenTurret', 'RDTurretTestPost', , 'KbrdStNmFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(3);
    JumpRandom('TurretKeyboard', 0.75, 'TurretDeactivate', 1.00, , , , , ,);
TurretDeactivate:
    Goal_Set(1, GOAL_Wait, 'DeactMove', 9, Vect(-5264.000000, -6815.019043, -1012.000000), , 'RDTurretConsolePoint', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'DeactMove');
    Goal_Set(1, GOAL_Anim, 'Deactivate', 8, , 'RDTurretConsole', , , 'LC05_ActivateTurret', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Deactivate');
    SendUnrealEvent('ETurretRDRange', 'Deactivate');
    Jump('InventoryCheck');
PEDEnd:
    End();
}

