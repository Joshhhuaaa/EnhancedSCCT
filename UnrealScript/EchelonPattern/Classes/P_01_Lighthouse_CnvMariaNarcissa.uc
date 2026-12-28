//=============================================================================
// P_01_Lighthouse_CnvMariaNarcissa
//=============================================================================
class P_01_Lighthouse_CnvMariaNarcissa extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int PopupPoppedup;
var int RadioConversationComplete;
var int RadioGuyCombat;
var int RadioGuySearched;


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

    strOutput = strOutput @ "PopupPoppedup =" @ PopupPoppedup $ "LINE_BREAK";
    strOutput = strOutput @ "RadioConversationComplete =" @ RadioConversationComplete $ "LINE_BREAK";
    strOutput = strOutput @ "RadioGuyCombat =" @ RadioGuyCombat $ "LINE_BREAK";
    strOutput = strOutput @ "RadioGuySearched =" @ RadioGuySearched $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceTechnician2')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'XLGHRadio3')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    PopupPoppedup = 0;
    RadioConversationComplete = 0;
    RadioGuyCombat = 0;
    RadioGuySearched = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles the radio conversation between the Maria Narcissa and the Lighthouse tech.");
MariaNarcissaRestart:
    Log("Restarts from scratch the Maria Narcissa Conversation.  Waits for the NPC to sit down first.");
    CheckVariables(PopupPoppedup, PEDOT_Equal, 1, 'loop');
    ChangeVariableValue(PopupPoppedup, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_01_Lighthouse", "P_01_Lighthouse_CnvMariaNarcissa", "POPUPMESSAGE_0017", false, false);
loop:
    Sleep(2);
    CheckNPCState(1, 'MariaNarcissaConv', NPCState_InChair);
    Jump('loop');
MariaNarcissaConv:
    Log("Begin radio conversation with the Maria Narcissa.  ");
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioDestroyed, PEDOT_Equal, 1, 'RadioEnd');
    CheckVariables(RadioConversationComplete, PEDOT_Equal, 1, 'RadioEnd');
    CheckVariables(V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, PEDOT_Equal, 1, 'RadioEnd');
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
RadioLoop:
    Goal_Set(1, GOAL_Anim, 'PushButton', 3, , , , , 'MicrSiNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Talk', 2, , , , , 'MicrSiNmTk0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'UnPushButton', 1, , , , , 'MicrSiNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_01Zom', 1, , , 0, false);
    CheckVariables(V01_Lighthouse(Level.VarObject).gTriggerMariaNarcissa, PEDOT_NotEqual, 0, 'StartForReal');
    Sleep(1.5 + FRand() * (4 - 1.5));
    Jump('RadioLoop');
StartForReal:
    Log("Begin the radio conversation for real.");
	LatentPlaySound(0, Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_02Rad', SLOT_Voice);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioConversationProgress, 1, PEDVMT_SetTo);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gGrimMariaNarcissaNoted, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, 'PushButton', 3, , , , , 'MicrSiNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Talk', 2, , , , , 'MicrSiNmPs0', false, , , , , false, true, , false, , , , None, 3, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'UnPushButton', 1, , , , , 'MicrSiNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_03Zom', 1, , , 0, false);
    Jump('ConvFinish');
    Log("Create Branches here.");
Search:
    Log("Below gets played if tech interrupted by search");
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioDestroyed, PEDOT_Equal, 1, 'RadioEndConv');
    Goal_Set(1, GOAL_Anim, 'PushButton', 3, , , , , 'MicrSiNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Talk', 2, , , , , 'MicrSiNmPs0', false, , , , , false, true, , false, , , , None, 5, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'UnPushButton', 1, , , , , 'MicrSiNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_04Zom', 1, , , 0, false);
	LatentPlaySound(0, Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_05Rad', SLOT_Voice);
    Goal_Set(1, GOAL_Anim, 'PushButton', 3, , , , , 'MicrSiNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Talk', 2, , , , , 'MicrSiNmTk0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'UnPushButton', 1, , , , , 'MicrSiNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_06Zom', 1, , , 0, false);
    Jump('ConvFinish');
Attack:
    Log("Below gets played if tech interrupted by an attack");
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioDestroyed, PEDOT_Equal, 1, 'RadioEndConv');
    Goal_Set(1, GOAL_Anim, 'PushButton', 3, , , , , 'MicrSiNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Talk', 2, , , , , 'MicrSiNmPs0', false, , , , , false, true, , false, , , , None, 5, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'UnPushButton', 1, , , , , 'MicrSiNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_07Zom', 1, , , 0, false);
	LatentPlaySound(0, Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_08Rad', SLOT_Voice);
    Goal_Set(1, GOAL_Anim, 'PushButton', 3, , , , , 'MicrSiNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Talk', 2, , , , , 'MicrSiNmPs0', false, , , , , false, true, , false, , , , None, 5, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'UnPushButton', 1, , , , , 'MicrSiNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_09Zom', 1, , , 0, false);
    CheckNPCState(1, 'RadioEnd', NPCState_Dead);
    CheckNPCState(1, 'RadioEnd', NPCState_Unconscious);
    CheckNPCState(1, 'RadioEnd', NPCState_Grabbed);
    CheckNPCState(1, 'RadioEnd', NPCState_InAttack);
    CheckNPCState(1, 'RadioEnd', NPCState_InSearch);
	LatentPlaySound(0, Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_10Rad', SLOT_Voice);
    Goal_Set(1, GOAL_Anim, 'PushButton', 3, , , , , 'MicrSiNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Talk', 2, , , , , 'MicrSiNmTk0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'UnPushButton', 1, , , , , 'MicrSiNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_11Zom', 1, , , 0, false);
	LatentPlaySound(0, Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_12Rad', SLOT_Voice);
    Goal_Set(1, GOAL_Anim, 'PushButton', 3, , , , , 'MicrSiNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Talk', 2, , , , , 'MicrSiNmPs0', false, , , , , false, true, , false, , , , None, 5, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'UnPushButton', 1, , , , , 'MicrSiNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_13Zom', 1, , , 0, false);
ConvFinish:
    CheckNPCState(1, 'RadioEndConv', NPCState_Dead);
    CheckNPCState(1, 'RadioEndConv', NPCState_Unconscious);
    CheckNPCState(1, 'RadioEndConv', NPCState_Grabbed);
    CheckNPCState(1, 'RadioEndConv', NPCState_InAttack);
    CheckNPCState(1, 'RadioEndConv', NPCState_InSearch);
	LatentPlaySound(0, Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_14Rad', SLOT_Voice);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioConversationProgress, 1, PEDVMT_SetTo);
    SendPatternEvent('Communications', 'GrimRadioHeard1');
    Goal_Set(1, GOAL_Anim, 'PushButton', 3, , , , , 'MicrSiNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Talk', 2, , , , , 'MicrSiNmPs0', false, , , , , false, true, , false, , , , None, 3, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'UnPushButton', 1, , , , , 'MicrSiNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_15Zom', 1, , , 0, false);
	LatentPlaySound(0, Sound'SCX_Voice_01LightHouse.Play_CNV_01_030_16Rad', SLOT_Voice);
RadioEndConv:
    EndConversation(false);
    SendPatternEvent('Communications', 'GrimRadioHeard');
    ChangeVariableValue(RadioConversationComplete, 1, PEDVMT_SetTo);
    Jump('Start_SittingAnims');
RadioEnd:
    End();
RadioGuySearches:
    Log("Called when the radio guy goes on a search.");
    CheckVariables(RadioConversationComplete, PEDOT_Equal, 1, 'Skip');
    CheckVariables(V01_Lighthouse(Level.VarObject).gGrimMariaNarcissaNoted, PEDOT_Equal, 0, 'Skip');
    SendPatternEvent('Communications', 'GrimRadioHeardDelay');
    End();
RadioGuyAttacks:
    Log("Called when the radio guy goes on a shooting spree.  Without a gun...");
    CheckVariables(RadioConversationComplete, PEDOT_Equal, 1, 'Skip');
    CheckVariables(V01_Lighthouse(Level.VarObject).gGrimMariaNarcissaNoted, PEDOT_Equal, 0, 'Skip');
    SendPatternEvent('Communications', 'GrimRadioHeardLongDelay');
    End();
RadioGuyPostSearch:
    Log("Called when the radio guy finishes a search.");
    CheckVariables(RadioConversationComplete, PEDOT_Equal, 1, 'SitDownLoop');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioConversationProgress, PEDOT_Equal, 0, 'MariaNarcissaRestart');
loop1:
    Sleep(2);
    CheckNPCState(1, 'Search', NPCState_InChair);
    Jump('loop1');
    End();
RadioGuyPostAttack:
    Log("Called when the radio guy finishes his attack.  ");
    CheckVariables(RadioConversationComplete, PEDOT_Equal, 1, 'SitDownLoop');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioConversationProgress, PEDOT_Equal, 0, 'MariaNarcissaRestart');
loop2:
    Sleep(2);
    CheckNPCState(1, 'Attack', NPCState_InChair);
    Jump('loop2');
Skip:
    End();
    Log("");
    Log("Handles the sitting/waiting animations for Jorge, the guy sitting in the keep.");
Start_SittingAnims:
    Log("Wait for the NPC to sit down, then start changing his anims.");
SitDownLoop:
    Sleep(2);
    CheckNPCState(1, 'StartDeskSit', NPCState_InChair);
    Jump('SitDownLoop');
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
InterruptSittingSequence:
    Log("Interrupting sitting sequence in pre-search");
    End();
PEDEnd:
    End();
}

