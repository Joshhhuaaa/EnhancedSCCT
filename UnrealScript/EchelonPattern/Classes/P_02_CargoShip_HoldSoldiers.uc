//=============================================================================
// P_02_CargoShip_HoldSoldiers
//=============================================================================
class P_02_CargoShip_HoldSoldiers extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int PumpActivatedBySomeOne;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('HoldUpSoldierDead');
            else if (TriggerActor == Members[2])
                EventJump('HoldDownSoldierDead');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "PumpActivatedBySomeOne =" @ PumpActivatedBySomeOne $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceSoldier3')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier4')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    PumpActivatedBySomeOne = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartConversation:
    Log("P_HoldSoldiers*******************************(Label)***StartConversation");
    Goal_Set(2, GOAL_Anim, 'WaitOnPump', 1, , 'LeftPumpFocus', , , 'MappStNrNt0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'HoldUpDefPatrol');
    Goal_Set(1, GOAL_MoveTo, 'InPlace', 9, Vect(-12006.000000, -2001.000000, -3522.000000), 'HoldDownSoldier', 'UpSoldierPumpPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, 'StartConversation', 'InPlace');
    Goal_Set(1, GOAL_Anim, '666', 8, , 'HoldDownSoldier', , , 'LookStNmDn2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitInPlace', 2, , 'HoldDownSoldier', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'MappStNrBg0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'SrchStAlFd1NT_1', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'Transition', 7, , , , , 'TranStNmRL2', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitTalk', 3, , , , , 'LeanStNmRL2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, 'backinposition', 5, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Transition');
    Log("P_HoldUpSoldier***************************(Comment)***StartConversation");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_020_01Nem', 1, , , 0, false);
    Log("P_HoldDownSoldier*********************************(Comment***FirstSpeech");
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'MappStNrBg0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '', 8, , , , , 'TrnOStNmLA1', true, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, 'TurnAround', 7, , 'HoldUpSoldier', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 6, , 'HoldUpSoldier', , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'TurnAround');
    Sleep(1);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_020_02Sau', 2, , , 0, false);
    Log("P_HoldUpSoldier************************************(Comment)***SecondSentence");
    Goal_Set(1, GOAL_Anim, 'Transition2', 6, , , , , 'TranStNmRL2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Transition2');
    Goal_Set(1, GOAL_Anim, '666', 5, , 'HoldDownSoldier', , , 'ConvStNmTA2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_020_03Nem', 1, , , 0, false);
    ResetGoals(2, 'WaitOnPump');
    Log("P_HoldDownSoldier************************************(Comment)***SecondSpeech");
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_020_04Sau', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'MappStNrBg0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_MoveTo, 'MoveOnSide', 6, Vect(-11363.940430, -1928.459106, -3841.000000), 'LeftPumpFocus', 'LeftPumpPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Log("P_HoldUpSoldier*****************************(Comment)***LastSentence");
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_020_05Nem', 1, , , 0, false);
    Log("P_HoldDownSoldier************************************(Comment)***FinishConversation");
    Sleep(2.5);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_020_06Sau', 2, , , 0, false);
    Log("P_HoldSoldiers************************(Comment)*****EndAnimSpeech");
    WaitForGoal(GOAL_MoveTo, 2, , 'MoveOnSide');
    Goal_Set(2, GOAL_Anim, '666', 9, , 'LeftPumpFocus', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    ResetGoals(1, 'WaitTalk');
    ResetGoals(1, 'WaitInPlace');
    EndConversation(true);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'TranStNmRL2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, 'LookUnder', 8, , 'LeftPumpFocus', , , 'SrchStAlFd1NT_3', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , 'LeftPumpFocus', , , 'WhatStNmNt1', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'LookUnder');
    Goal_Set(2, GOAL_MoveTo, 'GoBack', 5, Vect(-11497.681641, -1834.673950, -3834.000000), , 'FrontPumpPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_Anim, 'WaitOnPump2', 1, , , , , 'MappStNrNt0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    WaitForGoal(GOAL_MoveTo, 2, , 'GoBack');
    Goal_Set(2, GOAL_Anim, '666', 4, , 'LeftPumpFocus', , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    ResetGoals(2, 'WaitOnPump2');
RandomAnimGuardOnPump:
    Log("P_HoldSoldiers************************(Label)*****RandomAnimGuardonBow");
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    Sleep(20 + FRand() * (10 - 20));
    JumpRandom('FirstRandomAnim', 0.33, 'SecondRandomAnim', 0.66, 'ThirdRandomAnim', 1.00, , , ,);
    End();
MoveBackToThePump:
    Log("P_HoldSoldiers************************(Label)*****MoveBackToThePump");
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    Goal_Set(2, GOAL_MoveTo, 'GoBack2', 5, Vect(-11497.681641, -1834.673950, -3834.000000), , 'FrontPumpPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_Anim, 'WaitOnPump2', 1, , , , , 'MappStNrNt0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    WaitForGoal(GOAL_MoveTo, 2, 'MoveBackToThePump', 'GoBack2');
    Goal_Set(2, GOAL_Anim, '666', 4, , 'LeftPumpFocus', , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Sleep(20 + FRand() * (10 - 20));
    JumpRandom('FirstRandomAnim', 0.33, 'SecondRandomAnim', 0.66, 'ThirdRandomAnim', 1.00, , , ,);
    End();
FirstRandomAnim:
    Log("P_HoldSoldiers************************(Label)*****FirstRandomAnim");
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'EndRandAnim1', 9, , , , , 'MappStNrNt0_1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'EndRandAnim1');
    Jump('RandomAnimGuardOnPump');
    End();
SecondRandomAnim:
    Log("P_HoldSoldiers************************(Label)*****SecondRandomAnim");
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'MappStNrBg0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'WhatStNmNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'SrchStAlFd1NT_2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'EndRandAnim2', 6, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'EndRandAnim2');
    Jump('RandomAnimGuardOnPump');
    End();
ThirdRandomAnim:
    Log("P_HoldSoldiers************************(Label)*****ThirdRandomAnim");
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'MappStNrBg0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitBeubar', 2, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Sleep(10 + FRand() * (20 - 10));
    Goal_Set(2, GOAL_Anim, 'WaitAccroupi', 3, , , , , 'InvCrNmTh0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'InvCrNmSt0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Sleep(10 + FRand() * (20 - 10));
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'InvCrNmCS0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 5, , , , , 'InvCrNmSt0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    ResetGoals(2, 'WaitAccroupi');
    Sleep(10 + FRand() * (20 - 10));
    Goal_Set(2, GOAL_Anim, '666', 4, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    ResetGoals(2, 'WaitBeubar');
    Goal_Set(2, GOAL_Anim, 'EndRandAnim3', 3, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'EndRandAnim3');
    Jump('RandomAnimGuardOnPump');
    End();
HoldUpSoldierDead:
    Log("P_HoldSoldiers************************(Label)*****HoldUpSoldierDead");
    CheckVariables(V02_CargoShip(Level.VarObject).TeleportSoldiersEnterPumpRoom, PEDOT_Equal, 1, 'SendPatternEventChangeSubNavT2');
    ChangeVariableValue(V02_CargoShip(Level.VarObject).HoldUpDead, 1, PEDVMT_SetTo);
    Jump('MoveBackToThePump');
    End();
SendPatternEventChangeSubNavT2:
    Log("");
    SendPatternEvent('', 'TelePorteS2AssigneSubNavMesh');
    Jump('MoveBackToThePump');
    End();
HoldDownSoldierDead:
    Log("P_HoldSoldiers************************(Label)*****HoldDownSoldierDead");
    CheckVariables(V02_CargoShip(Level.VarObject).TeleportSoldiersEnterPumpRoom, PEDOT_Equal, 1, 'SendPatternEventChangeSubNavT1');
    ChangeVariableValue(V02_CargoShip(Level.VarObject).HoldDownDead, 1, PEDVMT_SetTo);
    End();
SendPatternEventChangeSubNavT1:
    Log("");
    SendPatternEvent('', 'TelePorteS1AssigneSubNavMesh');
    End();
PumpHasbeenActivatBySomeOne:
    Log("PumpHasbeenActivatBySomeOne");
    ChangeVariableValue(PumpActivatedBySomeOne, 1, PEDVMT_SetTo);
    Goal_Default(2, GOAL_Patrol, '666', 9, , , , 'HoldDownPostSearchPatrol');
    End();
DoNothing:
    Log("P_HoldSoldiers************************(Label)*****DoNothing");
    End();
PEDEnd:
    End();
}

