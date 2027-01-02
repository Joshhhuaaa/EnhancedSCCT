//=============================================================================
// P_02_CargoShip_TopDeckSoldiers
//=============================================================================
class P_02_CargoShip_TopDeckSoldiers extends EPattern;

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
        if (P.name == 'EPeoplesVoiceSoldier16')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier15')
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
    Log("P_TopDeckSoldiers***************************(Label)**StartConversation***(Comment)****Disable Other Volums");
    SendUnrealEvent('TopdialVolume1');
    SendUnrealEvent('TopdialVolume2');
    SendUnrealEvent('TopdialVolume3');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'TopPatrolTwoFloor');
    Goal_Set(1, GOAL_MoveTo, 'MoveTake', 9, Vect(-11554.812500, 2811.701416, -1908.000000), 'SoldierTopTakePoint', 'SoldierTopTakePoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveTake');
    Goal_Set(1, GOAL_Wait, 'WaitTakeTop', 2, Vect(0.000000, 0.000000, 0.000000), 'TopSideGuard2', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'ConvStNmLA2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_010_01Kem', 1, , , 0, false);
    Log("P_TopDeckObsSideSol***************************(Comment)**FirstSpeech");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'ConvStNmTB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_010_02Tom', 2, , , 0, false);
    Log("P_TopDeckServSideSol***************************(Comment)**SecondSpeech");
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_010_03Kem', 1, , , 0, false);
    Log("P_TopDeckObsSideSol***************************(Comment)**SecondSpeech");
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_010_04Tom', 2, , , 0, false);
    Log("P_TopDeckServSideSol***************************(Comment)**ThirdSpeech");
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 5, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_010_05Kem', 1, , , 0, false);
    Log("P_TopDeckObsSideSol***************************(Comment)**ThirdSpeech");
    Goal_Set(2, GOAL_Anim, '666', 4, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(1.5);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_010_06Tom', 2, , , 0, false);
    Log("P_TopDeckServSideSol***************************((Comment)**FourthSpeech");
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_010_07Kem', 1, , , 0, false);
    Log("P_TopDeckObsSideSol***************************(Comment)**LastSpeech");
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_010_08Tom', 2, , , 0, false);
    Log("P_TopDeckServSideSol***************************(Comment)**FinishConversation");
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'TalkStNmFd2Talk03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SRC_02_010_09Kem', 1, , , 0, false);
    EndConversation(true);
    Goal_Set(1, GOAL_Wait, '666', 8, Vect(-10670.000000, 2878.000000, -1910.000000), , 'TopAfterTalk', , , , 5, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 1.0, , 0.0);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'PrsoStNmCC2', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    ResetGoals(1, 'WaitTakeTop');
    ResetGoals(2, '');
RandomAnimGuardTopDeck:
    Log("P_TopDeckSoldiers***************************(Label)***RandomAnimGuardTopDeck");
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(15 + FRand() * (8 - 15));
    JumpRandom('FirstRandomAnim', 0.34, 'SecondRandomAnim', 0.67, 'ThirdRandomAnim', 1.00, , , ,);
    End();
FirstRandomAnim:
    Log("P_TopDeckSoldiers***************************(Label)****FirstRandomAnim");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'WaitStNmFd1_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Jump('RandomAnimGuardTopDeck');
    End();
SecondRandomAnim:
    Log("P_TopDeckSoldiers***************************(Label)***SecondRandomAnim");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'WaitStNmFd1_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Jump('RandomAnimGuardTopDeck');
    End();
ThirdRandomAnim:
    Log("P_TopDeckSoldiers***************************(Label)***ThirdRandomAnim");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Jump('RandomAnimGuardTopDeck');
    End();
PEDEnd:
    End();
}

