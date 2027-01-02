//=============================================================================
// P_05_Displace01_LobbyWindow
//=============================================================================
class P_05_Displace01_LobbyWindow extends EPattern;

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
    Log("This pattern manages the conversation that COULD take place for the EC window intro");
OfficeExecSamApproachToConf:
    Log("The player approaches the door leading out of the Office meeting room and as he approaches an executive touches the chromatic window, then proceeds to the conference area.");
    SendPatternEvent('OfficeEvents', 'CancelGoals');
    ChangeVariableValue(V05_Displace01(Level.VarObject).OfficeExecProgress, 1, PEDVMT_SetTo);
    CheckVariables(V05_Displace01(Level.VarObject).ExecAtWindow, PEDOT_NotEqual, 1, 'OfficeExecGOTOConf');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LobbyWindowCnv, 1, PEDVMT_SetTo);
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_Equal, 1, 'AlgoRetrieved');
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_LobbyWindow", "POPUPMESSAGE_0005", false, false);
AlgoRetrieved:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, 'ExecDrop', 9, , , 'EExecLaptop', , 'LtopStNmPd0', false, , , , , false, false, , true, , , , None, 1, , 0.2, , , false);
    FollowerLeader(false, 2,);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-1613.539063, -4137.090332, -1012.000000), , 'PolWaitWindow', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
CNV_05_050_08:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_08Jul', 1, , , 0, false);
    WaitForGoal(GOAL_Anim, 1, , 'ExecDrop');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 0, PEDVMT_SetTo);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 10, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-1591.796631, -4145.812500, -1011.994324), , 'OfficeHallwayECWindowWait', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('EAIVolumeRDServer');
    SendUnrealEvent('OfficeMeetingPrimaryExit');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-1247.918335, -4046.379150, -1008.000000), 'OfficeECGlassHallway', 'OfficeHallwayECWindowDemo', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-1610.734375, -4133.619141, -1013.000000), , 'OfficeHallwayECWindowDemoB', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Anim, '666', 8, , 'OfficeECGlassHallway', , 'OfficeECGlassHallway', 'CWinStNmFd1', false, , , , , false, true, , false, , 'Activate', , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(2, GOAL_Anim, '666', 9, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
CNV_05_050_09:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_09Tom', 2, , , 0, false);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, 'AtPoint', 8, Vect(-1591.796631, -4145.812500, -1011.994324), , 'OfficeHallwayECWindowWait', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.750000);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-1548.724976, -4157.371094, -1012.000000), , 'PolWaitWindow', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Anim, 'PickUpLap', 7, , , 'EExecLaptop', , 'LtopStNmPd0', false, , , , , true, false, , true, , , , None, 1, 'Mallette', 0.2, , , false);
CNV_05_050_10:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_10Jul', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LobbyWindowCnv, 0, PEDVMT_SetTo);
    CheckNPCState(1, 'CancelReddingComm', NPCState_Unconscious);
    SendPatternEvent('Lambert', 'ECWindowReddingComm');
    WaitForGoal(GOAL_Anim, 1, , 'PickUpLap');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 1, PEDVMT_SetTo);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 11, PEDVMT_SetTo);
OfficeExecGOTOConf:
    SendUnrealEvent('LobbyExecPolMezzPauseTrig', 'Activate');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 1, PEDVMT_SetTo);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 11, PEDVMT_SetTo);
    SendUnrealEvent('TriggerExecPolToMezz', 'Deactivate');
    SendUnrealEvent('OfficeMeetingPrimaryExit', 'Deactivate');
    FollowerLeader(true, 2, 1);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-2595.350830, -4607.187012, -1008.000000), , 'LobbyMezzPause', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.720000, , , , , false);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-2595.350830, -4607.187012, -1008.000000), , 'LobbyMezzPause', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
CancelReddingComm:
    End();
OfficeExecGOTOGF:
    Log("The Executive and Politician go downstairs for a talk in front of the elevators");
    SendPatternEvent('OfficeEvents', 'StopGoals');
    SendUnrealEvent('LobbyGFConvoTrig', 'Activate');
    SendUnrealEvent('TriggerMe', 'Deactivate');
    SendUnrealEvent('OfficeMeetingPrimaryExit', 'Deactivate');
    FollowerLeader(false, 2,);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 15, PEDVMT_SetTo);
    ResetGoals(2, '');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-2594.350830, -4606.187012, -1515.000000), , 'LobbyGFPause', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.780000, , , , , false);
    Goal_Set(2, GOAL_MoveTo, '666', 9, Vect(-2419.402832, -4606.985352, -1518.979492), , 'PolPausePointGF', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.750000, , , , , false);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-2594.350830, -4606.187012, -1515.000000), , 'LobbyGFPause', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-2419.402832, -4606.985352, -1518.979492), , 'PolPausePointGF', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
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

