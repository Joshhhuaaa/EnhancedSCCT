//=============================================================================
// P_08_SeoulOne_NDT_C4
//=============================================================================
class P_08_SeoulOne_NDT_C4 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Mover.uax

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
        if (P.name == 'ENorthKoreanSoldier2')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier1')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger0')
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
    Log("Describe the behavior of the soldiers using C4 on the glass door of the Communication room in the NDT");
    Log("");
C4_Post_Check:
    Log("(C4) => Post search/attack: check state");
    Log("[NDT_C4) => Door opened ?");
    CheckVariables(V08_SeoulOne(Level.VarObject).C4_door_opened, PEDOT_Equal, 1, 'C4_Enter_room');
    Log("[NDT_C4) => Standard conversation not started");
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V08_SeoulOne(Level.VarObject).C4_std_conv_started, V08_SeoulOne(Level.VarObject).C4_std_conv_completed, V08_SeoulOne(Level.VarObject).C4_explode, 0, 0, 0, 0, 0, 'C4_Start');
    Log("[NDT_C4) => Standard conversation not completed");
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V08_SeoulOne(Level.VarObject).C4_std_conv_started, V08_SeoulOne(Level.VarObject).C4_std_conv_completed, V08_SeoulOne(Level.VarObject).C4_explode, 0, 1, 0, 0, 0, 'C4_Back_to_cover');
    Log("[NDT_C4) => Standard conversation completed BUT no explosion yet");
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V08_SeoulOne(Level.VarObject).C4_std_conv_started, V08_SeoulOne(Level.VarObject).C4_std_conv_completed, V08_SeoulOne(Level.VarObject).C4_explode, 0, 1, 1, 0, 0, 'C4_Back_to_cover');
    Log("[NDT_C4) =>Explosion done");
    CheckVariables(V08_SeoulOne(Level.VarObject).C4_explode, PEDOT_Equal, 1, 'C4_Enter_room');
    Log("[NDT_C4) => C4_Post_Check FAILED !!");
    End();
    Log("");
C4_Pre_Check:
    Log("(C4) => Pre search/attack: init and check state");
    SendUnrealEvent('Ndt_NPC_01_Bong', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_01_Bong', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'EyesOpened');
    Log("[NDT_C4) => NormalHearing and EyesOpened DONE");
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V08_SeoulOne(Level.VarObject).C4_door_opened, V08_SeoulOne(Level.VarObject).Sam_IN, V08_SeoulOne(Level.VarObject).C4_explode, 0, 0, 1, 0, 0, 'C4_Pre_Check_subnav1');
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V08_SeoulOne(Level.VarObject).C4_door_opened, V08_SeoulOne(Level.VarObject).C4_explode, 0, 0, 1, 0, 0, 0, 'C4_Pre_Check_subnav2');
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V08_SeoulOne(Level.VarObject).C4_door_opened, V08_SeoulOne(Level.VarObject).C4_explode, 0, 0, 0, 1, 0, 0, 'C4_Pre_Check_subnav2');
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V08_SeoulOne(Level.VarObject).C4_door_opened, V08_SeoulOne(Level.VarObject).C4_explode, 0, 0, 0, 0, 0, 0, 'C4_Pre_Check_subnav1');
C4_Pre_Check_subnav1:
    Log("(C4) => Pre search/attack: change subnavmesh 1");
    ChangeNavigationMesh(1, 'NavMeshActor_NDT', 'NDT_without_com',);
    ChangeNavigationMesh(2, 'NavMeshActor_NDT', 'NDT_without_com',);
C4_Pre_Check_subnav2:
    Log("(C4) => Pre search/attack: change subnavmesh 2");
    ChangeNavigationMesh(1, 'NavMeshActor_NDT', 'NDT_all',);
    ChangeNavigationMesh(2, 'NavMeshActor_NDT', 'NDT_all',);
    End();
C4_Start:
    Log("(C4) => Soldiers start talking");
    Log("[NDT_C4) => Door opened ?");
    CheckVariables(V08_SeoulOne(Level.VarObject).C4_door_opened, PEDOT_Equal, 1, 'C4_Enter_room');
    CheckVariables(V08_SeoulOne(Level.VarObject).C4_std_conv_started, PEDOT_Equal, 1, 'C4_Back_to_cover');
    SendPatternEvent('P_08_SeoulOne_Conv_NDT_C4', 'Before_Explosion');
    End();
C4_GoToCover:
    Log("(C4) => Soldiers go to covers");
    SendUnrealEvent('Ndt_NPC_01_Bong', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_01_Bong', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'EyesOpened');
    Log("[NDT_C4) => NormalHearing and EyesOpened DONE");
    ResetGoals(2, '');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, 'to_cover_1', 3, Vect(-13252.402344, -3707.264160, -203.000000), , 'EInfoPoint_Bong_2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_MoveTo, 'to_cover_2', 3, Vect(-13255.430664, -4114.975586, -203.000000), , 'EInfoPoint_Feng_3', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Default(1, GOAL_Wait, 'cover1', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_CrouchWalk, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, 'cover2', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_CrouchWalk, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_MoveTo, 1, , 'to_cover_1');
    WaitForGoal(GOAL_MoveTo, 2, , 'to_cover_2');
    Sleep(1);
    Jump('C4_Explosion');
C4_Back_to_cover:
    Log("(C4) => Soldiers back to covers after std conv interruption and if the C4 hasn't exploded");
    SendUnrealEvent('Ndt_NPC_01_Bong', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_01_Bong', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'EyesOpened');
    Log("[NDT_C4) => NormalHearing and EyesOpened DONE");
    Goal_Set(1, GOAL_MoveTo, 'to_cover_1', 3, Vect(-13252.402344, -3707.264160, -203.000000), , 'EInfoPoint_Bong_2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_MoveTo, 'to_cover_2', 3, Vect(-13715.670898, -4261.071289, -195.000000), , 'EInfoPoint_Feng_2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Default(1, GOAL_Wait, 'cover1b', 2, Vect(0.000000, 0.000000, 0.000000), , 'EInfoPoint_Bong_2', , , , , MOVE_NotSpecified, , MOVE_CrouchWalk, 0.2);
    Goal_Default(2, GOAL_Wait, 'cover2b', 2, Vect(0.000000, 0.000000, 0.000000), , 'EInfoPoint_Feng_2', , , , , MOVE_NotSpecified, , MOVE_CrouchWalk, 0.2);
    WaitForGoal(GOAL_MoveTo, 1, , 'to_cover_1');
    WaitForGoal(GOAL_MoveTo, 2, , 'to_cover_2');
    SendPatternEvent('P_08_SeoulOne_Conv_NDT_C4', 'Blow_the_door');
    Sleep(2);
C4_Explosion:
    Log("(C4) => BOOOOM!");
    SendUnrealEvent('Ndt_NPC_01_Bong', 'IgnoreSearchRequest');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'IgnoreSearchRequest');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'IgnoreSearchRequest');
    SendUnrealEvent('Ndt_NPC_01_Bong', 'NoHearing');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'NoHearing');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'NoHearing');
    SendUnrealEvent('XExplosion_NDT', 'Activate');
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_03_GroundExplosion', SLOT_SFX);
    Sleep(0.5);
    SendUnrealEvent('EC4', 'Activate');
    SendUnrealEvent('EKeyPad', 'INTERACTION_Deactivate');
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).C4_door_opened, 1, PEDVMT_SetTo);
    Sleep(3);
    SendUnrealEvent('Ndt_NPC_01_Bong', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_01_Bong', 'AcknowledgeSearchRequest');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'AcknowledgeSearchRequest');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'AcknowledgeSearchRequest');
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).C4_explode, 1, PEDVMT_SetTo);
    Sleep(2);
C4_Enter_room:
    Log("(C4) => Soldiers enter Com room");
    ChangeNavigationMesh(1, 'NavMeshActor_NDT', 'NDT_com_only',);
    ChangeNavigationMesh(2, 'NavMeshActor_NDT', 'NDT_com_only',);
    Log("");
    Goal_Default(1, GOAL_Wait, '700', 3, Vect(-14061.478516, -3575.164063, -190.000000), , 'EInfoPoint_Drives', , 'KbrdStNmFd1', , , MOVE_StandWalk, , MOVE_StandWalk, 0.2);
    Sleep(5);
    Goal_Default(2, GOAL_Wait, '710', 3, Vect(-13802.887695, -3594.670654, -212.000000), , 'EInfoPoint_Drives_2', , , , 5, MOVE_StandWalk, , MOVE_StandWalk, 0.2);
    WaitForGoal(GOAL_Wait, 2, , '710');
    Goal_Set(2, GOAL_Anim, 'Scratch', 4, , , , , 'WaitStNmFd2_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Scratch');
    Sleep(1 + FRand() * (6 - 1));
C4_Feng_patrol:
    Log("(C4) => Feng starts patrolling");
    ChangeNavigationMesh(2, 'NavMeshActor_NDT', 'NDT_all',);
    Goal_Default(2, GOAL_Patrol, 'Pat', 9, , , , 'PAT_NDT_Feng');
    End();
    Log("");
Wait_animations:
    Log("(C4) => Feng is waiting");
    Sleep(7 + FRand() * (10 - 7));
    JumpRandom('Cough', 0.20, 'RubEyes', 0.45, 'WipeForehead', 0.70, 'Odeur', 0.75, 'Scratch', 1.00);
Cough:
    Goal_Set(2, GOAL_Anim, 'Cough', 4, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Cough');
    Jump('Wait_animations');
RubEyes:
    Goal_Set(2, GOAL_Anim, 'RubEyes', 4, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 2, , 'RubEyes');
    Jump('Wait_animations');
WipeForehead:
    Goal_Set(2, GOAL_Anim, 'WipeForehead', 4, , , , , 'WaitStNmFd2_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'WipeForehead');
    Jump('Wait_animations');
Odeur:
    Goal_Set(2, GOAL_Anim, 'Odeur', 4, , , , , 'WaitStNmFd2_odeur', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 2, , 'Odeur');
    Jump('Wait_animations');
Scratch:
    Goal_Set(2, GOAL_Anim, 'Scratch', 4, , , , , 'WaitStNmFd2_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'Scratch');
    Jump('Wait_animations');
THE_END_C4:
    Log("(C4) => THE END");
    End();
PEDEnd:
    End();
}

