//=============================================================================
// P_01_Lighthouse_CnvNoLacerda
//=============================================================================
class P_01_Lighthouse_CnvNoLacerda extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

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
        if (P.name == 'EPeoplesVoiceSoldier6')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier3')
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
    Log("Handles the conversation that tells the player that Lacerda isn't in the map.");
    Log("Depending on which direction the player comes in, send the NPCs to different points.");
    Log("If the player is in the keep when this gets started (determined by gKeepRadioAudible), don't play a conversation.");
NorthNoLacerdaConv:
    Jump('NorthEastNoLacerdaConv');
    Log("Use the same as when Sam comes in from the NorthEast.");
NorthEastNoLacerdaConv:
    MultipleCheck(2, 2, 2, 2, 1, 1, 1, 1, V01_Lighthouse(Level.VarObject).gLacerdaConversationHeard, V01_Lighthouse(Level.VarObject).gSRCAboutAGirl, V01_Lighthouse(Level.VarObject).gSRCAstronauts, V01_Lighthouse(Level.VarObject).gSRCSoccerPlayer, 1, 1, 1, 1, 'SkipConversation');
    Log("Move the guys to conversation point.  Sam is coming from the NorthEast (bottom of the keepstairs). Or he's coming in from the North (from the Keep).");
    Goal_Set(1, GOAL_Wait, 'GoToChat1', 2, Vect(2234.392578, -2727.265625, 839.553223), , 'NENoLacerdaChatPt1', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'GoToChat2', 2, Vect(2393.586182, -2702.899170, 839.553223), , 'NENoLacerdaChatPt2', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'ReadyToChat', 1, Vect(2234.392578, -2727.265625, 839.553223), , 'NENoLacerdaChatPt1', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'ReadyToChat', 1, Vect(2393.586182, -2702.899170, 839.553223), , 'NENoLacerdaChatPt2', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'GoToChat1');
    WaitForGoal(GOAL_Wait, 2, , 'GoToChat2');
    CheckVariables(V01_Lighthouse(Level.VarObject).gLacerdaObjectiveComplete, PEDOT_Equal, 1, 'AlternateConversations');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioKeepAudible, PEDOT_Equal, 1, 'SkipConversation');
    Jump('MainConv');
SouthEastNoLacerdaConv:
    MultipleCheck(2, 2, 2, 2, 1, 1, 1, 1, V01_Lighthouse(Level.VarObject).gLacerdaConversationHeard, V01_Lighthouse(Level.VarObject).gSRCAboutAGirl, V01_Lighthouse(Level.VarObject).gSRCAstronauts, V01_Lighthouse(Level.VarObject).gSRCSoccerPlayer, 1, 1, 1, 1, 'SkipConversation');
    Log("Move the guys to conversation point.  Sam coming from the SouthEast (front courtyard connect).");
    Goal_Set(1, GOAL_Wait, 'GoToChat1', 2, Vect(3002.653076, -3050.412842, 839.553223), , 'SENoLacerdaChatPt1', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'GoToChat2', 2, Vect(2850.497803, -3009.206055, 839.553223), , 'SENoLacerdaChatPt2', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'ReadyToChat', 1, Vect(3002.653076, -3050.412842, 839.553223), , 'SENoLacerdaChatPt1', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'ReadyToChat', 1, Vect(2850.497803, -3009.206055, 839.553223), , 'SENoLacerdaChatPt2', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'GoToChat1');
    WaitForGoal(GOAL_Wait, 2, , 'GoToChat2');
    CheckVariables(V01_Lighthouse(Level.VarObject).gLacerdaObjectiveComplete, PEDOT_Equal, 1, 'AlternateConversations');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioKeepAudible, PEDOT_Equal, 1, 'SkipConversation');
MainConv:
    Sleep(1 + FRand() * (4 - 1));
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gLacerdaConversationHeard, 1, PEDVMT_SetTo);
    Log("Begin conversation that tells the player that Lacerda isn't here.  ");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'BoatAway', 2, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'BoatAwayListen', 2, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_020_01Ger', 1, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'GoneListen', 3, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Gone', 3, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_020_02Iag', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'HowMany', 4, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'HowManyListen', 4, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_020_03Ger', 1, , , 0, false);
    Log("");
    CheckNPCState(1, 'SkipConversation', NPCState_Dead);
    CheckNPCState(1, 'SkipConversation', NPCState_Unconscious);
    CheckNPCState(1, 'SkipConversation', NPCState_Grabbed);
    CheckNPCState(1, 'SkipConversation', NPCState_InAttack);
    CheckNPCState(1, 'SkipConversation', NPCState_InSearch);
    CheckNPCState(2, 'SkipConversation', NPCState_Dead);
    CheckNPCState(2, 'SkipConversation', NPCState_Unconscious);
    CheckNPCState(2, 'SkipConversation', NPCState_Grabbed);
    CheckNPCState(2, 'SkipConversation', NPCState_InAttack);
    CheckNPCState(2, 'SkipConversation', NPCState_InSearch);
    Goal_Set(1, GOAL_Anim, 'LacerdaListen', 5, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Lacerda', 5, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_020_04Iag', 2, , , 0, false);
    CheckVariables(V01_Lighthouse(Level.VarObject).SamInRearCourtyard, PEDOT_Equal, 0, 'SkipConversation');
    Log("");
    Goal_Set(1, GOAL_Anim, 'KeepGuard', 6, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'KeepGuardListen', 6, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_020_05Ger', 1, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'NoOneListen', 7, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'NoOne', 8, , , , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'NoOne2', 7, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_020_06Iag', 2, , , 0, false);
    EndConversation(false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Log("Send massage to trigger COM_01_020");
    Sleep(2);
    SendPatternEvent('Communications', 'ScratchLacerda');
SkipConversation:
    Log("Go on, start the waiting anims");
    ResetGoals(1, '');
    ResetGoals(2, '');
    End();
AlternateConversations:
    Log("Choose an SRC conversation.");
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V01_Lighthouse(Level.VarObject).gSRCAboutAGirl, V01_Lighthouse(Level.VarObject).gSRCAstronauts, V01_Lighthouse(Level.VarObject).gSRCSoccerPlayer, 0, 0, 0, 0, 0, 'TriggerAnySRC');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V01_Lighthouse(Level.VarObject).gSRCAboutAGirl, V01_Lighthouse(Level.VarObject).gSRCAstronauts, V01_Lighthouse(Level.VarObject).gSRCSoccerPlayer, 0, 1, 0, 0, 0, 'TriggerAstronautsOrSoccer');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V01_Lighthouse(Level.VarObject).gSRCAboutAGirl, V01_Lighthouse(Level.VarObject).gSRCAstronauts, V01_Lighthouse(Level.VarObject).gSRCSoccerPlayer, 0, 0, 1, 0, 0, 'TriggerGirlOrSoccer');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V01_Lighthouse(Level.VarObject).gSRCAboutAGirl, V01_Lighthouse(Level.VarObject).gSRCAstronauts, V01_Lighthouse(Level.VarObject).gSRCSoccerPlayer, 0, 0, 0, 1, 0, 'TriggerGirlOrAstronauts');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V01_Lighthouse(Level.VarObject).gSRCAboutAGirl, V01_Lighthouse(Level.VarObject).gSRCAstronauts, V01_Lighthouse(Level.VarObject).gSRCSoccerPlayer, 0, 0, 1, 1, 0, 'TriggerAboutAGirl');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V01_Lighthouse(Level.VarObject).gSRCAboutAGirl, V01_Lighthouse(Level.VarObject).gSRCAstronauts, V01_Lighthouse(Level.VarObject).gSRCSoccerPlayer, 0, 1, 0, 1, 0, 'TriggerAstronauts');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V01_Lighthouse(Level.VarObject).gSRCAboutAGirl, V01_Lighthouse(Level.VarObject).gSRCAstronauts, V01_Lighthouse(Level.VarObject).gSRCSoccerPlayer, 0, 1, 1, 0, 0, 'TriggerSoccerPlayer');
    Log("All the SRCs have been played!");
    Jump('SkipConversation');
TriggerAnySRC:
    JumpRandom('TriggerAboutAGirl', 0.33, 'TriggerAstronauts', 0.66, 'TriggerSoccerPlayer', 1.00, , , ,);
TriggerGirlOrAstronauts:
    JumpRandom('TriggerAboutAGirl', 0.50, 'TriggerAstronauts', 1.00, , , , , ,);
TriggerGirlOrSoccer:
    JumpRandom('TriggerAboutAGirl', 0.50, 'TriggerSoccerPlayer', 1.00, , , , , ,);
TriggerAstronautsOrSoccer:
    JumpRandom('TriggerAstronauts', 0.50, 'TriggerSoccerPlayer', 1.00, , , , , ,);
TriggerAboutAGirl:
    SendPatternEvent('SRCAboutGirl', 'StartAboutAGirl');
    End();
TriggerAstronauts:
    SendPatternEvent('SRCAstronauts', 'AstronautsStart');
    End();
TriggerSoccerPlayer:
    SendPatternEvent('SRCSoccerPlayer', 'BeginSoccerPlayerConv');
    End();
    Log("");
Anim_Gerardo:
    Log("*********************** Looping wait animations of Gerardo ***********************");
    Goal_Default(1, GOAL_Wait, 'WaitBuffer', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'WaitStNmFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Jump('Move');
Restart:
    CheckNPCState(1, 'FinishWait', NPCState_Dead);
    CheckNPCState(1, 'FinishWait', NPCState_Unconscious);
    CheckNPCState(1, 'FinishWait', NPCState_Grabbed);
    CheckNPCState(1, 'LoopMe', NPCState_InAttack);
    CheckNPCState(1, 'LoopMe', NPCState_InSearch);
    JumpRandom('SickySicky', 0.22, 'Normal', 0.44, 'Sleepy', 0.66, 'Move', 0.80, 'Look', 1.00);
FinishWait:
    End();
    Log("");
SickySicky:
    Log("Waiting Anims where NPC acts sick.");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('Cough', 0.17, 'CoughTwice', 0.34, 'Sneeze', 0.56, 'RubEyes', 0.78, 'Restart', 1.00);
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
    JumpRandom('WipeForehead', 0.17, 'Rain', 0.47, 'Scratch', 0.64, 'Shift', 0.82, 'Restart', 1.00);
WipeForehead:
    Goal_Set(1, GOAL_Anim, 'WipeForehead', 1, , , , , 'WaitStNmFd1_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'WipeForehead');
    Jump('Normal');
Rain:
    Goal_Set(1, GOAL_Anim, 'Rain', 1, , , , , 'WetOStNmRn1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Rain');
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
    Log("Note: Sleeping anims taken out - out of context - Gerardo only does the sequence of anims here in post attack.  Falling asleep doesn't work well with that.");
Sleepy:
    Log("Waiting Anims where NPC dozes off.");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('Sleep', 0.00, 'Sleep2', 0.00, 'RubEyes', 0.33, 'ScratchHead', 0.66, 'Restart', 1.00);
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
    JumpRandom('Location1', 0.34, 'Location2', 0.67, 'Location3', 1.00, , , ,);
Location1:
    Goal_Set(1, GOAL_Wait, 'Loc1', 1, Vect(2903.824463, -3427.902344, 803.315308), , 'GerardoWait1', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc1');
    Jump('Restart');
Location2:
    Goal_Set(1, GOAL_Wait, 'Loc2', 1, Vect(2469.640381, -2608.368164, 876.018555), , 'GerardoWait2', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc2');
    Jump('Restart');
Location3:
    Goal_Set(1, GOAL_Wait, 'Loc3', 1, Vect(2234.392578, -2727.265625, 839.553223), , 'NENoLacerdaChatPt1', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc3');
    Jump('Restart');
FailureRecovery:
    Log("Wait for goal has failed.  Try to restart the pattern when conditions are acceptable...");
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

