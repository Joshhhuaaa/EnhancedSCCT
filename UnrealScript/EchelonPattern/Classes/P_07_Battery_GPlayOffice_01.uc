//=============================================================================
// P_07_Battery_GPlayOffice_01
//=============================================================================
class P_07_Battery_GPlayOffice_01 extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier0')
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
    Log("DO INVENTORY");
InventoryCheck:
    JumpRandom('MoveToPointA', 0.50, 'BrowsingComputer', 1.00, , , , , ,);
MoveToPointA:
    Goal_Set(1, GOAL_MoveTo, 'B', 1, Vect(2383.638916, -4470.044922, 10.000000), , 'OfficeGuyComesHere', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'B');
    Goal_Set(1, GOAL_Anim, 'C', 7, , 'OutpostLooksHere', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'C');
    Jump('ThinkStand');
    End();
    Log("DECIDING FACTOR");
ThinkStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    JumpRandom('BeginUsingComputer', 0.40, 'Stay', 1.00, , , , , ,);
Stay:
    JumpRandom('StandToCrouch', 0.20, 'CheckMiddleStand', 0.40, 'CheckRightStand', 0.60, 'CheckLeftStand', 0.80, 'WriteStanding', 1.00);
    End();
    Log("STANDING ANIMATIONS");
CheckMiddleStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmMS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
CheckRightStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
CheckLeftStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmLS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
WriteStanding:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmWr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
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
    Jump('ThinkStand');
    Log("USE COMPUTER");
BeginUsingComputer:
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(2455.689941, -4725.219727, 1.000000), , 'OutpostChair', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '666');
BrowsingComputer:
    JumpRandom('CopySomething', 0.20, 'LeanIntoMonitor', 0.40, 'LeanOnArm', 0.60, 'LeanOnLeg', 0.80, 'InventoryCheck', 1.00);
    Log("DIFFERENT TYPES OF ANIMATIONS");
CopySomething:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTyBB0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '2');
    Jump('BrowsingComputer');
LeanOnArm:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTrAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsAA0', false, , , , , false, true, , false, , , , None, 15, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , , , , 'OrdiSiTrAA0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('BrowsingComputer');
LeanOnLeg:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTrBB0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsBB0', false, , , , , false, true, , false, , , , None, 20, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , , , , 'OrdiSiTrBB0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('BrowsingComputer');
LeanIntoMonitor:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTrCC0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsCC0', false, , , , , false, true, , false, , , , None, 15, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , , , , 'OrdiSiTrCC0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('BrowsingComputer');
StopUsingComputer:
    End();
PEDEnd:
    End();
}

