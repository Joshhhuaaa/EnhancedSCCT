//=============================================================================
// P_02_CargoShip_OfficeAndInfirmary
//=============================================================================
class P_02_CargoShip_OfficeAndInfirmary extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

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
        if (P.name == 'EPeoplesVoiceSoldier9')
            Members[1] = P.controller;
        if (P.name == 'ECargoShipSailor7')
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
StartConversation:
    Log("P_ComputerSoldier*****************************(Label)**StartConversation");
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'ComputerSoldierPatrol');
    Goal_Set(1, GOAL_MoveTo, 'TakePoint', 9, Vect(-10808.512695, 3353.788818, -2973.000000), 'ComputerSailor', 'SoldierOfficePoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, 'StartConversation', 'TakePoint');
    Goal_Set(1, GOAL_Anim, 'WaitIn', 1, , 'ComputerSailor', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'TalkSiRtBg0_Ordi', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitTalkSit', 1, , , , , 'TalkSiRtPs0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_040_01Ste', 1, , , 0, false);
    Log("P_ComputerSailor******************************(Comment)**FirstSpeech");
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'TalkSiRtLg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_040_02Ern', 2, , , 0, false);
    Log("P_ComputerSoldier*****************************(Comment)**SecondSpeech");
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_040_03Ste', 1, , , 0, false);
    Log("P_ComuterSailor*****************************(Comment)**SecondSentence");
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'TalkSiRtSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_040_04Ern', 2, , , 0, false);
    Log("P_ComputerSoldier*****************************(Comment)**ThirdSpeech");
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_040_05Ste', 1, , , 0, false);
    Log("P_ComuterSailor******************************(Comment)**ThirdSentence");
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_040_06Ern', 2, , , 0, false);
    Log("P_ComputerSoldier******************************(Comment)**LastSpeech");
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_040_07Ste', 1, , , 0, false);
    Log("P_ComuterSailor******************************(Comment)***FinishConversation");
    Goal_Set(2, GOAL_Anim, '666', 8, , 'EFocusComputer', , , 'TalkSiRtEd0_ordi', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(2, 'WaitTalkSit');
    Goal_Set(2, GOAL_Anim, '666', 1, , 'EFocusComputer', , , 'OrdiSiPsNt0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_040_08Ern', 2, , , 0, false);
    EndConversation(true);
    Log("P_ComputerSoldier*****************************(Comment)**WaitAndGoPatrol");
    ResetGoals(1, 'WaitIn');
OfficeSoldierMoveOutSide:
    Log("P_ComputerSoldier*****************************(Label)********************OfficeSoldierMoveOutSide");
    Goal_Set(1, GOAL_MoveTo, 'MoveOutSide', 7, Vect(-11910.257813, 4052.194336, -2979.999023), 'FirstFloorPatrolingSoldier', 'ComputerSoldierPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, 'OfficeSoldierMoveOutSide', 'MoveOutSide');
    Goal_Set(1, GOAL_Anim, '666', 6, , 'BackSideCargo', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 5, , 'BackSideCargo', , , 'TranStNmRL2', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitOut', 1, , , , , 'LeanStNmRL2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
SelectRandomlyOfficeNPC:
    Log("SelectRandomlyOfficeNPC");
    JumpRandom('RandomAnimGuardComputer', 0.50, 'RandomAnimGuardOutOffice', 1.00, , , , , ,);
    End();
RandomAnimGuardComputer:
    Log("P_BowSoldiers************************(Label)*****RandomAnimGuardComputer");
    Sleep(10 + FRand() * (20 - 10));
    JumpRandom('FirstRandomAnimComputer', 0.34, 'SecondRandomAnimComputer', 0.67, 'ThirdRandomAnimComputer', 1.00, , , ,);
    End();
RandomAnimGuardOutOffice:
    Log("P_BowSoldiers************************(Label)*****RandomAnimGuardOutOffice");
    Sleep(10 + FRand() * (20 - 10));
    JumpRandom('FirstRandomAnimOutOffice', 0.34, 'SecondRandomAnimOutOffice', 0.67, 'ThirdRandomAnimOutOffice', 1.00, , , ,);
    End();
FirstRandomAnimOutOffice:
    Log("P_BowSoldiers************************(Label)*****FirstRandomAnimOutOffice");
    CheckNPCState(1, 'SelectRandomlyOfficeNPC', NPCState_InAttack);
    CheckNPCState(1, 'SelectRandomlyOfficeNPC', NPCState_InSearch);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'TranStNmRL2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim1', 7, , , , , 'TranStNmRL2', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim1');
    Jump('SelectRandomlyOfficeNPC');
    End();
FirstRandomAnimComputer:
    Log("P_BowSoldiers************************(Label)*****FirstRandomAnimComputer");
    CheckNPCState(2, 'SelectRandomlyOfficeNPC', NPCState_InAttack);
    CheckNPCState(2, 'SelectRandomlyOfficeNPC', NPCState_InSearch);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'OrdiSiTrCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitCloser', 2, , , , , 'OrdiSiPsCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(5 + FRand() * (10 - 5));
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'OrdiSiTrCC0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    ResetGoals(2, 'WaitCloser');
    Jump('SelectRandomlyOfficeNPC');
    End();
SecondRandomAnimOutOffice:
    Log("P_BowSoldiers************************(Label)*****SecondRandomAnimOutOffice");
    CheckNPCState(1, 'SelectRandomlyOfficeNPC', NPCState_InAttack);
    CheckNPCState(1, 'SelectRandomlyOfficeNPC', NPCState_InSearch);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'TranStNmRL2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'WaitStNmFd1_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim2', 7, , , , , 'TranStNmRL2', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim2');
    Jump('SelectRandomlyOfficeNPC');
    End();
SecondRandomAnimComputer:
    Log("P_BowSoldiers************************(Label)*****SecondRandomAnimComputer");
    CheckNPCState(2, 'SelectRandomlyOfficeNPC', NPCState_InAttack);
    CheckNPCState(2, 'SelectRandomlyOfficeNPC', NPCState_InSearch);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'OrdiSiTrBB0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitOneHand', 2, , , , , 'OrdiSiPsBB0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(10 + FRand() * (15 - 10));
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'OrdiSiTrBB0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    ResetGoals(2, 'WaitOneHand');
    Jump('SelectRandomlyOfficeNPC');
    End();
ThirdRandomAnimOutOffice:
    Log("P_BowSoldiers************************(Label)*****ThirdRandomAnimOutOffice");
    CheckNPCState(1, 'SelectRandomlyOfficeNPC', NPCState_InAttack);
    CheckNPCState(1, 'SelectRandomlyOfficeNPC', NPCState_InSearch);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'TranStNmRL2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim3', 7, , , , , 'TranStNmRL2', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim3');
    Jump('SelectRandomlyOfficeNPC');
    End();
ThirdRandomAnimComputer:
    Log("P_BowSoldiers************************(Label)*****ThirdRandomAnimComputer");
    CheckNPCState(2, 'SelectRandomlyOfficeNPC', NPCState_InAttack);
    CheckNPCState(2, 'SelectRandomlyOfficeNPC', NPCState_InSearch);
    Goal_Set(2, GOAL_Anim, 'AnimT', 9, , , , , 'OrdiSiAlLk0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'AnimT');
    Jump('SelectRandomlyOfficeNPC');
    End();
OfficeSoldierGoPatrol:
    Log("P_ComputerSoldier*****************************(Label)**OfficeSoldierGoPatrol");
    Sleep(5);
    ResetGoals(1, 'WaitOut');
RandomAnimComputerAlone:
    Log("RandomAnimComputerAlone");
    Sleep(20 + FRand() * (30 - 20));
    JumpRandom('FirstRandomAnimComputerAlone', 0.34, 'SecondRandomAnimComputerAlone', 0.67, 'ThirdRandomAnimComputerAlone', 1.00, , , ,);
    End();
FirstRandomAnimComputerAlone:
    Log("P_BowSoldiers************************(Label)*****FirstRandomAnimComputerAlone");
    CheckNPCState(2, 'RandomAnimComputerAlone', NPCState_InAttack);
    CheckNPCState(2, 'RandomAnimComputerAlone', NPCState_InSearch);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'OrdiSiTrCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitCloser', 2, , , , , 'OrdiSiPsCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(5 + FRand() * (10 - 5));
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'OrdiSiTrCC0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    ResetGoals(2, 'WaitCloser');
    Jump('RandomAnimComputerAlone');
    End();
SecondRandomAnimComputerAlone:
    Log("P_BowSoldiers************************(Label)*****SecondRandomAnimComputerAlone");
    CheckNPCState(2, 'RandomAnimComputerAlone', NPCState_InAttack);
    CheckNPCState(2, 'RandomAnimComputerAlone', NPCState_InSearch);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'OrdiSiTrBB0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitOneHand', 2, , , , , 'OrdiSiPsBB0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(10 + FRand() * (15 - 10));
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'OrdiSiTrBB0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    ResetGoals(2, 'WaitOneHand');
    Jump('RandomAnimComputerAlone');
    End();
ThirdRandomAnimComputerAlone:
    Log("P_BowSoldiers************************(Label)*****ThirdRandomAnimComputerAlone");
    CheckNPCState(2, 'RandomAnimComputerAlone', NPCState_InAttack);
    CheckNPCState(2, 'RandomAnimComputerAlone', NPCState_InSearch);
    Goal_Set(2, GOAL_Anim, 'AnimT', 9, , , , , 'OrdiSiAlLk0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'AnimT');
    Jump('RandomAnimComputerAlone');
    End();
PEDEnd:
    End();
}

