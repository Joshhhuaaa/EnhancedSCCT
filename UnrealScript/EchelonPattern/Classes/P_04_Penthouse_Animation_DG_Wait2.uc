//=============================================================================
// P_04_Penthouse_Animation_DG_Wait2
//=============================================================================
class P_04_Penthouse_Animation_DG_Wait2 extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            EventJump('Disabled');
            break;
        case AI_UNCONSCIOUS:
            EventJump('Disabled');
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
        if (P.name == 'EDisplaceSoldier12')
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
AnimWait_Doorkick:
    Log("********************** Loop Wait animations for the Doorkick guy ***************");
Restart:
    Log("Forces a restart of the anim loop");
Anim_Segundo:
    Log("*********************** Looping wait animations of Segundo ***********************");
    Goal_Default(1, GOAL_Wait, 'WaitBuffer', 1, Vect(3748.861328, 2310.781494, 4754.000488), , 'EInfoPoint_Doorkick', , 'WaitStNmFd2', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    JumpRandom('SickySicky', 0.25, 'Normal', 0.50, 'Sleepy', 0.75, 'Move', 0.85, 'Look', 1.00);
Disabled:
    End();
    Log("");
SickySicky:
    Log("Waiting Anims where NPC acts sick.");
    Sleep(1 + FRand() * (10 - 1));
    JumpRandom('Cough', 0.13, 'CoughTwice', 0.26, 'Sneeze', 0.48, 'RubEyes', 0.70, 'Restart', 1.00);
Cough:
    Goal_Set(1, GOAL_Anim, 'Cough', 1, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Cough');
    Jump('SickySicky');
CoughTwice:
    Goal_Set(1, GOAL_Anim, 'CoughTwice', 2, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'CoughTwice1', 1, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'CoughTwice1');
    Jump('SickySicky');
Sneeze:
    Goal_Set(1, GOAL_Anim, 'Sneeze', 1, , , , , 'WaitStNrFd2_sneeze', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Sneeze');
    Jump('SickySicky');
RubEyes:
    Goal_Set(1, GOAL_Anim, 'RubEyes', 1, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'RubEyes');
    Jump('SickySicky');
    End();
    Log("");
Normal:
    Log("Misc. Waiting Anims");
    Sleep(2 + FRand() * (10 - 2));
    JumpRandom('WipeForehead', 0.20, 'Odeur', 0.40, 'Scratch', 0.60, 'Shift', 0.80, 'Restart', 1.00);
WipeForehead:
    Goal_Set(1, GOAL_Anim, 'WipeForehead', 1, , , , , 'WaitStNmFd2_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'WipeForehead');
    Jump('Normal');
Odeur:
    Goal_Set(1, GOAL_Anim, 'Odeur', 1, , , , , 'WaitStNmFd2_odeur', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Odeur');
    Jump('Normal');
Scratch:
    Goal_Set(1, GOAL_Anim, 'Scratch', 1, , , , , 'WaitStNmFd2_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Scratch');
    Jump('Normal');
    End();
Shift:
    Goal_Set(1, GOAL_Anim, 'Shift', 3, , , , , 'WaitStNmLt2_Transition', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'ShiftWait', 2, , , , , 'WaitStNmLt2_Pose', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Sleep(3 + FRand() * (7 - 3));
    ResetGoals(1, 'ShiftWait');
    Goal_Set(1, GOAL_Anim, 'ShiftBack', 1, , , , , 'WaitStNmLt2_Transition', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Jump('Normal');
    End();
    Log("");
Sleepy:
    Log("Waiting Anims where NPC dozes off.");
    Sleep(2 + FRand() * (10 - 2));
    JumpRandom('Sleep', 0.20, 'Sleep2', 0.40, 'RubEyes', 0.60, 'ScratchHead', 0.80, ,);
Sleep:
    Goal_Set(1, GOAL_Anim, 'Sleep', 1, , , , , 'WaitStNrFd2_sleep', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Sleep');
    Jump('Sleepy');
Sleep2:
    Goal_Set(1, GOAL_Anim, 'Sleep2', 1, , , , , 'WaitStNrFd2_sleep02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Sleep2');
    Jump('Sleepy');
RubEyes2:
    Goal_Set(1, GOAL_Anim, 'RubEyes2', 1, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'RubEyes2');
    Jump('Sleepy');
ScratchHead:
    Goal_Set(1, GOAL_Anim, 'ScratchHead', 1, , , , , 'WhatStNmNt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'ScratchHead');
    Jump('Sleepy');
    Log("");
Look:
    Log("Various Lookaround anims.");
    Sleep(1 + FRand() * (3 - 1));
    JumpRandom('LookLeft', 0.20, 'LookRight', 0.40, 'LookDown', 0.60, 'LookFar', 0.80, 'LookNear', 1.00);
LookLeft:
    Goal_Set(1, GOAL_Anim, 'LookLeft', 1, , , , , 'LookStNmLt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookLeft');
    Jump('Restart');
    End();
LookRight:
    Goal_Set(1, GOAL_Anim, 'LookRight', 1, , , , , 'LookStNmRt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookRight');
    Jump('Restart');
    End();
LookDown:
    Goal_Set(1, GOAL_Anim, 'LookDown', 1, , , , , 'LookStNmDn2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookDown');
    Jump('Restart');
    End();
LookFar:
    Goal_Set(1, GOAL_Anim, 'LookFar', 1, , , , , 'LookStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookFar');
    Jump('Restart');
    End();
LookNear:
    Goal_Set(1, GOAL_Anim, 'LookNear', 1, , , , , 'LookStNmFB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookNear');
    Jump('Restart');
    End();
    Log("");
Move:
    Log("Possibly moves from one position to another.");
    JumpRandom('Location1', 0.50, 'Location2', 1.00, , , , , ,);
Location1:
    Goal_Set(1, GOAL_Wait, 'Loc1', 1, Vect(3748.861328, 2310.781494, 4754.000488), , 'EInfoPoint_Doorkick', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'Loc1');
    Jump('Restart');
Location2:
    Goal_Set(1, GOAL_Wait, 'Loc2', 1, Vect(3748.861328, 2310.781494, 4754.000488), , 'EInfoPoint_Doorkick', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'Loc2');
    Jump('Restart');
PEDEnd:
    End();
}

