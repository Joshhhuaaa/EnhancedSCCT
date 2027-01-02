//=============================================================================
// P_03_Chemical_OperationRoomComp
//=============================================================================
class P_03_Chemical_OperationRoomComp extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier18')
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
StartOperationRoomCompPattern:
    Log("");
    CheckNPCState(1, 'StopOperationRoomCompPattern', NPCState_Dead);
    CheckNPCState(1, 'StopOperationRoomCompPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopOperationRoomCompPattern', NPCState_Grabbed);
BeginUsingComputer:
    Goal_Default(1, GOAL_Wait, 'WaitComp', 1, Vect(-1886.880371, 1420.835449, -1312.000000), , 'EChair_OperationRoom_Chair01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'WaitComp');
BrowsingComputer:
    JumpRandom('CopySomething', 0.20, 'HitOneKey', 0.40, 'LeanOnArm', 0.60, 'LeanOnLeg', 0.80, 'LeanIntoMonitor', 1.00);
    Log("DIFFERENT TYPES OF ANIMATIONS");
CopySomething:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTyBB0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '2');
    Jump('BrowsingComputer');
HitOneKey:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTyAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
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
StopOperationRoomCompPattern:
    Log("");
    End();
PEDEnd:
    End();
}

