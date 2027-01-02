//=============================================================================
// P_04_Penthouse_Animation_Repair2
//=============================================================================
class P_04_Penthouse_Animation_Repair2 extends EPattern;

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
        if (P.name == 'EUSNationalGuardTechnician0')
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
    Log("This Pattern deals with the animation of the tech on the Helipad");
Anim_Mecano:
    Log("**************** Loop of animations when Chris tries to repair the elevator ****************");
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, 'PowerBox', 1, Vect(8954.981445, 2758.773926, 5087.000000), , 'Tech_helipad', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'powerbox');
    Goal_Set(1, GOAL_Anim, 'Reflechis', 9, , , , , 'FixxStNmDi0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Se baisse', 8, , , , , 'FixxStNmFx0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Prends', 7, , , , , 'FixxStTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Releve', 6, , , 'Tournevis2', , 'FixxStSdTk0', false, , , , , false, true, , true, , , , None, 1, 'Tag_Screwdriver_NPC', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Visse', 4, , , 'Tournevis2', , 'FixxStSdCy0', false, , , , , false, true, , true, , , , None, 15, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'visse');
    Goal_Set(1, GOAL_Anim, 'Repose', 7, , , 'Tournevis2', , 'FixxStTkTb0', false, , , , , false, true, , true, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Repose');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, 'WaitBuffer', 9, Vect(9028.883789, 2556.020264, 5087.000000), , 'Tech_helipad_2', , , , , MOVE_NotSpecified, , , , , , , , , 0.810000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'waitbuffer');
    Goal_Set(1, GOAL_Anim, 'inter', 9, , , , , 'FixxCrNmCC0', false, , , , , false, true, , false, , , , None, 1, , 0.6, , , false);
    Goal_Set(1, GOAL_Anim, 'cherche', 8, , , , , 'FixxStLkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.5, , , false);
    Goal_Set(1, GOAL_Anim, 'cherche', 7, , , , , 'FixxStLkTb0', false, , , , , false, false, , false, , , , None, 5, , 0, , , false);
    Goal_Set(1, GOAL_Anim, 'gratte', 6, , , , , 'FixxCrNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'gratte');
    Goal_Set(1, GOAL_MoveTo, 'retourne', 5, Vect(8954.981445, 2758.773926, 5087.000000), , 'Tech_helipad', , , , , MOVE_NotSpecified, , , , , , , , , 0.800000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'retourne');
    Jump('Anim_Mecano');
    End();
    Log("");
    Log("");
Mecano_PostSearch:
    Log("******************* Mecano PostSearch ***************");
    ResetGoals(1, '');
wait:
    Goal_Default(1, GOAL_Wait, 'WaitBuffer', 2, Vect(8926.981445, 2606.773926, 5087.000000), , 'Mecano_PostSearch', , 'WaitStNmFd1', , 10, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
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
End:
    End();
PEDEnd:
    End();
}

