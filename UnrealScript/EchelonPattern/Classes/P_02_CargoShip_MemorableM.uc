//=============================================================================
// P_02_CargoShip_MemorableM
//=============================================================================
class P_02_CargoShip_MemorableM extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FreezerOpen;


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

    strOutput = strOutput @ "FreezerOpen =" @ FreezerOpen $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EHugoLacerda0')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier1')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceSoldier0')
            Members[3] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    FreezerOpen = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
TelePortLacerda:
    Log("P_MemorableM**************(Label)**TelePortLacerda******(Comment)**Teleport and sit every body.");
    SendUnrealEvent('CaptainDetectionVolume');
    Teleport(1, 'GetBottelPoint', false, false,);
    Teleport(3, 'TeleportDisplaceOne', false, false,);
    Teleport(2, 'TelePorteDispGard1', false, false,);
    Sleep(1);
    Goal_Default(1, GOAL_Wait, 'GoalWaitLac', 1, Vect(-11521.262695, 3165.645996, -2427.000000), , 'GetBottelPoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(3, GOAL_Wait, '666', 1, Vect(-11739.000000, 3278.000000, -2432.000000), , 'EchairEliteA', , 'SittDDNmDD0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 1.0);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-11831.699219, 3717.360596, -2438.000000), , 'EchairEliteB', , 'SittAANmAA0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 1.0);
    End();
StartLacerdasScript:
    Log("P_MemorableM**************(Label)**StartLacerdasScript**********(Comment)****Check If Find Lacerda Obj Done");
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_MemorableM", "POPUPMESSAGE_0028", false, false);
    CheckNPCState(1, 'DoNothing', NPCState_InSearch);
    CheckNPCState(1, 'DoNothing', NPCState_InAttack);
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    CheckNPCState(3, 'DoNothing', NPCState_InSearch);
    CheckNPCState(3, 'DoNothing', NPCState_InAttack);
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'DoNothing');
    Goal_Default(1, GOAL_Wait, 'LacStand', 2, Vect(-11521.262695, 3165.645996, -2427.000000), , 'GetBottelPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, 'SitM2', 2, Vect(-11831.699219, 3717.360596, -2438.000000), , 'EchairEliteB', , 'SittAANmAA0', , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 1.0);
    Goal_Default(3, GOAL_Wait, 'SitM3', 2, Vect(-11739.000000, 3278.000000, -2432.000000), 'DispaceEliteForce1', 'EchairEliteA', , 'SittDDNmDD0', , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 1.0);
    WaitForGoal(GOAL_Wait, 1, 'StartLacerdasScript', 'LacStand');
    WaitForGoal(GOAL_Wait, 2, 'StartLacerdasScript', 'SitM2');
    WaitForGoal(GOAL_Wait, 3, 'StartLacerdasScript', 'SitM3');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, 3, , , true, false);
    ChangeVariableValue(V02_CargoShip(Level.VarObject).LacerdaIsInOrOut, 0, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, 'LacWaitTalk', 1, , 'DispaceEliteForce1', , , 'LC02_Lacerda_talk', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , true);
    ResetGoals(1, 'GoalWaitLac');
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'LC02_Lacerda_talk02', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'LC02_Lacerda_talk03', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_000_01Lac', 1, , , 0, false);
    Log("P_MemorableM******************(Comment)**DisSoldierOneFirstRespondToLacerda");
    Goal_Set(2, GOAL_Anim, '666', 9, , 'Lacerda', , , 'LC02_Soldier_talkStart', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitTalk', 1, , 'Lacerda', , , 'TalkSiRtPs0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , true);
    Goal_Set(2, GOAL_Anim, '666', 8, , 'Lacerda', , , 'LC02_Soldier_talkBreaker', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Goal_Set(2, GOAL_Anim, 'Cicle1', 7, , 'Lacerda', , , 'LC02_Soldier_talkCycle', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_000_02Dam', 2, , , 0, false);
    Log("P_MemorableM********************************(Comment)***LacerdaSecondSpeech");
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'LC02_Lacerda_talk04', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'LC02_Lacerda_talk02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '666', 7, Vect(0.000000, 0.000000, 0.000000), , , , 'LC02_Lacerda_talk', , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 5, , , , , 'LC02_Lacerda_talk03', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Log("P_MemorableM******************(Comment)**Send Pattern Event > *ContactObjCompleted* To > P_Obj");
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_000_03Lac', 1, , , 0, false);
    Log("P_MemorableM******************(Comment)**Send Pattern Event > *ContactObjCompleted* To > P_Obj");
    SendPatternEvent('Obj', 'ContactObjCompleted');
    Log("P_MemorableM******************(Commen)**DisSoldierOneSecondRespondToLacerda");
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_000_04Dam', 2, , , 0, false);
    Log("P_MemorableM********************************(Label)***LacerdaThirdSpeech");
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'LC02_Lacerda_talk02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'LC02_Lacerda_talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_000_05Lac', 1, , , 0, false);
    Log("P_MemorableM*****************(Comment)**DisEliteThirdSpeech");
    Goal_Set(2, GOAL_Anim, 'EndAnim', 4, , 'Lacerda', , , 'TalkSiRtBg0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , true);
    ResetGoals(2, 'WaitTalk');
    Goal_Set(2, GOAL_Anim, 'LastSit', 1, , 'DispaceEliteForce2', , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , true);
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_000_06Dam', 2, , , 0, false);
    WaitForGoal(GOAL_Anim, 2, , 'EndAnim');
    Goal_Set(1, GOAL_Anim, 'NeedaDrink', 5, , , , , 'LC02_Lacerda_talk04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(1, 'LacWaitTalk');
    Talk(Sound'SCX_Voice_02CargoShip.Play_CNV_02_000_07Lac', 1, , , 0, false);
    WaitForGoal(GOAL_Anim, 1, , 'NeedaDrink');
    Goal_Set(1, GOAL_MoveTo, 'EnterKitcha', 9, Vect(-11451.000000, 3437.000000, -2424.000000), 'Lacerda2', 'Lacerda1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Log("P_MemorableM************************************(Comment)*LacerdaEntersTheKitchen");
    WaitForGoal(GOAL_MoveTo, 1, , 'EnterKitcha');
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, , , , , true, false);
    Log("P_MemorableM********************************(Label)***LacerdaFifthSpeech");
    Goal_Set(1, GOAL_Anim, 'LetMeSee', 8, , 'Lacerda2', , , 'WhatStNmNt1', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_010_01Lac', 1, , , 0, false);
    WaitForGoal(GOAL_Anim, 1, , 'LetMeSee');
    Goal_Set(1, GOAL_MoveTo, 'LookforAlcool', 7, Vect(-11485.271484, 3735.626953, -2409.000000), , 'Lacerda2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'LookforAlcool');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, 'WaitaGenou1', 1, , , , , 'LC02_Lacerda_search01', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitaGenou', 9, , 'FreezerDoorMover', , , 'LC02_Lacerda_search', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(1);
    SendUnrealEvent('FreezerDoorMover', 'ToggleUse');
    ChangeVariableValue(FreezerOpen, 1, PEDVMT_SetTo);
    Sleep(2);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'LC02_Lacerda_search02', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Log("P_MemorableM********************************(Label)***LacerdaSixthSpeech");
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_010_02Lac', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'LC02_Lacerda_search02', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Log("P_MemorableM********************************(Label)***LacerdaSeventhSpeech");
    Sleep(3);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_010_03Lac', 1, , , 0, false);
    EndConversation(false);
    Log("P_MemorableM******************(Label)**DisEliteFourthSpeech");
    ResetGoals(1, 'WaitaGenou1');
    Goal_Set(1, GOAL_Anim, 'WaitaGenou2', 1, , , , , 'InvCrNmTh0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'InvCrNmCS0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    SendPatternEvent('BodyGuards', 'AlmostEndTheMemorableM');
    End();
LacerdaEighthSpeech:
    Log("P_MemorableM********************************(Label)***LacerdaEighthSpeech");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, , , , , true, false);
    ResetGoals(1, 'WaitaGenou2');
    Goal_Set(1, GOAL_Anim, 'WaitDebout', 1, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'InvStNmCr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'StandLAcerda', 6, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'StandLAcerda');
    Goal_Set(1, GOAL_Anim, 'LastPart', 5, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_010_05Lac', 1, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 1, , 'LastPart');
    Goal_Set(1, GOAL_Anim, 'AnimBetween', 9, , , , , 'WhatStNmNt1', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimBetween');
    SendPatternEvent('BodyGuards', 'EndTheMemorableM');
    End();
LacerdaTenthSpeech:
    Log("P_MemorableM***************************************(Label)*LacerdaTenthSpeech");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, , , , , true, false);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'LookStNmLt0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_010_07Lac', 1, , , 0, false);
    Log("P_MemorableM***************************************(Comment)*LacerdaTenthSpeech");
    ResetGoals(1, 'WaitDebout');
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmTh0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'LastLacerda', 6, , , , , 'InvStNmCr0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_010_08Lac', 1, , , 0, false);
    EndConversation(true);
    WaitForGoal(GOAL_Anim, 1, , 'LastLacerda');
    Jump('LacerdaLoopAnimBottel');
    End();
PostSearchLacerda:
    Log("P_MemorableM******************(Label)**PostSearchLacerda");
    Goal_Set(1, GOAL_MoveTo, 'MoveToSearchBottel', 9, Vect(-11478.358398, 3741.136719, -2409.000000), , 'Lacerda2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, 'PostSearchLacerda', 'MoveToSearchBottel');
    ResetGoals(1, '');
    CheckVariables(FreezerOpen, PEDOT_Equal, 1, 'PostSearchLacerdaFreezerOpen');
    Goal_Set(1, GOAL_Anim, 'WaitaGenou1', 1, , , , , 'LC02_Lacerda_search01', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitaGenou', 9, , 'FreezerDoorMover', , , 'LC02_Lacerda_search', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(1);
    SendUnrealEvent('FreezerDoorMover', 'ToggleUse');
    ChangeVariableValue(FreezerOpen, 1, PEDVMT_SetTo);
    Sleep(2);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'LC02_Lacerda_search02', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'OpenFreezerAnim');
    Jump('LacerdaLoopAnimBottel');
    End();
PostSearchLacerdaFreezerOpen:
    Log("P_MemorableM******************(Label)**PostSearchLacerdaFreezerOpen");
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'LookStNmLt0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmTh0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'FreezerAlreadyOpen', 6, , , , , 'InvStNmCr0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'FreezerAlreadyOpen');
    Jump('LacerdaLoopAnimBottel');
    End();
LacerdaLoopAnimBottel:
    Log("P_MemorableM******************(Label)**LacerdaLoopAnimBottel");
    Sleep(2);
    Goal_Set(1, GOAL_Anim, '666', 2, , 'EbottleWineb', , , , false, , , , , false, true, , false, , , , None, 0, , 1.0, , , true);
    Sleep(5 + FRand() * (10 - 5));
    Goal_Set(1, GOAL_Anim, '666', 9, , 'EbottleWineb', , , 'LC02_Lacerda_search02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Sleep(2 + FRand() * (6 - 2));
    Goal_Set(1, GOAL_Anim, 'HandTotheMouth', 8, , , , , 'InvCrNmTh0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(5 + FRand() * (15 - 5));
    ResetGoals(1, 'HandTotheMouth');
    Jump('LacerdaLoopAnimBottel');
    End();
DamFirstIntervInLacerdasInterogation:
    Log("P_MemorableM******************(Label)**FirstInterventionInLacerdasInterogation");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 2, , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_05Dam', 2, , , 0, false);
    EndConversation(false);
    Log("P_DisplaceEliteOne******************(Comment)**Send Pattern Event > IntreogSecondPart To > P_IntrerogLacerdaUnde");
    SendPatternEvent('IntrerogLacerdaUnde', 'IntreogSecondPart');
    Sleep(15);
    ResetGoals(2, 'LastSit');
    Goal_Set(2, GOAL_MoveTo, 'DamCome', 8, Vect(-11451.000000, 3437.000000, -2424.000000), , 'Lacerda1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
DontGo:
    End();
DamSecondIntervInLacerdasInterogation:
    Log("P_MemorableM******************(Label)**DamSecondIntervInLacerdasInterogation");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 2, , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_08Dam', 2, , , 0, false);
    EndConversation(false);
    Sleep(15);
    ResetGoals(2, 'LastSit');
    Goal_Set(2, GOAL_MoveTo, 'DamCome', 8, Vect(-11451.000000, 3437.000000, -2424.000000), , 'Lacerda1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    End();
DamThirdIntervInLacerdasInterogation:
    Log("P_MemorableM******************(Label)**DamThirdIntervInLacerdasInterogation");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 2, , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_18Dam', 2, , , 0, false);
    EndConversation(true);
    Sleep(15);
    ResetGoals(2, 'LastSit');
    Goal_Set(2, GOAL_MoveTo, 'DamCome', 8, Vect(-11451.000000, 3437.000000, -2424.000000), , 'Lacerda1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    End();
DamDontCome:
    Log("P_MemorableM*****************************(Label)**DamDontCome");
    ResetGoals(2, 'DamCome');
    End();
DoNothing:
    Log("P_MemorableM******************************(Label)**DoNothing");
    End();
PEDEnd:
    End();
}

