//=============================================================================
// P_05_Displace01_OfficeLoungeLoop
//=============================================================================
class P_05_Displace01_OfficeLoungeLoop extends EPattern;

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
        if (P.name == 'EDisplaceExecutive0')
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
    Log("This pattern will manage the executives computer loop on his final pause");
GotoTable:
    ResetGoals(1, '');
    ChangeObjectiveBeaconStatus("LaptopLocation", true, 6, "", false);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 50, PEDVMT_SetTo);
    SendPatternEvent('OpsRandomLoop', 'CancelBehavior');
    Sleep(2);
Member2Inactive:
    Goal_Set(1, GOAL_Wait, 'MoveTable', 1, Vect(-336.610138, -4839.822266, -1524.020508), , 'OfficeLougePoint', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'MoveTable');
    Goal_Set(1, GOAL_Anim, 'DropLap', 9, , , 'EExecLaptop', , 'LtopStNmTa0', false, , , , , false, false, , true, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'DropLap');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 0, PEDVMT_SetTo);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 51, PEDVMT_SetTo);
GotoComputer:
    ResetGoals(1, '');
    ChangeVariableValue(V05_Displace01(Level.VarObject).OfficeExecProgress, 2, PEDVMT_SetTo);
    Goal_Default(1, GOAL_Wait, 'sit', 1, Vect(-337.995544, -4928.014160, -1536.020508), , 'ChairOfficeLounge', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
BeginUsingComputer:
    Goal_Set(1, GOAL_Wait, 'sit', 9, Vect(-337.995544, -4928.014160, -1536.020508), , 'ChairOfficeLounge', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'sit');
    Goal_Default(1, GOAL_Wait, 'sit', 1, Vect(-337.995544, -4928.014160, -1536.020508), , 'ChairOfficeLounge', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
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
    End();
    Log("Reactivation of exec/pol and teleport.");
StopGoals:
    Log("Cancels all Previous behaviors of exec and pol.");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

