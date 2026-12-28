//=============================================================================
// P_01_Lighthouse_NPCControl2
//=============================================================================
class P_01_Lighthouse_NPCControl2 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_NpcFoley.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int BlowTorchBlowing;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('HoracioDead');
            else if (TriggerActor == Members[3])
                EventJump('WelderInterrupt');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('HoracioDead');
            else if (TriggerActor == Members[3])
                EventJump('WelderInterrupt');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "BlowTorchBlowing =" @ BlowTorchBlowing $ "LINE_BREAK";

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
        if (P.name == 'EBruceMorgenholt0')
            Members[2] = P.controller;
        if (P.name == 'EPeoplesVoiceTechnician0')
            Members[3] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier10')
            Members[4] = P.controller;
        if (P.name == 'EPeoplesVoiceTechnician1')
            Members[5] = P.controller;
        if (P.name == 'ELambert0')
            Members[6] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EPeoplesVoiceTechnician0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    BlowTorchBlowing = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("More NPC controlling patterns.");
Ding:
    Log("Ding!");
    End();
    Log("");
HoracioPreSearch:
    Log("Plays the animations and resets things when Horacio goes on Search - Horacio drops the tazers, and morgenholt goes into his relaxed position");
    CheckVariables(V01_Lighthouse(Level.VarObject).gTortureFinished, PEDOT_Equal, 1, 'StopPreSearchAttack');
    SendPatternEvent('IntTorture', 'TechGetsOutOfTortureDelay');
    Goal_Set(1, GOAL_Anim, 'IDTransition', 9, , , , , 'LC01StNmNt0_Horatio_End', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(2, '');
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, PEDOT_Equal, 0, '_skipMorgenholtFinish');
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, PEDOT_Equal, 2, '_morgenholtdeadfinish');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 0, PEDVMT_SetTo);
    Log("set morgenholt torturing to 0");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gTortureFinished, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Anim, 'IDTransition', 9, , , , , 'LC01StNmNt0_Morgen_TortureEnd', false, , , , , false, true, , false, , , , None, 1, , 0.5, , , false);
    Jump('_skipMorgenholtFinish');
_morgenholtdeadfinish:
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 0, PEDVMT_SetTo);
    Log("set morgenholt torturing to 0");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gTortureFinished, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Anim, 'IDTransition', 9, , , , , 'LC01StNmNt0_Morgen_TortureLast', false, , , , , false, true, , false, , , , None, 1, , 0.5, , , false);
    Goal_Set(2, GOAL_Anim, 'TortureLastPose', 1, , , , , 'LC01StNmNt0_Morgen_TorturePose', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
_skipMorgenholtFinish:
    Sleep(1);
    WaitForGoal(GOAL_Anim, 1, , 'IDTransition');
    ResetGoals(1, '');
StopPreSearchAttack:
    End();
HoracioPreAttack:
    Log("Plays the animations and resets things when Horacio goes on Attack");
    CheckVariables(V01_Lighthouse(Level.VarObject).gTortureFinished, PEDOT_Equal, 1, 'StopPreSearchAttack');
    SendPatternEvent('IntTorture', 'TechGetsOutOfTortureDelay');
    ResetGoals(2, '');
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, PEDOT_Equal, 0, '_skipMorgenholtFinish_attack');
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, PEDOT_Equal, 2, '_morgenholtdeadfinish_attack');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 0, PEDVMT_SetTo);
    Log("set morgenholt torturing to 0");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gTortureFinished, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Anim, 'IDTransition', 9, , , , , 'LC01StNmNt0_Morgen_TortureEnd', false, , , , , false, true, , false, , , , None, 1, , 0.5, , , false);
    Jump('_skipMorgenholtFinish_attack');
_morgenholtdeadfinish_attack:
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 0, PEDVMT_SetTo);
    Log("set morgenholt torturing to 0");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gTortureFinished, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Anim, 'IDTransition', 9, , , , , 'LC01StNmNt0_Morgen_TortureLast', false, , , , , false, true, , false, , , , None, 1, , 0.5, , , false);
    Goal_Set(2, GOAL_Anim, 'TortureLastPose', 1, , , , , 'LC01StNmNt0_Morgen_TorturePose', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
_skipMorgenholtFinish_attack:
    Sleep(1);
    End();
HoracioDead:
    Log("Resets Morgenholt if Horacio dies or goes unconscious when Horacio is torturing him.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gTortureFinished, PEDOT_Equal, 1, 'StopPreSearchAttack');
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, PEDOT_Equal, 0, 'StopPreSearchAttack');
    ResetGoals(2, '');
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, PEDOT_Equal, 2, '_morgenholtdeadfinish_dead');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 0, PEDVMT_SetTo);
    Log("set morgenholt torturing to 0");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gTortureFinished, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Anim, 'IDTransition', 9, , , , , 'LC01StNmNt0_Morgen_TortureEnd', false, , , , , false, true, , false, , , , None, 1, , 0.5, , , false);
    Jump('StopPreSearchAttack');
_morgenholtdeadfinish_dead:
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, 0, PEDVMT_SetTo);
    Log("set morgenholt torturing to 0");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gTortureFinished, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Anim, 'IDTransition', 9, , , , , 'LC01StNmNt0_Morgen_TortureLast', false, , , , , false, true, , false, , , , None, 1, , 0.5, , , false);
    Goal_Set(2, GOAL_Anim, 'TortureLastPose', 1, , , , , 'LC01StNmNt0_Morgen_TorturePose', true, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    End();
MorgenholtShotReact:
    Log("Morgenholt has been shot.  NPCs around him react to this.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gTortureFinished, PEDOT_Equal, 1, 'SkipUpdate');
    SendAIEvent(1, AI_BACKUP_ATTACK,);
    SendAIEvent(4, AI_BACKUP_ATTACK,);
    CheckVariables(V01_Lighthouse(Level.VarObject).gTechInSWTower, PEDOT_Equal, 1, 'SkipUpdate');
    SendAIEvent(5, AI_BACKUP_ATTACK,);
    End();
    Log("");
    Log("Welder in Lookout animations.  These were separated from the speech pattern (CnvWelderTech) to ensure that the animations and triggering of the special effect are not put out of sync by the speech.");
WelderAnims1:
    Log("Plays Leandros first set of animations, and triggers the welding effect at the correct time.");
    Goal_Set(3, GOAL_Anim, 'ScratchHead', 9, , , , , 'FixxStNmSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'Discouraged', 7, , , , , 'FixxStNmDi0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'Crouch', 5, , , , , 'FixxStTrCr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'Wonder2', 4, , , , , 'FixxCrNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'CrouchToTool', 3, , , , , 'FixxCrTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'GrabTool', 2, , , 'BlowTorch', , 'FixxCrBtTk0', false, , , , , false, true, , true, , , , None, 1, 'Tag_BlowTorch_NPC', 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'Fix1', 1, , , , , 'FixxCrBtCy0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 3, 'WelderInterrupt', 'GrabTool');
    CheckVariables(V01_Lighthouse(Level.VarObject).gWelderGone, PEDOT_Equal, 1, 'WelderInterrupt');
    SendUnrealEvent('MachineShopEmitter');
    Log("Effect triggered On");
    SendUnrealEvent('BlowtorchLightController', 'Activate');
    Log("Light triggered On");
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Play_Sfx_MetalSolder_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    ChangeVariableValue(BlowTorchBlowing, 1, PEDVMT_SetTo);
    End();
WelderAnims2:
    Log("Plays Leandros second set of animations, and triggers the welding effect at the correct time.");
    ResetGoals(3, '');
    CheckVariables(V01_Lighthouse(Level.VarObject).gWelderGone, PEDOT_Equal, 1, 'WelderInterrupt');
    SendUnrealEvent('MachineShopEmitter');
    Log("Effect triggered Off");
    SendUnrealEvent('BlowtorchLightController', 'Deactivate');
    Log("Light triggered Off");
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Stop_MetalSolder', SLOT_SFX);
    ChangeVariableValue(BlowTorchBlowing, 0, PEDVMT_SetTo);
    Goal_Set(3, GOAL_Anim, 'PutAwayTool', 9, , , 'BlowTorch', , 'FixxCrBtTk0', false, , , , , true, true, , true, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'BackToCrouch', 8, , , , , 'FixxCrTkTb0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'ScratchHead', 7, , , , , 'FixxCrNmSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'CrouchToTool', 6, , , , , 'FixxCrTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'GrabTool', 5, , , 'BlowTorch', , 'FixxCrBtTk0', false, , , , , false, true, , true, , , , None, 1, 'Tag_BlowTorch_NPC', 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'Fix1', 4, , , , , 'FixxCrBtCy0', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'PutAwayTool', 3, , , 'BlowTorch', , 'FixxCrBtTk0', false, , , , , true, true, , true, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'BackToCrouch2', 2, , , , , 'FixxCrTkTb0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, 'StandUp', 1, , , , , 'FixxStTrCr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 3, 'WelderInterrupt', 'GrabTool');
    CheckVariables(V01_Lighthouse(Level.VarObject).gWelderGone, PEDOT_Equal, 1, 'WelderInterrupt');
    SendUnrealEvent('MachineShopEmitter');
    Log("Effect triggered On");
    SendUnrealEvent('BlowtorchLightController', 'Activate');
    Log("Light triggered On");
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Play_Sfx_MetalSolder_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    ChangeVariableValue(BlowTorchBlowing, 1, PEDVMT_SetTo);
    Sleep(2);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_Dead);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_Unconscious);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_Grabbed);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_InAttack);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_InSearch);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_Stressed);
    SendUnrealEvent('Plank4', 'EVENT_Detach');
    SendUnrealEvent('Plank3', 'EVENT_Detach');
    Sleep(3);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_Dead);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_Unconscious);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_Grabbed);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_InAttack);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_InSearch);
    CheckNPCState(3, 'BlowTorchTorched', NPCState_Stressed);
    SendUnrealEvent('Plank2', 'EVENT_Detach');
    SendUnrealEvent('Plank1', 'EVENT_Detach');
    Log("Use a mover to move the collision primitive that blocks the player from going through to the ziping out of the way.  Also moves the collision primitive that blocks bullets.");
    SendUnrealEvent('RemoveBlock');
    WaitForGoal(GOAL_Anim, 3, 'BlowTorchTorched', 'Fix1');
    SendUnrealEvent('MachineShopEmitter');
    Log("Effect triggered Off");
    SendUnrealEvent('BlowtorchLightController', 'Deactivate');
    Log("Light triggered Off");
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Stop_MetalSolder', SLOT_SFX);
    ChangeVariableValue(BlowTorchBlowing, 0, PEDVMT_SetTo);
WelderInterrupt:
    Log("Welder Interrupted");
    End();
BlowTorchTorched:
    Log("The blow torch has been destroyed or dropped");
    CheckVariables(BlowTorchBlowing, PEDOT_Equal, 0, 'BlowMeYouTorchOfBlowingness');
    SendUnrealEvent('MachineShopEmitter');
    SendUnrealEvent('BlowtorchLightController', 'Deactivate');
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Stop_MetalSolder', SLOT_SFX);
BlowMeYouTorchOfBlowingness:
    Log("Deactivate WelderDude");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gWelderGone, 1, PEDVMT_SetTo);
    End();
BlowTorchBoom:
    Log("The blow torch has been destroyed");
    SendUnrealEvent('Plank4', 'EVENT_Detach');
    SendUnrealEvent('Plank3', 'EVENT_Detach');
    SendUnrealEvent('Plank2', 'EVENT_Detach');
    SendUnrealEvent('Plank1', 'EVENT_Detach');
    SendUnrealEvent('RemoveBlock');
    CheckVariables(BlowTorchBlowing, PEDOT_Equal, 0, 'BlowMeYouTorchOfBloominess');
    SendUnrealEvent('MachineShopEmitter');
    SendUnrealEvent('BlowtorchLightController', 'Deactivate');
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Stop_MetalSolder', SLOT_SFX);
BlowMeYouTorchOfBloominess:
    Log("Deactivate WelderDude");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gWelderGone, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

