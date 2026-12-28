//=============================================================================
// P_01_Lighthouse_IntTorture
//=============================================================================
class P_01_Lighthouse_IntTorture extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_SpanishInexperienced.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicInexperience.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int IntTorturePlayed;
var int MoveOrderGiven;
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
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('EduardoTakenOut');
            break;
        case AI_GRABBED:
            if (TriggerActor == Members[1])
                EventJump('EduardoTakenOut');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('EduardoTakenOut');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "IntTorturePlayed =" @ IntTorturePlayed $ "LINE_BREAK";
    strOutput = strOutput @ "MoveOrderGiven =" @ MoveOrderGiven $ "LINE_BREAK";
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
        if (P.name == 'EPeoplesVoiceTechnician1')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    IntTorturePlayed = 0;
    MoveOrderGiven = 0;
    Singer = 0;
    Talker = 0;
    Whistler = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern contains 1. the interrogation of the technician in the torture chamber,  2.  the code to move him out of the torture chamber and teleport him to the Southwest tower, and 3.  His waiting loop animation once he gets there.");
StartTortureTechInt:
    Log("Handles the interrogation of the technician in the torture chamber.");
    CheckVariables(IntTorturePlayed, PEDOT_Equal, 1, 'IntTortureLoop');
    ChangeVariableValue(IntTorturePlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_02Edu', 1, , , 0, false);
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_IntTorture", "Note_0028L");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_04Edu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_06Edu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_08Edu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_09Fis', 0, , , 0, false);
    EndConversation(false);
    End();
IntTortureLoop:
    Log("Loops");
    JumpRandom('IntTortureLoop1', 0.50, 'IntTortureLoop2', 1.00, , , , , ,);
IntTortureLoop1:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_10Edu', 1, , , 0, false);
    EndConversation(false);
    End();
IntTortureLoop2:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_020_11Edu', 1, , , 0, false);
    EndConversation(false);
    End();
    Log("");
    Log("Patterns to control Eduardo");
EduardoTakenOut:
    Log("Eduardo has been killed/knocked out/grabbed.");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTechTakenOut, 1, PEDVMT_SetTo);
    End();
TechGetsOutOfTortureDelay:
    Sleep(3);
TechGetsOutOfTorture:
    Log("The segment moves the technician out of the Morgenholt torture room, through the door to the front courtyard, then teleports him to the southwest tower.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gTechInSWTower, PEDOT_Equal, 1, 'Move');
    SendUnrealEvent('Eduardo', 'NoHearing');
    SendUnrealEvent('Eduardo', 'EyesClosed');
    SendUnrealEvent('Eduardo', 'IgnoreSearchRequest');
    Log("Check if we've already told the Technician to move.  If so, reissue the same move order.");
    CheckVariables(MoveOrderGiven, PEDOT_Equal, 1, 'GotoFrontCourtyard');
    CheckVariables(MoveOrderGiven, PEDOT_Equal, 2, 'GotoAmpitheatre');
    Log("Technician hasn't been told to move yet.");
    ResetGoals(1, '');
    CheckVariables(V01_Lighthouse(Level.VarObject).SamInWindyPath, PEDOT_Equal, 1, 'TechGetsOutOfTortureAlternate');
    ChangeNavigationMesh(1, 'TortureRoomNavmesh', 'TechNavmesh_escape',);
GotoFrontCourtyard:
    Goal_Set(1, GOAL_MoveTo, 'IDTransition', 9, Vect(6382.935059, -3677.772217, 792.099976), , 'TechnicianToHere', , , , , MOVE_StandJog, , , , , , , , , 1.000000, , , , , false);
    Log("Move order given to go to Front Courtyard.");
    ChangeVariableValue(MoveOrderGiven, 1, PEDVMT_SetTo);
SetTechOutta:
    Log("set tech get outta here: move order given to go to FrontCourtyard.");
    WaitForGoal(GOAL_MoveTo, 1, 'SkippingMoveTo', 'IDTransition');
    Log("waited");
    ResetGoals(1, '');
TeleportEduardo:
    Log("Teleport the guy!");
    CheckNPCState(1, 'DontTeleport', NPCState_Dead);
    CheckNPCState(1, 'DontTeleport', NPCState_Unconscious);
    CheckNPCState(1, 'DontTeleport', NPCState_Grabbed);
    Log("Eduardo ready to go.  Start teleporting.  Beam me up!");
    ChangeNavigationMesh(1, 'SouthwestTowerNavmesh', ,);
    Teleport(1, 'TechTeleport', false, false, 'SouthwestTower');
    ResetGoals(1, '');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gTechInSWTower, 1, PEDVMT_SetTo);
    Log("Waking up Eduardo.");
    SendUnrealEvent('Eduardo', 'NormalHearing');
    SendUnrealEvent('Eduardo', 'EyesOpened');
    SendUnrealEvent('Eduardo', 'AcknowledgeSearchRequest');
    Log("Eduardo woken up.");
    Jump('Anim_Eduardo');
DontTeleport:
    Log("Don't teleport Eduardo because he's not supposed to go.  Either he's grabbed, Unconscious, Dead, whatever.");
    End();
TechGetsOutOfTortureAlternate:
    Log("Use alternative path to get out of torture room.  Lie.");
    ChangeNavigationMesh(1, 'TortureRoomNavmesh', 'TechNavmesh_escape2',);
GotoAmpitheatre:
    Goal_Set(1, GOAL_MoveTo, 'IDTransition', 9, Vect(7882.904297, -4354.396484, 922.099976), , 'ToiletPoint', , , , , MOVE_StandJog, , , , , , , , , 0.600000, , , , , false);
    Log("Move order given to go to Ampitheatre Courtyard.");
    ChangeVariableValue(MoveOrderGiven, 2, PEDVMT_SetTo);
    Jump('SetTechOutta');
    Log("");
Anim_Eduardo:
    Log("*********************** Looping wait animations of Eduardo ***********************");
    Goal_Default(1, GOAL_Wait, 'WaitBuffer', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'WaitStNmFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
Restart1:
    CheckNPCState(1, 'FinishWait', NPCState_Dead);
    CheckNPCState(1, 'FinishWait', NPCState_Unconscious);
    CheckNPCState(1, 'FinishWait', NPCState_Grabbed);
    CheckNPCState(1, 'LoopMe', NPCState_InSearch);
    CheckNPCState(1, 'LoopMe', NPCState_InAttack);
    JumpRandom('CycleBreakerAnims', 0.90, 'BoredBarks', 1.00, , , , , ,);
CycleBreakerAnims:
    JumpRandom('SickySicky', 0.25, 'Normal', 0.50, 'Sleepy', 0.75, 'Move', 0.85, 'Look', 1.00);
BoredBarks:
    Log("Play a bored bark");
    CheckVariables(Singer, PEDOT_Equal, 1, 'BoredSinging');
    CheckVariables(Talker, PEDOT_Equal, 1, 'BoredSpeech');
    CheckVariables(Whistler, PEDOT_Equal, 1, 'BoredWhistle');
    JumpRandom('BoredSpeech', 0.33, 'BoredWhistle', 0.66, 'BoredSinging', 1.00, , , ,);
FinishWait:
    End();
SkippingMoveTo:
    Log("Skipping the move to teleport out.");
    End();
    Log("");
SickySicky:
    Log("Waiting Anims where NPC acts sick.");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('Cough', 0.13, 'CoughTwice', 0.26, 'Sneeze', 0.48, 'RubEyes', 0.70, 'Restart1', 1.00);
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
    JumpRandom('WipeForehead', 0.20, 'Odeur', 0.40, 'Scratch', 0.60, 'Shift', 0.80, 'Restart1', 1.00);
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
    JumpRandom('Sleep', 0.20, 'Sleep2', 0.40, 'RubEyes', 0.60, 'ScratchHead', 0.80, 'Restart1', 1.00);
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
    Sleep(1 + FRand() * (3 - 1));
    JumpRandom('LookLeft', 0.20, 'LookRight', 0.40, 'LookDown', 0.60, 'LookFar', 0.80, 'LookNear', 1.00);
LookLeft:
    Goal_Set(1, GOAL_Anim, 'LookLeft', 1, , , , , 'LookStNmLt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookLeft');
    Jump('Restart1');
    End();
LookRight:
    Goal_Set(1, GOAL_Anim, 'LookRight', 1, , , , , 'LookStNmRt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookRight');
    Jump('Restart1');
    End();
LookDown:
    Goal_Set(1, GOAL_Anim, 'LookDown', 1, , , , , 'LookStNmDn1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookDown');
    Jump('Restart1');
    End();
LookFar:
    Goal_Set(1, GOAL_Anim, 'LookFar', 1, , , , , 'LookStNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookFar');
    Jump('Restart1');
    End();
LookNear:
    Goal_Set(1, GOAL_Anim, 'LookNear', 1, , , , , 'LookStNmFB1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'LookNear');
    Jump('Restart1');
    End();
    Log("");
Move:
    Log("Possibly moves from one position to another.");
    JumpRandom('Location1', 0.50, 'Location2', 1.00, , , , , ,);
Location1:
    Goal_Set(1, GOAL_Wait, 'Loc1', 1, Vect(1123.682861, -1928.371826, 1235.099854), , 'TechTeleport', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc1');
    Jump('Restart1');
Location2:
    Goal_Set(1, GOAL_Wait, 'Loc2', 1, Vect(1124.852905, -1727.891113, 1220.099854), , 'TortureTechPoint2', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc2');
    Jump('Restart1');
    Log("");
    Log("Bored Bark Code");
BoredSpeech:
    Log("Talking to himself");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_SpanishInexperienced.Play_random_INS_SRA_Npc_Bor_S', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Talker, 1, PEDVMT_SetTo);
    Jump('Restart1');
BoredWhistle:
    Log("Whistle while you work...");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Whi', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Whistler, 1, PEDVMT_SetTo);
    Jump('Restart1');
BoredSinging:
    Log("I'm singing in the rain...");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Sin', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Singer, 1, PEDVMT_SetTo);
    Jump('Restart1');
    Log("");
FailureRecovery:
    Log("IntTorture: Wait for goal has failed.  Try to restart the pattern when conditions are acceptable...");
LoopMe:
    Sleep(2);
    CheckNPCState(1, 'FinishWait', NPCState_Dead);
    CheckNPCState(1, 'FinishWait', NPCState_Unconscious);
    CheckNPCState(1, 'FinishWait', NPCState_Grabbed);
    CheckNPCState(1, 'LoopMe', NPCState_InAttack);
    CheckNPCState(1, 'LoopMe', NPCState_InSearch);
    Jump('Move');
SuperFailure:
    Log("The wait for goal to get Eduardo out of the room has failed.");
    End();
ForceTeleport:
    Log("Force a teleport for Eduardo");
    CheckVariables(V01_Lighthouse(Level.VarObject).gTechInSWTower, PEDOT_Equal, 1, 'Anim_Eduardo');
    Jump('TeleportEduardo');
PEDEnd:
    End();
}

