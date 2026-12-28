//=============================================================================
// P_03_Chemical_MainLabTech02
//=============================================================================
class P_03_Chemical_MainLabTech02 extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int SwitchComputer;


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

    strOutput = strOutput @ "SwitchComputer =" @ SwitchComputer $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier5')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    SwitchComputer = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartMainLabTech02Pattern:
    Log("This pattern handles the behaviour of the tech02 in the Main Lab room.");
CheckForComputerChange:
    CheckVariables(V03_ChemBunker(Level.VarObject).MainLabGuard02ChangeComputer, PEDOT_Equal, 1, 'ComputerChange');
    CheckVariables(V03_ChemBunker(Level.VarObject).MainLabGuard02ChangeComputer, PEDOT_Equal, 0, 'BrowsingComputer');
ComputerChange:
    CheckVariables(SwitchComputer, PEDOT_Equal, 1, 'BeginUsingLabComputer');
    CheckVariables(SwitchComputer, PEDOT_Equal, 0, 'BeginUsingServerComputer');
BeginUsingLabComputer:
    Goal_Default(1, GOAL_Wait, 'WaitChair', 1, Vect(-2839.000000, -1179.000000, -1456.000000), , 'EChair_MainLab_Chair02', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'WaitChair');
    SendPatternEvent('P_03_Chemical_MainLabTech02Timer', 'StartMainLabTech02TimerPattern');
    ChangeVariableValue(SwitchComputer, 0, PEDVMT_SetTo);
    Jump('BrowsingComputer');
BeginUsingServerComputer:
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-2238.000000, -1197.000000, -1457.000000), , 'EChair_MainLab_Chair03', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , '666');
    SendPatternEvent('P_03_Chemical_MainLabTech02Timer', 'StartMainLabTech02TimerPattern');
    ChangeVariableValue(SwitchComputer, 1, PEDVMT_SetTo);
BrowsingComputer:
    JumpRandom('CopySomething', 0.20, 'HitOneKey', 0.40, 'LeanOnArm', 0.60, 'LeanOnLeg', 0.80, 'LeanIntoMonitor', 1.00);
    Log("DIFFERENT TYPES OF ANIMATIONS");
CopySomething:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTyBB0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '2');
    Jump('CheckForComputerChange');
HitOneKey:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTyAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '2');
    Jump('CheckForComputerChange');
LeanOnArm:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTrAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsAA0', false, , , , , false, true, , false, , , , None, 15, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , , , , 'OrdiSiTrAA0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('CheckForComputerChange');
LeanOnLeg:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTrBB0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsBB0', false, , , , , false, true, , false, , , , None, 20, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , , , , 'OrdiSiTrBB0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('CheckForComputerChange');
LeanIntoMonitor:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTrCC0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsCC0', false, , , , , false, true, , false, , , , None, 15, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , , , , 'OrdiSiTrCC0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('CheckForComputerChange');
StopUsingComputer:
    End();
StopMainLabTech02Pattern:
    Log("");
PEDEnd:
    End();
}

