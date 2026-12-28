//=============================================================================
// P_01_Lighthouse_CnvWeather
//=============================================================================
class P_01_Lighthouse_CnvWeather extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_SpanishInexperienced.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicInexperience.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ConversationTriggered;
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
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "ConversationTriggered =" @ ConversationTriggered $ "LINE_BREAK";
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
        if (P.name == 'EPeoplesVoiceSoldier4')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier7')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    ConversationTriggered = 0;
    Singer = 0;
    Talker = 0;
    Whistler = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles the conversation between two guards about the weather.");
    Log("Turn Ignacio towards the ocean...");
ThunderstormConv:
    Log("Begin conversation about thunderstorms.  ");
    CheckVariables(ConversationTriggered, PEDOT_Equal, 1, 'ExitLookout');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gEnteredLookout, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Wait, 'GotoHere', 2, Vect(845.891785, -43.839684, 864.665405), , 'ConvPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'GotoThere', 2, Vect(824.458496, -124.400368, 864.665405), , 'ConvPoint2', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'WaitHere', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , 0, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'WaitThere', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 2, , 'GotoHere');
    WaitForGoal(GOAL_Wait, 1, , 'GotoThere');
    Sleep(1 + FRand() * (3 - 1));
    ChangeVariableValue(ConversationTriggered, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Listen2', 2, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Talk2', 2, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_01Rub', 2, , , 0, false);
    Sleep(1);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Talk3', 3, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Listen3', 3, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_02Hec', 1, , , 0, false);
    Sleep(0.5);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Why', 5, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Listen4', 4, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Talk4', 4, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_03Rub', 2, , , 0, false);
    Sleep(1);
    Log("");
    Log("Turn ignacio towards the ocean");
    Goal_Set(1, GOAL_Anim, 'WhenIWasABoy', 7, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Invaded', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Talk5', 5, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WhenI_listen', 7, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Invaded_listen', 6, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Listen5', 5, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_04Hec', 1, , , 0, false);
    Sleep(0.5);
    Log("");
    Goal_Set(2, GOAL_Anim, 'And', 6, , , , , 'TalkStNmFd1_TkEg04', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_05Rub', 2, , , 0, false);
    Sleep(0.5);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Americans', 8, , , , , 'TalkStNmFd1_TkEg01', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Thunderstorm', 7, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'LikeThisOne', 6, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Americans_listen', 7, , , , , 'TalkStNmFd1List03', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Thunderstorm_listen', 6, , , , , 'TalkStNmFd1List02', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_06Hec', 1, , , 0, false);
    Sleep(0.5);
    Log("");
    Goal_Set(2, GOAL_Anim, 'WhatHappened', 8, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WhatHappened_listen', 7, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Happened', 7, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_07Rub', 2, , , 0, false);
    Sleep(0.5);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Wait, 'WaitHere', 1, Vect(845.891785, -43.839684, 864.665405), , 'ConvPoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'WaitThere', 1, Vect(824.458496, -124.400368, 864.665405), , 'ConvPoint2', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Log("");
    Goal_Set(1, GOAL_Anim, 'StruckInTheDark', 5, , , , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'NeverHeard', 4, , , , , 'TalkStNmFd1_TkCm03', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TimedTheirFire', 3, , , , , 'TalkStNmFd1_TkEg03', false, , , , , true, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'BodiesDropped', 2, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Struck_listen', 5, , , , , 'TalkStNmFd1List02', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'NeverHeard_listen', 4, , , , , 'TalkStNmFd1List03', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Timed_listen', 3, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Bodies_listen', 2, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_08Hec', 1, , , 0, false);
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_CnvWeather", "Note_0014L");
    Sleep(0.5);
    Log("");
    Goal_Set(2, GOAL_Anim, 'USurvived', 3, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'USurvived_listen', 3, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_09Rub', 2, , , 0, false);
    Sleep(0.5);
    Log("");
    Goal_Set(1, GOAL_Anim, 'WomenChildren', 6, , , , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'NotButchers', 5, , , , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'SinceThatNight', 4, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Women_listen', 6, , , , , 'TalkStNmFd1List02', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Not_listen', 5, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Since_listen', 4, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_10Hec', 1, , , 0, false);
    Sleep(0.5);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Listen4', 5, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Talk4', 5, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_11Rub', 2, , , 0, false);
    Sleep(0.5);
    Log("");
    Goal_Set(1, GOAL_Anim, 'NotButchers', 7, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WeaponFear', 6, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Butchers_listen', 6, , , , , 'TalkStNmFd1List01', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_060_12Hec', 1, , , 0, false);
    EndConversation(false);
ExitLookout:
    ResetGoals(1, '');
    ResetGoals(2, '');
SkipConversation:
    Log("Go on to Ignacio's waiting anims");
    Log("");
Anim_Ignacio:
    Log("*********************** Looping wait animations of Ignacio ***********************");
    Goal_Default(1, GOAL_Wait, 'WaitBuffer', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'WaitStNmFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Jump('Move');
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
    JumpRandom('SickySicky', 0.26, 'Normal', 0.50, 'Sleepy', 0.60, 'Move', 0.77, 'Look', 1.00);
FinishWait:
    End();
    Log("");
SickySicky:
    Log("Waiting Anims where NPC acts sick.");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('Cough', 0.20, 'CoughTwice', 0.40, 'Sneeze', 0.60, 'RubEyes', 0.80, 'Restart', 1.00);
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
    JumpRandom('Wet', 0.26, 'Rain', 0.52, 'Scratch', 0.67, 'Shift', 0.82, 'Restart', 1.00);
Wet:
    Goal_Set(1, GOAL_Anim, 'Wet', 1, , , , , 'WetIStNmSp1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'FailureRecovery', 'Wet');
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
    Sleep(1 + FRand() * (3 - 1));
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
    Goal_Set(1, GOAL_Wait, 'Loc1', 1, Vect(834.578430, 40.618523, 842.335510), , 'IgnacioWait1', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc1');
    Jump('Restart');
Location2:
    Goal_Set(1, GOAL_Wait, 'Loc2', 1, Vect(802.723999, -542.330322, 842.310364), , 'IgnacioWait2', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc2');
    Jump('Restart');
Location3:
    Goal_Set(1, GOAL_Wait, 'Loc3', 1, Vect(1216.599487, 391.723907, 846.293396), , 'IgnacioWait3', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'FailureRecovery', 'Loc3');
    Jump('Restart');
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
    Log("CnvWeather: Wait for goal has failed.  Try to restart the pattern when conditions are acceptable...");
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

