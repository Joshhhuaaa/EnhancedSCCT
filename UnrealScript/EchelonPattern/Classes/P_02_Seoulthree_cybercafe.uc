//=============================================================================
// P_02_Seoulthree_cybercafe
//=============================================================================
class P_02_Seoulthree_cybercafe extends EPattern;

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

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier20')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier13')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier24')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier21')
            Members[4] = P.controller;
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
reaction:
    Log("The guards react to Jong's stimuli");
    CheckVariables(V02_seoulthree(Level.VarObject).Protect_jong, PEDOT_Equal, 0, 'inside');
    CheckVariables(V02_seoulthree(Level.VarObject).Protect_jong, PEDOT_Equal, 1, 'ventway');
    End();
ventway:
    Log("The guards check both entrance to the vent and then, wait for Jong to go inside the conference room");
    Goal_Default(2, GOAL_Patrol, '408', 1, , , , 'cc_check_vent_2ndfloor');
    Goal_Default(3, GOAL_Patrol, '508', 1, , , , 'cc_checkvent_tempo');
    Goal_Set(3, GOAL_MoveTo, '509', 9, Vect(8586.000000, 11771.000000, -603.000000), , 'tempomovevent', , , , , MOVE_StandJog, , , , , , , , , 0.860000, , , , , false);
    Goal_Set(2, GOAL_MoveTo, '409', 9, Vect(7907.059082, 12447.364258, -596.000000), , 'extraguardjong', , , , , MOVE_StandJog, , , , , , , , , 0.880000, , , , , false);
    End();
ventprotect:
    Log("When Jong has moved to the conference room, the NPCs move next to him.");
    ChangeNavigationMesh(2, 'cybercafenavmesh', 'cyber_retreat_vent', 'retreat_jong_bar');
    ChangeNavigationMesh(3, 'cybercafenavmesh', 'cyber_retreat_inside', 'retreat_jong_bar');
    ChangeNavigationMesh(1, 'cybercafenavmesh', 'cyber_retreat_1stfloorvent', 'retreath_vent_1');
    ChangeNavigationMesh(4, 'cybercafenavmesh', 'cyber_retreat_1stfloorvent', 'retreath_vent_2');
    Goal_Default(2, GOAL_Wait, '404', 1, Vect(8064.000000, 11920.000000, -612.000000), 'retreat_jong_bar', 'ventguardjong', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(3, GOAL_Wait, '504', 1, Vect(8386.000000, 11571.000000, -593.000000), 'retreat_jong_bar', 'guard_retreat_vent', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(1, GOAL_Wait, '105', 1, Vect(8759.630859, 13208.583008, -1018.000000), , 'guard_vent_retreat', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(4, GOAL_Patrol, '205', 1, , , , 'cc_insideway_outside_pat');
    End();
inside:
    Log("When the players are on the second floor, the guards protect Jong's room and only that.");
    ChangeNavigationMesh(1, 'cybercafenavmesh', 'cyber_inside_outside',);
    ChangeNavigationMesh(2, 'cybercafenavmesh', 'cyber_retreat_inside', 'retreath_inside');
    ChangeNavigationMesh(3, 'cybercafenavmesh', 'cyber_retreat_inside', 'retreath_inside');
    ChangeNavigationMesh(4, 'cybercafenavmesh', 'cyber_inside_outside',);
    Goal_Set(1, GOAL_Wait, '101', 1, Vect(7720.000000, 12808.000000, -1028.000000), 'outside1', 'look_out1', , , , , MOVE_CrouchJog, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Default(2, GOAL_Wait, '405', 1, Vect(7894.000000, 12476.000000, -605.000000), 'retreath_inside', 'guard_npc1_inside', , , , , MOVE_StandJog, , MOVE_CrouchWalk, 0.2);
    Goal_Default(3, GOAL_Wait, '505', 1, Vect(7736.000000, 12784.000000, -596.000000), 'retreath_inside', 'tempowaitjong', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    Goal_Set(4, GOAL_Patrol, '201', 1, , , , 'cc_vent_patrol');
    End();
PEDEnd:
    End();
}

