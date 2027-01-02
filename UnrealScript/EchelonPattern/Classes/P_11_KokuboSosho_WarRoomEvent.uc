//=============================================================================
// P_11_KokuboSosho_WarRoomEvent
//=============================================================================
class P_11_KokuboSosho_WarRoomEvent extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Mus_Common.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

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
        if (P.name == 'EJapaneseSDFColonel1')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFBureaucrat1')
            Members[2] = P.controller;
        if (P.name == 'EJapaneseSDFTechnician3')
            Members[3] = P.controller;
        if (P.name == 'EJapaneseSDFBureaucrat0')
            Members[4] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObjectLight1')
            SoundActors[0] = A;
        if (A.name == 'SM_Chair_Bossy01_KKS_6')
            SoundActors[1] = A;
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
    Log("This pattern handles all parameters of the war room meeting event.");
LoopBeforeWarRoomEvent:
    Log("Loops before Sam reaches the end of the vent.");
	SoundActors[1].PlaySound(Sound'SCX_Mus_Common.Play_theme_Mus_Gen_SpyRoom_2', SLOT_Ambient);
    SendUnrealEvent('LockInVentMover', 'Toggle');
    Sleep(3 + FRand() * (4 - 3));
    JumpRandom('LoopBeforeA', 0.34, 'LoopBeforeB', 0.67, 'LoopBeforeC', 1.00, , , ,);
    End();
LoopBeforeA:
    Log("Loop A before laser mic.");
    Goal_Set(2, GOAL_Anim, '9', 1, , 'Zen', , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_01Tom', 2, , , 100, false);
    EndConversation(false);
    SendPatternEvent('SamGen', 'SamGenericsSeeNPC');
    Jump('MilestoneWarRoomEvent');
    End();
LoopBeforeB:
    Log("Loop B before laser mic.");
    Goal_Set(4, GOAL_Anim, '8', 1, , 'Tomo', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_02Yuk', 4, , , 100, false);
    EndConversation(false);
    SendPatternEvent('SamGen', 'SamGenericsSeeNPC');
    Jump('MilestoneWarRoomEvent');
    End();
LoopBeforeC:
    Log("Loop C before laser mic.");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_03Rin', 3, , , 100, false);
    EndConversation(false);
    SendPatternEvent('SamGen', 'SamGenericsSeeNPC');
    Jump('MilestoneWarRoomEvent');
    End();
MilestoneWarRoomEvent:
    Log("Start of the war room meeting event.");
    Sleep(3);
    SendUnrealEvent('TheNoOtomoSwitch', 'Toggle');
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_04Rin', 3, , , 0, false);
    SendUnrealEvent('WarWoomNoOtomo', 'Toggle');
    SendUnrealEvent('WarWoomYeaOtomo', 'Toggle');
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Wait, '50', 1, Vect(11501.792969, -8158.294922, -2766.986328), 'TheYesOtomoPanel', 'TomoPointA', , 'Lc11_TalkPose_03', , 10, MOVE_NotSpecified, , MOVE_NotSpecified, 0.75);
    ResetGoals(4, '');
    Goal_Default(4, GOAL_Wait, '1111', 1, Vect(11503.314453, -8010.454102, -2766.000000), 'TheYesOtomoPanel', 'WarPointAtScreenaa', , 'Lc11_TalkPose_02', , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.75);
    Goal_Set(4, GOAL_Anim, '1', 1, , 'TheYesOtomoPanel', , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.75, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_05Yuk', 4, , , 0, false);
    SendUnrealEvent('TheYesOtomoSwitch', 'Toggle');
	LatentPlaySound(0, Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_16Oto', SLOT_Voice);
    SendUnrealEvent('TheYesOtomoSwitch', 'Toggle');
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Wait, '50000', 1, Vect(11501.792969, -8158.294922, -2766.986328), 'TheYesOtomoPanel', 'TomoPointA', , 'Lc11_TalkPose_04', , 10, MOVE_NotSpecified, , MOVE_NotSpecified, 0.75);
    Goal_Set(2, GOAL_Anim, '33333', 1, , 'TheYesOtomoPanel', , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.75, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_17Yuk', 2, , , 0, false);
    SendUnrealEvent('TheYesOtomoSwitch', 'Toggle');
	LatentPlaySound(0, Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_18Oto', SLOT_Voice);
    SendUnrealEvent('TheYesOtomoSwitch', 'Toggle');
    ResetGoals(4, '');
    Goal_Default(4, GOAL_Wait, '50000', 1, Vect(11503.314453, -8010.454102, -2766.000000), 'TheYesOtomoPanel', 'WarPointAtScreenaa', , 'Lc11_TalkPose_01', , 10, MOVE_NotSpecified, , MOVE_NotSpecified, 0.75);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_19Tom', 2, , , 0, false);
    SendUnrealEvent('TheYesOtomoSwitch', 'Toggle');
	LatentPlaySound(0, Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_20Oto', SLOT_Voice);
    SendUnrealEvent('TheYesOtomoSwitch', 'Toggle');
    SendUnrealEvent('WarWoomNoOtomo', 'Toggle');
    SendUnrealEvent('WarWoomYeaOtomo', 'Toggle');
    Goal_Set(3, GOAL_Anim, '444', 1, , , , , 'TalkSiNmRt0_Ordi', false, , , , , false, true, , false, , , , None, 1, , 0.75, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_21Rin', 3, , , 0, false);
    Goal_Set(4, GOAL_Anim, '5', 1, , 'WarWoomYeaOtomo', , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.75, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_22Yuk', 4, , , 0, false);
    EndConversation(false);
    SendPatternEvent('Obj', 'WarRoomMikObjectives');
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '1', 1, Vect(11319.658203, -8448.956055, -2766.000000), 'ELaptopGSDF', 'WarRoomeGenPointZ', , 'Lc11_TalkPose_04', , 1000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.75);
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Wait, '60', 1, Vect(11396.622070, -8450.890625, -2766.986328), 'ELaptopGSDF', 'TomoPointB', , 'Lc11_TalkPose_01', , 10, MOVE_NotSpecified, , MOVE_NotSpecified, 0.75);
    Sleep(3);
    ResetGoals(4, '');
    Goal_Default(4, GOAL_Patrol, '666777', 1, , , , 'WarRoomTension');
    SendUnrealEvent('TheNoOtomoSwitch', 'Toggle');
    End();
LoopsAfterPartAWarRoomEvent:
    Log("Loops before Sam hacks the laptop.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).GSDFaccessed, PEDOT_Equal, 1, 'TheEnd');
    Sleep(2 + FRand() * (3 - 2));
    JumpRandom('LoopAfterA', 0.33, 'LoopAfterB', 0.66, 'LoopAfterC', 1.00, , , ,);
    End();
LoopAfterA:
    Log("Loop A after laser mic.");
    Goal_Set(2, GOAL_Anim, '11', 1, , 'Zen', , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_23Tom', 2, , , 0, false);
    EndConversation(false);
    Jump('LoopsAfterPartAWarRoomEvent');
    End();
LoopAfterB:
    Log("Loop B after laser mic.");
    Goal_Set(4, GOAL_Anim, '12', 1, , 'Tomo', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_24Yuk', 4, , , 0, false);
    EndConversation(false);
    Jump('LoopsAfterPartAWarRoomEvent');
    End();
LoopAfterC:
    Log("Loop C after laser mic.");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_25Rin', 3, , , 0, false);
    EndConversation(false);
    Jump('LoopsAfterPartAWarRoomEvent');
    End();
MilestoneBWarRoomEvent:
    Log("After having hacked the laptop, Otomo coming onscreen one last time.");
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Wait, '1111', 2, Vect(11482.584961, -8225.860352, -2766.986328), 'TheYesOtomoPanel', 'YukioPointA', , 'Lc11_TalkPose_05', , 50, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.75, , 0.000000);
    ResetGoals(4, '');
    Goal_Set(4, GOAL_Wait, '2222', 2, Vect(11501.792969, -8158.294922, -2766.986328), 'TheYesOtomoPanel', 'TomoPointA', , 'Lc11_TalkPose_01', , 50, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.75, , 0.000000);
    SendUnrealEvent('TheNoOtomoSwitch', 'Toggle');
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_26Rin', 3, , , 0, false);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '999', 1, Vect(12104.920898, -8479.026367, -2772.000000), , 'GeneralFlee', , , , 10000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.75);
    SendUnrealEvent('WarWoomNoOtomo', 'Toggle');
    SendUnrealEvent('WarWoomYeaOtomo', 'Toggle');
    Goal_Set(4, GOAL_Anim, '6', 9, , 'TheYesOtomoPanel', , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.75, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_27Yuk', 4, , , 0, false);
    SendUnrealEvent('TheYesOtomoSwitch', 'Toggle');
	LatentPlaySound(0, Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_28Oto', SLOT_Voice);
    SendUnrealEvent('TheYesOtomoSwitch', 'Toggle');
    EndConversation(false);
    SendUnrealEvent('WarWoomNoOtomo', 'Toggle');
    SendUnrealEvent('WarWoomYeaOtomo', 'Toggle');
    Jump('LoopsAfterPartBWarRoomEvent');
    End();
LoopsAfterPartBWarRoomEvent:
    Log("Loops after Sam hacks the laptop.");
    JumpRandom('LoopFinalA', 0.50, 'LoopFinalB', 1.00, , , , , ,);
    End();
LoopFinalA:
    Log("Loop A final");
    ResetGoals(4, '');
    Goal_Default(4, GOAL_Wait, '777', 3, Vect(12099.674805, -7895.439453, -2773.000000), , , , , , 10000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(1);
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Wait, '888', 3, Vect(12105.581055, -8478.800781, -2773.000000), , 'AfterMeetingHideHereA', , , , 10000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('TheNoOtomoSwitch', 'Toggle');
    SendUnrealEvent('LockInVentMover', 'Toggle');
	SoundActors[1].PlaySound(Sound'SCX_Mus_Common.Stop_theme_Mus_Gen_SpyRoom_2', SLOT_Ambient);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_29Tom', 4, , , 0, false);
    EndConversation(false);
    SendPatternEvent('Obj', 'LaptopSeenObjectives');
    End();
LoopFinalB:
    Log("Loop B final");
    ResetGoals(4, '');
    Goal_Default(4, GOAL_Wait, '777', 3, Vect(12099.674805, -7895.439453, -2773.000000), , , , , , 10000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(1);
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Wait, '888', 3, Vect(12105.581055, -8478.800781, -2773.000000), , 'AfterMeetingHideHereA', , , , 10000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('TheNoOtomoSwitch', 'Toggle');
    SendUnrealEvent('LockInVentMover', 'Toggle');
	SoundActors[1].PlaySound(Sound'SCX_Mus_Common.Stop_theme_Mus_Gen_SpyRoom_2', SLOT_Ambient);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_020_30Yuk', 2, , , 0, false);
    EndConversation(false);
    SendPatternEvent('Obj', 'LaptopSeenObjectives');
    End();
TheEnd:
    Log("End of war room pattern");
    End();
HiddenTimerUse:
    Log("Miisile hidden timer for Lambert comm");
    Sleep(120);
    SendPatternEvent('Comm', 'OneMinuteLeftComm');
    Sleep(30);
    SendPatternEvent('Comm', 'ThirtySecLeftComm');
    End();
PEDEnd:
    End();
}

