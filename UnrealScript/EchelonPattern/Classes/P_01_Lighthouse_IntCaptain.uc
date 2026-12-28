//=============================================================================
// P_01_Lighthouse_IntCaptain
//=============================================================================
class P_01_Lighthouse_IntCaptain extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_SpanishExperienced.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicExperience.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int IntCaptainLoop;
var int Singer;
var int Talker;
var int Whistler;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_GRABBED:
            if (TriggerActor == Members[1])
                EventJump('CaptainGrabbed');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "IntCaptainLoop =" @ IntCaptainLoop $ "LINE_BREAK";
    strOutput = strOutput @ "Singer =" @ Singer $ "LINE_BREAK";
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
        if (P.name == 'EPeoplesVoiceSergent0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    IntCaptainLoop = 0;
    Singer = 0;
    Talker = 0;
    Whistler = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
BeginIntCaptain:
    Log("Interrogation for the Guerilla Captain");
    CheckVariables(IntCaptainLoop, PEDOT_Equal, 1, 'CaptainInterrogationLoops');
    ChangeVariableValue(IntCaptainLoop, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_080_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_080_02Seg', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_080_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_080_04Seg', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_080_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_080_06Seg', 1, , , 0, false);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gLacerdaGoneSegundo, 1, PEDVMT_SetTo);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_080_07Fis', 0, , , 0, false);
    EndConversation(false);
    Sleep(2);
    SendPatternEvent('Communications', 'ScratchLacerda');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gLacerdaGoneSegundo, 0, PEDVMT_SetTo);
    End();
CaptainInterrogationLoops:
    Log("Loops");
    JumpRandom('CaptainInterrogationLoop1', 0.50, 'CaptainInterrogationLoop2', 1.00, , , , , ,);
CaptainInterrogationLoop1:
    Log("");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_080_08Seg', 1, , , 0, false);
    EndConversation(false);
    End();
CaptainInterrogationLoop2:
    Log("");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_080_09Seg', 1, , , 0, false);
    EndConversation(false);
    End();
    Log("");
CaptainGrabbed:
    Log("The Captain has been grabbed.  Make sure others know this...");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gCaptainGrabbed, 1, PEDVMT_SetTo);
    End();
    Log("");
Anim_SegundoRestart:
    Log("Forces a restart of the anim loop");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gSegundoWaitDisabled, 0, PEDVMT_SetTo);
    Jump('Move');
Anim_Segundo:
    Log("*********************** Looping wait animations of Segundo ***********************");
    Goal_Default(1, GOAL_Wait, 'WaitBuffer', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'WaitStNmFd2', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
Restart:
    CheckVariables(V01_Lighthouse(Level.VarObject).gSegundoWaitDisabled, PEDOT_Equal, 1, 'Disabled');
    CheckNPCState(1, 'Disabled', NPCState_Dead);
    CheckNPCState(1, 'Disabled', NPCState_Unconscious);
    CheckNPCState(1, 'Disabled', NPCState_Grabbed);
    CheckNPCState(1, 'LoopMe', NPCState_InAttack);
    CheckNPCState(1, 'LoopMe', NPCState_InSearch);
    JumpRandom('CycleBreakerAnims', 0.95, 'BoredBarks', 1.00, , , , , ,);
BoredBarks:
    Log("Play a bored bark");
    CheckVariables(Singer, PEDOT_Equal, 1, 'BoredSinging');
    CheckVariables(Talker, PEDOT_Equal, 1, 'BoredSpeech');
    CheckVariables(Whistler, PEDOT_Equal, 1, 'BoredWhistle');
    JumpRandom('BoredSpeech', 0.33, 'BoredWhistle', 0.66, 'BoredSinging', 1.00, , , ,);
CycleBreakerAnims:
    JumpRandom('SickySicky', 0.25, 'Normal', 0.50, 'Sleepy', 0.75, 'Move', 0.85, 'Look', 1.00);
Disabled:
    End();
    Log("");
SickySicky:
    Log("Waiting Anims where NPC acts sick.");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('Cough', 0.13, 'CoughTwice', 0.26, 'Sneeze', 0.48, 'RubEyes', 0.70, 'Restart', 1.00);
Cough:
    Goal_Set(1, GOAL_Anim, 'Cough', 1, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Cough');
    Jump('SickySicky');
CoughTwice:
    Goal_Set(1, GOAL_Anim, 'CoughTwice', 2, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'CoughTwice1', 1, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'CoughTwice1');
    Jump('SickySicky');
Sneeze:
    Goal_Set(1, GOAL_Anim, 'Sneeze', 1, , , , , 'WaitStNrFd2_sneeze', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Sneeze');
    Jump('SickySicky');
RubEyes:
    Goal_Set(1, GOAL_Anim, 'RubEyes', 1, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'RubEyes');
    Jump('SickySicky');
    End();
    Log("");
Normal:
    Log("Misc. Waiting Anims");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('WipeForehead', 0.20, 'Odeur', 0.40, 'Scratch', 0.60, 'Shift', 0.80, 'Restart', 1.00);
WipeForehead:
    Goal_Set(1, GOAL_Anim, 'WipeForehead', 1, , , , , 'WaitStNmFd2_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'WipeForehead');
    Jump('Normal');
Odeur:
    Goal_Set(1, GOAL_Anim, 'Odeur', 1, , , , , 'WaitStNmFd2_odeur', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Odeur');
    Jump('Normal');
Scratch:
    Goal_Set(1, GOAL_Anim, 'Scratch', 1, , , , , 'WaitStNmFd2_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Scratch');
    Jump('Normal');
    End();
Shift:
    Goal_Set(1, GOAL_Anim, 'Shift', 3, , , , , 'WaitStNmLt2_Transition', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'ShiftWait', 2, , , , , 'WaitStNmLt2_Pose', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Sleep(3 + FRand() * (7 - 3));
    ResetGoals(1, 'ShiftWait');
    Goal_Set(1, GOAL_Anim, 'ShiftBack', 1, , , , , 'WaitStNmLt2_Transition', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Jump('Normal');
    End();
    Log("");
Sleepy:
    Log("Waiting Anims where NPC dozes off.");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('Sleep', 0.20, 'Sleep2', 0.40, 'RubEyes', 0.60, 'ScratchHead', 0.80, 'Restart', 1.00);
Sleep:
    Goal_Set(1, GOAL_Anim, 'Sleep', 1, , , , , 'WaitStNrFd2_sleep', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Sleep');
    Jump('Sleepy');
Sleep2:
    Goal_Set(1, GOAL_Anim, 'Sleep2', 1, , , , , 'WaitStNrFd2_sleep02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Sleep2');
    Jump('Sleepy');
RubEyes2:
    Goal_Set(1, GOAL_Anim, 'RubEyes2', 1, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'RubEyes2');
    Jump('Sleepy');
ScratchHead:
    Goal_Set(1, GOAL_Anim, 'ScratchHead', 1, , , , , 'WhatStNmNt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'ScratchHead');
    Jump('Sleepy');
    Log("");
Look:
    Log("Various Lookaround anims.");
    Sleep(1 + FRand() * (3 - 1));
    JumpRandom('LookLeft', 0.20, 'LookRight', 0.40, 'LookDown', 0.60, 'LookFar', 0.80, 'LookNear', 1.00);
LookLeft:
    Goal_Set(1, GOAL_Anim, 'LookLeft', 1, , , , , 'LookStNmLt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookLeft');
    Jump('Restart');
    End();
LookRight:
    Goal_Set(1, GOAL_Anim, 'LookRight', 1, , , , , 'LookStNmRt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookRight');
    Jump('Restart');
    End();
LookDown:
    Goal_Set(1, GOAL_Anim, 'LookDown', 1, , , , , 'LookStNmDn2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookDown');
    Jump('Restart');
    End();
LookFar:
    Goal_Set(1, GOAL_Anim, 'LookFar', 1, , , , , 'LookStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookFar');
    Jump('Restart');
    End();
LookNear:
    Goal_Set(1, GOAL_Anim, 'LookNear', 1, , , , , 'LookStNmFB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookNear');
    Jump('Restart');
    End();
    Log("");
Move:
    Log("Possibly moves from one position to another.");
    JumpRandom('Location1', 0.50, 'Location2', 1.00, , , , , ,);
Location1:
    Goal_Set(1, GOAL_Wait, 'Loc1', 1, Vect(5602.281250, -3429.409424, 862.501221), , 'SegundosGuardPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc1');
    Jump('Restart');
Location2:
    Goal_Set(1, GOAL_Wait, 'Loc2', 1, Vect(5602.281250, -3429.409424, 862.501221), , 'SegundosGuardPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc2');
    Jump('Restart');
    Log("");
    Log("Bored Bark Code");
BoredSpeech:
    Log("Talking to himself");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Barks_SpanishExperienced.Play_random_EXS_SRA_Npc_Bor_S', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Talker, 1, PEDVMT_SetTo);
    Jump('Restart');
BoredWhistle:
    Log("Whistle while you work...");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Whi', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Whistler, 1, PEDVMT_SetTo);
    Jump('Restart');
BoredSinging:
    Log("I'm singing in the rain...");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Sin', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Singer, 1, PEDVMT_SetTo);
    Jump('Restart');
    Log("");
FailureRecovery:
    Log("IntCaptain: Wait for goal has failed.  Try to restart the pattern when conditions are acceptable...");
LoopMe:
    Sleep(2);
    CheckNPCState(1, 'Disabled', NPCState_Dead);
    CheckNPCState(1, 'Disabled', NPCState_Unconscious);
    CheckNPCState(1, 'Disabled', NPCState_Grabbed);
    CheckNPCState(1, 'LoopMe', NPCState_InAttack);
    CheckNPCState(1, 'LoopMe', NPCState_InSearch);
    Jump('Move');
PEDEnd:
    End();
}

