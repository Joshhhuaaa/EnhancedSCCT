//=============================================================================
// P_01_Lighthouse_CnvCaveGuards
//=============================================================================
class P_01_Lighthouse_CnvCaveGuards extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_SpanishInexperienced.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicInexperience.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int CaveExplorersActivated;
var int ConversationSequenceCount;
var int QuintonBusy;
var int Singer;
var int StefanoBusy;
var int Talker;
var int Whistler;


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

    strOutput = strOutput @ "CaveExplorersActivated =" @ CaveExplorersActivated $ "LINE_BREAK";
    strOutput = strOutput @ "ConversationSequenceCount =" @ ConversationSequenceCount $ "LINE_BREAK";
    strOutput = strOutput @ "QuintonBusy =" @ QuintonBusy $ "LINE_BREAK";
    strOutput = strOutput @ "Singer =" @ Singer $ "LINE_BREAK";
    strOutput = strOutput @ "StefanoBusy =" @ StefanoBusy $ "LINE_BREAK";
    strOutput = strOutput @ "Talker =" @ Talker $ "LINE_BREAK";
    strOutput = strOutput @ "Whistler =" @ Whistler $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceSoldier1')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier0')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    CaveExplorersActivated = 0;
    ConversationSequenceCount = 0;
    QuintonBusy = 0;
    Singer = 0;
    StefanoBusy = 0;
    Talker = 0;
    Whistler = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles the conversation between the guards exploring the caves.");
Explorers:
    CheckVariables(CaveExplorersActivated, PEDOT_Equal, 1, 'CheckNPCsAvailable');
    Log("The guards exploring the cave system have been triggered.  They will start walking towards the large cavern now - their talking should be audible.");
    SendPatternEvent('SamProgress', 'SamEnterCavern');
    Log("<cave guards> Sam in Cavern");
    ChangeVariableValue(CaveExplorersActivated, 1, PEDVMT_SetTo);
    Jump('CavernExplorers');
SkipExplorers:
    End();
CavernExplorers:
    Log("Start the conversation between the cavern explorers.");
    Goal_Set(1, GOAL_Wait, 'Wait1', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , 7, MOVE_StandWalkSearch, , MOVE_StandWalkSearch, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'Wait2', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , 8, MOVE_StandWalkSearch, , MOVE_StandWalkSearch, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'WalkOut', 1, Vect(5051.023438, -2166.902588, 320.100006), , 'CavernWow2', , , , , MOVE_StandWalkSearch, , MOVE_StandWalkSearch, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'WalkOut2', 1, Vect(4732.469238, -2218.122070, 303.100006), , 'CavernWow1', , , , , MOVE_StandWalkSearch, , MOVE_StandWalkSearch, , , , , , , , , , , 0.2, , 0.0);
    Sleep(4.5 + FRand() * (6 - 4.5));
    Log("slept");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_01Qui', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_02Ste', 2, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_03Qui', 1, , , 0, false);
    EndConversation(false);
    Log("Guards enter the chamber with the bridge.");
    Sleep(0.5 + FRand() * (1.5 - 0.5));
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_04Ste', 2, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_05Qui', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_06Ste', 2, , , 0, false);
    Goal_Set(1, GOAL_Wait, 'hangforasec', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , 3, MOVE_StandWalkSearch, , MOVE_StandWalkSearch, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'CrossBridge', 1, Vect(3858.383545, -1434.223511, 66.000000), , 'PathEnd', , , , , MOVE_StandWalkSearch, , MOVE_StandWalkSearch, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_07Qui', 1, , , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_CnvCaveGuards", "Note_0031L");
CaveGuardsRestart1:
    ChangeVariableValue(ConversationSequenceCount, 1, PEDVMT_IncreaseBy);
    Log("Member 1 (Quinton) starts across the bridge.");
    Goal_Set(2, GOAL_Wait, 'Rest', 1, Vect(0.000000, 0.000000, 0.000000), , 'RestPoint1', , , , 1, MOVE_StandWalkSearch, , MOVE_StandWalkSearch, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 2, , 'Rest');
    Goal_Set(2, GOAL_Wait, 'xx', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'ExploreToTunnel', 1, Vect(4488.864746, -1358.870361, 262.000000), , 'CavernAdmire', , , , , MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    Sleep(2);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_08Ste', 2, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_09Qui', 1, , , 0, false);
    EndConversation(false);
    Sleep(7 + FRand() * (10 - 7));
    Log("Member 2 (Stefano) follows");
CaveGuardsRestart2:
    ChangeVariableValue(ConversationSequenceCount, 1, PEDVMT_IncreaseBy);
    Goal_Set(2, GOAL_MoveTo, 'rest2', 1, Vect(4242.176758, -2164.278564, 338.000000), , 'RestPoint2', , , , , MOVE_StandWalk, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , 'rest2');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, 'ExploreToTunnel', 1, Vect(4011.201660, -1449.108154, 110.000000), , 'PathEnd', , , , , MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'Chat', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    Sleep(5);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_10Ste', 2, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_11Qui', 1, , , 0, false);
    Log("Member 2 (Stefano) turns back");
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Wait, 'Chat2', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , 3, MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'TurnBack', 1, Vect(4476.000000, -2185.000000, 338.000000), , 'RestPoint1', , , , , MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_12Ste', 2, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_13Qui', 1, , , 0, false);
    EndConversation(false);
    Log("Member 1 (Quinton) looks around on the far side of the bridge.  30 seconds pass...");
    Goal_Set(1, GOAL_Wait, 'LooksAround', 2, Vect(4539.997559, -1263.421753, 262.000000), , 'CavernAdmire', , , , 5, MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    Log("Member 1 (Quinton) walks to middle of bridge, looks up at lighthouse light");
    Goal_Set(1, GOAL_MoveTo, 'ToLookout', 1, Vect(4163.153320, -1383.687866, 79.000000), 'RestPoint2', 'LookMaNoHands', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.500000, , , , , false);
    Sleep(3 + FRand() * (6 - 3));
CaveGuardRestart3:
    ChangeVariableValue(ConversationSequenceCount, 1, PEDVMT_IncreaseBy);
    Goal_Set(2, GOAL_MoveTo, 'Rest', 1, Vect(4612.000000, -2183.000000, 283.000000), , 'RestPoint1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , 'Rest');
    Goal_Set(2, GOAL_MoveTo, 'rest2', 1, Vect(4979.388184, -2234.935791, 287.100006), , 'CavernWow2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(1, GOAL_Wait, 'WaitBridgeMiddle', 1, Vect(4163.153320, -1383.687866, 79.000000), , 'LookMaNoHands', , , , , MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_14Ste', 2, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_040_15Qui', 1, , , 0, false);
    EndConversation(false);
    Log("Member 2 (Stephano) returns to wine cellar.");
    ResetGoals(2, '');
    Goal_Set(2, GOAL_MoveTo, 'ToCellar', 2, Vect(5392.291016, -3840.581055, 263.393341), , 'ShootAtPoint1', , , , , MOVE_StandWalkSearch, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , 'ToCellar');
    ResetGoals(2, '');
    Sleep(3 + FRand() * (6 - 3));
    Jump('CaveGuardFinish');
    End();
    Log("");
QuintonPostSearch:
    Log("Check if Stefano's not busy, then PostSearch.");
    CheckVariables(ConversationSequenceCount, PEDOT_GreaterThen, 4, 'CaveGuardFinish');
    CheckNPCState(2, 'CaveGuardFinish', NPCState_Dead);
    CheckNPCState(2, 'CaveGuardFinish', NPCState_Unconscious);
    CheckNPCState(2, 'CaveGuardFinish', NPCState_Grabbed);
    CheckNPCState(2, 'CaveGuardFinish', NPCState_InSearch);
    CheckNPCState(2, 'CaveGuardFinish', NPCState_InAttack);
    Jump('CaveGuardsPostSearch');
StefanoPostSearch:
    Log("Check if Quinton's not busy, then PostSearch.");
    CheckVariables(ConversationSequenceCount, PEDOT_GreaterThen, 4, 'CaveGuardFinish');
    CheckNPCState(1, 'CaveGuardFinish', NPCState_Dead);
    CheckNPCState(1, 'CaveGuardFinish', NPCState_Unconscious);
    CheckNPCState(1, 'CaveGuardFinish', NPCState_Grabbed);
    CheckNPCState(1, 'CaveGuardFinish', NPCState_InSearch);
    CheckNPCState(1, 'CaveGuardFinish', NPCState_InAttack);
    Jump('CaveGuardsPostSearch');
CheckNPCsAvailable:
    Log("Checks to see if the NPCs can take part in the conversation");
    CheckNPCState(1, 'CaveGuardFinish', NPCState_Dead);
    CheckNPCState(1, 'CaveGuardFinish', NPCState_Unconscious);
    CheckNPCState(1, 'CaveGuardFinish', NPCState_Grabbed);
    CheckNPCState(1, 'CaveGuardFinish', NPCState_InSearch);
    CheckNPCState(1, 'CaveGuardFinish', NPCState_InAttack);
    CheckNPCState(2, 'CaveGuardFinish', NPCState_Dead);
    CheckNPCState(2, 'CaveGuardFinish', NPCState_Unconscious);
    CheckNPCState(2, 'CaveGuardFinish', NPCState_Grabbed);
    CheckNPCState(2, 'CaveGuardFinish', NPCState_InSearch);
    CheckNPCState(2, 'CaveGuardFinish', NPCState_InAttack);
CaveGuardsPostSearch:
    Log("Jumps the guard conversation and sequence to the right point after a search.");
    Log("Check the conversation isn't done.");
    CheckVariables(ConversationSequenceCount, PEDOT_GreaterThen, 4, 'CaveGuardFinish');
    Log("Jump to the correct conversation point.");
    CheckVariables(ConversationSequenceCount, PEDOT_Equal, 0, 'CaveGuardsRestart1');
    Log("Higher than restart 1");
    CheckVariables(ConversationSequenceCount, PEDOT_Equal, 1, 'CaveGuardsRestart2');
    Log("Higher than restart 2");
    CheckVariables(ConversationSequenceCount, PEDOT_Equal, 2, 'CaveGuardRestart3');
    Log("Higher than restart 3");
    CheckVariables(ConversationSequenceCount, PEDOT_Equal, 3, 'CaveGuardFinish');
    Log("Higher than restart 4");
    CheckVariables(ConversationSequenceCount, PEDOT_Equal, 4, 'CaveGuardFinish');
    Log("Higher than restart 5");
CaveGuardFinish:
    Log("Go here if for some reason this pattern can't run...");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Log("");
Anim_Quinton:
    Log("*********************** Looping wait animations of Quinton ***********************");
    Goal_Default(1, GOAL_Wait, 'WaitBuffer', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'WaitStNmFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
Restart:
    CheckNPCState(1, 'FinishWait', NPCState_Dead);
    CheckNPCState(1, 'FinishWait', NPCState_Unconscious);
    CheckNPCState(1, 'FinishWait', NPCState_Grabbed);
    CheckNPCState(1, 'LoopMe', NPCState_InAttack);
    CheckNPCState(1, 'LoopMe', NPCState_InSearch);
    JumpRandom('CycleBreakerAnims', 0.90, 'BoredBarks', 1.00, , , , , ,);
BoredBarks:
    Log("Play a bored bark");
    CheckVariables(Singer, PEDOT_Equal, 1, 'BoredSinging');
    CheckVariables(Talker, PEDOT_Equal, 1, 'BoredSpeech');
    CheckVariables(Whistler, PEDOT_Equal, 1, 'BoredWhistle');
    JumpRandom('BoredSpeech', 0.33, 'BoredWhistle', 0.66, 'BoredSinging', 1.00, , , ,);
CycleBreakerAnims:
    JumpRandom('SickySicky', 0.18, 'Normal', 0.36, 'Sleepy', 0.54, 'Move', 0.70, 'Look', 1.00);
    Log("");
SickySicky:
    Log("Waiting Anims where NPC acts sick.");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('Cough', 0.12, 'CoughTwice', 0.24, 'Sneeze', 0.44, 'RubEyes', 0.64, 'Restart', 1.00);
Cough:
    Goal_Set(1, GOAL_Anim, 'Cough', 1, , , , , 'WaitStNmFd1_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Cough');
    Jump('SickySicky');
CoughTwice:
    Goal_Set(1, GOAL_Anim, 'CoughTwice', 2, , , , , 'WaitStNmFd1_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'CoughTwice1', 1, , , , , 'WaitStNmFd1_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'CoughTwice1');
    Jump('SickySicky');
Sneeze:
    Goal_Set(1, GOAL_Anim, 'Sneeze', 1, , , , , 'WaitStNrFd1_sneeze', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Sneeze');
    Jump('SickySicky');
RubEyes:
    Goal_Set(1, GOAL_Anim, 'RubEyes', 1, , , , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'RubEyes');
    Jump('SickySicky');
    End();
    Log("");
Normal:
    Log("Misc. Waiting Anims");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('WipeForehead', 0.20, 'Odeur', 0.40, 'Scratch', 0.60, 'Shift', 0.80, 'Restart', 1.00);
WipeForehead:
    Goal_Set(1, GOAL_Anim, 'WipeForehead', 1, , , , , 'WaitStNmFd1_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'WipeForehead');
    Jump('Normal');
Odeur:
    Goal_Set(1, GOAL_Anim, 'Odeur', 1, , , , , 'WaitStNmFd1_odeur', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Odeur');
    Jump('Normal');
Scratch:
    Goal_Set(1, GOAL_Anim, 'Scratch', 1, , , , , 'WaitStNmFd1_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Scratch');
    Jump('Normal');
    End();
Shift:
    Goal_Set(1, GOAL_Anim, 'Shift', 3, , , , , 'WaitStNmLt1_Transition', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'ShiftWait', 2, , , , , 'WaitStNmLt1_Pose', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Sleep(3 + FRand() * (7 - 3));
    ResetGoals(1, 'ShiftWait');
    Goal_Set(1, GOAL_Anim, 'ShiftBack', 1, , , , , 'WaitStNmLt1_Transition', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Jump('Normal');
    End();
    Log("");
Sleepy:
    Log("Waiting Anims where NPC dozes off.");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('Sleep', 0.20, 'Sleep2', 0.40, 'RubEyes', 0.60, 'ScratchHead', 0.80, 'Restart', 1.00);
Sleep:
    Goal_Set(1, GOAL_Anim, 'Sleep', 1, , , , , 'WaitStNrFd1_sleep', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Sleep');
    Jump('Sleepy');
Sleep2:
    Goal_Set(1, GOAL_Anim, 'Sleep2', 1, , , , , 'WaitStNrFd1_sleep02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Sleep2');
    Jump('Sleepy');
RubEyes2:
    Goal_Set(1, GOAL_Anim, 'RubEyes2', 1, , , , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'RubEyes2');
    Jump('Sleepy');
ScratchHead:
    Goal_Set(1, GOAL_Anim, 'ScratchHead', 1, , , , , 'WhatStNmNt1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'ScratchHead');
    Jump('Sleepy');
    Log("");
Look:
    Log("Various Lookaround anims.");
    Sleep(1 + FRand() * (4 - 1));
    JumpRandom('LookLeft', 0.20, 'LookRight', 0.40, 'LookDown', 0.60, 'LookFar', 0.80, 'LookNear', 1.00);
LookLeft:
    Goal_Set(1, GOAL_Anim, 'LookLeft', 1, , , , , 'LookStNmLt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookLeft');
    Jump('Restart');
    End();
LookRight:
    Goal_Set(1, GOAL_Anim, 'LookRight', 1, , , , , 'LookStNmRt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookRight');
    Jump('Restart');
    End();
LookDown:
    Goal_Set(1, GOAL_Anim, 'LookDown', 1, , , , , 'LookStNmDn1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookDown');
    Jump('Restart');
    End();
LookFar:
    Goal_Set(1, GOAL_Anim, 'LookFar', 1, , , , , 'LookStNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookFar');
    Jump('Restart');
    End();
LookNear:
    Goal_Set(1, GOAL_Anim, 'LookNear', 1, , , , , 'LookStNmFB1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookNear');
    Jump('Restart');
    End();
    Log("");
Move:
    Log("Possibly moves from one position to another.");
    JumpRandom('Location1', 0.25, 'Location2', 0.35, 'Location3', 0.60, 'Location4', 0.80, 'Location5', 1.00);
Location1:
    Goal_Set(1, GOAL_Wait, 'Loc1', 1, Vect(4104.459473, -2126.501709, 288.000000), , 'QuintonWait1', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc1');
    Jump('Restart');
Location2:
    Goal_Set(1, GOAL_Wait, 'Loc2', 1, Vect(4824.000000, -1712.000000, 177.000000), , 'QuintonWait2', , , , 1, MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc2');
    Jump('Restart');
Location3:
    Goal_Set(1, GOAL_Wait, 'Loc3', 1, Vect(4804.299805, -1552.000000, 183.000000), , 'QuintonWait3', , , , 1, MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc2');
    Jump('Restart');
Location4:
    Goal_Set(1, GOAL_Wait, 'Loc4', 1, Vect(4218.514648, -1356.293579, 181.000000), , 'LookMaNoHands', , , , 1, MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc2');
    Jump('Restart');
Location5:
    Goal_Set(1, GOAL_Wait, 'Loc5', 1, Vect(4513.591797, -1386.723022, 230.000000), , 'PathEnd', , , , 1, MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc2');
    Jump('Restart');
FinishWait:
    End();
    Log("");
    Log("Bored Bark Code");
BoredSpeech:
    Log("Talking to himself");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Barks_SpanishInexperienced.Play_random_INS_SRA_Npc_Bor_S', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Talker, 1, PEDVMT_SetTo);
    Jump('Restart');
BoredWhistle:
    Log("Whistle while you work...");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Whi', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Whistler, 1, PEDVMT_SetTo);
    Jump('Restart');
BoredSinging:
    Log("I'm singing in the rain...");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Sin', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Singer, 1, PEDVMT_SetTo);
    Jump('Restart');
    Log("");
FailureRecovery:
    Log("CaveGuards: Wait for goal has failed.  Try to restart the pattern when conditions are acceptable...");
LoopMe:
    Sleep(2);
    CheckNPCState(1, 'FinishWait', NPCState_Dead);
    CheckNPCState(1, 'FinishWait', NPCState_Unconscious);
    CheckNPCState(1, 'FinishWait', NPCState_Grabbed);
    CheckNPCState(1, 'LoopMe', NPCState_InAttack);
    CheckNPCState(1, 'LoopMe', NPCState_InSearch);
    Jump('Move');
PEDEnd:
    End();
}

