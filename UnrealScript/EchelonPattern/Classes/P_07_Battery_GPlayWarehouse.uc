//=============================================================================
// P_07_Battery_GPlayWarehouse
//=============================================================================
class P_07_Battery_GPlayWarehouse extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_KoreanExperienced.uax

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
        if (P.name == 'ENorthKoreanTechnician3')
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
    Log("SEND PATTERN EVENTS");
VirtualAlertCheck:
    SendPatternEvent('VirtualAlertZones', 'IsBedroomStressed');
GuitarPlayer:
    SendPatternEvent('GPlayWarehouse_01', 'PlayGuitar');
    Log("DO INVENTORY");
InventoryCheck:
    JumpRandom('MoveToPointA', 0.30, 'MoveToPointB', 0.70, 'MoveToPointC', 1.00, , , ,);
MoveToPointA:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(1055.951538, -5262.231445, 10.000000), , 'PointA_Warehouse', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 1, , 'Warehouse_PointA', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
    End();
MoveToPointB:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(1854.937134, -5277.868164, 10.000000), , 'PointB_Warehouse', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 1, , 'Warehouse_Point_B', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
    End();
MoveToPointC:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(1304.898438, -5739.533691, 10.000000), 'CrateC_Warehouse', 'PointC_Warehouse', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 1, , 'CrateC_Warehouse', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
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
    SendPatternEvent('Barks', 'SecondBoredNPC');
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
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Barks_KoreanExperienced.Play_random_EXK_SRA_Npc_Bor_S', 1, , , 0, false);
    EndConversation(false);
PEDEnd:
    End();
}

