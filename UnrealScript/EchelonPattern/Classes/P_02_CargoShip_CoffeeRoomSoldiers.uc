//=============================================================================
// P_02_CargoShip_CoffeeRoomSoldiers
//=============================================================================
class P_02_CargoShip_CoffeeRoomSoldiers extends EPattern;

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
        if (P.name == 'EPeoplesVoiceSoldier13')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier12')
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
    Log("P_CoffeeSoldiers*******************************(Label)**StartConversation");
    SendUnrealEvent('CofeeDialVolume1');
    SendUnrealEvent('CofeeDialVolume2');
CheckNPC1Sit:
    Log("P_CoffeeSoldiers*******************************(Label)**CheckNPC1Sit");
    CheckNPCState(1, 'CheckNPC2Sit', NPCState_InChair);
    Sleep(1);
    Jump('CheckNPC1Sit');
    End();
CheckNPC2Sit:
    Log("P_CoffeeSoldiers*******************************(Label)**CheckNPC2Sit");
    CheckNPCState(2, 'OkToStartConversation', NPCState_InChair);
    Sleep(1);
    Jump('CheckNPC2Sit');
    End();
DoNothing:
    Log("P_CoffeeSoldiers*******************************(Label)**DoNothing");
    End();
OkToStartConversation:
    Log("P_CoffeeSoldiers*******************************(Label)**OkToStartConversation");
    Sleep(1.5);
    CheckNPCState(1, 'DoNothing', NPCState_InAttack);
    CheckNPCState(1, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    Sleep(1);
    Goal_Set(2, GOAL_Anim, 'WaitNPC2', 1, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitNPC1', 1, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, 'StartTalk', 9, , , , , 'TalkSiRtBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'StartTalk');
    Goal_Set(1, GOAL_Anim, '666', 8, , 'LeftCofeeRoomSoldier', , , 'TalkSiRtLg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Goal_Set(1, GOAL_Anim, 'WAitSide', 2, , 'LeftCofeeRoomSoldier', , , 'TalkSiRtPs0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , true);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'TalkSiLtBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'BeginPause', 2, , , , , 'TalkSiLtPs0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_050_01Jav', 1, , , 0, false);
    Log("P_LeftCofeeSoldier*********************************(Comment)**FirstSentence");
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'TalkSiLtSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_050_02Ped', 2, , , 0, false);
    Log("P_RightCoffeeSoldier*******************************(Comment)**SecondSentence");
    Goal_Set(1, GOAL_Anim, '666', 7, , 'LeftCofeeRoomSoldier', , , 'TalkSiRtSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_050_03Jav', 1, , , 0, false);
    Log("P_LeftCofeeSoldier*********************************(Comment)**SecondSentence");
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'TalkSiLtSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_050_04Ped', 2, , , 0, false);
    Log("P_RightCoffeeSoldier******************************(Comment)**ThirdSentence");
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_050_05Jav', 1, , , 0, false);
    Log("P_LeftCofeeSoldier*********************************(Comment)**ThirdSentence");
    Goal_Set(2, GOAL_Anim, '', 6, , , , , 'TalkSiLtLg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_050_06Ped', 2, , , 0, false);
    Log("P_RightCoffeeSoldier*******************************(Comment)*LastSentence");
    Goal_Set(1, GOAL_Anim, '666', 6, , 'LeftCofeeRoomSoldier', , , 'TalkSiRtSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_050_07Jav', 1, , , 0, false);
    Log("P_LeftCofeeSoldier*********************************(Comment)**FinishConversation");
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_050_08Ped', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, 'FinishIT', 5, , , , , 'TalkSiLtEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(2, 'BeginPause');
    WaitForGoal(GOAL_Anim, 1, , 'FinishIT');
    Sleep(2);
    Goal_Set(1, GOAL_Anim, '666', 5, , , , , 'TalkSiRtEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(1, 'WAitSide');
    EndConversation(true);
    ResetGoals(2, 'WaitNPC2');
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'SittAANmDD0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    ResetGoals(1, 'WaitNPC1');
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'SittAANmDD0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
StartRandomAnim:
    Log("P_CoffeeSoldiers*******************************(Label)**StartRandomAnim");
    CheckNPCState(1, 'DoNothing', NPCState_InAttack);
    CheckNPCState(1, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    Sleep(8 + FRand() * (15 - 8));
    CheckNPCState(1, 'DoNothing', NPCState_InAttack);
    CheckNPCState(1, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    JumpRandom('FirstRandomAnim', 0.50, 'SecondRandomAnim', 1.00, , , , , ,);
    End();
FirstRandomAnim:
    Log("P_CoffeeSoldiers*******************************(Label)**FirstRandomAnim");
    Goal_Set(2, GOAL_Anim, 'Wait1', 9, , , , , 'SittABNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(3 + FRand() * (10 - 3));
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'SittBBNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'SittBCNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitAlonger2', 3, , , , , 'SittCCNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (15 - 8));
    ResetGoals(2, 'WaitAlonger2');
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'SittBCNmTr0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Sleep(3 + FRand() * (10 - 3));
    Goal_Set(2, GOAL_Anim, 'Anim1', 9, , , , , 'SittABNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim1');
    ResetGoals(2, 'Wait1');
    Jump('StartRandomAnim');
    End();
SecondRandomAnim:
    Log("P_CoffeeSoldiers*******************************(Label)**SecondRandomAnim");
    Goal_Set(1, GOAL_Anim, 'Wait2', 9, , , , , 'SittABNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(3 + FRand() * (10 - 3));
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'SittBBNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'SittBCNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitAlonger1', 3, , , , , 'SittCCNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (15 - 8));
    ResetGoals(1, 'WaitAlonger1');
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'SittBCNmTr0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Sleep(3 + FRand() * (10 - 3));
    Goal_Set(1, GOAL_Anim, 'Anim2', 9, , , , , 'SittABNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim2');
    ResetGoals(1, 'Wait2');
    Jump('StartRandomAnim');
    End();
RandomAnimCofeePostSearch:
    Log("P_CoffeeSoldiers*******************************(Label)**RandomAnimCofeePostSearch");
    Sleep(15 + FRand() * (8 - 15));
    JumpRandom('FirstRandomAnimCofeePostSearch', 0.25, 'SecondRandomAnimCofeePostSearch', 0.50, 'ThirdRandomAnimCofeePostSearch', 0.75, 'RighSoldierRandomAnim', 1.00, ,);
    End();
FirstRandomAnimCofeePostSearch:
    Log("P_CoffeeSoldiers*******************************(Label)**FirstRandomAnimCofeePostSearch");
    CheckNPCState(2, 'RandomAnimCofeePostSearch', NPCState_InSearch);
    CheckNPCState(2, 'RandomAnimCofeePostSearch', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim2', 9, , , , , 'WaitStNmFd1_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim2');
    Jump('RandomAnimCofeePostSearch');
    End();
SecondRandomAnimCofeePostSearch:
    Log("P_CoffeeSoldiers*******************************(Label)**SecondRandomAnimCofeePostSearch");
    CheckNPCState(2, 'RandomAnimCofeePostSearch', NPCState_InSearch);
    CheckNPCState(2, 'RandomAnimCofeePostSearch', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim4', 9, , , , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim4');
    Jump('RandomAnimCofeePostSearch');
    End();
ThirdRandomAnimCofeePostSearch:
    Log("P_CoffeeSoldiers*******************************(Label)**ThirdRandomAnimCofeePostSearch");
    CheckNPCState(2, 'RandomAnimCofeePostSearch', NPCState_InSearch);
    CheckNPCState(2, 'RandomAnimCofeePostSearch', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim6', 9, , , , , 'WaitStNmFd1_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim6');
    Jump('RandomAnimCofeePostSearch');
    End();
RighSoldierRandomAnim:
    Log("P_CoffeeSoldiers*******************************(Label)**RighSoldierRandomAnim");
    CheckNPCState(1, 'RandomAnimCofeePostSearch', NPCState_InSearch);
    CheckNPCState(1, 'RandomAnimCofeePostSearch', NPCState_InAttack);
    Sleep(20 + FRand() * (40 - 20));
    Goal_Set(1, GOAL_Anim, 'Wait2', 9, , , , , 'SittABNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(3 + FRand() * (10 - 3));
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'SittBBNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'SittBCNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitAlonger1', 3, , , , , 'SittCCNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (15 - 8));
    ResetGoals(1, 'WaitAlonger1');
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'SittBCNmTr0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Sleep(3 + FRand() * (10 - 3));
    Goal_Set(1, GOAL_Anim, 'Anim2', 9, , , , , 'SittABNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim2');
    ResetGoals(1, 'Wait2');
    Jump('RandomAnimCofeePostSearch');
    End();
StopRandomAnim:
    Log("P_CoffeeSoldiers*******************************(Label)**StopRandomAnim");
    ResetGoals(1, '');
    ResetGoals(2, '');
    End();
PEDEnd:
    End();
}

