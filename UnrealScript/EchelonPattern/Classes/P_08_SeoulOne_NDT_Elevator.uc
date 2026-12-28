//=============================================================================
// P_08_SeoulOne_NDT_Elevator
//=============================================================================
class P_08_SeoulOne_NDT_Elevator extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Mover.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Doors_closed;
var int Elevator_debug;
var int NDT_Elev_Already_in_patrol;
var int Not_safe;
var int Sam_in_corridor;
var int Still_Blocked;
var int Teleport_done;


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

    strOutput = strOutput @ "Doors_closed =" @ Doors_closed $ "LINE_BREAK";
    strOutput = strOutput @ "Elevator_debug =" @ Elevator_debug $ "LINE_BREAK";
    strOutput = strOutput @ "NDT_Elev_Already_in_patrol =" @ NDT_Elev_Already_in_patrol $ "LINE_BREAK";
    strOutput = strOutput @ "Not_safe =" @ Not_safe $ "LINE_BREAK";
    strOutput = strOutput @ "Sam_in_corridor =" @ Sam_in_corridor $ "LINE_BREAK";
    strOutput = strOutput @ "Still_Blocked =" @ Still_Blocked $ "LINE_BREAK";
    strOutput = strOutput @ "Teleport_done =" @ Teleport_done $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier4')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier5')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier3')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier1')
            Members[4] = P.controller;
        if (P.name == 'ENorthKoreanSoldier2')
            Members[5] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'SM_Elevator_Interior_SE1_1')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    Doors_closed = 1;
    Elevator_debug = 0;
    NDT_Elev_Already_in_patrol = 0;
    Not_safe = 0;
    Sam_in_corridor = 0;
    Still_Blocked = 0;
    Teleport_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Describe NDT Elevator behavior");
Elevator_Teleport_Out:
    Log("(NDT_Elevator) => Backup soldiers are teleported with Lambert (not used for now)");
    CheckVariables(Teleport_done, PEDOT_Equal, 1, 'THE_END_Elevator');
    ChangeVariableValue(Teleport_done, 1, PEDVMT_SetTo);
    Teleport(1, 'EInfoPoint_Lamb_NDT_Backup_01', true, true,);
    Teleport(2, 'EInfoPoint_Lamb_NDT_Backup_02', true, true,);
    Log("(NDT_Elevator) => No more ears or search for elevator guys");
    SendUnrealEvent('Ndt_NPC_05_Kwan', 'IgnoreSearchRequest');
    SendUnrealEvent('Ndt_NPC_06_Sun', 'IgnoreSearchRequest');
    SendUnrealEvent('Ndt_NPC_05_Kwan', 'NoHearing');
    SendUnrealEvent('Ndt_NPC_06_Sun', 'NoHearing');
    End();
Elevator_State_from_corridor:
    Log("(NDT_Elevator) => Check elevator state when Sam is in corridor");
    ChangeVariableValue(Sam_in_corridor, 1, PEDVMT_SetTo);
    Jump('Elevator_State');
Elevator_State_from_button:
    Log("(NDT_Elevator) => Check elevator state when button is pressed (not in corridor)");
    ChangeVariableValue(Sam_in_corridor, 0, PEDVMT_SetTo);
Elevator_State:
    Log("(NDT_Elevator) => Check elevator state");
    MultipleCheck(2, 2, 2, 0, 1, 2, 2, 0, V08_SeoulOne(Level.VarObject).P10_completed, Still_Blocked, Sam_in_corridor, 0, 0, 0, 0, 0, 'Elevator_Blocked');
    MultipleCheck(2, 2, 2, 0, 1, 2, 2, 0, V08_SeoulOne(Level.VarObject).P10_completed, Still_Blocked, Sam_in_corridor, 0, 0, 0, 1, 0, 'Elevator_Blocked');
    MultipleCheck(2, 2, 2, 0, 1, 2, 2, 0, V08_SeoulOne(Level.VarObject).P10_completed, Still_Blocked, Sam_in_corridor, 0, 0, 1, 0, 0, 'Elevator_still_Blocked');
    MultipleCheck(2, 2, 0, 0, 1, 2, 0, 0, V08_SeoulOne(Level.VarObject).P10_completed, Doors_closed, 0, 0, 1, 0, 0, 0, 'Elevator_Available');
    MultipleCheck(2, 2, 2, 2, 1, 2, 2, 1, V08_SeoulOne(Level.VarObject).P10_completed, Doors_closed, Sam_in_corridor, V08_SeoulOne(Level.VarObject).Elev_door_first_opening, 1, 1, 1, 0, 'Elevator_Coming');
    MultipleCheck(2, 2, 2, 2, 1, 2, 2, 1, V08_SeoulOne(Level.VarObject).P10_completed, Doors_closed, Sam_in_corridor, V08_SeoulOne(Level.VarObject).Elev_door_first_opening, 1, 1, 1, 1, 'Elevator_NPC_Patrol');
    Log("(NDT_Elevator) => STATE NOT DEFINED (Pb!)");
    End();
Elevator_Blocked:
    Log("(NDT_Elevator) => Elevator is blocked");
    Log("(NDT_Elevator) => Sound signal: elevator is blocked (Buzz!)");
    ChangeVariableValue(Still_Blocked, 1, PEDVMT_SetTo);
    SendPatternEvent('P_08_SeoulOne_HQcom', 'NDT_Elevator_blocked');
    End();
Elevator_still_Blocked:
    Log("(NDT_Elevator) => Elevator is blocked (Summary)");
    SendPatternEvent('P_08_SeoulOne_HQCom_Summaries', 'NDT_Elevator_Blocked');
    End();
Elevator_Coming:
    Log("(NDT_Elevator) => Elevator is coming");
    Log("(NDT_Elevator) => Deactivate elevator button interaction");
    SendUnrealEvent('EElevatorButton_Out', 'INTERACTION_Deactivate');
    Log("(NDT_Elevator) => Deactivate EAIVolume_Elevator");
    SendUnrealEvent('EAIVolume_Elevator', 'Activate');
    Teleport(1, 'EInfoPoint_NDT_backup_01', false, false,);
    Teleport(2, 'EInfoPoint_NDT_backup_02', false, false,);
    Log("(NDT_Elevator) => Ears and search back");
    SendUnrealEvent('Ndt_NPC_05_Kwan', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_06_Sun', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_05_Kwan', 'AcknowledgeSearchRequest');
    SendUnrealEvent('Ndt_NPC_06_Sun', 'AcknowledgeSearchRequest');
    Log("(NDT_Elevator) => Patrolling guy is going in the data room (to avoid collision pb and weird stuff with elevator guys)");
    ChangeNavigationMesh(3, 'NavMeshActor_NDT', 'NDT_data_only',);
    Goal_Default(3, GOAL_Wait, '666', 1, Vect(-13465.868164, -4841.153809, 76.000000), , 'EInfoPoint_Data_room', , , , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(1);
    Log("(NDT_Elevator) => Sound signal: elevator is here (Ding!)");
    SendPatternEvent('P_08_SeoulOne_Conv_NDT_Elevator', 'Elevator_opens');
    Log("(NDT_Elevator) => Elevator arrival & sound signal: elevator is here (Ding!)");
	LatentPlaySound(0, Sound'SCX_Mover.Play_Sfx_Elevator_End_1', SLOT_SFX);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_Elevator_Ding_1', SLOT_SFX);
    Sleep(1);
    Log("(NDT_Elevator) => Ears and search back");
    SendUnrealEvent('Ndt_NPC_05_Kwan', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_06_Sun', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_05_Kwan', 'AcknowledgeSearchRequest');
    SendUnrealEvent('Ndt_NPC_06_Sun', 'AcknowledgeSearchRequest');
    Log("(NDT_Elevator) => Then open doors");
    SendUnrealEvent('ESlidingDoor_Elevator_A', 'Open');
    SendUnrealEvent('ESlidingDoor_Elevator_B', 'Open');
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elev_door_first_opening, 1, PEDVMT_SetTo);
    ChangeVariableValue(Doors_closed, 0, PEDVMT_SetTo);
    Sleep(5);
    ChangeNavigationMesh(1, 'NavMeshActor_NDT', 'NDT_all_without_corridor',);
    ChangeNavigationMesh(2, 'NavMeshActor_NDT', 'NDT_all_without_corridor',);
    Goal_Set(1, GOAL_Wait, '220', 1, Vect(-5813.537109, -3272.855957, 111.000000), , 'EInfoPoint_NDT_backup_01b', , , , 12, MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '270', 1, Vect(-12374.133789, -4720.867676, 79.000000), , 'EInfoPoint_NDT_backup_02b', , , , 12, MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , '220');
    WaitForGoal(GOAL_Wait, 2, , '270');
Elevator_NPC_Patrol:
    Log("(NDT_Elevator) => Elevator NPC start patrolling");
    CheckVariables(NDT_Elev_Already_in_patrol, PEDOT_Equal, 1, 'THE_END_Elevator');
    ChangeVariableValue(NDT_Elev_Already_in_patrol, 1, PEDVMT_SetTo);
    Goal_Default(1, GOAL_Patrol, '100', 1, , , , 'PAT_NDT_05');
    Sleep(2);
    Goal_Default(2, GOAL_Wait, '300', 1, Vect(-12312.053711, -4618.715332, 79.000000), , 'EInfoPoint_NDT_backup_02c', , , , , MOVE_StandWalk, , MOVE_StandWalk, 0.2);
    End();
Elevator_Available:
    Log("(NDT_Elevator) => Elevator is available");
    Log("(NDT_Elevator) => Deactivate elevator button interaction");
    SendUnrealEvent('EElevatorButton_Out', 'INTERACTION_Deactivate');
    Log("(NDT_Elevator) => Elevator is now available and can be used by Sam");
    End();
    Log("(NDT_Elevator) => Re-open doors if Sam rush OUT of the elevator after pressing the button");
Open_Doors:
    Log("(NDT_Elevator) => Open doors");
    SendUnrealEvent('ESlidingDoor_Elevator_A', 'Open');
    SendUnrealEvent('ESlidingDoor_Elevator_B', 'Open');
    ChangeVariableValue(Doors_closed, 0, PEDVMT_SetTo);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elev_door_opened, 1, PEDVMT_SetTo);
    End();
Elevator_Closing:
    Log("(NDT_Elevator) => Elevator is closing when Sam press button inside");
    SendUnrealEvent('EAIVolume_Open_doors', 'activate');
    SendUnrealEvent('ESlidingDoor_Elevator_A', 'Activate');
    SendUnrealEvent('ESlidingDoor_Elevator_B', 'Activate');
    ChangeVariableValue(Doors_closed, 1, PEDVMT_SetTo);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elev_door_opened, 0, PEDVMT_SetTo);
    End();
Elevator_Closing_OK:
    Log("(NDT_Elevator) => Elevator is closed (jump at this label when doors are closed (cf. in doors properties))");
    Log("(NDT_Elevator) => Deactivate elevator button interaction AND open_doors EAIvolume");
    SendUnrealEvent('ECustomObjectiveInteraction_elevator', 'INTERACTION_Deactivate');
    SendUnrealEvent('EAIVolume_Open_doors', 'Deactivate');
    ShakeCamera(200, 500, 500);
    Log("(NDT_Elevator) => Elevator starts then loop sound");
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_Elevator_Lp_1', SLOT_SFX);
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V08_SeoulOne(Level.VarObject).Kwan_IN, V08_SeoulOne(Level.VarObject).Sun_IN, 0, 0, 0, 0, 0, 0, 'Elevator_Closing_SAFE');
Elevator_Closing_check_Kwan:
    Log("(NDT_Elevator) => Check if elevator is safe (Kwan)");
    MultipleCheck(2, 1, 0, 0, 1, 1, 0, 0, V08_SeoulOne(Level.VarObject).Kwan_IN, 0, 0, 0, 1, 0, 0, 0, 'Elevator_Closing_Kwan_safe');
    MultipleCheck(2, 1, 0, 0, 1, 1, 0, 0, V08_SeoulOne(Level.VarObject).Kwan_IN, 2, 0, 0, 1, 0, 0, 0, 'Elevator_Closing_Kwan_safe');
    MultipleCheck(2, 0, 0, 0, 1, 0, 0, 0, V08_SeoulOne(Level.VarObject).Kwan_IN, 0, 0, 0, 0, 0, 0, 0, 'Elevator_Closing_Kwan_safe');
    ChangeNavigationMesh(1, 'NavMeshActor_NDT', 'NDT_elevator',);
    ChangeVariableValue(Not_safe, 1, PEDVMT_SetTo);
    Sleep(1);
    Jump('Elevator_Closing_check_Sun');
Elevator_Closing_Kwan_safe:
    Log("(NDT_Elevator) => Elevator is safe (Kwan)");
    ChangeVariableValue(Not_safe, 0, PEDVMT_SetTo);
Elevator_Closing_check_Sun:
    Log("(NDT_Elevator) => Check if elevator is safe (Sun)");
    MultipleCheck(2, 1, 2, 0, 1, 2, 2, 0, V08_SeoulOne(Level.VarObject).Sun_IN, 0, Not_safe, 0, 1, 0, 0, 0, 'Elevator_Closing_SAFE');
    MultipleCheck(2, 1, 2, 0, 1, 2, 2, 0, V08_SeoulOne(Level.VarObject).Sun_IN, 2, Not_safe, 0, 1, 0, 0, 0, 'Elevator_Closing_SAFE');
    MultipleCheck(2, 2, 0, 0, 1, 2, 0, 0, V08_SeoulOne(Level.VarObject).Sun_IN, Not_safe, 0, 0, 0, 0, 0, 0, 'Elevator_Closing_SAFE');
    ChangeNavigationMesh(2, 'NavMeshActor_NDT', 'NDT_elevator',);
    Sleep(1);
    Jump('Elevator_Closing_check_Kwan');
Elevator_Closing_SAFE:
    Log("(NDT_Elevator) => Elevator is closed and safe (no live NPC inside)");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elevator_is_safe, 1, PEDVMT_SetTo);
    ChangeNavigationMesh(1, 'NavMeshActor_NDT', 'NDT_all_without_corridor',);
    ChangeNavigationMesh(2, 'NavMeshActor_NDT', 'NDT_all_without_corridor',);
    Log("(NDT_Elevator) => Activate mover_elevator to prevent Sam from rushing out of the elevator when triggered");
    Sleep(5);
    SendPatternEvent('P_08_SeoulOne_Objectives', 'Elevator_activated');
    Log("(NDT_Elevator) => Teleport alive NPCs far from here (just because the elevator is not actually moving, don't want them to mess around...)");
Check_NPC_1:
    Log("(NDT_Elevator) => Check NPC state for teleport");
    CheckNPCState(1, 'Check_NPC_2', NPCState_Dead);
    CheckNPCState(1, 'Check_NPC_2', NPCState_Unconscious);
    Jump('Elevator_OK_Teleport_NPC_1');
Check_NPC_2:
    Log("(NDT_Elevator) => Check NPC state for teleport");
    CheckNPCState(2, 'Check_NPC_3', NPCState_Dead);
    CheckNPCState(2, 'Check_NPC_3', NPCState_Unconscious);
    Jump('Elevator_OK_Teleport_NPC_2');
Check_NPC_3:
    Log("(NDT_Elevator) => Check NPC state for teleport");
    CheckNPCState(3, 'Check_NPC_4', NPCState_Dead);
    CheckNPCState(3, 'Check_NPC_4', NPCState_Unconscious);
    Jump('Elevator_OK_Teleport_NPC_3');
Check_NPC_4:
    Log("(NDT_Elevator) => Check NPC state for teleport");
    CheckNPCState(4, 'Check_NPC_5', NPCState_Dead);
    CheckNPCState(4, 'Check_NPC_5', NPCState_Unconscious);
    Jump('Elevator_OK_Teleport_NPC_4');
Check_NPC_5:
    Log("(NDT_Elevator) => Check NPC state for teleport");
    CheckNPCState(5, 'THE_END_Elevator', NPCState_Dead);
    CheckNPCState(5, 'THE_END_Elevator', NPCState_Unconscious);
    Jump('Elevator_OK_Teleport_NPC_5');
    End();
    Log("(NDT_Elevator) => Teleport ALIVE ONLY NPC out of the NDT to prevent weird sounds and reaction.");
Elevator_OK_Teleport_NPC_1:
    Log("(NDT_Elevator) => Teleport ALIVE ONLY NPC out of the NDT to prevent weird sounds and reaction.");
    Teleport(1, 'EInfoPoint_Lamb_NDT_Backup_01', true, true,);
    Jump('Check_NPC_2');
Elevator_OK_Teleport_NPC_2:
    Log("(NDT_Elevator) => Teleport ALIVE ONLY NPC out of the NDT to prevent weird sounds and reaction.");
    Teleport(2, 'EInfoPoint_Lamb_NDT_Backup_02', true, true,);
    Jump('Check_NPC_3');
Elevator_OK_Teleport_NPC_3:
    Log("(NDT_Elevator) => Teleport ALIVE ONLY NPC out of the NDT to prevent weird sounds and reaction.");
    Teleport(3, 'EInfoPoint_NDT_get_rid_03', true, true,);
    Jump('Check_NPC_4');
Elevator_OK_Teleport_NPC_4:
    Log("(NDT_Elevator) => Teleport ALIVE ONLY NPC out of the NDT to prevent weird sounds and reaction.");
    Teleport(4, 'EInfoPoint_NDT_get_rid_02', true, true,);
    Jump('Check_NPC_5');
Elevator_OK_Teleport_NPC_5:
    Log("(NDT_Elevator) => Teleport ALIVE ONLY NPC out of the NDT to prevent weird sounds and reaction.");
    Teleport(5, 'EInfoPoint_NDT_get_rid_01', true, true,);
    Jump('Stop_sound');
    End();
Ears_and_eyes_back:
    Log("");
    SendUnrealEvent('Ndt_NPC_01_Bong', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_01_Bong', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'EyesOpened');
    Log("(NDT_Elevator) => NormalHearing and EyesOpened DONE");
    ChangeNavigationMesh(3, 'NavMeshActor_NDT', 'NDT_upper_floor',);
    End();
Stop_sound:
    Log("(NDT_Elevator) => Stop elev sound");
    Sleep(12);
    Log("(NDT_Elevator) => Elevator loop sound stops");
	SoundActors[0].PlaySound(Sound'SCX_Mover.StopNgo_Elevator_Lp_1', SLOT_SFX);
THE_END_Elevator:
    Log("(NDT_Elevator) => THE END");
    End();
PEDEnd:
    End();
}

