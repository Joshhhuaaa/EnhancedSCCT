//=============================================================================
// P_04_Penthouse_Animation_DG_Assis
//=============================================================================
class P_04_Penthouse_Animation_DG_Assis extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            EventJump('End');
            break;
        case AI_UNCONSCIOUS:
            EventJump('End');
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


    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier11')
            Members[1] = P.controller;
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
Start_Server_WaitAnims:
    Log("Handles the sitting/waiting animations for the guy sitting on the toilets in the server building");
    SendPatternEvent('Anim_2handed', 'AnimWait_Doorkick');
Start_SittingAnims:
    Log("Wait for the NPC to sit down, then start changing his anims.");
loop:
    Sleep(2);
    CheckNPCState(1, 'EE_LeanForward', NPCState_InChair);
    Jump('loop');
AA_StraightBack:
    Log("Sitting poses where the NPC has a straight back (AA).");
    Sleep(1 + FRand() * (10 - 1));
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
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittAANmDD0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'AA_to_BB', 1, , , , , 'SittABNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AA_to_BB');
    Jump('RelaxedBack');
AA_to_EE:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittAANmAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'AA_to_EE', 1, , , , , 'SittEANmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AA_to_EE');
    Jump('LF_LeftShoulder');
    Log("");
BB_RelaxedBack:
    Log("Sitting poses where the NPC has a relaxed back (BB).");
    Sleep(1 + FRand() * (10 - 1));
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
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'BB_to_AA', 1, , , , , 'SittABNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'BB_to_AA');
    Jump('StraightHandsFolded');
BB_to_CC:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittBBNmCC0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'BB_to_CC', 1, , , , , 'SittBCNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'BB_to_CC');
    Jump('ArmsClose');
    Log("");
CC_LeanBack:
    Log("Sitting poses where the NPC leans back with his legs straight (CC).");
    Sleep(1 + FRand() * (10 - 1));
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
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittCCNmAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'CC_to_BB', 1, , , , , 'SittBCNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'CC_to_BB');
    Jump('RelaxedLegBack');
CC_to_DD:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittCCNmCC0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'CC_to_DD', 1, , , , , 'SittCDNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'CC_to_DD');
    Jump('LC_Back');
    Log("");
DD_LegsCrossed:
    Log("Sitting poses where the NPC leans back with his legs crossed (DD).");
    Sleep(1 + FRand() * (10 - 1));
    ResetGoals(1, '');
    JumpRandom('LC_Back', 0.20, 'LC_HandsApart', 0.40, 'LC_LeftShoulder', 0.60, 'LC_Straight', 0.80, 'DD_Transitions', 1.00);
LC_Back:
    Goal_Set(1, GOAL_Anim, 'LC_Back', 1, , , , , 'SittDDNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('DD_LegsCrossed');
LC_HandsApart:
    Goal_Set(1, GOAL_Anim, 'LC_Foward', 1, , , , , 'SittDDNmBB0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('DD_LegsCrossed');
LC_LeftShoulder:
    Goal_Set(1, GOAL_Anim, 'LC_LeftShoulder', 1, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('DD_LegsCrossed');
LC_Straight:
    Goal_Set(1, GOAL_Anim, 'LC_Straight', 1, , , , , 'SittDDNmDD0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Jump('DD_LegsCrossed');
    Log("");
DD_Transitions:
    JumpRandom('DD_to_EE', 0.45, 'DD_to_CC', 1.00, , , , , ,);
DD_to_EE:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittDDNmDD0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DD_to_EE', 1, , , , , 'SittDENmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'DD_to_EE');
    Jump('LF_HandsFolded');
DD_to_CC:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittDDNmAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DD_to_CC', 1, , , , , 'SittCDNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'DD_to_CC');
    Jump('LeanBHandsFolded');
    Log("");
EE_LeanForward:
    Log("Sitting poses where the NPC leans forward (EE).");
    Sleep(1 + FRand() * (10 - 1));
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
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittEENmCC0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'EE_to_AA', 1, , , , , 'SittEANmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'EE_to_AA');
    Jump('StraightBack');
EE_to_DD:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'EE_to_DD', 1, , , , , 'SittDENmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'EE_to_DD');
    Jump('LC_Straight');
    Log("");
End:
    End();
    Log("");
    Log("");
PostSearch:
    Log("");
    ResetGoals(1, '');
wait:
    Goal_Default(1, GOAL_Wait, 'WaitBuffer', 2, Vect(3424.991455, 1809.279053, 5031.000488), , 'BA_ServerRoom_2', , 'WaitStNmFd1', , 10, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'WaitBuffer');
    JumpRandom('Random_1', 0.50, 'Random_2', 1.00, , , , , ,);
Random_1:
    Log("");
    JumpRandom('Anim1', 0.10, 'Anim2', 0.20, 'Anim3', 0.60, 'Anim4', 1.00, ,);
Anim1:
    Goal_Set(1, GOAL_Anim, 'Anim1', 1, , , , , 'WaitStNmFd1_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim1');
    Jump('wait');
Anim2:
    Goal_Set(1, GOAL_Anim, 'Anim2', 1, , , , , 'WaitStNmFd1_odeur', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Anim2');
    Jump('wait');
Anim3:
    Goal_Set(1, GOAL_Anim, 'Anim3', 1, , , , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Anim3');
    Jump('wait');
Anim4:
    Goal_Set(1, GOAL_Anim, 'Anim4', 1, , , , , 'WaitStNmFd1_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim4');
    Jump('wait');
    End();
Random_2:
    Log("");
    JumpRandom('Anim5', 0.45, 'Anim6', 0.90, 'anim7', 1.00, , , ,);
Anim5:
    Goal_Set(1, GOAL_Anim, 'Anim5', 1, , , , , 'WaitStNmFd1_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim5');
    Jump('wait');
Anim6:
    Goal_Set(1, GOAL_Anim, 'Anim6', 1, , , , , 'WaitStNrFd1_sleep', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Anim6');
    Jump('wait');
anim7:
    Goal_Set(1, GOAL_Anim, 'Anim7', 1, , , , , 'WaitStNrFd1_sneeze', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim7');
    Jump('wait');
    End();
PEDEnd:
    End();
}

