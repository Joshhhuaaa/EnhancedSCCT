//=============================================================================
// P_02_CargoShip_BowSoldiers
//=============================================================================
class P_02_CargoShip_BowSoldiers extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicExperience.uax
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
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceSoldier0')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier2')
            Members[2] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier1')
            Members[3] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EPeoplesVoiceSoldier1')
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
SitAndSleepOnChair:
    Log("P_BowSoldiers******************************************(Label)****SitAndSleepOnChair");
    SendUnrealEvent('ManOnChair', 'GoToSleep');
	SoundActors[0].PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Sno', SLOT_Voice);
    End();
StopSleepSound:
    Log("P_BowSoldiers******************************************(Label)****StopSleepSound");
	SoundActors[0].PlaySound(Sound'SCX_Barks_OrganicExperience.Stop_random_EXU_Org_Sno', SLOT_Voice);
    End();
MoveToAndStartConversation:
    Log("P_BowSoldiers**********************************(Label)**MoveToAndStartConversation");
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'MapStartPatrol02');
    Goal_Set(1, GOAL_MoveTo, 'InPlace', 9, Vect(-11942.524414, -1687.531250, -3206.000000), 'BreakBowSoldier', 'PatrollingBowSoldierTalke', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'InPlace');
    Goal_Set(2, GOAL_Anim, '666', 1, , 'PatrolBowSoldier', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Wait, 'WaitStairs', 2, Vect(0.000000, 0.000000, 0.000000), 'BreakBowSoldier', , , 'TalkStNmFd2List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Log("P_BowSoldiers****************************************(Comment)**StartConversation");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, '666', 8, , 'BreakBowSoldier', , , 'LookStNmUp2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_010_01Aur', 1, , , 0, false);
    Log("P_BowSoldiers*****************************************(Comment)****FirstSentence");
    Goal_Set(2, GOAL_Anim, '666', 9, , 'PatrolBowSoldier', , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_010_02Vic', 2, , , 0, false);
    Log("P_BowSoldiers**********************************(Comment)**SecondSentence");
    Goal_Set(1, GOAL_Anim, '666', 7, , 'BreakBowSoldier', , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_010_03Aur', 1, , , 0, false);
    Log("P_BowSoldiers*************************(Comment****SecondSentence");
    Goal_Set(2, GOAL_Anim, '666', 8, , 'PatrolBowSoldier', , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_010_04Vic', 2, , , 0, false);
    Log("P_BowSoldiers**************************(Comment**LastSentence");
    Goal_Set(1, GOAL_Anim, '666', 6, , 'BreakBowSoldier', , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_010_05Aur', 1, , , 0, false);
    Log("P_BowSoldiers************************(Comment)****FinishConversation");
    Goal_Set(2, GOAL_Anim, '666', 7, , 'PatrolBowSoldier', , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_010_06Vic', 2, , , 0, false);
    EndConversation(true);
    Log("P_BowSoldiers************************(Comment)**PatrollingSoldierBowGoPatrol");
    Goal_Set(1, GOAL_Wait, '666', 5, Vect(0.000000, 0.000000, 0.000000), 'PostAttackPatrollingBowSolPoint', , , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_MoveTo, '666', 4, Vect(-12252.732422, 1139.700073, -3204.000000), , 'PatrollingBowSoldierGoBeforePatrol', , , , 0.1, MOVE_StandWalk, , , , , , , , , 0.000000, , , , , true);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'TranStNmRL2', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitBerckAnim1', 1, , 'PatrolBowSoldier', , , 'LeanStNmRL2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    ResetGoals(1, 'WaitStairs');
    Goal_Set(1, GOAL_Wait, '666', 3, Vect(0.000000, 0.000000, 0.000000), 'EfocusSideBow', , , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Anim, '666', 2, , 'EfocusSideBow', , , 'PrsoStNmDD2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
RandomAnimGuardBow:
    Log("P_BowSoldiers************************(Label)*****RandomAnimGuardBow");
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    Sleep(8 + FRand() * (15 - 8));
    JumpRandom('FirstRandomAnim', 0.34, 'SecondRandomAnim', 0.67, 'ThirdRandomAnim', 1.00, , , ,);
    End();
FirstRandomAnim:
    Log("P_BowSoldiers************************(Label)*****FirstRandomAnim");
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim1', 8, , , , , 'WaitStNrFd2_sneeze', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim1');
    Jump('RandomAnimGuardBow');
    End();
SecondRandomAnim:
    Log("P_BowSoldiers************************(Label)*****SecondRandomAnim");
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim2', 8, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim2');
    Jump('RandomAnimGuardBow');
    End();
ThirdRandomAnim:
    Log("P_BowSoldiers************************(Label)*****ThirdRandomAnim");
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim3', 8, , , , , 'WaitStNrFd2_sleep02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim3');
    Jump('RandomAnimGuardBow');
    End();
DoNothing:
    Log("P_BowSoldiers************************(Label)*****DoNothing");
    End();
PEDEnd:
    End();
}

