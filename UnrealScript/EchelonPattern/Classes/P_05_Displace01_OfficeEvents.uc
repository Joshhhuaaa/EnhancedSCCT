//=============================================================================
// P_05_Displace01_OfficeEvents
//=============================================================================
class P_05_Displace01_OfficeEvents extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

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
        if (P.name == 'EPolitician0')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceTechnician3')
            Members[3] = P.controller;
        if (P.name == 'EDisplaceTechnician5')
            Members[4] = P.controller;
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
    Log("This pattern manages the events in the Office area of Displace. Mostly in charge of the first part of the Office meeting.");
OfficeMeeting:
    Log("This comm takes place in the meeting when Sam approaches the meeting room above information. After a couple seconds the executive abruptly ends it, saying he has to head to the conference room. He asks the politician to walk with him.");
    Goal_Set(2, GOAL_Wait, 'PolSit', 9, Vect(-229.985352, -5633.001953, -1023.020508), , 'OfficeMeetingChairRight', , , , 2, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.740000);
    WaitForGoal(GOAL_Wait, 2, , 'PolSit');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, 'certainly', 2, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitCertainly', 2, , 'EPawnOfficeExecutiveJulian', , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_01:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_01Jul', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'certainly', 3, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
    Goal_Set(2, GOAL_Anim, 'Sure', 3, , 'EPawnOfficeExecutiveJulian', , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_02:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_02Tom', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Contrary', 4, , , , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitCertainly', 4, , 'EPawnOfficeExecutiveJulian', , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_03:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_03Jul', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitCheap', 5, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
    Goal_Set(2, GOAL_Anim, 'Cheap', 5, , 'EPawnOfficeExecutiveJulian', , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_04:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_04Tom', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Hmm', 6, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitHmm', 6, , 'EPawnOfficeExecutiveJulian', , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_05:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_05Jul', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitWhat', 7, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_06:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_06Tom', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, 'WaitCmon', 8, , 'EPawnOfficeExecutiveJulian', , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, 'WaitLapA', 1, Vect(-425.216522, -5644.393066, -1014.000000), , 'OfficeLaptopPoint', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
CNV_05_050_07:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_07Jul', 1, , , 0, false);
    EndConversation(false);
GotoMalette:
    Log("The executive goes to pick up the briefcase");
    Goal_Set(1, GOAL_Wait, 'WaitLap', 9, Vect(-425.216522, -5644.393066, -1014.000000), , 'OfficeLaptopPoint', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.800000);
    WaitForGoal(GOAL_Wait, 1, , 'WaitLap');
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Wait, 'PolGetUp', 1, Vect(0.000000, 0.000000, 0.000000), 'EPawnOfficeExecutiveJulian', , , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Anim, 'ExecPickLap', 8, , , 'EExecLaptop', , 'LtopStNmPd0', false, , , , , true, false, , true, , , , None, 1, 'Mallette', 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'ExecPickLap');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 1, PEDVMT_SetTo);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 1, PEDVMT_SetTo);
    ResetGoals(2, '');
    Goal_Set(1, GOAL_MoveTo, 'ExecLeave', 9, Vect(-556.151123, -5271.818359, -1014.000000), , 'ExecLeavePoint', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.910000, , , , , false);
    Goal_Set(2, GOAL_MoveTo, 'PolLeave', 9, Vect(-431.523529, -5269.207031, -1014.000000), , 'PolLeavePoint', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.980000, , , , , false);
    Goal_Default(1, GOAL_Wait, 'ExecBridge', 1, Vect(-543.548401, -4879.877930, -1014.000000), , 'ExecGetUpPoint', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, 'PolBridge', 1, Vect(-431.279388, -4882.456543, -1014.000000), , 'PolGetUpPoint', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('OpsWorkLoop', 'RandomMove');
    SendPatternEvent('OpsRandomLoop', 'CancelBehavior');
    End();
GotoWindow:
    Log("The executive goes to the chromatic window");
    SendUnrealEvent('GrimmLaptopCommTrigPol', 'Deactivate');
    SendUnrealEvent('GrimmLaptopCommTrig', 'Deactivate');
    ResetGoals(1, '');
    ResetGoals(2, '');
    FollowerLeader(true, 2, 1);
    Goal_Set(1, GOAL_Wait, 'GotoWindow', 9, Vect(-1591.796631, -4145.812500, -1011.994324), , 'OfficeHallwayECWindowWait', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.760000);
    WaitForGoal(GOAL_Wait, 1, , 'GotoWindow');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-1591.796631, -4145.812500, -1011.994324), , 'OfficeHallwayECWindowWait', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    FollowerLeader(false, 2,);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-1548.724976, -4157.371094, -1012.000000), , 'PolWaitWindow', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    ChangeObjectiveBeaconStatus("LaptopLocation", true, 1, "", false);
    ChangeVariableValue(V05_Displace01(Level.VarObject).ExecAtWindow, 1, PEDVMT_SetTo);
    End();
CancelGoals:
    Log("This cancels the npc's goals");
    ResetGoals(1, '');
    End();
OfficeExecPolPostSearch:
    Log("A search has been triggered in the zone that the executive and politician were in. They go to the conference room and stay together to be safe towards to conference room.");
    CheckVariables(V05_Displace01(Level.VarObject).OpsConvo, PEDOT_Equal, 1, 'OpsConvoNotComplete');
    ResetGoals(3, '');
    ResetGoals(4, '');
    Goal_Default(3, GOAL_Wait, '666', 1, Vect(-714.190979, -4771.468750, -1524.020508), , 'OfficeLoungeRadioPoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(4, GOAL_Wait, '666', 1, Vect(-545.122864, -2851.779541, -1171.000000), , 'ComputerSystemEPoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('OpsRandomLoop', 'CancelBehavior');
    Sleep(3);
    SendPatternEvent('OpsWorkLoop', 'RandomMove');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 0, 'GotoMalette');
    End();
OpsConvoNotComplete:
    Log("Micheal and the exec-pol didn't finish their convo and now Mike is finished investigating");
    ChangeVariableValue(V05_Displace01(Level.VarObject).OpsConvo, 0, PEDVMT_SetTo);
    SendPatternEvent('OfficeOpsConvo', 'OpsPickUp');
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

