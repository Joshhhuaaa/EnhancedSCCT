//=============================================================================
// P_02_CargoShip_TeleportSoldiers
//=============================================================================
class P_02_CargoShip_TeleportSoldiers extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            EventJump('JumpIfNPCGrabbedOrDead');
            break;
        case AI_UNCONSCIOUS:
            EventJump('JumpIfNPCGrabbedOrDead');
            break;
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
        if (P.name == 'EPeoplesVoiceSoldier22')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier21')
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
GoToThePumpRoom:
    Log("P_TeleportSoldiers**********************************(Label)**GoToThePumpRoom");
    Teleport(1, 'SoldierTelePortPoint1', false, false,);
    Teleport(2, 'SoldierTelePortPoint2', false, false,);
    End();
SartSpeech:
    Log("P_TeleportSoldiers**********************************(Label)**SartSpeech");
    Log("P_TeleportSoldiers**********************************(Comment)**StartConversation");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_020_01Ped', 1, , , 0, false);
    Goal_Set(1, GOAL_Wait, 'WaitCorridor1', 3, Vect(-10687.000000, 482.000000, -3838.000000), 'TelePortNPC2', , , , , 4, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Sleep(2);
    Goal_Set(2, GOAL_Wait, 'WaitCorridor2', 9, Vect(0.000000, 0.000000, 0.000000), 'TelePortNPC1', , , 'waitStNmFd2', , 5, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 1.0, , 0.000000);
    Log("P_TeleportSoldiers**********************(Comment)***FirstSpeech");
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_020_02Jav', 2, , , 0, false);
    Log("P_TeleportSoldiers**********************************(Comment)**SecondSpeech");
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_020_03Ped', 1, , , 0, false);
    Log("P_TeleportSoldiers**********************(Comment)***SecondSpeech");
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_020_04Jav', 2, , , 0, false);
    Log("P_TeleportSoldiers*********************************(Comment)**LastSpeech");
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_020_05Ped', 1, , , 0, false);
    Log("P_TeleportSoldiers**********************(Comment)***FinishConversation");
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_020_06Jav', 2, , , 0, false);
    EndConversation(false);
    End();
AssigneSubNavMesh:
    Log("P_TeleportSoldiers*******************************(Label)***AssigneSubNavMesh");
    CheckVariables(V02_CargoShip(Level.VarObject).HoldUpDead, PEDOT_Equal, 1, 'HoldUpIsDead');
    CheckVariables(V02_CargoShip(Level.VarObject).HoldDownDead, PEDOT_Equal, 1, 'HoldDownIsDead');
    ChangeNavigationMesh(2, 'PumpAndEngineNav', 'DownPumpRoom',);
    ChangeNavigationMesh(1, 'PumpAndEngineNav', 'DownPumpRoom',);
    WaitForGoal(GOAL_MoveTo, 1, , 'InPlace1');
    ChangeVariableValue(V02_CargoShip(Level.VarObject).TeleportSoldiersEnterPumpRoom, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, '666', 2, , 'UpSoldierPumpPoint', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , 'LeftPumpFocus', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('SelectNPCRandom');
    End();
HoldUpIsDead:
    Log("P_TeleportSoldiers*******************************(Label)***HoldUpIsDead");
    CheckVariables(V02_CargoShip(Level.VarObject).HoldDownDead, PEDOT_Equal, 1, 'BothOfHoldSoldierAreDead');
    ChangeNavigationMesh(2, 'PumpAndEngineNav', 'CargoHold',);
    ChangeNavigationMesh(1, 'PumpAndEngineNav', 'DownPumpRoom',);
    WaitForGoal(GOAL_MoveTo, 1, , 'InPlace1');
    ChangeVariableValue(V02_CargoShip(Level.VarObject).TeleportSoldiersEnterPumpRoom, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, '666', 2, , 'UpSoldierPumpPoint', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , 'LeftPumpFocus', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('SelectNPCRandom');
    End();
HoldDownIsDead:
    Log("P_TeleportSoldiers*******************************(Label)***HoldDownIsDead");
    ChangeNavigationMesh(2, 'PumpAndEngineNav', 'DownPumpRoom',);
    ChangeNavigationMesh(1, 'PumpAndEngineNav', 'CargoHold',);
    WaitForGoal(GOAL_MoveTo, 1, , 'InPlace1');
    ChangeVariableValue(V02_CargoShip(Level.VarObject).TeleportSoldiersEnterPumpRoom, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, '666', 2, , 'UpSoldierPumpPoint', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , 'LeftPumpFocus', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('SelectNPCRandom');
    End();
BothOfHoldSoldierAreDead:
    Log("P_TeleportSoldiers*******************************(Label)***BothOfHoldSoldierAreDead");
    ChangeNavigationMesh(2, 'PumpAndEngineNav', 'CargoHold',);
    ChangeNavigationMesh(1, 'PumpAndEngineNav', 'CargoHold',);
    WaitForGoal(GOAL_MoveTo, 1, , 'InPlace1');
    ChangeVariableValue(V02_CargoShip(Level.VarObject).TeleportSoldiersEnterPumpRoom, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, '666', 2, , 'UpSoldierPumpPoint', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , 'LeftPumpFocus', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('SelectNPCRandom');
    End();
TelePorteS1AssigneSubNavMesh:
    Log("P_TeleportSoldiers*******************************(Label)***TelePorteS1AssigneSubNavMesh");
    ChangeNavigationMesh(1, 'PumpAndEngineNav', 'CargoHold',);
    Jump('SelectNPCRandom');
    End();
TelePorteS2AssigneSubNavMesh:
    Log("P_TeleportSoldiers*******************************(Label)***TelePorteS2AssigneSubNavMesh");
    ChangeNavigationMesh(2, 'PumpAndEngineNav', 'CargoHold',);
    Jump('SelectNPCRandom');
    End();
SelectNPCRandom:
    Log("P_TeleportSoldiers************************(Label)*****SelectNPCRandom");
    JumpRandom('RandomAnimGuardTeleport1', 0.50, 'RandomAnimGuardTeleport2', 1.00, , , , , ,);
    End();
RandomAnimGuardTeleport1:
    Log("P_TeleportSoldiers************************(Label)*****RandomAnimGuardTeleport1");
    Sleep(15 + FRand() * (8 - 15));
    JumpRandom('FirstRandomAnimNPC1', 0.34, 'SecondRandomAnimNPC1', 0.67, 'ThirdRandomAnimNPC1', 1.00, , , ,);
    End();
RandomAnimGuardTeleport2:
    Log("P_TeleportSoldiers************************(Label)*****RandomAnimGuardTeleport2");
    Sleep(15 + FRand() * (8 - 15));
    JumpRandom('FirstRandomAnimNPC2', 0.34, 'SecondRandomAnimNPC2', 0.67, 'ThirdRandomAnimNPC2', 1.00, , , ,);
    End();
FirstRandomAnimNPC1:
    Log("P_TeleportSoldiers************************(Label)*****FirstRandomAnimNPC1");
    Goal_Set(1, GOAL_Anim, 'Anim1', 9, , , , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim1');
    Jump('SelectNPCRandom');
    End();
FirstRandomAnimNPC2:
    Log("P_TeleportSoldiers************************(Label)*******FirstRandomAnimNPC2");
    Goal_Set(2, GOAL_Anim, 'Anim2', 9, , , , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim2');
    Jump('SelectNPCRandom');
    End();
SecondRandomAnimNPC1:
    Log("P_TeleportSoldiers************************(Label)******SecondRandomAnimNPC1");
    Goal_Set(1, GOAL_Anim, 'Anim3', 9, , , , , 'WaitStNmFd1_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim3');
    Jump('SelectNPCRandom');
    End();
SecondRandomAnimNPC2:
    Log("P_TeleportSoldiers************************(Label)******SecondRandomAnimNPC2");
    Goal_Set(2, GOAL_Anim, 'Anim4', 9, , , , , 'WaitStNmFd1_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim4');
    Jump('SelectNPCRandom');
    End();
ThirdRandomAnimNPC1:
    Log("P_TeleportSoldiers************************(Label)*****ThirdRandomAnimNPC1");
    Goal_Set(1, GOAL_Anim, 'Anim5', 9, , , , , 'WaitStNmFd1_odeur', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim5');
    Jump('SelectNPCRandom');
    End();
ThirdRandomAnimNPC2:
    Log("P_TeleportSoldiers***********************(Label)*****ThirdRandomAnimNPC2");
    Goal_Set(2, GOAL_Anim, 'Anim6', 9, , , , , 'WaitStNmFd1_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim6');
    Jump('SelectNPCRandom');
    End();
PEDEnd:
    End();
}

