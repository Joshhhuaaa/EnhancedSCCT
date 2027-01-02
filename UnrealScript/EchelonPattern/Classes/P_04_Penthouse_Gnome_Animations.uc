//=============================================================================
// P_04_Penthouse_Gnome_Animations
//=============================================================================
class P_04_Penthouse_Gnome_Animations extends EPattern;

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
        if (P.name == 'EDvorakTechnicianGnome0')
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
    Log("This Label deals with all the Gnome animations");
    Log("These Labels deal with the wait animation on the first part of the room");
Wait01:
    Log("************ Wait 01 ***************");
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '1', 1, Vect(4342.990723, 1317.497314, 4751.000000), , 'Tea', , 'LC04gnome_wait01', , 3, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , '1');
    Goal_Set(1, GOAL_Anim, '2', 1, , , , , 'LC04gnome_waitbreaker01a', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '2');
    Goal_Set(1, GOAL_Wait, '3', 1, Vect(4342.990723, 1317.497314, 4751.000000), , 'Tea', , 'LC04gnome_wait01', , 3, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '3');
    Goal_Set(1, GOAL_Anim, '4', 1, , , , , 'LC04gnome_waitbreaker01b', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '4');
    Goal_Set(1, GOAL_Wait, '5', 1, Vect(4342.990723, 1317.497314, 4751.000000), , 'Tea', , 'LC04gnome_wait01', , 3, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '5');
    Goal_Set(1, GOAL_Anim, '6', 1, , , , , 'LC04gnome_waitbreaker01c', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '6');
    Goal_Set(1, GOAL_Wait, '7', 1, Vect(4342.990723, 1317.497314, 4751.000000), , 'Tea', , 'LC04gnome_wait01', , 3, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '7');
    Goal_Set(1, GOAL_Anim, '8', 1, , , , , 'LC04gnome_transitionNT01toNT02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '8');
    Goal_Set(1, GOAL_Wait, '9', 1, Vect(4342.990723, 1317.497314, 4751.000000), , 'Tea', , 'LC04gnome_wait02', , 3, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '9');
    Goal_Set(1, GOAL_Anim, '10', 1, , , , , 'LC04gnome_waitbreaker02a', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '10');
Wait02:
    Log("**************** Wait 02 *******************");
    Goal_Set(1, GOAL_Wait, '11', 1, Vect(4342.990723, 1317.497314, 4751.000000), , 'Tea', , 'LC04gnome_wait02', , 3, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '11');
    Goal_Set(1, GOAL_Anim, '12', 1, , , , , 'LC04gnome_waitbreaker02b', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '12');
    Goal_Set(1, GOAL_Wait, '13', 1, Vect(4342.990723, 1317.497314, 4751.000000), , 'Tea', , 'LC04gnome_wait02', , 3, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '13');
    Goal_Set(1, GOAL_Anim, '14', 1, , , , , 'LC04gnome_waitbreaker02c', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '14');
    Goal_Set(1, GOAL_Wait, '15', 1, Vect(4342.990723, 1317.497314, 4751.000000), , 'Tea', , 'LC04gnome_wait02', , 3, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '15');
    Goal_Set(1, GOAL_Anim, '16', 1, , , , , 'LC04gnome_transitionNT02toNT01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '16');
    Jump('Wait01');
End:
    End();
    Log("These Label deal with the Gnome animations in the Dvorak Server");
    Log("");
    Log("");
Position1:
    Log("");
    Sleep(0.5);
check1:
    CheckVariables(V04_Penthouse(Level.VarObject).Position1_1, PEDOT_Equal, 0, 'pat1_2');
    Goal_Set(1, GOAL_Patrol, '666', 3, , , , 'Gnome_1_1');
    Jump('End');
pat1_2:
    Goal_Set(1, GOAL_Patrol, '666', 3, , , , 'Gnome_1_2');
    End();
    Log("");
    Log("");
default_dial2:
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 9, Vect(5155.959473, 2150.292236, 4748.000488), , 'Gnome_dvorak', , , , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
    Log("");
    Log("");
Wait_Dvorak:
    Log("**************** Animations on the Dvorak ********************");
    CheckVariables(V04_Penthouse(Level.VarObject).Position2_1, PEDOT_Equal, 1, 'Position2_2');
    Goal_Set(1, GOAL_Patrol, '666', 1, , , , 'Gnome_2_1');
    End();
Position2_2:
    Goal_Set(1, GOAL_Patrol, '666', 1, , , , 'Gnome_2_2');
    End();
    Log("");
    Log("");
Position3:
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'check3');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'check3');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'check3');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'check3');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'check3');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'check3');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'check3');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'check3');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'check3');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'check3');
    Sleep(1);
check3:
    ResetGoals(1, '');
    CheckVariables(V04_Penthouse(Level.VarObject).Position3_1, PEDOT_Equal, 1, 'position3_1');
    Goal_Set(1, GOAL_Patrol, '666', 1, , , , 'Gnome_3_2');
    Jump('End');
position3_1:
    Goal_Set(1, GOAL_Patrol, '666', 1, , , , 'Gnome_3_1');
    End();
    Log("");
    Log("");
Position4:
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 1, 'Check4');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 1, 'Check4');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 1, 'Check4');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 1, 'Check4');
    Sleep(1);
Check4:
    CheckVariables(V04_Penthouse(Level.VarObject).Position1_1, PEDOT_Equal, 1, 'position4_1');
    Goal_Set(1, GOAL_Patrol, '666', 1, , , , 'Gnome_4_2');
    Jump('End');
position4_1:
    Goal_Set(1, GOAL_Patrol, '666', 1, , , , 'Gnome_4_1');
    End();
    Log("");
    Log("");
wait_server:
    Log("");
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '17', 9, Vect(5072.108398, 1414.145020, 4748.000488), , 'Gnome_wait_server', , 'LC04gnome_wait02', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
    Log("");
    Log("");
wait_help:
    Log("**************** Gnome waiting to help the player ****************");
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(5117.468750, 1834.247559, 4746.000000), , 'EInfoPoint_help', , 'LC04gnome_wait01', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

