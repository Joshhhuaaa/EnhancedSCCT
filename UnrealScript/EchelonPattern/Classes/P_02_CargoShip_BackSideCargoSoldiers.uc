//=============================================================================
// P_02_CargoShip_BackSideCargoSoldiers
//=============================================================================
class P_02_CargoShip_BackSideCargoSoldiers extends EPattern;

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
        if (P.name == 'EPeoplesVoiceSoldier19')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier18')
            Members[2] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier20')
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
StartConversation:
    Log("P_BackSideCargoSoldiers******************************(Label)***StartConversation");
    Sleep(3);
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'WaitStNmFd1_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'SecAnim', 8, , , , , 'LookStNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'SecAnim');
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, 'ThirdAnim', 7, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_030_01Orl', 1, , , 0, false);
    WaitForGoal(GOAL_Anim, 1, , 'ThirdAnim');
    Log("P_BackSideCargoSoldiers******************************(Comment)***FirstSpeech");
    Goal_Set(2, GOAL_Anim, 'FirstAnim', 9, , , , , 'ConvStNmLB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'WaitStNmFd2_odeur', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_030_02Ste', 2, , , 0, false);
    WaitForGoal(GOAL_Anim, 2, , 'FirstAnim');
    Log("P_BackSideCargoSoldiers******************************(Comment)***SecondSpeech");
    Goal_Set(1, GOAL_Anim, 'TurnAround', 5, , , , , 'TrnOStNmRC1', true, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'TurnAround');
    Goal_Set(1, GOAL_Anim, 'Anim4', 5, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_030_03Orl', 1, , , 0, false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim4');
    Log("P_BackSideCargoSoldiers******************************(Comment)***LastSpeech");
    Goal_Set(2, GOAL_Anim, 'SecAnim', 7, , , , , 'ConvStNmLB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_030_04Ste', 2, , , 0, false);
    WaitForGoal(GOAL_Anim, 2, , 'SecAnim');
    Log("P_BackSideCargoSoldiers******************************(Comment)***FinishConversation");
    Goal_Set(1, GOAL_Anim, '', 4, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_030_05Orl', 1, , , 0, false);
    EndConversation(true);
    Log("P_BackSideCargoSoldiers******************************(Comment)***MoveUnderPlateForm");
    Goal_Set(2, GOAL_Anim, 'AndScrit', 6, , , , , 'LC02_Lacerda_talk04', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'AndScrit');
    Goal_Set(2, GOAL_MoveTo, 'MoveVeryBack2', 5, Vect(-11645.048828, 6050.979980, -3196.000000), 'VeryBackFocus', 'BackSoldier2Point', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(2, GOAL_Anim, '666', 1, , 'VeryBackFocus', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
StartBacksidePatrol:
    Log("P_BackSideCargoSoldiers******************************(Label)***StartBacksidePatrol");
    Sleep(2);
    Goal_Default(3, GOAL_Patrol, '666', 9, , , , 'PatrolBackSideCargo');
    Goal_Set(1, GOAL_MoveTo, 'MoveVeryBack', 3, Vect(-11461.022461, 5163.879883, -3196.000000), , 'BackSoldier1Point', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveVeryBack');
    Goal_Set(1, GOAL_Anim, '666', 1, , 'BackSoldier2Point', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
RandomSelectNpc:
    Log("P_BackSideCargoSoldiers************************(Label)*****RandomSelectNpc");
    JumpRandom('RandomAnimGuardBackSide1', 0.50, 'RandomAnimGuardBackSide2', 1.00, , , , , ,);
    End();
RandomAnimGuardBackSide1:
    Log("P_BackSideCargoSoldiers************************(Label)*****RandomAnimGuardBackSide1");
    Sleep(15 + FRand() * (8 - 15));
    JumpRandom('FirstRandomAnimNPC1', 0.34, 'SecondRandomAnimNPC1', 0.67, 'ThirdRandomAnimNPC1', 1.00, , , ,);
    End();
RandomAnimGuardBackSide2:
    Log("P_BackSideCargoSoldiers************************(Label)*****RandomAnimGuardBackSide2");
    Sleep(15 + FRand() * (8 - 15));
    JumpRandom('FirstRandomAnimNPC2', 0.34, 'SecondRandomAnimNPC2', 0.67, 'ThirdRandomAnimNPC2', 1.00, , , ,);
    End();
FirstRandomAnimNPC1:
    Log("P_BackSideCargoSoldiers************************(Label)*****FirstRandomAnimNPC1");
    CheckNPCState(1, 'RandomSelectNpc', NPCState_InAttack);
    CheckNPCState(1, 'RandomSelectNpc', NPCState_InSearch);
    Goal_Set(1, GOAL_Anim, 'Anim1', 9, , , , , 'WaitStNmFd1_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim1');
    Jump('RandomSelectNpc');
    End();
FirstRandomAnimNPC2:
    Log("P_BackSideCargoSoldiers************************(Label)*******FirstRandomAnimNPC2");
    CheckNPCState(2, 'RandomSelectNpc', NPCState_InAttack);
    CheckNPCState(2, 'RandomSelectNpc', NPCState_InSearch);
    Goal_Set(2, GOAL_Anim, 'Anim2', 9, , , , , 'PrsoStNmBB2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim2');
    Jump('RandomSelectNpc');
    End();
SecondRandomAnimNPC1:
    Log("P_BackSideCargoSoldiers************************(Label)******SecondRandomAnimNPC1");
    CheckNPCState(1, 'RandomSelectNpc', NPCState_InAttack);
    CheckNPCState(1, 'RandomSelectNpc', NPCState_InSearch);
    Goal_Set(1, GOAL_Anim, 'Anim3', 9, , , , , 'WaitStNmFd1_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim3');
    Jump('RandomSelectNpc');
    End();
SecondRandomAnimNPC2:
    Log("P_BackSideCargoSoldiers************************(Label)******SecondRandomAnimNPC2");
    CheckNPCState(2, 'RandomSelectNpc', NPCState_InAttack);
    CheckNPCState(2, 'RandomSelectNpc', NPCState_InSearch);
    Goal_Set(2, GOAL_Anim, 'Anim4', 9, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim4');
    Jump('RandomSelectNpc');
    End();
ThirdRandomAnimNPC1:
    Log("P_BackSideCargoSoldiers************************(Label)*****ThirdRandomAnimNPC1");
    CheckNPCState(1, 'RandomSelectNpc', NPCState_InAttack);
    CheckNPCState(1, 'RandomSelectNpc', NPCState_InSearch);
    Goal_Set(1, GOAL_Anim, 'Anim5', 9, , , , , 'WaitStNmFd1_Lkdn', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim5');
    Jump('RandomSelectNpc');
    End();
ThirdRandomAnimNPC2:
    Log("P_BackSideCargoSoldiers************************(Label)*****ThirdRandomAnimNPC2");
    CheckNPCState(2, 'RandomSelectNpc', NPCState_InAttack);
    CheckNPCState(2, 'RandomSelectNpc', NPCState_InSearch);
    Goal_Set(2, GOAL_Anim, 'Anim6', 9, , , , , 'PrsoStNmCC2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim6');
    Jump('RandomSelectNpc');
    End();
PEDEnd:
    End();
}

