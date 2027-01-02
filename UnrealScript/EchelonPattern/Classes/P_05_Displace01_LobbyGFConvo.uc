//=============================================================================
// P_05_Displace01_LobbyGFConvo
//=============================================================================
class P_05_Displace01_LobbyGFConvo extends EPattern;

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
    Log("This pattern manages the conversation that takes place in the lobby");
LobbyMezzExecPolConvo:
    Log("The executive and politician have a conversation as Sam approaches them on the mezzanine.");
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_Equal, 1, 'AlgoRetrieved');
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_LobbyGFConvo", "POPUPMESSAGE_0008", false, false);
AlgoRetrieved:
    SendUnrealEvent('LobbyGFConvoTrig', 'Deactivate');
    ChangeObjectiveBeaconStatus("LaptopLocation", true, 3, "", false);
    FollowerLeader(false, 2,);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Wait, 'GOTOGFPol', 9, Vect(-2419.402832, -4606.985352, -1518.979492), , 'PolPausePointGF', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.780000);
    Goal_Default(1, GOAL_Wait, 'Orientation', 1, Vect(-2594.350830, -4606.187012, -1515.000000), , 'LobbyGFPause', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 2, , 'GOTOGFPol');
    Goal_Set(1, GOAL_Wait, 'Orientation', 1, Vect(-2594.350830, -4606.187012, -1515.000000), , 'LobbyGFPause', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.800000);
    Goal_Default(2, GOAL_Wait, 'WaitGFPol', 1, Vect(-2419.402832, -4606.985352, -1518.979492), , 'PolPausePointGF', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'Orientation');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, 'DropLap', 9, , , 'EExecLaptop', , 'LtopStNmPd0', false, , , , , false, true, , true, , , , None, 1, , 0.4, , , false);
    Goal_Set(2, GOAL_Anim, 'What', 2, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_11:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_11Tom', 2, , , 0, false);
    WaitForGoal(GOAL_Anim, 1, , 'DropLap');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 0, PEDVMT_SetTo);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 25, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, 'Orientation', 1, Vect(-2456.621094, -4606.304688, -1008.000000), , 'LobbyGFPause', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Anim, 'Lobby', 2, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitLobby', 3, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_12:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_12Jul', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitWhat', 3, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
    Goal_Set(2, GOAL_Anim, 'What', 4, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_13:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_13Tom', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Machines', 4, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitMachines', 5, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_050_14:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_14Jul', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitHunh', 6, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'Hunh', 6, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_15:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_15Tom', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'MyPoint', 7, , 'EPawnOfficePoliticianTom', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitPoint', 7, , 'EPawnOfficeExecutiveJulian', , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , false);
CNV_05_050_16:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_16Jul', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, 'Orientation', 9, Vect(-2456.621094, -4606.304688, -1008.000000), , 'LobbyGFPause', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.810000);
    Goal_Default(2, GOAL_Wait, '', 1, Vect(-2420.402832, -4607.985352, -1011.979492), , 'PolPausePointGF', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Anim, 'PickUpLap', 8, , , 'EExecLaptop', , 'LtopStNmPd0', false, , , , , true, false, , true, , , , None, 1, 'Mallette', 0.2, , , false);
    Goal_Default(1, GOAL_Wait, 'Orientation', 1, Vect(-2456.621094, -4606.304688, -1008.000000), , 'LobbyGFPause', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
CNV_05_050_17:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_17Tom', 2, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 1, , 'PickUpLap');
    SendPatternEvent('LobbyMezzConvo', 'MezzPickUp');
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

