//=============================================================================
// P_05_Displace01_DeactivationTimer
//=============================================================================
class P_05_Displace01_DeactivationTimer extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Deactivated;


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

    strOutput = strOutput @ "Deactivated =" @ Deactivated $ "LINE_BREAK";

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
    }

    if (!bInit)
    {
		bInit = true;
    Deactivated = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern will simulate passed time for the exec/pol sequence");
DeactivationCheck:
    Log("This checks if the exec is still active");
    CheckNPCState(1, 'NPCActive', NPCState_Alive);
    CheckNPCState(1, 'NPCActive', NPCState_Unconscious);
    ChangeVariableValue(Deactivated, 1, PEDVMT_SetTo);
    Jump('DeactivationTimer');
NPCActive:
    End();
DeactivationTimer:
    Log("This counts the time taken since deactivation");
    ChangeVariableValue(V05_Displace01(Level.VarObject).DeactivationTimer, 0, PEDVMT_SetTo);
Sleep120:
    Sleep(120);
    ChangeVariableValue(V05_Displace01(Level.VarObject).DeactivationTimer, 120, PEDVMT_IncreaseBy);
    Jump('Sleep120');
    End();
Reactivation:
    Log("This Checks if the npc is being reactivated and if so cancels the timer.");
    CheckVariables(Deactivated, PEDOT_Equal, 0, 'NPCActive');
    CheckVariables(V05_Displace01(Level.VarObject).DeactivationTimer, PEDOT_Equal, 0, 'LessThan2MinPass');
    CheckVariables(V05_Displace01(Level.VarObject).DeactivationTimer, PEDOT_Equal, 120, 'MinPass2');
    CheckVariables(V05_Displace01(Level.VarObject).DeactivationTimer, PEDOT_Equal, 240, 'MinPass4');
    CheckVariables(V05_Displace01(Level.VarObject).DeactivationTimer, PEDOT_Equal, 360, 'MinPass6');
    CheckVariables(V05_Displace01(Level.VarObject).DeactivationTimer, PEDOT_Equal, 480, 'MinPass8');
    CheckVariables(V05_Displace01(Level.VarObject).DeactivationTimer, PEDOT_GreaterThenOrEqual, 600, 'MinPass10');
    End();
    Log("Location Modifier");
LessThan2MinPass:
    Log("0-2 minutes have passed since deactivation");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 10, PEDVMT_IncreaseBy);
    Jump('WhereTo');
    End();
MinPass2:
    Log("2 minutes have passed since deactivation");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 10, PEDVMT_IncreaseBy);
    Jump('WhereTo');
    End();
MinPass4:
    Log("4 minutes have passed since deactivation");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 20, PEDVMT_IncreaseBy);
    Jump('WhereTo');
    End();
MinPass6:
    Log("6 minutes have passed since deactivation");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 30, PEDVMT_IncreaseBy);
    Jump('WhereTo');
    End();
MinPass8:
    Log("8 minutes have passed since deactivation");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 40, PEDVMT_IncreaseBy);
    Jump('WhereTo');
    End();
MinPass10:
    Log("10 minutes have passed since deactivation");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 50, PEDVMT_IncreaseBy);
    Jump('WhereTo');
    End();
    Log("Forward to appropriate location");
WhereTo:
    Log("This will direct the exec to the appropriate behavior set");
    ChangeVariableValue(Deactivated, 0, PEDVMT_SetTo);
    SendPatternEvent('OfficeEvents', 'StopGoals');
    SendPatternEvent('LobbyWindow', 'StopGoals');
    SendPatternEvent('LobbyGFConvo', 'StopGoals');
    SendPatternEvent('LobbyMezzConvo', 'StopGoals');
    SendPatternEvent('ConfEvents', 'StopGoals');
    SendPatternEvent('OfficeOpsConvo', 'StopGoals');
    SendPatternEvent('OfficeLoungeLoop', 'StopGoals');
    FollowerLeader(false, 2,);
    ResetGoals(1, '');
    ResetGoals(2, '');
    CheckNPCState(1, 'ExecKO', NPCState_Unconscious);
    CheckNPCState(2, 'PolKO', NPCState_Unconscious);
    AttachObjectToBone(1, 'EExecLaptop', 'Mallette', false);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 1, PEDVMT_SetTo);
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_GreaterThenOrEqual, 50, 'FinalPausePoint');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_GreaterThenOrEqual, 40, 'OpsConvo');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_GreaterThenOrEqual, 30, 'HallwayConvo');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_GreaterThenOrEqual, 20, 'MezzConvo');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_GreaterThenOrEqual, 10, 'WindowConvo');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_GreaterThenOrEqual, 0, 'OfficeConvo');
    End();
FinalPausePoint:
    Log("This is the final possible position");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 50, PEDVMT_SetTo);
    CheckVariables(V05_Displace01(Level.VarObject).OfficeExecProgress, PEDOT_Equal, 2, 'CheckPolSit');
    Teleport(1, 'OfficeLougePoint', false, false, 'EAIZoneOffice');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
CheckPolSit:
    CheckVariables(V05_Displace01(Level.VarObject).PolSit, PEDOT_Equal, 1, 'PolSitting');
    Teleport(2, 'OfficeExecLean', false, false, 'EAIZoneOffice');
    FollowerLeader(false, 2,);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-801.883545, -2367.821533, -1367.900024), , 'ChairOpsPolPause', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
PolSitting:
    SendPatternEvent('OfficeLoungeLoop', 'GotoTable');
    End();
OpsConvo:
    Log("This is the ops possible position");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 40, PEDVMT_SetTo);
    Teleport(2, 'ConfExecutiveMayorCoverPoint', false, false, 'EAIZoneOffice');
    Teleport(1, 'ConfExecutiveCoverPoint', false, false, 'EAIZoneOffice');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('OfficeOpsConvo', 'Member3NonActiveAfter');
    End();
HallwayConvo:
    Log("This is the hallway possible position");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 30, PEDVMT_SetTo);
    Teleport(1, 'MeetingRoomWindowPause', false, false, 'EAIZoneOffice');
    Teleport(2, 'MeetingRoomWindowPausePol', false, false, 'EAIZoneOffice');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('ConfEvents', 'HallwayPickUp');
    End();
MezzConvo:
    Log("This is the mezzanine possible position");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 20, PEDVMT_SetTo);
    Teleport(1, 'LobbyMezzPause', false, false, 'EAIZoneLobby');
    Teleport(2, 'PolPausePointMezz', false, false, 'EAIZoneLobby');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('LobbyMezzConvo', 'MezzPickUp');
    End();
WindowConvo:
    Log("This is the window possible position");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 10, PEDVMT_SetTo);
    Teleport(1, 'OfficeHallwayECWindowWait', false, false, 'EAIZoneLobby');
    Teleport(2, 'OfficeHallwayECWindowDemoB', false, false, 'EAIZoneLobby');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('LobbyWindow', 'OfficeExecGOTOConf');
    End();
OfficeConvo:
    Log("This is the first possible position");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 0, PEDVMT_SetTo);
    Teleport(1, 'OfficeLaptopPoint', false, false, 'EAIZoneOffice');
    Teleport(2, 'ExecGetUpPoint', false, false, 'EAIZoneOffice');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('OfficeEvents', 'GotoMalette');
    End();
PolKO:
    Log("If Pol was KOd, exec is sent to lounge.");
    CheckNPCState(1, 'BothKO', NPCState_Unconscious);
    Teleport(1, 'ExecAlarmPoint', false, false, 'EAIZoneOffice');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('ExecPolAlarm', 'OfficeExecPolAlarm');
    End();
ExecKO:
    Log("If Exec was KOd, pol is sent to lounge.");
    CheckNPCState(2, 'BothKO', NPCState_Unconscious);
    Teleport(2, 'OpsPolRetreat', false, false, 'EAIZoneOffice');
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-801.883545, -2367.821533, -1367.900024), , 'ChairOpsPolPause', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('ExecPolAlarm', 'OfficeExecPolAlarm');
BothKO:
    End();
PEDEnd:
    End();
}

