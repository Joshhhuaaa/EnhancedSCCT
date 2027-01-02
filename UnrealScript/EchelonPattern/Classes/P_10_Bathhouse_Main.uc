//=============================================================================
// P_10_Bathhouse_Main
//=============================================================================
class P_10_Bathhouse_Main extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Fire.uax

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
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject90')
            SoundActors[0] = A;
        if (A.name == 'EGameplayObject75')
            SoundActors[1] = A;
        if (A.name == 'EGameplayObject74')
            SoundActors[2] = A;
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
Main:
    Log("This pattern handles the level events and the global logic.");
    SendPatternEvent('P_10_Bathhouse_Objectives', 'StartMapInitialObjectives');
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_TapPhoneLines');
    SendUnrealEvent('EAIVolume_BigFightSetup');
    SendUnrealEvent('EFireVolume_Furnace_B_BombFireVolume01');
    SendUnrealEvent('EFireVolume_Furnace_B_BombFireVolume02');
    SendUnrealEvent('EFireVolume_Furnace_B_BombFireVolume03');
    SendUnrealEvent('EAIVolume_EavesdropMeeting');
    SendUnrealEvent('EAIVolume_PrivateBaths_VentChat01_A');
    SendUnrealEvent('EAIVolume_PrivateBaths_VentChat01_B');
    SendUnrealEvent('EAIVolume_FurnaceB_BombDefusalCheckA');
    SendPatternEvent('P_10_Bathhouse_PublicBathsValve01', 'StopSteam');
    SendPatternEvent('P_10_Bathhouse_PublicBathsValve02', 'StopSteam');
    SendPatternEvent('P_10_Bathhouse_NeonSign', 'StartNeonLightsPattern');
    SendUnrealEvent('Emitter_PrivateBaths_ElectricLight01', 'Toggle');
    SendPatternEvent('P_10_Bathhouse_Bomb_Lights', 'SwitchOff_BombsLights');
    SendPatternEvent('P_10_Bathhouse_AlarmCheck', 'StartAlarmCheckPattern');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane01', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane02', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane03', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane04', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane05', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane06', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane07', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane08', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane09', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane10', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane11', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane12', 'Hide');
    SendUnrealEvent('EGameplayObject_HelicopterLightCone', 'Hide');
    SendUnrealEvent('ELaptop_PrivateBaths_ShetlandLaptop', 'Hide');
    SendUnrealEvent('EGameplayObject_RestaurantDrill01', 'Hide');
    SendUnrealEvent('ECollisionSteam_Turret03_A', 'Hide');
    SendUnrealEvent('ECollisionSteam_Turret03_C', 'Hide');
    SendPatternEvent('P_10_Bathhouse_TechnicianRepair', 'StartTechnicianRepairPattern');
    SendUnrealEvent('EGameplayObjectLight_PrivateBaths_CeilingLightFightDestroyed', 'Deactivate');
    SendUnrealEvent('Emitter_PrivateBaths_ElectricLight01', 'Toggle');
    SendUnrealEvent('EGameplayObjectLight_PrivateBaths_CeilingLightFightDestroyed', 'Hide');
    SendUnrealEvent('ESBRopeActor_PrivateBaths_CeilingLightRope', 'Hide');
    SendUnrealEvent('EAIVolume_MeetingSpyingReminder');
    Log("TESTS SECTION");
    End();
PlayFireSound01:
    Log("");
	SoundActors[0].PlaySound(Sound'SCX_Fire.Play_Sfx_Car_Burning_1', SLOT_SFX);
    End();
PlayFireSound02:
    Log("");
	SoundActors[1].PlaySound(Sound'SCX_Fire.Play_Sfx_Car_Burning_1', SLOT_SFX);
    End();
PlayFireSound03:
    Log("");
	SoundActors[2].PlaySound(Sound'SCX_Fire.Play_Sfx_Car_Burning_1', SLOT_SFX);
    End();
PEDEnd:
    End();
}

