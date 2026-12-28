//=============================================================================
// P_01_Lighthouse_CnvMorgenholt
//=============================================================================
class P_01_Lighthouse_CnvMorgenholt extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_XXMorgenholt.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int PostDeathShocks;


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

    strOutput = strOutput @ "PostDeathShocks =" @ PostDeathShocks $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceSoldier8')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier10')
            Members[2] = P.controller;
        if (P.name == 'EPeoplesVoiceTechnician1')
            Members[3] = P.controller;
        if (P.name == 'EBruceMorgenholt0')
            Members[4] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EBruceMorgenholt0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    PostDeathShocks = 7;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles the conversations of the actors during the Morgenholt torture sequence.");
TortureLoop:
    Log("This loops a torture sequence before Sam arrives to witness the death of Morgenholt.");
    AttachObjectToBone(1, 'Tazer2', 'TazerLBone', false);
    AttachObjectToBone(1, 'Tazer1', 'TazerRBone', false);
    SendUnrealEvent('Morgenholt', 'NoHearing');
    SendUnrealEvent('Morgenholt', 'EyesClosed');
    Goal_Set(1, GOAL_Wait, 'HoracioWaits1', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'LC01StNmNt0_Horatio_TorturePose', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'SaulWaits', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, 'EduardoWaits', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(4, GOAL_Wait, 'MorgenholtDefault', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'LC01StNmNt0_Morgen_TorturePose', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
TortureInnerLoop:
    Goal_Set(1, GOAL_Anim, 'Shock', 3, , , , , 'LC01StNmNt0_Horatio_Torture', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'Shocked', 4, , , , , 'LC01StNmNt0_Morgen_Torture', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'ShockedEnd', 3, , , , , 'LC01StNmNt0_Morgen_TortureEnd', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, 'HoracioWaits2', 2, Vect(0.000000, 0.000000, 0.000000), , , , 'LC01StNmNt0_Horatio_TorturePose', , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(4, GOAL_Wait, 'MorgenholtWaits', 2, Vect(0.000000, 0.000000, 0.000000), , , , 'LC01StNmNt0_Morgen_TorturePose', , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 1, PEDVMT_SetTo);
    SendPatternEvent('IntTortureGuard', 'FlickerLights');
	LatentPlaySound(0, Sound'SCX_Voice_XXMorgenholt.Play_Random_CNV_01_010_05Mor', SLOT_Voice, 0.0f, FADE_LINEAR, 80.0f, true);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 0, PEDVMT_SetTo);
    WaitForGoal(GOAL_Wait, 1, , 'HoracioWaits');
    WaitForGoal(GOAL_Wait, 4, , 'MorgenholtWaits');
    CheckVariables(V01_Lighthouse(Level.VarObject).gStartTorture, PEDOT_Equal, 1, 'MorgenholtTortureConv');
    Sleep(0 + FRand() * (2 - 0));
    Log("waited, reloop");
    Jump('TortureInnerLoop');
MorgenholtTortureConv:
    Log("Start the Morgenholt Torture conversation");
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    ResetGoals(4, '');
    Goal_Set(1, GOAL_Wait, 'TorturePos', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'LC01StNmNt0_Horatio_TorturePose', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'SaulWaits', 1, Vect(0.000000, 0.000000, 0.000000), 'Morgenholt', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(3, GOAL_Wait, 'EduardoWaits', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(4, GOAL_Wait, 'TorturedPos', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'LC01StNmNt0_Morgen_TorturePose', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'transtotalk', 4, , , , , 'LC01StNmNt0_Horatio_TranToTalk', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'dont_listen', 3, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'dont_listen2', 2, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'dont', 3, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'enough', 2, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_01Edu', 3, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'hadenough', 5, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'stopstalking', 4, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'had_listen', 3, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'had_listen', 3, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_02Hor', 1, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'talking_listen', 5, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'talking', 4, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_03Edu', 3, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'faking', 7, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'transtotorture', 6, , , , , 'LC01StNmNt0_Horatio_TranToTalk', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'faking_listen', 4, , , , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_04Hor', 1, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Log("Horacio gives Morgenholt a shock.");
    WaitForGoal(GOAL_Anim, 1, , 'transtotorture');
    Goal_Set(1, GOAL_Anim, 'Shock', 8, , , , , 'LC01StNmNt0_Horatio_Torture', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'ShockWait', 7, , , , , 'LC01StNmNt0_Horatio_TorturePose', false, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'Shocked', 4, , , , , 'LC01StNmNt0_Morgen_Torture', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'ShockedEnd', 3, , , , , 'LC01StNmNt0_Morgen_TortureLast', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'ShockedWait', 2, , , , , 'LC01StNmNt0_Morgen_DeadPose', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 1, PEDVMT_SetTo);
    Log("Big torture flicker lights");
    SendPatternEvent('IntTortureGuard', 'FlickerLights');
	LatentPlaySound(0, Sound'SCX_Voice_XXMorgenholt.Play_Random_CNV_01_010_05Mor', SLOT_Voice, 0.0f, FADE_LINEAR, 80.0f, true);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 0, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, 'TorturePos', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'LC01StNmNt0_Horatio_TorturePose', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    SendPatternEvent('SamProgress', 'SamWitnessTorture');
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'transtotalk', 3, , , , , 'LC01StNmNt0_Horatio_TranToTalk', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'Jesus', 4, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_06Edu', 3, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Listening', 2, , , , , 'TalkStNmFd1List02', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'sifaking', 4, , , , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'faking_listen', 4, , , , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_07Sau', 2, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(3, GOAL_Anim, 'lumpofcoal', 5, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_08Edu', 3, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'morejuice', 3, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_09Hor', 1, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'maximum', 5, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_10Sau', 2, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'what', 4, , , , , 'TalkStNmFd1_TkCm02', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(1);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_11Hor', 1, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'anotherbat', 5, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_12Sau', 2, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'hehheh', 9, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'amigo', 8, , , , , 'TalkStNrFd1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'anotherbat', 7, , , , , 'TalkStNrFd1Nt_1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'waitaminute', 6, , , , , 'TalkStNrFd1', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_13Hor', 1, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'earslisten', 5, , , , , 'TalkStNmFd1List02', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'earssmoking', 5, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_14Sau', 2, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(3, GOAL_Anim, 'JesusIll', 1, , , , , 'FixxStNmDi0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_15Edu', 3, , , 0, false);
    Log("Technician leaves to back up data.");
    SendPatternEvent('IntTorture', 'TechGetsOutOfTorture');
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'hesdead', 6, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_16Sau', 2, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_CnvMorgenholt", "Note_0022L");
    Log("");
    Goal_Set(1, GOAL_Anim, 'besure', 8, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'transtotorture2', 7, , , , , 'LC01StNmNt0_Horatio_TranToTalk', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'torturepose', 6, , , , , 'LC01StNmNt0_Horatio_TorturePose', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_17Hor', 1, , , 0, false);
    EndConversation(false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'walk', 7, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_18Sau', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(2, '');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, 'TorturePos', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'LC01StNmNt0_Horatio_TorturePose', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Log("Member 1 continues to give Morgenholt shocks (Loop)");
LoopyDoopy:
    Goal_Set(1, GOAL_Anim, 'Shock', 2, , , , , 'LC01StNmNt0_Horatio_TortureDead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'Shocked', 2, , , , , 'LC01StNmNt0_Morgen_TortureDead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 2, PEDVMT_SetTo);
    Log("flicking lights post torture");
    SendPatternEvent('IntTortureGuard', 'FlickerLights');
	LatentPlaySound(0, Sound'SCX_Voice_XXMorgenholt.Play_random_Sfx_torture', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 0, PEDVMT_SetTo);
    WaitForGoal(GOAL_Anim, 1, , 'Shock');
    WaitForGoal(GOAL_Anim, 4, , 'Shocked');
    ChangeVariableValue(PostDeathShocks, 1, PEDVMT_DecreaseBy);
    CheckVariables(PostDeathShocks, PEDOT_Equal, 1, 'StopTorturing');
    CheckNPCState(1, 'StopTorturing', NPCState_Dead);
    CheckNPCState(1, 'StopTorturing', NPCState_Unconscious);
    CheckNPCState(1, 'StopTorturing', NPCState_Grabbed);
    CheckNPCState(1, 'StopTorturing', NPCState_InAttack);
    CheckNPCState(1, 'StopTorturing', NPCState_InSearch);
    CheckNPCState(1, 'StopTorturing', NPCState_Stressed);
    Jump('LoopyDoopy');
    End();
StopTorturing:
    Log("Stop torturing the poor guy!");
    Goal_Set(1, GOAL_Anim, 'finishtorture', 9, , , 'Tazer1', , 'LC01StNmNt0_Horatio_End', false, , , , , false, true, , true, , , , None, 1, , 0.2, , , false);
    Sleep(1);
    AttachObjectToBone(1, 'Tazer2', '', true);
    SendUnrealEvent('Tazer2', 'EVENT_Detach');
    WaitForGoal(GOAL_Anim, 1, , 'finishtorture');
    ResetGoals(4, '');
    ResetGoals(1, '');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gTortureFinished, 1, PEDVMT_SetTo);
    Log("Move to the radio and turn it on.");
    Goal_Set(1, GOAL_Wait, 'ToRadio', 4, Vect(8025.637207, -3736.000000, 574.000000), , 'RadioOnPoint', , , , 1, MOVE_StandWalk, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Anim, 'RadioOn', 3, , , , , 'ButnStNmFd1_Wais', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'ToRadio');
    SendUnrealEvent('TortureRadio', 'Toggle');
    WaitForGoal(GOAL_Anim, 1, , 'RadioOn');
    ResetGoals(1, '');
    Jump('Start_SittingAnims');
    End();
    Log("Loops to attract the player to the event.");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Log("split 4 ways");
    Log("Morgenholt:  Aaaarrrrggghhhhh");
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_90Mor', 4, , , 0, false);
    Log("Morgenholt: Eeeehuuuh.... eehhehuuehh");
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_91Mor', 4, , , 0, false);
    Speech(Localize("P_01_Lighthouse_CnvMorgenholt", "Speech_0017L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_92Hor', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_CnvMorgenholt", "Speech_0018L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_CNV_01_010_93Sau', 2, 0, , 0, false);
    EndConversation(false);
TheEnd:
    End();
    Log("");
OCP_Interrupt:
    Log("Handles interrupting the torture sequence if the big spotlight is OCP'd");
    CheckVariables(V01_Lighthouse(Level.VarObject).gTortureFinished, PEDOT_Equal, 1, 'TheEnd');
    SendPatternEvent('IntTorture', 'TechGetsOutOfTorture');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Anim, 'finishtorture', 9, , , 'Tazer1', , 'LC01StNmNt0_Horatio_End', false, , , , , false, true, , true, , , , None, 1, , 0.2, , , false);
    Sleep(1);
    AttachObjectToBone(1, 'Tazer2', '', true);
    SendUnrealEvent('Tazer1', 'EVENT_Detach');
    SendUnrealEvent('Tazer2', 'EVENT_Detach');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gTortureFinished, 1, PEDVMT_SetTo);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 0, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, 'LkRight', 8, , , , , , false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Hmmm', 7, , , , , 'WaitStNmFd1_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, 'BlockDoor', 6, Vect(7905.687012, -4249.110840, 583.099976), , 'BlockDoorPoint', , , , 1, MOVE_NotSpecified, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.490000);
    Goal_Set(1, GOAL_Anim, 'LookIn', 5, , , , , 'LookStNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'LookClose', 4, , , , , 'LookStNmFB1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, 'WaitSomeMore', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , 10, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'WaitSomeMore');
    ResetGoals(1, '');
    End();
    Log("");
    Log("Handles the sitting/waiting animations for Jorge, the guy sitting in the keep.");
Start_SittingAnims:
    Log("Wait for the NPC to sit down, then start changing his anims.");
loop:
    Sleep(2);
    CheckNPCState(1, 'StartDeskSit', NPCState_InChair);
    Jump('loop');
StartDeskSit:
    Log("Pause, then transition from the desk sit pose to the sitting poses.");
    Sleep(5 + FRand() * (20 - 5));
    Goal_Set(1, GOAL_Anim, 'Desk_to_AA', 1, , , , , 'OrdiSiPsATr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Desk_to_AA');
    Jump('StraightBack');
AA_StraightBack:
    Log("Sitting poses where the NPC has a straight back (AA).");
    Sleep(5 + FRand() * (30 - 5));
    ResetGoals(1, '');
    JumpRandom('StraightBack', 0.19, 'StraightStraight', 0.38, 'StraightLeftShoulder', 0.57, 'StraightHandsFolded', 0.76, 'AA_Transitions', 1.00);
StraightBack:
    Goal_Set(1, GOAL_Anim, 'Back', 1, , , , , 'SittAANmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('AA_StraightBack');
StraightStraight:
    Goal_Set(1, GOAL_Anim, 'Straight', 1, , , , , 'SittAANmBB0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('AA_StraightBack');
StraightLeftShoulder:
    Goal_Set(1, GOAL_Anim, 'LeftShoulder', 1, , , , , 'SittAANmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('AA_StraightBack');
StraightHandsFolded:
    Goal_Set(1, GOAL_Anim, 'HandsFolded', 1, , , , , 'SittAANmDD0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('AA_StraightBack');
    Log("");
    Log("In all cases with transitions, the pose to go to is the 'nearest' pose to the next section.  ");
    Log("For example, in transitioning from poses AA to BB, you start in pose AADD (the last AA pose), transition, then go to pose BBAA (the first BB pose).  ");
    Log("Similarily to transition from poses DD to CC, you start in pose DDAA (the first DD pose), transition in reverse, then go to pose CCCC (the last CC pose).");
AA_Transitions:
    JumpRandom('AA_to_BB', 0.55, 'AA_to_EE', 1.00, , , , , ,);
AA_to_BB:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittAANmDD0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AA_to_BB', 1, , , , , 'SittABNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AA_to_BB');
    Jump('RelaxedBack');
AA_to_EE:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittAANmAA0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AA_to_EE', 1, , , , , 'SittEANmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AA_to_EE');
    Jump('LF_LeftShoulder');
    Log("");
BB_RelaxedBack:
    Log("Sitting poses where the NPC has a relaxed back (BB).");
    Sleep(10 + FRand() * (30 - 10));
    ResetGoals(1, '');
    JumpRandom('RelaxedBack', 0.19, 'RelaxedLeftShoulder', 0.38, 'RelaxedLegBack', 0.57, 'BB_to_AA', 0.76, 'BB_to_CC', 1.00);
RelaxedBack:
    Goal_Set(1, GOAL_Anim, 'RelaxedBack', 1, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('BB_RelaxedBack');
RelaxedLeftShoulder:
    Goal_Set(1, GOAL_Anim, 'RelaxedLeftShoulder', 1, , , , , 'SittBBNmBB0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('BB_RelaxedBack');
RelaxedLegBack:
    Goal_Set(1, GOAL_Anim, 'RelaxedLegBack', 1, , , , , 'SittBBNmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('BB_RelaxedBack');
    Log("");
    Log("BB_Transitions");
BB_to_AA:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'BB_to_AA', 1, , , , , 'SittABNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'BB_to_AA');
    Jump('StraightHandsFolded');
BB_to_CC:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittBBNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'BB_to_CC', 1, , , , , 'SittBCNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'BB_to_CC');
    Jump('ArmsClose');
    Log("");
CC_LeanBack:
    Log("Sitting poses where the NPC leans back with his legs straight (CC).");
    Sleep(10 + FRand() * (30 - 10));
    ResetGoals(1, '');
    JumpRandom('ArmsClose', 0.20, 'ArmsRelaxed', 0.40, 'LeanBHandsFolded', 0.60, 'CC_to_BB', 0.80, 'CC_to_DD', 1.00);
ArmsClose:
    Goal_Set(1, GOAL_Anim, 'ArmsClose', 1, , , , , 'SittCCNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('CC_LeanBack');
ArmsRelaxed:
    Goal_Set(1, GOAL_Anim, 'ArmsRelaxed', 1, , , , , 'SittCCNmBB0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('CC_LeanBack');
LeanBHandsFolded:
    Goal_Set(1, GOAL_Anim, 'HandsFolded', 1, , , , , 'SittCCNmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('CC_LeanBack');
    Log("");
    Log("CC_Transitions");
CC_to_BB:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittCCNmAA0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'CC_to_BB', 1, , , , , 'SittBCNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'CC_to_BB');
    Jump('RelaxedLegBack');
    Log("Note: When sitting behind a table, the DD animations are skipped (because they intersect with the table object.");
CC_to_EE:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittCCNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'CC_to_EE', 1, , , , , 'SittCCNmEETr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'CC_to_EE');
    Jump('LF_HandsFolded');
    Log("");
EE_LeanForward:
    Log("Sitting poses where the NPC leans forward (EE).");
    Sleep(10 + FRand() * (30 - 10));
    ResetGoals(1, '');
    JumpRandom('LF_HandsFolded', 0.18, 'LF_Relaxed', 0.36, 'LF_LeftShoulder', 0.54, 'EE_to_AA', 0.77, 'EE_to_DD', 1.00);
LF_HandsFolded:
    Goal_Set(1, GOAL_Anim, 'LF_HandsFolded', 1, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('EE_LeanForward');
LF_Relaxed:
    Goal_Set(1, GOAL_Anim, 'LF_Relaxed', 1, , , , , 'SittEENmBB0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('EE_LeanForward');
LF_LeftShoulder:
    Goal_Set(1, GOAL_Anim, 'LF_LeftShoulder', 1, , , , , 'SittEENmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('EE_LeanForward');
    Log("");
    Log("EE_Transitions");
EE_to_AA:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittEENmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'EE_to_AA', 1, , , , , 'SittEANmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'EE_to_AA');
    Jump('StraightBack');
    Log("Note: When sitting behind a table, the DD animations are skipped (because they intersect with the table object.");
EE_to_CC:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'EE_to_CC', 1, , , , , 'SittCCNmEETr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'EE_to_CC');
    Jump('LeanBHandsFolded');
PEDEnd:
    End();
}

