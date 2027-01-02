//=============================================================================
// P_02_CargoShip_PilothouseConv
//=============================================================================
class P_02_CargoShip_PilothouseConv extends EPattern;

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
            if (TriggerActor == Members[1])
                EventJump('CaptainMoveAlone');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('CaptainMoveAlone');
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
        if (P.name == 'ECargoShipSailor2')
            Members[1] = P.controller;
        if (P.name == 'ECargoShipCaptain0')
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
    Log("P_PilothouseConv******************(Label)*StartConversation");
    ResetGoals(2, '');
    SendUnrealEvent('EPilotHouseDialVolume1');
    SendUnrealEvent('EPilotHouseDialVolume2');
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InSearch);
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InAttack);
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InSearch);
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim1', 9, , , , , 'LC02StNmFd_Cptn01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim1');
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'LC02StNmFd_Cptn02', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Default(2, GOAL_Wait, 'WaitAfterTurn', 1, Vect(-11664.489258, 2848.143066, -2158.000000), 'PilothouseOfficer', , , 'WaitStNmFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 1.0);
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_060_01Die', 2, , , 0, false);
    Log("P_PilothouseConv************************(Comment)* Officer go take with the Captain.");
    Goal_Set(1, GOAL_Anim, 'turnAnim', 9, , , , , 'TrnOStNmLC1', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitEndConv', 1, , 'CaptainDiego', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_060_02Fid', 1, , , 0, false);
    Log("P_PilothouseConv******************(Comment)*SecondSpeech");
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_060_03Die', 2, , , 0, false);
    Log("P_PilothouseConv************************(Comment)**SecondSpeech");
    Goal_Set(1, GOAL_Anim, '666', 8, , 'CaptainDiego', , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_060_04Fid', 1, , , 0, false);
    Sleep(1);
    Log("P_PilothouseConv*************************(Comment)**ThirdSpeech");
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_060_05Die', 2, , , 0, false);
    Sleep(1);
    Log("P_PilothouseConv****************************(Comment)**LastSentence");
    Goal_Set(1, GOAL_Anim, '666', 7, , 'CaptainDiego', , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_060_06Fid', 1, , , 0, false);
    Sleep(1);
    Log("P_PilothouseConv*************************(Comment)**FinishConversation");
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(0.5);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_060_07Die', 2, , , 0, false);
    EndConversation(true);
    ResetGoals(1, 'WaitEndConv');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-11645.389648, 2824.551025, -2158.000000), 'OfficerFocus', 'OfficerCheck', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, '666', 8, , 'OfficerFocus', , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitOfficer', 1, , 'OfficerFocus', , , 'MappStNrNt0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , true);
    Goal_Default(2, GOAL_Wait, 'WaitCaptain', 2, Vect(-11322.608398, 2470.472656, -2165.000000), 'WindowFocus', 'CaptainStand', , 'WaitStNmFd1', , 5, MOVE_NotSpecified, , MOVE_NotSpecified, 1.0);
    WaitForGoal(GOAL_Wait, 2, , 'WaitCaptain');
    Goal_Set(2, GOAL_Anim, '666', 3, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
PilotHouseRandomAnim:
    Log("P_PilothouseConv*************************(Label)**********PilotHouseRandomAnim");
    Sleep(10 + FRand() * (20 - 10));
    JumpRandom('FirstRandomAnim', 0.25, 'SecondRandomAnim', 0.50, 'ThirdRandomAnim', 0.75, 'FourthRandomAnim', 1.00, ,);
    End();
CaptainMoveAlone:
    Log("CaptainMoveAlone");
    ResetGoals(2, '');
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InSearch);
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InAttack);
    Goal_Set(2, GOAL_MoveTo, 'MoveFront', 9, Vect(-11645.389648, 2824.551025, -2158.000000), 'OfficerFocus', 'OfficerCheck', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 2, 'CaptainMoveAlone', 'MoveFront');
    Goal_Set(2, GOAL_Anim, '666', 8, , 'OfficerFocus', , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitOfficer', 1, , 'OfficerFocus', , , 'MappStNrNt0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , true);
    Sleep(2);
    Jump('RandomCaptainOnly');
    End();
MoveInplaceCaptaisIsDead:
    Log("MoveInplaceCaptaisIsDead");
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InSearch);
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InAttack);
    ResetGoals(1, 'WaitOfficer');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-11645.389648, 2824.551025, -2158.000000), 'OfficerFocus', 'OfficerCheck', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'animBack', 8, , 'OfficerFocus', , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitOfficer', 1, , 'OfficerFocus', , , 'MappStNrNt0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , true);
    WaitForGoal(GOAL_Anim, 1, , 'animBack');
SailorRandomOnly:
    Log("SailorRandomOnly");
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InSearch);
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InAttack);
    JumpRandom('SailorOnlyFirstRandomAnim', 0.50, 'SailorOnlySecondRandomAnim', 1.00, , , , , ,);
    End();
FirstRandomAnim:
    Log("P_PilothouseConv*************************(Label)**********FirstRandomAnim");
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InSearch);
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InAttack);
    Goal_Set(1, GOAL_Anim, 'Anim1', 5, , 'OfficerFocus', , , 'MappStNrNt0_1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    WaitForGoal(GOAL_Anim, 1, , 'Anim1');
    Jump('PilotHouseRandomAnim');
    End();
SecondRandomAnim:
    Log("P_PilothouseConv*************************(Label)**********SecondRandomAnim");
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InSearch);
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InAttack);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'MappStNrBg0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitBouche', 2, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(5 + FRand() * (15 - 5));
    ResetGoals(1, 'WaitBouche');
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim2', 6, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim2');
    Jump('PilotHouseRandomAnim');
    End();
ThirdRandomAnim:
    Log("P_PilothouseConv*************************(Label)**********ThirdRandomAnim");
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InSearch);
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim3', 9, , , , , 'LC02StNmFd_Cptn01', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim3');
    Jump('PilotHouseRandomAnim');
    End();
FourthRandomAnim:
    Log("P_PilothouseConv*************************(Label)**********FourthRandomAnim");
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InSearch);
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim4', 9, , , , , 'WhatStNmNt0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim4');
    Jump('PilotHouseRandomAnim');
    End();
SailorOnlyFirstRandomAnim:
    Log("P_PilothouseConv*************************(Label)**********SailorOnlyFirstRandomAnim");
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InSearch);
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InAttack);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'MappStNrBg0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitBouche', 2, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(5 + FRand() * (15 - 5));
    ResetGoals(1, 'WaitBouche');
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim2', 6, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim2');
    Jump('SailorRandomOnly');
    End();
SailorOnlySecondRandomAnim:
    Log("P_PilothouseConv*************************(Label)**********SailorOnlySecondRandomAnim");
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InSearch);
    CheckNPCState(1, 'DoNothingResetPilotHSailorGoal', NPCState_InAttack);
    Goal_Set(1, GOAL_Anim, 'Anim1', 5, , 'OfficerFocus', , , 'MappStNrNt0_1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    WaitForGoal(GOAL_Anim, 1, , 'Anim1');
    Jump('SailorRandomOnly');
    End();
RandomCaptainOnly:
    Log("RandomCaptainOnly");
    JumpRandom('FirstCaptainRandomAnim', 0.50, 'SecondCaptainRandomAnim', 1.00, , , , , ,);
    End();
FirstCaptainRandomAnim:
    Log("P_PilothouseConv*************************(Label)**********FirstCaptainRandomAnim");
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InSearch);
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim3', 9, , , , , 'LC02StNmFd_Cptn01', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim3');
    Jump('RandomCaptainOnly');
    End();
SecondCaptainRandomAnim:
    Log("P_PilothouseConv*************************(Label)**********SecondCaptainRandomAnim");
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InSearch);
    CheckNPCState(2, 'DoNothingResetCaptainGoal', NPCState_InAttack);
    Goal_Set(2, GOAL_Anim, 'Anim4', 9, , , , , 'WhatStNmNt0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Anim4');
    Jump('RandomCaptainOnly');
    End();
DoNothingResetPilotHSailorGoal:
    Log("P_PilothouseConv*************************(Label)**********DoNothingResetPilotHSailorGoal");
    ResetGoals(1, 'WaitSailor');
    ResetGoals(1, 'WaitSailor2');
    End();
DoNothingResetCaptainGoal:
    Log("P_PilothouseConv*************************(Label)**********DoNothingResetCaptainGoal");
    ResetGoals(2, 'WaitCaptain');
    End();
PEDEnd:
    End();
}

