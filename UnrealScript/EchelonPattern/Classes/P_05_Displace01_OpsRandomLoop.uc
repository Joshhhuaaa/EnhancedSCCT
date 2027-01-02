//=============================================================================
// P_05_Displace01_OpsRandomLoop
//=============================================================================
class P_05_Displace01_OpsRandomLoop extends EPattern;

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
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceTechnician3')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject42')
            SoundActors[0] = A;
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
    Log("LISTENING TO RADIO");
CancelBehavior:
    ResetGoals(1, '');
    CheckAlertLevel(0, 'AlarmWait');
    Goal_Set(1, GOAL_Wait, 'GotoRadio', 9, Vect(-714.190979, -4771.468750, -1524.020508), , 'OfficeLoungeRadioPoint', , , , 0.1, MOVE_StandWalk, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 1.000000);
    WaitForGoal(GOAL_Wait, 1, 'CancelBehavior', 'GotoRadio');
    CheckVariables(V05_Displace01(Level.VarObject).RadioDestroy, PEDOT_Equal, 1, 'GotoChair');
    Goal_Set(1, GOAL_Anim, 'Think', 8, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'CancelBehavior', 'Think');
    Goal_Set(1, GOAL_Anim, 'Crouch', 7, , , , , 'InvStNmCr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'CancelBehavior', 'Crouch');
    Goal_Set(1, GOAL_Anim, 'Press', 6, , , , , 'InvCrNmCS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'CancelBehavior', 'Press');
    Goal_Set(1, GOAL_Anim, 'Stand', 5, , , , , 'InvCrNmSt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'StopThink', 4, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    SendUnrealEvent('LoungeRadio', 'Activate');
    End();
FootTap:
    Log("NPC listens to music");
    Goal_Default(1, GOAL_Wait, 'MusListen', 1, Vect(-714.190979, -4771.468750, -1524.020508), , 'OfficeLoungeRadioPoint', , 'MusiStNmNt1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
NewsWait:
    Log("NPC listening to ODell snippet");
    Goal_Set(1, GOAL_Anim, 'Think', 8, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, 'CancelBehavior', 'Think');
    Goal_Default(1, GOAL_Wait, 'NewsListen', 1, Vect(-714.190979, -4771.468750, -1524.020508), , 'OfficeLoungeRadioPoint', , 'InvStNmTh0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
NewsStop:
    Log("NPC finishes listening to ODell snippet");
    Goal_Set(1, GOAL_Anim, 'Think', 9, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    End();
AlarmWait:
    Log("NPC goes into guard mode");
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-302.138550, -4639.069336, -1523.987061), , 'CoffeWait', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
    Log("Sitting down");
GotoChair:
    Log("The radio is destroyed so the npc goes to sit in the sofa");
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-820.000000, -5128.000000, -1497.000000), , 'EChair', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Start_SittingAnims:
    Log("Wait for the NPC to sit down, then start changing his anims.");
loop:
    Sleep(2);
    CheckNPCState(1, 'EE_LeanForward', NPCState_InChair);
    Jump('loop');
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
CC_to_DD:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittCCNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'CC_to_DD', 1, , , , , 'SittCDNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'CC_to_DD');
    Jump('LC_Back');
    Log("");
DD_LegsCrossed:
    Log("Sitting poses where the NPC leans back with his legs crossed (DD).");
    Sleep(10 + FRand() * (30 - 10));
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
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittDDNmDD0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'DD_to_EE', 1, , , , , 'SittDENmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'DD_to_EE');
    Jump('LF_HandsFolded');
DD_to_CC:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittDDNmAA0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'DD_to_CC', 1, , , , , 'SittCDNmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'DD_to_CC');
    Jump('LeanBHandsFolded');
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
EE_to_DD:
    Goal_Set(1, GOAL_Anim, 'Transition', 2, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'EE_to_DD', 1, , , , , 'SittDENmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'EE_to_DD');
    Jump('LC_Straight');
    Log("");
Stop_Sitting:
    End();
PEDEnd:
    End();
}

