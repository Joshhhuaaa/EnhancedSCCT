//=============================================================================
// P_10_Bathhouse_ShetlandFight
//=============================================================================
class P_10_Bathhouse_ShetlandFight extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Mus_Common.uax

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
        if (P.name == 'EShetland0')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceElite4')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceElite5')
            Members[3] = P.controller;
        if (P.name == 'EDisplaceElite6')
            Members[4] = P.controller;
        if (P.name == 'EDisplaceElite8')
            Members[5] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger18')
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
StartShetlandFightPattern:
    Log("This pattern handles the bomb difusal with Shetland in the Furnace_B.");
    ChangeObjectiveBeaconStatus("EliminateShetland", true, 1, "", false);
    SendUnrealEvent('EAIVolume_FurnaceB_BombDefusalCheckA');
    TriggerDynamicEvent('Furnace_B_Bomb01');
    SendPatternEvent('P_10_Bathhouse_Bomb_Lights', 'Switch_BombLight01');
    SendUnrealEvent('Shetland', 'NoHearing');
    SendUnrealEvent('Shetland', 'EyesClosed');
    Teleport(1, 'EInfoPoint_Furnace_B_Shetland_Start_Point01', false, false,);
    ChangeNavigationMesh(1, 'NavMeshActor_Furnace_B', ,);
    Goal_Set(1, GOAL_MoveTo, 'Start_MoveTo_P02', 9, Vect(6593.000000, 3039.000000, -250.000000), , 'EInfoPoint_Furnace_B_Shetland_Start_Point02', , , , , MOVE_StandJog, , , , , , , , , 1.000000, , , , , false);
    Sleep(5);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_010_01She', 0, , , 0, false);
    EndConversation(false);
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_BombWarning');
    WaitForGoal(GOAL_MoveTo, 1, , 'Start_MoveTo_P02');
    Log("Teleport Shetland");
    Teleport(1, 'EInfoPoint_Shetland_HiddenBox', true, true,);
    SendPatternEvent('P_10_Bathhouse_Bombs_Timers', 'StartTimer_Bomb01');
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.Play_theme_Mus_Gen_Shetland1', SLOT_Ambient);
    End();
DefuseBomb_01:
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).Bomb_01_Defused, 1, PEDVMT_SetTo);
    Log("Defuse bomb 1");
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.StopNGo_Mus_Gen_Shetland2', SLOT_Ambient);
    SendPatternEvent('P_10_Bathhouse_Bombs_Timers', 'StopBombTimerPattern');
    Teleport(2, 'EInfoPoint_FurnaceB_EDG_Entrance_SpawnPoint02', false, false,);
    Goal_Set(2, GOAL_MoveTo, 'B01_EDG01_MoveToStartPoint', 9, Vect(7296.000000, 3328.000000, -508.000000), , 'EInfoPoint_FurnaceB_EntranceSpawn_StartPoint', , , , , MOVE_StandJog, , , , , , , , , 0.600000, , , , , false);
    Goal_Default(2, GOAL_Patrol, 'B1_EDG01_Patrol01', 8, , , , 'Furnace_B_Bomb01_Patrol01');
    SendUnrealEvent('Shetland', 'NoHearing');
    SendUnrealEvent('Shetland', 'EyesClosed');
    Teleport(1, 'EInfoPoint_Furnace_B_Shetland_BombSpawn01_Point01', false, false,);
    Goal_Set(1, GOAL_Wait, 'Bomb01_Wait_P02', 9, Vect(6782.049316, 3039.565430, -245.995911), 'EInfoPoint_Furnace_B_Shetland_BombSpawn01_Point02_Focus', 'EInfoPoint_Furnace_B_Shetland_BombSpawn01_Point02', , , , 1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Bomb01_Wait_P02');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, 'Anim01', 8, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim02', 7, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_010_02She', 1, , , 0, true);
    EndConversation(false);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, 'Bomb01_MoveTo_P03', 9, Vect(6450.000000, 3359.000000, -249.000000), , 'EInfoPoint_Furnace_B_Shetland_BombSpawn01_Point03', , , , , MOVE_StandJog, , , , , , , , , 0.520000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, , 'Bomb01_MoveTo_P03');
    ResetGoals(1, '');
    Teleport(1, 'EInfoPoint_Shetland_HiddenBox', true, true,);
    TriggerDynamicEvent('Furnace_B_Bomb02');
    ChangeObjectiveBeaconStatus("Bombs", true, 1, "", false);
    SendPatternEvent('P_10_Bathhouse_Bomb_Lights', 'SwitchOff_BombsLight01');
    SendPatternEvent('P_10_Bathhouse_Bombs_Timers', 'StartTimer_Bomb02');
    SendPatternEvent('P_10_Bathhouse_Bomb_Lights', 'Switch_BombLight02');
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.StopNGo_Mus_Gen_Shetland1', SLOT_Ambient);
    End();
DefuseBomb_02:
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).Bomb_02_Defused, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.StopNGo_Mus_Gen_Shetland2', SLOT_Ambient);
    SendPatternEvent('P_10_Bathhouse_Bombs_Timers', 'StopBombTimerPattern');
    Teleport(3, 'EInfoPoint_FurnaceB_EDG_Entrance_SpawnPoint01', false, false,);
    Goal_Set(3, GOAL_MoveTo, 'B02_EDG01_MoveToStartPoint', 9, Vect(7296.000000, 3328.000000, -508.000000), , 'EInfoPoint_FurnaceB_EntranceSpawn_StartPoint', , , , , MOVE_StandJog, , , , , , , , , 0.600000, , , , , false);
    Goal_Default(3, GOAL_Patrol, 'B2_EDG01_Patrol01', 8, , , , 'Furnace_B_Bomb02_Patrol01');
    Teleport(4, 'EInfoPoint_FurnaceB_EDG_Entrance_SpawnPoint02', false, false,);
    Goal_Set(4, GOAL_MoveTo, 'B02_EDG02_MoveToStartPoint', 9, Vect(7296.000000, 3328.000000, -508.000000), , 'EInfoPoint_FurnaceB_EntranceSpawn_StartPoint', , , , , MOVE_StandJog, , , , , , , , , 0.600000, , , , , false);
    Goal_Default(4, GOAL_Patrol, 'B2_EDG02_Patrol02', 8, , , , 'Furnace_B_Bomb02_Patrol02');
    SendUnrealEvent('Shetland', 'NoHearing');
    SendUnrealEvent('Shetland', 'EyesClosed');
    Teleport(1, 'EInfoPoint_Furnace_B_Shetland_BombSpawn02_Point01', false, false,);
    Goal_Set(1, GOAL_Wait, 'Bomb02_Wait_P02', 9, Vect(0.000000, 0.000000, 0.000000), , 'EInfoPoint_Furnace_B_Shetland_BombSpawn02_Point02', , , , 1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Bomb02_Wait_P02');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, 'Anim01', 8, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim02', 7, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_010_03She', 1, , , 0, true);
    EndConversation(false);
    Goal_Set(1, GOAL_MoveTo, 'Bomb02_MoveTo_P03', 9, Vect(5785.000000, 3300.000000, -254.000000), , 'EInfoPoint_Furnace_B_Shetland_BombSpawn02_Point03', , , , , MOVE_StandWalk, , , , , , , , , 1.000000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'Bomb02_MoveTo_P03');
    ResetGoals(1, '');
    Teleport(1, 'EInfoPoint_Shetland_HiddenBox', true, true,);
    ChangeNavigationMesh(2, 'NavMeshActor_Furnace_B', 'ALL_Restricted',);
    ChangeNavigationMesh(3, 'NavMeshActor_Furnace_B', 'ALL_Restricted',);
    ChangeNavigationMesh(4, 'NavMeshActor_Furnace_B', 'ALL_Restricted',);
    TriggerDynamicEvent('Furnace_B_Bomb03');
    ChangeObjectiveBeaconStatus("Bombs", true, 2, "", false);
    SendPatternEvent('P_10_Bathhouse_Bomb_Lights', 'SwitchOff_BombsLight02');
    SendPatternEvent('P_10_Bathhouse_Bombs_Timers', 'StartTimer_Bomb03');
    SendPatternEvent('P_10_Bathhouse_Bomb_Lights', 'Switch_BombLight03');
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.StopNGo_Mus_Gen_Shetland1', SLOT_Ambient);
    End();
DefuseBomb_03:
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).Bomb_03_Defused, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.StopNGo_Mus_Gen_Shetland2', SLOT_Ambient);
    SendPatternEvent('P_10_Bathhouse_Objectives', 'OBJ_10_P_50_Completed');
    SendPatternEvent('P_10_Bathhouse_Bombs_Timers', 'StopBombTimerPattern');
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).BombDefusalCompleted, 1, PEDVMT_SetTo);
    Teleport(1, 'EInfoPoint_Furnace_B_Shetland_BombSpawn03_Point01', false, false,);
    Goal_Set(1, GOAL_Wait, 'Bomb03_Wait_P02', 9, Vect(5903.625000, 2835.951904, -241.000000), , 'EInfoPoint_Furnace_B_Shetland_BombSpawn03_Point02', , , , 1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Bomb03_Wait_P02');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, 'Anim01', 8, , , , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim02', 7, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_010_04She', 1, , , 0, true);
    EndConversation(false);
    Goal_Set(1, GOAL_MoveTo, 'Bomb03_MoveTo_P03', 9, Vect(4985.011719, 2955.073730, -235.000000), , 'EInfoPoint_Furnace_B_Shetland_BombSpawn03_Point03', , , , , MOVE_StandJog, , , , , , , , , 1.000000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'Bomb03_MoveTo_P03');
    ResetGoals(1, '');
    Teleport(1, 'EInfoPoint_Shetland_HiddenBox', false, false,);
    ChangeNavigationMesh(2, 'NavMeshActor_Furnace_B', 'ALL_NonRestricted',);
    ChangeNavigationMesh(3, 'NavMeshActor_Furnace_B', 'ALL_NonRestricted',);
    ChangeNavigationMesh(4, 'NavMeshActor_Furnace_B', 'ALL_NonRestricted',);
    ChangeNavigationMesh(5, 'NavMeshActor_Furnace_B', 'ALL_NonRestricted',);
    ChangeObjectiveBeaconStatus("EliminateShetland", true, 2, "", false);
    SendPatternEvent('P_10_Bathhouse_Bomb_Lights', 'SwitchOff_BombsLight03');
    Teleport(5, 'EInfoPoint_FurnaceB_EDG_Exit_SpawnPoint', false, false,);
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.StopNGo_Mus_Gen_Shetland3', SLOT_Ambient);
    End();
PEDEnd:
    End();
}

