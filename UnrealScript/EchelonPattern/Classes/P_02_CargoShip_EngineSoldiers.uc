//=============================================================================
// P_02_CargoShip_EngineSoldiers
//=============================================================================
class P_02_CargoShip_EngineSoldiers extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Interupted;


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

    strOutput = strOutput @ "Interupted =" @ Interupted $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceSoldier6')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier5')
            Members[2] = P.controller;
        if (P.name == 'ECargoShipSailor8')
            Members[3] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Interupted = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
GetInPlace:
    Log("P_EngineSoldiers********************************(Label)**GetInPlace");
    Goal_Default(3, GOAL_Patrol, '666', 9, , , , 'EngineSailorDefPatrol');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'EngineMidPatrolDef');
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'EngineDownSoldierPatrol');
    Goal_Set(2, GOAL_MoveTo, 'MoveTO2', 9, Vect(-11609.279297, 4113.392578, -3813.000000), , 'EngineSoldierTalkeDown', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_MoveTo, 'GetInPlace1', 9, Vect(-11805.454102, 3178.820313, -3835.000000), , 'EngineSoldierTalkeUp', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_Anim, 'WaitS2', 2, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitS1', 2, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    WaitForGoal(GOAL_MoveTo, 2, 'GetInPlace', 'MoveTO2');
    Sleep(2);
    Log("P_EngineSoldiers********************************(Label)**StartConversation");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_030_01Iag', 1, , , 0, false);
    Log("P_EngineSoldiers************************************(Comment)****FirstSentence");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Wait, 'WaitE2', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_030_02Orl', 2, , , 0, false);
    Log("P_AlarmSoldierEngine***********************************(Comment)***SecondSentence");
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'ConvStNmLB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_030_03Iag', 1, , , 0, false);
    Log("P_FenceSoldierEngine************************************(Comment)****SecondSentence");
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_030_04Orl', 2, , , 0, false);
    Log("P_AlarmSoldierEngine**********************************(Comment)****ThirdSentence");
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'LookStNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_030_05Iag', 1, , , 0, false);
    Log("P_FenceSoldierEngine***********************************(Comment)****ThirdSentence");
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_030_06Orl', 2, , , 0, false);
    Log("P_AlarmSoldierEngine****************************************(Comment)***LastSentence");
    Goal_Set(1, GOAL_Anim, '666', 5, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_030_07Iag', 1, , , 0, false);
    Log("P_FenceSoldierEngine***********************************(Comment)***FinishConversation");
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_030_08Orl', 2, , , 0, false);
    Sleep(1);
    ResetGoals(2, 'WaitE2');
    ResetGoals(2, 'WaitS2');
    EndConversation(true);
    Sleep(2.5);
    Goal_Set(1, GOAL_Anim, '666', 4, , , , , 'PrsoStNmAA2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'SecAnimGun', 3, , , , , 'PrsoStNmBB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'SecAnimGun');
    ResetGoals(1, 'WaitS1');
    ResetGoals(1, 'WaitE1');
    End();
RandomAnimGuardEngineStop:
    Log("P_BowSoldiers************************(Label)*****RandomAnimGuardEngineStop");
    Sleep(15 + FRand() * (8 - 15));
    JumpRandom('FirstRandomAnimStop', 0.34, 'SecondRandomAnimStop', 0.67, 'ThirdRandomAnimStop', 1.00, , , ,);
    End();
FirstRandomAnimStop:
    Log("P_BowSoldiers************************(Label)*****FirstRandomAnimStop");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Jump('RandomAnimGuardEngineStop');
    End();
SecondRandomAnimStop:
    Log("P_BowSoldiers************************(Label)*****SecondRandomAnimStop");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'WaitStNmFd2_odeur', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Jump('RandomAnimGuardEngineStop');
    End();
ThirdRandomAnimStop:
    Log("P_BowSoldiers************************(Label)*****ThirdRandomAnimStop");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Jump('RandomAnimGuardEngineStop');
    End();
RandomAnimGuardEngine:
    Log("P_BowSoldiers************************(Label)*****RandomAnimGuardEngine");
    Goal_Set(2, GOAL_Anim, 'WaitPat', 8, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(15 + FRand() * (8 - 15));
    JumpRandom('FirstRandomAnim', 0.34, 'SecondRandomAnim', 0.67, 'ThirdRandomAnim', 1.00, , , ,);
    End();
FirstRandomAnim:
    Log("P_BowSoldiers************************(Label)*****FirstRandomAnim");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(2, 'WaitPat');
    End();
SecondRandomAnim:
    Log("P_BowSoldiers************************(Label)*****SecondRandomAnim");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'WaitStNmFd2_odeur', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(2, 'WaitPat');
    End();
ThirdRandomAnim:
    Log("P_BowSoldiers************************(Label)*****ThirdRandomAnim");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(2, 'WaitPat');
    End();
PEDEnd:
    End();
}

