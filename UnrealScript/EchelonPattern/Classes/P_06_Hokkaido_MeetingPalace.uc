//=============================================================================
// P_06_Hokkaido_MeetingPalace
//=============================================================================
class P_06_Hokkaido_MeetingPalace extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_NpcFoley.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadyStarted;
var int coins_sound;
var int Disturbed;
var int popup;
var int SequenceADone;
var int SequenceBDone;
var int SequenceCDone;
var int SequenceDDone;
var int SoldierSpreading;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_STRESSLEVEL_CHANGED:
            EventJump('Disturbed');
            break;
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "AlreadyStarted =" @ AlreadyStarted $ "LINE_BREAK";
    strOutput = strOutput @ "coins_sound =" @ coins_sound $ "LINE_BREAK";
    strOutput = strOutput @ "Disturbed =" @ Disturbed $ "LINE_BREAK";
    strOutput = strOutput @ "popup =" @ popup $ "LINE_BREAK";
    strOutput = strOutput @ "SequenceADone =" @ SequenceADone $ "LINE_BREAK";
    strOutput = strOutput @ "SequenceBDone =" @ SequenceBDone $ "LINE_BREAK";
    strOutput = strOutput @ "SequenceCDone =" @ SequenceCDone $ "LINE_BREAK";
    strOutput = strOutput @ "SequenceDDone =" @ SequenceDDone $ "LINE_BREAK";
    strOutput = strOutput @ "SoldierSpreading =" @ SoldierSpreading $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EMilanNedich0')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier12')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceSoldier14')
            Members[3] = P.controller;
        if (P.name == 'EDisplaceSoldier13')
            Members[4] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EAIGenericNPC22')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadyStarted = 0;
    coins_sound = 0;
    Disturbed = 0;
    popup = 0;
    SequenceADone = 0;
    SequenceBDone = 0;
    SequenceCDone = 0;
    SequenceDDone = 0;
    SoldierSpreading = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern is handling the meeting with Shetland's bodyguard in the palace");
TelephoneTalk:
    Log("Starts a dummy telephone talk by Milan");
    CheckVariables(V06_Hokkaido(Level.VarObject).MemorableMomentFinished, PEDOT_Equal, 1, 'SoldierSpreading');
    CheckVariables(popup, PEDOT_Equal, 1, 'Sleep_Rand');
    SendUnrealEvent('ESpeechDispatcher_garden', 'DeActivate');
    SendUnrealEvent('ESpeechDispatcher_Trucks', 'DeActivate');
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_MeetingPalace", "POPUPMESSAGE_0043", false, false);
    ChangeVariableValue(popup, 1, PEDVMT_SetTo);
    Teleport(1, 'MilanMeetingTalk', false, false,);
Sleep_Rand:
    Sleep(4 + FRand() * (6 - 4));
    JumpRandom('RandomA', 0.20, 'RandomB', 0.40, 'RandomC', 0.60, 'RandomD', 0.80, 'RandomE', 1.00);
    End();
RandomA:
    Log("RandomA");
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_01Ned', 1, , , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    JumpRandom('TelephoneTalk', 0.50, 'RandomF', 1.00, , , , , ,);
    End();
RandomB:
    Log("RandomB");
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_02Ned', 1, , , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    Jump('TelephoneTalk');
    End();
RandomC:
    Log("RandomC");
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_03Ned', 1, , , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    Jump('TelephoneTalk');
    End();
RandomD:
    Log("RandomD");
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_04Ned', 1, , , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    Jump('TelephoneTalk');
    End();
RandomE:
    Log("RandomE");
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_05Ned', 1, , , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    Jump('TelephoneTalk');
    End();
RandomF:
    Log("RandomF");
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Sleep(1);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_06Ned', 1, , , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanInterrupt, PEDOT_Equal, 1, 'SequenceA');
    Jump('TelephoneTalk');
    End();
SequenceA:
    Log("The meeting starts");
    CheckAlertLevel(3, 'End');
    CheckVariables(Disturbed, PEDOT_Equal, 1, 'End');
    CheckNPCState(1, 'End', NPCState_InAttack);
    CheckNPCState(1, 'End', NPCState_InSearch);
    CheckNPCState(2, 'End', NPCState_InAttack);
    CheckNPCState(2, 'End', NPCState_InSearch);
    CheckNPCState(3, 'End', NPCState_InAttack);
    CheckNPCState(3, 'End', NPCState_InSearch);
    CheckNPCState(4, 'End', NPCState_InAttack);
    CheckNPCState(4, 'End', NPCState_InSearch);
    SendPatternEvent('Mumblings', 'StopMumbling');
    Log("Temporary Waits to keep the characters where they are.");
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    ResetGoals(4, '');
    Goal_Default(1, GOAL_Wait, 'DefaultWait', 1, Vect(-437.866333, -4440.798828, 974.000000), , 'MilanMeetingTalk', , 'CNV_06_000_000SEB', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(3, GOAL_Wait, 'DefaultWait', 1, Vect(-862.999146, -4327.757813, 948.000000), , 'LutherMeeting', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(4, GOAL_Wait, 'SitWait', 1, Vect(-518.000000, -4254.000000, 955.000000), , 'GregChair', , 'TalkSiLtFd0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(4, GOAL_Wait, 'SitWaitGreg', 1, Vect(-518.000000, -4254.000000, 955.000000), , 'GregChair', , 'TalkSiLtFd0', , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(2, GOAL_MoveTo, 'seatjordan', 1, Vect(0.000000, 0.000000, 0.000000), , 'JordanChair', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , 'seatjordan');
    Goal_Default(2, GOAL_Wait, 'DefaultWait', 1, Vect(-563.000000, -4530.000000, 954.000000), , 'JordanChair', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Wait, 'MilanWait', 1, Vect(-437.866333, -4440.798828, 974.000000), , 'MilanMeetingTalk', , 'CNV_06_000_000SEB', , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MilanWait');
    WaitForGoal(GOAL_Wait, 4, , 'SitWaitGreg');
    Goal_Default(1, GOAL_Wait, 'DefaultWait', 1, Vect(-437.866333, -4440.798828, 974.000000), , 'MilanMeetingTalk', , 'GEN_06_100_02', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, 4, , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'HangUp', 5, , , , , 'GEN_06_100_02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'HangUpEnd', 4, , , , , 'CNV_06_000_01SEB', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Buffer', 1, , , , , 'CNV_06_000_000SEB', true, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'LookLeft', 3, , , , , 'TalkSiLtBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'SitWait', 2, , , , , 'TalkSiLtPs0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'HangUp');
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_01Ned', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_02Lut', 3, , , 0, false);
    Log("");
    EndConversation(false);
    SendPatternEvent('Mumblings', 'NedichSpeechHack');
    Goal_Set(2, GOAL_Anim, 'LeftToNeutral', 5, , , , , 'TalkSiLtEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'LeftToNeutral');
    Goal_Set(2, GOAL_Anim, 'BufferNeutral', 4, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    EndConversation(false);
    Log("Sequence A Done - reset NPCs to a neutral stance");
    Jump('WhereToDrop');
    End();
SequenceB:
    Log("Sequence B Starts");
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    ResetGoals(4, '');
    Goal_Default(1, GOAL_Wait, 'DefaultWait', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'CNV_06_000_000SEB', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(3, GOAL_Wait, 'DefaultWait', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(4, GOAL_Wait, 'SitWait', 1, Vect(-518.000000, -4254.000000, 955.000000), , 'GregChair', , 'TalkSiLtFd0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, 'SitForward', 1, Vect(-563.000000, -4530.000000, 954.000000), , 'JordanChair', , 'TalkSiRtPs0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, 4, , true, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'RightToNeutral', 5, , , , , 'TalkSiRtEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'NeutralBuffer', 4, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'SitTurnRight', 4, , , , , 'TalkSiRtBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'ByWho', 3, , , , , 'TalkSiRtSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'SitWait', 2, , , , , 'TalkSiRtPs0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_04Zre', 4, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'WhoCares', 7, , , , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'NeutralBuffer', 6, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_05Jor', 2, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'NeutralToLeft', 5, , , , , 'TalkSiLtBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'LeftBuffer', 4, , , , , 'TalkSiLtPs0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'NotSure', 6, , , , , 'CNV_06_000_03SEB', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_06Ned', 1, , , 0, false);
    Log("");
    Goal_Set(4, GOAL_Anim, 'TurnToFront', 4, , , , , 'TalkSiRtEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'WhatIf', 3, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_07Zre', 4, , , 0, false);
    Log("");
    EndConversation(false);
    Log("Sequence B Done");
    Jump('SequenceC');
    End();
SequenceC:
    Log("Start last part of the conversation");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, 4, , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Nevermind', 6, , , , , 'CNV_06_000_12SEB', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_08Ned', 1, , , 0, false);
    Log("");
    EndConversation(false);
    Log("Sequence C Done");
    Jump('SoldierSpreading');
    End();
    Log("Initiates the drop coin sequence");
WhereToDrop:
    Log("Determines where the NPC should drop the coins");
    CheckVariables(V06_Hokkaido(Level.VarObject).DropSpotA, PEDOT_Equal, 1, 'DropA');
    CheckVariables(V06_Hokkaido(Level.VarObject).DropSpotB, PEDOT_Equal, 1, 'DropB');
    CheckVariables(V06_Hokkaido(Level.VarObject).DropSpotC, PEDOT_Equal, 1, 'DropC');
    CheckVariables(V06_Hokkaido(Level.VarObject).DropSpotD, PEDOT_Equal, 1, 'DropD');
    End();
DroppingCoins:
    Log("Luther moves near Sam to drop some coins");
DropA:
    Goal_Set(3, GOAL_MoveTo, 'DropCoinSpot', 8, Vect(2216.242676, 1167.000000, 964.000000), , 'LutherMeeting', , , , , MOVE_NotSpecified, , , , , , , , , 1.000000, , , , , false);
    Log("Drop A");
    Jump('DropNow');
DropB:
    Goal_Set(3, GOAL_MoveTo, 'DropCoinSpot', 8, Vect(-737.258423, -4163.056152, 950.000000), , 'DropCoinB', , , , , MOVE_NotSpecified, , , , , , , , , 1.000000, , , , , false);
    Log("Drop B");
    Jump('DropNow');
DropC:
    Goal_Set(3, GOAL_MoveTo, 'DropCoinSpot', 8, Vect(-652.606934, -4169.858887, 950.000000), , 'DropCoinC', , , , , MOVE_NotSpecified, , , , , , , , , 1.000000, , , , , false);
    Log("Drop C");
    Jump('DropNow');
DropD:
    Goal_Set(3, GOAL_MoveTo, 'DropCoinSpot', 8, Vect(-569.200134, -4170.118164, 951.000000), , 'DropCoinD', , , , , MOVE_NotSpecified, , , , , , , , , 1.000000, , , , , false);
    Log("Drop D");
    Jump('DropNow');
DropE:
    Goal_Set(3, GOAL_MoveTo, 'DropCoinSpot', 8, Vect(-488.656036, -4171.735840, 950.000000), , , , , , , MOVE_NotSpecified, , , , , , , , , 1.000000, , , , , false);
    Log("Drop E");
    Jump('DropNow');
    End();
DropNow:
    Log("Drops the coin at the spot specified by the flags");
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).InterruptNOW, 0, PEDVMT_SetTo);
    WaitForGoal(GOAL_MoveTo, 3, , 'DropCoinSpot');
    SendUnrealEvent('EnteredVent');
    SendUnrealEvent('DropSpotB');
    SendUnrealEvent('DropSpotC');
    SendUnrealEvent('DropSpotD');
    WaitForGoal(GOAL_MoveTo, 3, , 'DropCoinSpot');
    SendUnrealEvent('Coins');
    Sleep(0.5);
    CheckVariables(coins_sound, PEDOT_Equal, 1, 'conv');
    ChangeVariableValue(coins_sound, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Play_random_Fol_CoinConH', SLOT_SFX);
conv:
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, 3, 4, , true, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'BackToCenter', 6, , , , , 'TalkSiRtBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Buffer', 5, , , , , 'TalkSiRtPs0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'GetCoins', 7, , , , , 'CNV_06_000_07LUT', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'UnGetCoins', 6, , , , , 'CNV_06_000_07LUT', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'UnGetCoins', 5, , , , , 'CNV_06_000_0aLUT', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Wait, 'SitWait', 2, Vect(-518.000000, -4254.000000, 955.000000), , 'GregChair', , 'TalkSiLtFd0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(4, GOAL_Anim, 'SitWait', 2, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_81Lut', 3, , , 0, false);
    Log("");
    Goal_Set(4, GOAL_Anim, 'GoodOne', 4, , , , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_82Zre', 4, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'OnlyYen', 7, , , , , 'TalkSiRtSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TalkRightBuffer', 6, , , , , 'TalkSiRtPs0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_83Jor', 2, , , 0, false);
    Log("");
    Goal_Set(4, GOAL_Anim, 'NotWorth', 4, , , , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_84Zre', 4, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_85Lut', 3, , , 0, false);
    Log("");
    EndConversation(false);
    Jump('SequenceB');
    End();
SoldierSpreading:
    Log("When the soldiers leave the meeting");
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).CanInterrupt, 0, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Anim, 'NeutralBuffer', 5, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    ResetGoals(1, '');
    ResetGoals(3, '');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(2259.957031, -115.449081, 968.000000), , 'NedichAfterMeeting', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , 'MilanTarget', , , 'GEN_06_100_02', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-492.000000, -4754.000000, 952.000000), 'MilanTarget', 'NedichAfterMeeting', , 'GEN_06_100_01', , , MOVE_StandWalk, , MOVE_StandWalk, 0.2);
    Sleep(1);
    Goal_Set(3, GOAL_Anim, '666', 8, , , , , 'CNV_06_000_0aLUT', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_MoveTo, '666', 7, Vect(-286.505249, -4395.608398, 972.000000), , 'LutherPatrolStart', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.600000, , , , , false);
    Goal_Default(3, GOAL_Patrol, '666', 1, , , , 'Palace_PatrolA');
    Sleep(3);
    ResetGoals(2, '');
    Goal_Set(2, GOAL_MoveTo, '666', 8, Vect(-829.212524, -3071.177979, 912.000000), , 'LutherAfterMeeting', , , , , MOVE_NotSpecified, , , , , , , , , 0.620000, , , , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-829.212524, -3071.177979, 912.000000), , 'LutherAfterMeeting', , 'MappStNrNt0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(3);
    ResetGoals(4, '');
    Goal_Default(4, GOAL_Wait, '666', 9, Vect(-1138.367310, -3811.360352, 942.000000), 'PaperWallGrabFocus', 'PaperWallGrabB', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    ChangeVariableValue(SoldierSpreading, 1, PEDVMT_SetTo);
    CheckVariables(V06_Hokkaido(Level.VarObject).MemorableMomentFinished, PEDOT_Equal, 1, 'End');
    Jump('TelephoneTalk');
End:
    EndConversation(false);
    End();
Disturbed:
    Log("*************** npcs in the meeting room have been disturbed **************");
    ChangeVariableValue(disturbed, 1, PEDVMT_SetTo);
End2:
    End();
PEDEnd:
    End();
}

