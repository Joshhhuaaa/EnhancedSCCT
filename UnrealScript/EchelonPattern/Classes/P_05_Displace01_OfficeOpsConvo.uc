//=============================================================================
// P_05_Displace01_OfficeOpsConvo
//=============================================================================
class P_05_Displace01_OfficeOpsConvo extends EPattern;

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
        if (P.name == 'EDisplaceTechnician5')
            Members[3] = P.controller;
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
    Log("This pattern manages the conversation that takes place in the ops room.");
ConfEntry:
    Log("The executive from the office meeting has arrived with the politician in the conference room.");
    ResetGoals(1, '');
    ResetGoals(2, '');
    SendPatternEvent('OpsWorkLoop', 'CancelBehaviour');
    ResetGoals(3, '');
    Goal_Default(1, GOAL_Wait, 'ExecWait', 1, Vect(-988.971436, -2619.794922, -1268.668213), , 'ConfExecutiveCoverPoint', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, 'PolWait', 1, Vect(-989.248352, -2488.933838, -1318.137939), , 'ConfExecutiveMayorCoverPoint', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Default(3, GOAL_Wait, 'MikeWait', 1, Vect(-842.067688, -2615.479004, -1252.000000), , 'OfficeOpsWorkStationEnzo', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    End();
ConfExecArrival:
    Log("The executive from the office meeting has arrived with the politician iat the convopoint");
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_Equal, 1, 'AlgoRetrieved');
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_OfficeOpsConvo", "POPUPMESSAGE_0008", false, false);
AlgoRetrieved:
    SendUnrealEvent('ExecPolOpsPause', 'Deactivate');
    ChangeObjectiveBeaconStatus("LaptopLocation", true, 5, "", false);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 40, PEDVMT_SetTo);
    CheckNPCState(3, 'Member3NonActive', NPCState_Unconscious);
    SendPatternEvent('OpsWorkLoop', 'CancelBehaviour');
    ResetGoals(3, '');
    Goal_Set(3, GOAL_Wait, 'GotoPlatform', 9, Vect(-842.067688, -2615.479004, -1252.000000), , 'OfficeOpsWorkStationEnzo', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.760000);
    WaitForGoal(GOAL_Wait, 3, , 'GotoPlatform');
    Goal_Default(3, GOAL_Wait, 'WaitPlatform', 1, Vect(-842.067688, -2615.479004, -1252.000000), , 'OfficeOpsWorkStationEnzo', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
Member3NonActive:
    ResetGoals(1, '');
    FollowerLeader(false, 2,);
    Goal_Set(1, GOAL_Wait, 'OpsWait', 1, Vect(-988.971436, -2619.794922, -1268.668213), , 'ConfExecutiveCoverPoint', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.800000);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-989.248352, -2488.933838, -1318.137939), , 'ConfExecutiveMayorCoverPoint', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'OpsWait');
    Goal_Set(1, GOAL_Anim, 'DropLap', 9, , , 'EExecLaptop', , 'LtopStNmPd0', false, , , , , false, false, , true, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'DropLap');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 0, PEDVMT_SetTo);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 41, PEDVMT_SetTo);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Wait, '', 1, Vect(-988.971436, -2619.794922, -1268.668213), , 'ConfExecutiveCoverPoint', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    CheckNPCState(3, 'Member3NonActiveConvo', NPCState_Unconscious);
    ResetGoals(3, '');
    ChangeVariableValue(V05_Displace01(Level.VarObject).OpsConvo, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 3, 2, , , true, false);
    Goal_Set(1, GOAL_Anim, 'Heya', 2, , 'EPawnOfficeTechMicheal', , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.4, , , true);
    Goal_Set(1, GOAL_Anim, 'HeyaB', 3, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitHeya', 2, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(3, GOAL_Anim, 'WaitBHeya', 2, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_050_25:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_25Jul', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitLook', 4, , 'EPawnOfficeTechMicheal', , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitBLook', 3, , 'EPawnOfficeTechMicheal', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(3, GOAL_Anim, 'Look', 3, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_050_26:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_26Mic', 3, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Forget', 5, , 'EPawnOfficeTechMicheal', , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.4, , , true);
    Goal_Set(1, GOAL_Anim, 'ForgetB', 6, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitBForget', 4, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(3, GOAL_Anim, 'WaitForget', 4, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_050_27:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_27Jul', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitBYeah', 7, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'Yeah', 5, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.4, , , true);
    Goal_Set(3, GOAL_Anim, 'WaitYeah', 5, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_050_28:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_28Tom', 2, , , 0, false);
    EndConversation(false);
Member3NonActiveConvo:
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, 'Pwork', 8, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitPwork', 6, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_050_29:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_29Jul', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitAllright', 9, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'Allright', 7, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.4, , , true);
CNV_05_050_30:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_30Tom', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    ChangeVariableValue(V05_Displace01(Level.VarObject).OpsConvo, 0, PEDVMT_SetTo);
OpsPickUp:
    CheckNPCState(3, 'Member3NonActiveAfter', NPCState_Unconscious);
    SendPatternEvent('OpsWorkLoop', 'RandomMove');
    Sleep(5);
Member3NonActiveAfter:
    FollowerLeader(false, 2,);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-801.883545, -2379.821533, -1367.900024), , 'ChairOpsPolPause', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Anim, 'PickUpLap', 9, , , 'EExecLaptop', , 'LtopStNmPd0', false, , , , , true, false, , true, , , , None, 1, 'Mallette', 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'PickUpLap');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 1, PEDVMT_SetTo);
GotoLounge:
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 42, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-801.883545, -2379.821533, -1367.900024), , 'ChairOpsPolPause', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    ChangeVariableValue(V05_Displace01(Level.VarObject).PolSit, 1, PEDVMT_SetTo);
    Goal_Default(1, GOAL_Wait, 'WaitLounge', 1, Vect(-336.610138, -4839.822266, -1524.020508), , 'OfficeLougePoint', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('ExecFinalPauseTrig', 'Activate');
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

