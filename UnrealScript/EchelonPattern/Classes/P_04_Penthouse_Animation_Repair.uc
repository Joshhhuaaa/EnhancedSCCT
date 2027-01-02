//=============================================================================
// P_04_Penthouse_Animation_Repair
//=============================================================================
class P_04_Penthouse_Animation_Repair extends EPattern;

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
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EUSNationalGuardTechnician1')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EUSNationalGuardTechnician1')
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
    Log("This label deals with the animations of the National guard that repairs the elevator power box.");
Anim_chris:
    Log("**************** Loop of animations when Chris tries to repair the elevator ****************");
    CheckVariables(V04_Penthouse(Level.VarObject).Elevator_Street_Repaired, PEDOT_Equal, 1, 'End');
Loop:
    ResetGoals(1, '');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Chris_Panel, 1, PEDVMT_SetTo);
    Goal_Default(1, GOAL_Wait, 'PowerBox', 1, Vect(9377.946289, 2225.022217, 45.000000), , 'repare_corridor_lift', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'powerbox');
    Goal_Set(1, GOAL_Anim, 'Reflechis', 9, , , , , 'FixxStNmDi0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Se baisse', 8, , , , , 'FixxStNmFx0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Prends', 7, , , , , 'FixxStTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Releve', 6, , , 'Tournevis', , 'FixxStSdTk0', false, , , , , false, true, , true, , , , None, 1, 'Tag_Screwdriver_NPC', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Visse', 4, , , 'Tournevis', , 'FixxStSdCy0', false, , , , , false, true, , true, , , , None, 15, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'visse');
    Goal_Set(1, GOAL_Anim, 'Repose', 7, , , 'Tournevis', , 'FixxStTkTb0', false, , , , , false, true, , true, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Repose');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Chris_Panel, 0, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, 'WaitBuffer', 9, Vect(9182.637695, 2126.459717, 24.000000), , 'EInfoPoint_RepairPoint2', , , , , MOVE_NotSpecified, , , , , , , , , 0.810000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'waitbuffer');
    Goal_Set(1, GOAL_Anim, 'inter', 9, , , , , 'FixxCrNmCC0', false, , , , , false, true, , false, , , , None, 1, , 0.6, , , false);
    Goal_Set(1, GOAL_Anim, 'cherche', 8, , , , , 'FixxStLkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.5, , , false);
    Goal_Set(1, GOAL_Anim, 'cherche', 7, , , , , 'FixxStLkTb0', false, , , , , false, false, , false, , , , None, 5, , 0, , , false);
    Goal_Set(1, GOAL_Anim, 'gratte', 6, , , , , 'FixxCrNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'gratte');
    Goal_Set(1, GOAL_MoveTo, 'retourne', 5, Vect(9373.946289, 2219.022217, 45.000000), , 'repare_corridor_lift', , , , , MOVE_NotSpecified, , , , , , , , , 0.800000, , , , , false);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Chris_Panel, 1, PEDVMT_SetTo);
    WaitForGoal(GOAL_MoveTo, 1, , 'retourne');
    Jump('Loop');
End:
    End();
End_All:
    SendPatternEvent('C_L', 'End');
    ResetGoals(1, '');
    Sleep(0.1);
    Jump('End');
    End();
PEDEnd:
    End();
}

