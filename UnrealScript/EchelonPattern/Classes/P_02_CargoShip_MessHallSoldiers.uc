//=============================================================================
// P_02_CargoShip_MessHallSoldiers
//=============================================================================
class P_02_CargoShip_MessHallSoldiers extends EPattern;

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
        if (P.name == 'EPeoplesVoiceSoldier10')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier11')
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
    Log("P_MessSoldier*************************************(Label)**StartConversation");
    SendUnrealEvent('MessDialVolume2');
    SendUnrealEvent('MessDialVolume1');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'MessHallBasicPatrol');
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-11465.000000, 2953.000000, -2708.000000), 'MessHallSoldier1Point1', 'MessGuard2WaitPoint', , 'waitStNmFd2', , , MOVE_NotSpecified, , MOVE_NotSpecified, 1.0);
JumpStartConv:
    Log("P_MessSoldier*************************************(Label)**JumpStartConv");
    CheckNPCState(1, 'NpcSearchOrAttack', NPCState_InSearch);
    CheckNPCState(1, 'NpcSearchOrAttack', NPCState_InAttack);
    CheckNPCState(2, 'NpcSearchOrAttack', NPCState_InSearch);
    CheckNPCState(2, 'NpcSearchOrAttack', NPCState_InAttack);
    Goal_Set(1, GOAL_MoveTo, 'MoveTakeS1', 9, Vect(-11444.000000, 3363.000000, -2686.000000), 'MessHallSoldier2', 'MessHallSoldier1Point1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(2, GOAL_Anim, 'SM2Wait', 2, , 'MessHallSoldier1', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    WaitForGoal(GOAL_MoveTo, 1, 'JumpStartConv', 'MoveTakeS1');
    Goal_Set(1, GOAL_Anim, 'SM1Wait', 2, , 'MessHallSoldier2', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , 'MessHallSoldier2', , , 'WhatStNmNt0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_MoveTo, 'MoveTakeS2', 9, Vect(-11442.000000, 3170.000000, -2676.000000), 'MessHallSoldier1', 'MessHallSoldier2Point1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_070_01Kem', 1, , , 0, false);
    Log("P_RightMessSoldier*******************************(Comment)**FirstSentence");
    Goal_Set(2, GOAL_Anim, '666', 7, , 'MessHallSoldier1', , , 'ConvStNmTB2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_070_02Tom', 2, , , 0, false);
    Log("P_LeftMessSoldier*************************************(Comment)**SecondSentence");
    Goal_Set(1, GOAL_Anim, '666', 8, , 'MessHallSoldier2', , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_070_03Kem', 1, , , 0, false);
    Log("P_RightMessSoldier*******************************(Comment)**SecondSentence");
    Goal_Set(2, GOAL_Anim, '666', 6, , 'MessHallSoldier1', , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_070_04Tom', 2, , , 0, false);
    Log("P_LeftMessSoldier*************************************(Comment)**LastSentence");
    Goal_Set(1, GOAL_Anim, '666', 7, , 'MessHallSoldier2', , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_070_05Kem', 1, , , 0, false);
    Log("P_RightMessSoldier*******************************(Label)**FinishConversation");
    Goal_Set(2, GOAL_Anim, '666', 5, , 'MessHallSoldier1', , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , true);
    Sleep(2);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_070_06Tom', 2, , , 0, false);
    EndConversation(true);
    Sleep(1.5);
    ChangeVariableValue(V02_CargoShip(Level.VarObject).MessHallSpeechDone, 1, PEDVMT_SetTo);
    ResetGoals(2, 'SM2Wait');
    ResetGoals(2, 'SM2Wait2');
    Sleep(2);
    ResetGoals(1, 'SM1Wait');
RandomAnimGuardMessHall2:
    Log("P_MessSoldier************************(Label)*****RandomAnimGuardMessHall2");
    Sleep(15 + FRand() * (8 - 15));
    JumpRandom('FirstRandomAnimNPC2', 0.34, 'SecondRandomAnimNPC2', 0.67, 'ThirdRandomAnimNPC2', 1.00, , , ,);
    End();
FirstRandomAnimNPC2:
    Log("P_MessSoldier************************(Label)*******FirstRandomAnimNPC2");
    Goal_Set(2, GOAL_Anim, 'Anim2', 9, , , , , 'WaitStNmFd2_Yawn', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim2');
    Jump('RandomAnimGuardMessHall2');
    End();
SecondRandomAnimNPC2:
    Log("P_MessSoldier************************(Label)******SecondRandomAnimNPC2");
    Goal_Set(2, GOAL_Anim, 'Anim4', 9, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim4');
    Jump('RandomAnimGuardMessHall2');
    End();
ThirdRandomAnimNPC2:
    Log("P_MessSoldier************************(Label)*****ThirdRandomAnimNPC2");
    Goal_Set(2, GOAL_Anim, 'Anim6', 9, , , , , 'WaitStNmFd2_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim6');
    Jump('RandomAnimGuardMessHall2');
    End();
NpcSearchOrAttack:
    Log("");
    End();
PEDEnd:
    End();
}

