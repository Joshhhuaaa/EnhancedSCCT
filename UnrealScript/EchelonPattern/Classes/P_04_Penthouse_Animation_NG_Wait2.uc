//=============================================================================
// P_04_Penthouse_Animation_NG_Wait2
//=============================================================================
class P_04_Penthouse_Animation_NG_Wait2 extends EPattern;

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
        if (P.name == 'EUSNationalGuardSoldier2')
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
    Log("This Label deals with the wait animations of David");
Anim_Paul:
    Log("*********************** Looping animations of Paul (Post Search) ***********************");
    ResetGoals(1, '');
wait:
    Goal_Default(1, GOAL_Wait, 'WaitBuffer', 2, Vect(10581.682617, 1069.442261, -68.004021), , 'EInfoPoint_PS_Paul', , 'waitStNmFd2', , 10, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'WaitBuffer');
    JumpRandom('Random_1', 0.50, 'Random_2', 1.00, , , , , ,);
Random_1:
    Log("");
    JumpRandom('Anim1', 0.10, 'Anim2', 0.20, 'Anim3', 0.60, 'Anim4', 1.00, ,);
Anim1:
    Goal_Set(1, GOAL_Anim, 'Anim1', 1, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim1');
    Jump('wait');
Anim2:
    Goal_Set(1, GOAL_Anim, 'Anim2', 1, , , , , 'WaitStNmFd2_odeur', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Anim2');
    Jump('wait');
Anim3:
    Goal_Set(1, GOAL_Anim, 'Anim3', 1, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Anim3');
    Jump('wait');
Anim4:
    Goal_Set(1, GOAL_Anim, 'Anim4', 1, , , , , 'WaitStNmFd2_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim4');
    Jump('wait');
    End();
Random_2:
    Log("");
    JumpRandom('Anim5', 0.45, 'Anim6', 0.90, 'anim7', 1.00, , , ,);
Anim5:
    Goal_Set(1, GOAL_Anim, 'Anim5', 1, , , , , 'WaitStNmFd2_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim5');
    Jump('wait');
Anim6:
    Goal_Set(1, GOAL_Anim, 'Anim6', 1, , , , , 'WaitStNrFd2_sleep', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Anim6');
    Jump('wait');
anim7:
    Goal_Set(1, GOAL_Anim, 'Anim7', 1, , , , , 'WaitStNrFd2_sneeze', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim7');
    Jump('wait');
End:
    End();
PEDEnd:
    End();
}

