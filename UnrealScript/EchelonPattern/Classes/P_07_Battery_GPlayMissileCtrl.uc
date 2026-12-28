//=============================================================================
// P_07_Battery_GPlayMissileCtrl
//=============================================================================
class P_07_Battery_GPlayMissileCtrl extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int WhereIsNPC;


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

    strOutput = strOutput @ "WhereIsNPC =" @ WhereIsNPC $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier6')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    WhereIsNPC = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("DO INVENTORY");
InventoryCheck:
    Log("");
    CheckVariables(WhereIsNPC, PEDOT_Equal, 0, 'MoveToPointA');
    CheckVariables(WhereIsNPC, PEDOT_Equal, 1, 'MoveToPointB');
    CheckVariables(WhereIsNPC, PEDOT_Equal, 2, 'MoveToPointC');
MoveToPointA:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(-12.015930, -9538.232422, -371.999969), , 'HalfWayPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(-657.928589, -10101.005859, -238.000000), , 'PointA_MissileCtrl', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    ChangeVariableValue(WhereIsNPC, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, '666', 1, , 'PointA_FocusMsCt', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
    End();
MoveToPointB:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(2423.638184, -4821.177246, 78.000000), , 'HalfWayPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(1787.517822, -9918.203125, -240.000000), , 'PointB_MissileCtrl', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    ChangeVariableValue(WhereIsNPC, 2, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, '666', 1, , 'PointB_FocusMsCt', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
    End();
MoveToPointC:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(1338.782959, -9557.490234, -238.000000), , 'PointC_MissileCtrl', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    ChangeVariableValue(WhereIsNPC, 0, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, '666', 1, , 'LookAtTheBigScreen', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
    End();
    Log("DECIDING FACTOR");
ThinkStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    JumpRandom('InventoryCheck', 0.40, 'Stay', 1.00, , , , , ,);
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
PEDEnd:
    End();
}

