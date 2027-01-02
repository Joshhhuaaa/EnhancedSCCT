//=============================================================================
// P_05_Displace01_LobbySecGuard
//=============================================================================
class P_05_Displace01_LobbySecGuard extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_NpcFoley.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_ALARM:
            EventJump('InteruptedPee');
            break;
        case AI_GRABBED:
            EventJump('InteruptedPee');
            break;
        case AI_HEAR_ALARM:
            EventJump('InteruptedPee');
            break;
        case AI_HEAR_GAZ:
            EventJump('InteruptedPee');
            break;
        case AI_HEAR_GUN_RELOAD:
            EventJump('InteruptedPee');
            break;
        case AI_HEAR_GUNFIRE:
            EventJump('InteruptedPee');
            break;
        case AI_HEAR_HEAVY_FOOTSTEP:
            EventJump('InteruptedPee');
            break;
        case AI_HEAR_RICOCHET:
            EventJump('InteruptedPee');
            break;
        case AI_HEAR_SCREAM:
            EventJump('InteruptedPee');
            break;
        case AI_SEE_ENEMY_ALERT:
            EventJump('InteruptedPee');
            break;
        case AI_SEE_ENEMY_BARELY:
            EventJump('InteruptedPee');
            break;
        case AI_SEE_ENEMY_MOSTLY:
            EventJump('InteruptedPee');
            break;
        case AI_SEE_ENEMY_PARTIALLY:
            EventJump('InteruptedPee');
            break;
        case AI_SEE_ENEMY_SURPRISED:
            EventJump('InteruptedPee');
            break;
        case AI_SHOT_JUST_MISSED:
            EventJump('InteruptedPee');
            break;
        case AI_STRESSLEVEL_CHANGED:
            EventJump('InteruptedPee');
            break;
        case AI_TAKE_DAMAGE:
            EventJump('InteruptedPee');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('InteruptedPee');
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
        if (P.name == 'EDisplaceSoldier7')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EDisplaceSoldier7')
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
    Log("This pattern manages the behavior of the lobby security guard");
GuardRandom:
    Log("The player approaches the security desk and the guard gets up to do something.");
    JumpRandom('GuardConvo', 0.50, 'GuardGoPee', 1.00, , , , , ,);
    End();
GuardConvo:
    Log("The guard goes to the bodyguard area to talk with his buddy.");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LockerConvo, 1, PEDVMT_SetTo);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-4199.084473, -3944.830566, -1012.000000), , 'LockerPoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
GuardGoPee:
    Log("The guard gets up and goes to take a leak");
    Sleep(5);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-3192.535645, -5411.755859, -1011.994263), , 'SecUrinalPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Log("Guard go pee 1");
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'PissStNmBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'PissStNmNt0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Play_Fol_NPC_Pee', SLOT_SFX);
    Log("Guard go pee 2");
    ChangeVariableValue(V05_Displace01(Level.VarObject).GuardPeeing, 1, PEDVMT_SetTo);
    Sleep(60 + FRand() * (120 - 60));
    Goal_Set(1, GOAL_Anim, 'EndPee', 6, , , , , 'PissStNmEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.StopNGo_NPC_Pee', SLOT_SFX);
    WaitForGoal(GOAL_Anim, 1, , 'EndPee');
    ChangeVariableValue(V05_Displace01(Level.VarObject).GuardPeeing, 0, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Wait, 'StWash', 5, Vect(-3353.205811, -5127.999512, -1011.992554), , 'WashHandsPoint', , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'StWash');
    Goal_Set(1, GOAL_Anim, 'Wash', 4, , , , , 'Wash_StNmFd2_Debut', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Wash', 3, , , , , 'Wash_StNmFd2_Cycle', false, , , , , false, true, , false, , , , None, 10, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Wash', 2, , , , , 'Wash_StNmFd2_Fin', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-3411.999512, -4566.000000, -1008.000000), , 'SecurityChair', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Log("Guard go pee 4");
AbortPeeing:
    End();
InteruptedPee:
    Log("The guard has been disrupted while peeing");
    CheckVariables(V05_Displace01(Level.VarObject).GuardPeeing, PEDOT_Equal, 0, 'AbortPeeing');
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Stop_Fol_NPC_Pee', SLOT_SFX);
    End();
    Log("RandomComputer animations");
BeginUsingComputer:
    Goal_Set(1, GOAL_Wait, '666', 9, Vect(-3411.999512, -4566.000000, -1008.000000), , 'SecurityChair', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '666');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-3411.999512, -4566.000000, -1008.000000), 'SecuPC', 'SecurityChair', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
BrowsingComputer:
    JumpRandom('CopySomething', 0.20, 'HitOneKey', 0.40, 'LeanOnArm', 0.60, 'LeanOnLeg', 0.80, 'LeanIntoMonitor', 1.00);
CancelBehavior:
    End();
    Log("DIFFERENT TYPES OF ANIMATIONS");
CopySomething:
    Goal_Set(1, GOAL_Anim, '1', 9, , 'SecuPC', , , 'OrdiSiTyBB0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , 'SecuPC', , , 'OrdiSiPsNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '2');
    Jump('BrowsingComputer');
HitOneKey:
    Goal_Set(1, GOAL_Anim, '1', 9, , 'SecuPC', , , 'OrdiSiTyAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , 'SecuPC', , , 'OrdiSiPsNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '2');
    Jump('BrowsingComputer');
LeanOnArm:
    Goal_Set(1, GOAL_Anim, '1', 9, , 'SecuPC', , , 'OrdiSiTrAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , 'SecuPC', , , 'OrdiSiPsAA0', false, , , , , false, true, , false, , , , None, 15, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , 'SecuPC', , , 'OrdiSiTrAA0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('BrowsingComputer');
LeanOnLeg:
    Goal_Set(1, GOAL_Anim, '1', 9, , 'SecuPC', , , 'OrdiSiTrBB0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , 'SecuPC', , , 'OrdiSiPsBB0', false, , , , , false, true, , false, , , , None, 20, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , 'SecuPC', , , 'OrdiSiTrBB0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('BrowsingComputer');
LeanIntoMonitor:
    Goal_Set(1, GOAL_Anim, '1', 9, , 'SecuPC', , , 'OrdiSiTrCC0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , 'SecuPC', , , 'OrdiSiPsCC0', false, , , , , false, true, , false, , , , None, 15, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , 'SecuPC', , , 'OrdiSiTrCC0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('BrowsingComputer');
PEDEnd:
    End();
}

