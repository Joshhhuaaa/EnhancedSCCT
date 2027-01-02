//=============================================================================
// P_02_CargoShip_Doctor
//=============================================================================
class P_02_CargoShip_Doctor extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[2])
                EventJump('StopMachineShopSailorDeadOrKo');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[2])
                EventJump('StopMachineShopSailorDeadOrKo');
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
        if (P.name == 'ECargoShipSailor6')
            Members[1] = P.controller;
        if (P.name == 'ECargoShipSailor9')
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
StartDocScript:
    Log("P_Doctor************************************(Label)**********StartDocScript***********");
    Goal_Set(1, GOAL_MoveTo, 'MoveToWashHands', 9, Vect(-11411.522461, 3368.020264, -2981.899902), 'DocFocus3', 'DocWaitPoint3', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, 'StartDocScript', 'MoveToWashHands');
    Goal_Set(1, GOAL_Anim, '666', 8, , 'DocFocus3', , , 'Wash_StNmFd2_Debut', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitWash', 1, , , , , 'Wash_StNmFd2_Cycle', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(10);
    ResetGoals(1, 'WaitWash');
    Goal_Set(1, GOAL_Anim, 'initalAnim', 7, , , , , 'Wash_StNmFd2_Fin', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'initalAnim');
RandomDocMoveAnim:
    Log("P_Doctor************************************(Label)**********RandomDocMoveAnim***********");
    Sleep(10 + FRand() * (15 - 10));
    JumpRandom('FirstRandomAnim', 0.34, 'SecondRandomAnim', 0.67, 'ThirdRandomAnim', 1.00, , , ,);
    End();
FirstRandomAnim:
    Log("P_Doctor************************************(Label)**********FirstRandomAnim");
    CheckNPCState(1, 'RandomDocMoveAnim', NPCState_InSearch);
    CheckNPCState(1, 'RandomDocMoveAnim', NPCState_InAttack);
    Goal_Set(1, GOAL_MoveTo, 'MoveToWaitPoint1', 9, Vect(-11763.273438, 3467.681152, -2981.899902), 'DocFocus3', 'DocWaitPoint1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, 'FirstRandomAnim', 'MoveToWaitPoint1');
    Goal_Set(1, GOAL_Anim, '666', 7, , 'DocFocus3', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitBowns', 1, , 'DocFocus3', , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(4 + FRand() * (8 - 4));
    Goal_Set(1, GOAL_Anim, '666', 5, , 'DocFocus3', , , 'InvStNmLS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(4 + FRand() * (8 - 4));
    Goal_Set(1, GOAL_Anim, '666', 4, , 'DocFocus3', , , 'InvStNmMS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(4 + FRand() * (8 - 4));
    Goal_Set(1, GOAL_Anim, '666', 3, , 'DocFocus3', , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(1, 'WaitBowns');
    Goal_Set(1, GOAL_Anim, 'AndAnim1', 2, , , , , 'WhatStNmNt1', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AndAnim1');
    Jump('RandomDocMoveAnim');
    End();
SecondRandomAnim:
    Log("P_Doctor************************************(Label)*********SecondRandomAnim");
    CheckNPCState(1, 'RandomDocMoveAnim', NPCState_InSearch);
    CheckNPCState(1, 'RandomDocMoveAnim', NPCState_InAttack);
    Goal_Set(1, GOAL_MoveTo, 'MoveToWaitPoint2', 9, Vect(-11536.000000, 3600.000000, -2980.000000), 'DocFocus2a', 'DocWaitPoint2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, 'SecondRandomAnim', 'MoveToWaitPoint2');
    Goal_Set(1, GOAL_Anim, '666', 8, , 'DocFocus2a', , , 'WhatStNmNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , 'DocFocus2a', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitAnatomi', 1, , 'DocFocus2a', , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(4 + FRand() * (8 - 4));
    Goal_Set(1, GOAL_Anim, '666', 5, , 'DocFocus2a', , , 'InvStNmLS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(4 + FRand() * (8 - 4));
    Goal_Set(1, GOAL_Anim, '666', 4, , 'DocFocus2b', , , 'InvStNmRS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(4 + FRand() * (8 - 4));
    Goal_Set(1, GOAL_Anim, '666', 3, , 'DocFocus2b', , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(1, 'WaitAnatomi');
    Goal_Set(1, GOAL_Anim, 'AndAnim2', 2, , 'DocFocus2b', , , 'WhatStNmNt1', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AndAnim2');
    Jump('RandomDocMoveAnim');
    End();
ThirdRandomAnim:
    Log("P_Doctor************************************(Label)**********ThirdRandomAnim");
    CheckNPCState(1, 'RandomDocMoveAnim', NPCState_InSearch);
    CheckNPCState(1, 'RandomDocMoveAnim', NPCState_InAttack);
    Goal_Set(1, GOAL_MoveTo, 'MoveToWaitPoint3', 9, Vect(-11411.522461, 3368.020264, -2981.899902), 'DocFocus3', 'DocWaitPoint3', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, 'ThirdRandomAnim', 'MoveToWaitPoint3');
    Goal_Set(1, GOAL_Anim, '666', 8, , 'DocFocus3', , , 'Wash_StNmFd2_Debut', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitWash', 7, , 'DocFocus3', , , 'Wash_StNmFd2_Cycle', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(10);
    ResetGoals(1, 'WaitWash');
    Goal_Set(1, GOAL_Anim, 'AndAnim3', 6, , 'DocFocus3', , , 'Wash_StNmFd2_Fin', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AndAnim3');
    Jump('RandomDocMoveAnim');
    End();
CheckMachineShopSailor:
    Log("P_Doctor************************************(Label)**********CheckMachineShopSailor");
    CheckNPCState(2, 'StopMachineShopSailorGrab', NPCState_Grabbed);
    Sleep(0.5);
    Jump('CheckMachineShopSailor');
    End();
StopMachineShopSailorGrab:
    Log("P_Doctor************************************(Label)**********StopMachineShopSailorGrab");
    SendPatternEvent('MachineShopSailor', 'StopDrilingGrab');
    End();
StopMachineShopSailorDestract:
    Log("StopMachineShopSailorDestract");
    SendPatternEvent('MachineShopSailor', 'StopDrilingDestract');
    End();
StopMachineShopSailorDeadOrKo:
    Log("StopMachineShopSailorDeadOrKo");
    SendPatternEvent('MachineShopSailor', 'StopDrilingDeadOrKo');
    End();
PEDEnd:
    End();
}

