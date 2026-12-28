//=============================================================================
// P_08_SeoulOne_NDT_Elev_pre_post
//=============================================================================
class P_08_SeoulOne_NDT_Elev_pre_post extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int NPC1_ps_done;
var int NPC2_ps_done;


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

    strOutput = strOutput @ "NPC1_ps_done =" @ NPC1_ps_done $ "LINE_BREAK";
    strOutput = strOutput @ "NPC2_ps_done =" @ NPC2_ps_done $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier4')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier5')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    NPC1_ps_done = 0;
    NPC2_ps_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("(NDT_Elev_pre_post) => Pre and post behaviors for Kwan and Sun");
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V08_SeoulOne(Level.VarObject).Kwan_IN, V08_SeoulOne(Level.VarObject).Elev_door_opened, V08_SeoulOne(Level.VarObject).Elev_door_first_opening, 0, 1, 0, 0, 0, 'Elevator_Pre_behavior_Kwan_open');
Elevator_Pre_behavior_Kwan:
    Log("(NDT_Elev_pre_post) => Change navmesh in pre-search and pre-attack for Kwan if he's in the elevator");
    CheckVariables(V08_SeoulOne(Level.VarObject).Kwan_IN, PEDOT_Equal, 0, 'Elevator_Pre_behavior_Kwan_2');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V08_SeoulOne(Level.VarObject).Kwan_IN, V08_SeoulOne(Level.VarObject).Elev_door_opened, V08_SeoulOne(Level.VarObject).Elev_door_first_opening, 0, 1, 0, 0, 0, 'Elevator_Pre_behavior_Kwan_open');
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V08_SeoulOne(Level.VarObject).Kwan_IN, V08_SeoulOne(Level.VarObject).Elev_door_opened, 0, 0, 1, 1, 0, 0, 'Elevator_Pre_behavior_Kwan_2');
    Log("(NDT_Elev_pre_post) =>  => Kwan is inside, doors are closed and has been opened once yet.");
    Log("(NDT_Elev_pre_post) =>  CheckVariables (Elevator_is_safe,PEDOT_Equal,1,'Elevator_Closing_SAFE');");
    ChangeNavigationMesh(1, 'NavMeshActor_NDT', 'NDT_elevator',);
    Log("(NDT_Elev_pre_post) =>  => Kwan is inside, doors are closed and has been opened once yet.");
    End();
Elevator_Pre_behavior_Kwan_open:
    Log("(NDT_Elev_pre_post) => Change navmesh in pre-search and pre-attack for Kwan if he's in the elevator and doors never opened");
    SendUnrealEvent('ESlidingDoor_Elevator_A', 'Open');
    SendUnrealEvent('ESlidingDoor_Elevator_B', 'Open');
Elevator_Pre_behavior_Kwan_2:
    Log("(NDT_Elev_pre_post) => Change navmesh in pre-search and pre-attack if Kwan is not inside the elevator");
    ChangeNavigationMesh(1, 'NavMeshActor_NDT', 'NDT_all_without_corridor',);
    End();
Elevator_Pre_behavior_Sun:
    Log("(NDT_Elev_pre_post) => Change navmesh in pre-search and pre-attack for Sun if he's in the elevator");
    CheckVariables(V08_SeoulOne(Level.VarObject).Sun_IN, PEDOT_Equal, 0, 'Elevator_Pre_behavior_Sun_2');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V08_SeoulOne(Level.VarObject).Sun_IN, V08_SeoulOne(Level.VarObject).Elev_door_opened, V08_SeoulOne(Level.VarObject).Elev_door_first_opening, 0, 1, 0, 0, 0, 'Elevator_Pre_behavior_Sun_open');
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V08_SeoulOne(Level.VarObject).Sun_IN, V08_SeoulOne(Level.VarObject).Elev_door_opened, 0, 0, 1, 1, 0, 0, 'Elevator_Pre_behavior_Sun_2');
    Log("(NDT_Elev_pre_post) =>  => Sun is inside, doors are closed and has been opened once yet.");
    ChangeNavigationMesh(2, 'NavMeshActor_NDT', 'NDT_elevator',);
    End();
Elevator_Pre_behavior_Sun_open:
    Log("(NDT_Elev_pre_post) => Change navmesh in pre-search and pre-attack for Sun if he's in the elevator and doors never opened");
    SendUnrealEvent('ESlidingDoor_Elevator_A', 'Open');
    SendUnrealEvent('ESlidingDoor_Elevator_B', 'Open');
Elevator_Pre_behavior_Sun_2:
    Log("(NDT_Elev_pre_post) => Change navmesh in pre-search and pre-attack if Sun is not inside the elevator");
    ChangeNavigationMesh(2, 'NavMeshActor_NDT', 'NDT_all_without_corridor',);
    CheckVariables(V08_SeoulOne(Level.VarObject).Elevator_is_safe, PEDOT_Equal, 1, 'Elevator_Pre_behavior_Kwan_2');
    End();
Elevator_NPC1_Post:
    Log("(NDT_Elev_pre_post) => Elevator NPC1 starts patrolling");
    CheckVariables(NPC1_ps_done, PEDOT_Equal, 1, 'The_End');
    CheckVariables(V08_SeoulOne(Level.VarObject).Kwan_IN, PEDOT_Equal, 1, 'The_End');
    Goal_Set(1, GOAL_Patrol, '120', 9, , , , 'PAT_NDT_Patrol');
    ChangeVariableValue(NPC1_ps_done, 1, PEDVMT_SetTo);
    Jump('Elevator_NPC2_Post');
    End();
Elevator_NPC2_Post:
    Log("(NDT_Elev_pre_post)  => Elevator NPC2 is guarding");
    CheckVariables(NPC2_ps_done, PEDOT_Equal, 1, 'The_End');
    CheckVariables(V08_SeoulOne(Level.VarObject).Sun_IN, PEDOT_Equal, 1, 'The_End');
    Goal_Set(2, GOAL_MoveTo, '300', 1, Vect(0.000000, 0.000000, 0.000000), , 'EInfoPoint_NDT_backup_02c', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , '300');
    Goal_Default(2, GOAL_Wait, '301', 1, Vect(0.000000, 0.000000, 0.000000), , 'EInfoPoint_NDT_backup_02c', , , , , MOVE_StandWalk, , MOVE_StandWalk, 0.2);
    ChangeVariableValue(NPC2_ps_done, 1, PEDVMT_SetTo);
    Jump('Elevator_NPC1_Post');
    End();
The_End:
    Log("(NDT_Elev_pre_post) => The end");
    End();
PEDEnd:
    End();
}

