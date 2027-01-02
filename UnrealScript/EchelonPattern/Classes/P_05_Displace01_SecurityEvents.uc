//=============================================================================
// P_05_Displace01_SecurityEvents
//=============================================================================
class P_05_Displace01_SecurityEvents extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_NpcFoley.uax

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
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier10')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceTechnician6')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EDisplaceTechnician6')
            SoundActors[0] = A;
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
    Log("This pattern manages the events that take place in the security area");
TrappedNPCConvo:
    Log("Triggered when Sam gets into the server security area");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Anim, 'WaitAlright', 2, , 'EPawnServerTechJack', , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Alright', 2, , , , , 'FixxCrFlCy0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_010_01:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_01Jac', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitHurry', 3, , 'EPawnServerTechJack', , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Hurry', 9, , , , , 'FixxCrFlTk0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HurryB', 8, , , , , 'FixxCrTkTb0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HurryC', 7, , , , , 'FixxCrNmBB0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HurryD', 6, , , , , 'FixxStTrCr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HurryE', 5, , , , , 'FixxStNmNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HurryF', 4, , , , , 'FixxStTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HurryG', 3, , , , , 'FixxStSdTk0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
CNV_05_010_02:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_02Ale', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitLook', 4, , 'EPawnServerTechJack', , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, 'Look', 2, , , , , 'FixxStSdCy0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_010_03:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_03Jac', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'And', 5, , 'EPawnServerTechJack', , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_010_04:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_04Ale', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitDamn', 6, , 'EPawnServerTechJack', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Damn', 6, , , , , 'FixxStSdEl0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DamnB', 5, , , , , 'FixxStNmAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DamnC', 4, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DamnD', 3, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Play_random_Sfx_ElecReparator', SLOT_SFX);
CNV_05_010_05:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_05Jac', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Kiddin', 7, , 'EPawnServerTechJack', , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_010_06:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_06Ale', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitHold', 7, , 'EPawnServerTechJack', , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Hold', 8, , , , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HoldB', 7, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_010_07:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_07Jac', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Hour', 8, , 'EPawnServerTechJack', , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_010_08:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_08Ale', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
TrappedNPCConvoTake2:
    Log("Triggered when Sam gets inside the server room through the electrical room.");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'FixxStNmAA0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Anim, 'WaitOkOk', 2, , 'EPawnServerTechJack', , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'OkOk', 9, , , , , 'FixxStNmSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'OkOk', 8, , , , , 'FixxStNmFx0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'OkOk', 7, , , , , 'FixxStNmDi0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HurryE', 6, , , , , 'FixxStNmNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HurryF', 5, , , , , 'FixxStTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HurryG', 4, , , , , 'FixxStSdTk0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Look', 3, , , , , 'FixxStSdCy0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_010_09:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_09Jac', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Sort', 4, , 'EPawnServerTechJack', , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitNo', 3, , 'EPawnServerTechJack', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_010_10:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_10Ale', 1, , , 0, false);
CNV_05_010_11:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_11Jac', 2, , , 0, false);
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Anim, 'WaitDamn', 6, , 'EPawnServerTechJack', , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitDamn', 5, , 'EPawnServerTechJack', , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Damn', 6, , , , , 'FixxStSdEl0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DamnB', 5, , , , , 'FixxStNmAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DamnC', 4, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DamnD', 3, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Play_random_Sfx_ElecReparator', SLOT_SFX);
CNV_05_010_12:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_12Ale', 1, , , 0, false);
CNV_05_010_13:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_13Jac', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
TrappedNPCsFreed:
    Log("Triggered when Sam gets inside the server room through the electrical room.");
    SendUnrealEvent('SecurityFrimsDetourTrigg', 'Deactivate');
    SendUnrealEvent('ServerTrappedNPCConvo1', 'Deactivate');
    SendUnrealEvent('ServerTrappedNPCConvo2', 'Deactivate');
    ChangeNavigationMesh(1, 'NavMeshMeetOp', 'Server',);
    ChangeNavigationMesh(2, 'NavMeshMeetOp', 'Server',);
    SendUnrealEvent('ServerControlSwitch', 'Activate');
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('Lambert', 'GrimsWarning');
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, 'WaitOkOk', 2, , 'EPawnServerTechJack', , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
CNV_05_010_14:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_14Ale', 1, , , 0, false);
    Goal_Set(2, GOAL_MoveTo, '666', 9, Vect(-5528.494629, -5627.132813, -1510.000000), 'EPawnSecuritySoldierAlex', 'TechPausePoint', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.470000, , , , , false);
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-5530.118652, -5437.466309, -1510.000000), 'EPawnServerTechJack', 'AlexPausePoint', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.470000, , , , , false);
    Goal_Default(2, GOAL_Wait, '666', 5, Vect(-5528.494629, -5627.132813, -1526.000000), 'EPawnSecuritySoldierAlex', 'TechPausePoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(1, GOAL_Wait, '666', 5, Vect(-5530.118652, -5437.466309, -1526.000000), , 'AlexPausePoint', , 'TalkStNmFd2_TkEg02', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
CNV_05_010_15:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_15Jac', 2, , , 0, false);
CNV_05_010_16:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_16Ale', 1, , , 0, false);
CNV_05_010_17:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_17Jac', 2, , , 0, false);
CNV_05_010_18:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_18Ale', 1, , , 0, false);
CNV_05_010_19:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_010_19Jac', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(2, GOAL_MoveTo, 'GOTOEC', 9, Vect(-3706.000000, -5918.000000, -1410.000000), 'ServerECTrig', 'ServerECTrig', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.540000, , , , , false);
    SendPatternEvent('ServerRandom', 'InventoryCheck');
    WaitForGoal(GOAL_MoveTo, 2, , 'GOTOEC');
    Goal_Set(2, GOAL_Anim, 'AnimEC', 8, , , , 'ServerECTrig', 'LigtStNmOn1', false, , , , , false, true, , false, , 'Deactivate', , None, 1, , 0.2, , , false);
    SendUnrealEvent('ServerECTrig', 'Deactivate');
    WaitForGoal(GOAL_Anim, 2, , 'AnimEC');
ServTechInteract:
    Log("Server tech goes to the central server and interacts with it");
    CheckVariables(V05_Displace01(Level.VarObject).MainServerAccessed, PEDOT_Equal, 0, 'Trapped');
    CheckAlertLevel(3, 'BaseAlert');
    ResetGoals(2, '');
    Goal_Set(2, GOAL_MoveTo, 'GOTOServ', 9, Vect(-3528.751709, -6122.204102, -1512.000000), 'ServerFocus', 'TechServerInteract', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.540000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , 'GOTOServ');
    Goal_Set(2, GOAL_Wait, 'TurnServ', 8, Vect(-3528.751709, -6122.204102, -1512.000000), 'ServerScreen', 'TechServerInteract', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Anim, 'ServBegin', 7, , , , , 'KbrdStBgFd1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'ServBegin');
    Goal_Default(2, GOAL_Wait, 'WaitServ', 1, Vect(-3528.751709, -6122.204102, -1512.000000), 'ServerScreen', 'TechServerInteract', , 'KbrdStNmFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
SecurityElevatorPowerCheck:
    Log("Triggered when Sam leaves the server area if the elevators don't have power and the guard is knocked out");
    CheckVariables(V05_Displace01(Level.VarObject).MainServerAccessed, PEDOT_Equal, 0, 'CancelCheck');
    CheckVariables(V05_Displace01(Level.VarObject).ElevatorPower, PEDOT_Equal, 1, 'CancelCheck');
    CheckNPCState(1, 'CancelCheck', NPCState_Alive);
    SendPatternEvent('Lambert', 'ElevatorPowerComm');
CancelCheck:
    End();
Trapped:
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
BaseAlert:
    Log("BaseAlert Behavior");
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-3472.000000, -5640.000000, -1524.000000), , 'EInfoPoint', , 'WaitCrGUFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'ServerSearch');
    End();
PEDEnd:
    End();
}

