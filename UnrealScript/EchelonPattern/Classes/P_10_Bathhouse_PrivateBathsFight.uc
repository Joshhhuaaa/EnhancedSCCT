//=============================================================================
// P_10_Bathhouse_PrivateBathsFight
//=============================================================================
class P_10_Bathhouse_PrivateBathsFight extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Dysfunction.uax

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
        if (P.name == 'EJapaneseSDFElite2')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFElite3')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceElite10')
            Members[3] = P.controller;
        if (P.name == 'EDisplaceElite9')
            Members[4] = P.controller;
        if (P.name == 'EDisplaceSoldier0')
            Members[5] = P.controller;
        if (P.name == 'EDisplaceTechnician0')
            Members[6] = P.controller;
        if (P.name == 'EJapaneseSDFElite0')
            Members[7] = P.controller;
        if (P.name == 'EJapaneseSDFElite1')
            Members[8] = P.controller;
        if (P.name == 'EJapaneseSDFElite6')
            Members[9] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObjectLight64')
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
StartPrivateBathsFightPattern:
    Log("This pattern handles the fight sequence occuring in the private baths after the meeting with Shetland and the ISDF representatives.");
Fight_01:
    Log("This section handles the fight occuring right next to the big private baths.");
    SendUnrealEvent('EAIVolume_BigFightSetup');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane01', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane02', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane03', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane04', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane05', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane06', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane07', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane08', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane09', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane10', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane11', 'UnHide');
    SendUnrealEvent('StaticMeshActor_PrivateBathsFightDamagePlane12', 'UnHide');
    SendUnrealEvent('EGameplayObjectLight_PrivateBaths_CeilingLightFightNormal', 'Deactivate');
    SendUnrealEvent('EGameplayObjectLight_PrivateBaths_CeilingLightFightNormal', 'Hide');
    SendUnrealEvent('EGameplayObject_PrivateBaths_PlantHide_Plant', 'Hide');
    SendUnrealEvent('StaticMeshActor_PrivateBaths_PlantHide_Pot', 'Hide');
    SendUnrealEvent('EGameplatObject_PrivateBaths_PhoneHide', 'Hide');
    SendUnrealEvent('EGameplayObjectLight_PrivateBaths_CeilingLightFightDestroyed', 'UnHide');
    SendUnrealEvent('EGameplayObjectLight_PrivateBaths_CeilingLightFightDestroyed', 'Activate');
    SendUnrealEvent('ESBRopeActor_PrivateBaths_CeilingLightRope', 'UnHide');
    SendUnrealEvent('Emitter_PrivateBaths_ElectricLight01', 'Toggle');
    SendPatternEvent('P_10_Bathhouse_BrokenLight', 'StartBrokenLightPattern');
    SendPatternEvent('P_10_Bathhouse_FakeFight', 'StopFakeFightPattern');
    TriggerDynamicEvent('PBaths_Barricades');
    Teleport(1, 'EInfoPoint_PrivateBaths_Fight01_IEG01_Spawn', false, false,);
    Teleport(2, 'EInfoPoint_PrivateBaths_Fight01_IEG02_Spawn', false, false,);
    Teleport(9, 'EInfoPoint_PrivateBaths_ISDF05_PrivateBathsFight', false, false,);
    Teleport(3, 'EInfoPoint_PrivateBaths_Fight01_DEG01_Spawn', false, false,);
    Teleport(4, 'EInfoPoint_PrivateBaths_Fight01_DEG02_Spawn', false, false,);
    Teleport(5, 'EInfoPoint_PrivateBaths_DG_MeetingReady_HiddenBox_01', true, true,);
    Teleport(6, 'EInfoPoint_PrivateBaths_DisplaceTech_HiddenBox_01', true, true,);
    Teleport(7, 'EInfoPoint_PrivateBaths_ISDFSoldier03_HiddenBox', true, true,);
    Teleport(8, 'EInfoPoint_PrivateBaths_ISDFSoldier04_HiddenBox', true, true,);
	SoundActors[0].PlaySound(Sound'SCX_Dysfunction.Play_Sfx_Light_Flicker', SLOT_SFX);
    SendUnrealEvent('PrivateBaths_ISDFG_05', 'IgnoreSearchRequest');
    Goal_Set(1, GOAL_Shoot, 'Attack', 9, , , 'PrivateBaths_EDG_02', , , , , MOVE_NotSpecified, , , , , , , true);
    Sleep(10);
    SendUnrealEvent('EFragGrenade_PrivateBaths_SfxGrenade01', 'UnHide');
    SendUnrealEvent('EFragGrenade_PrivateBaths_SfxGrenade01', 'EVENT_Destroy');
    Sleep(0.5);
    SendUnrealEvent('EFragGrenade_PrivateBaths_SfxGrenade02', 'UnHide');
    SendUnrealEvent('EFragGrenade_PrivateBaths_SfxGrenade02', 'EVENT_Destroy');
    Sleep(0.5);
    SendUnrealEvent('EFragGrenade_PrivateBaths_SfxGrenade03', 'UnHide');
    SendUnrealEvent('EFragGrenade_PrivateBaths_SfxGrenade03', 'EVENT_Destroy');
    SendUnrealEvent('ECandle_PrivateBaths_Candle01', 'Deactivate');
    Sleep(5);
    SendUnrealEvent('EFragGrenade_PrivateBaths_SfxGrenade04', 'UnHide');
    SendUnrealEvent('EFragGrenade_PrivateBaths_SfxGrenade04', 'EVENT_Destroy');
    Sleep(3);
    SendUnrealEvent('EFragGrenade_PrivateBaths_SfxGrenade05', 'UnHide');
    SendUnrealEvent('EFragGrenade_PrivateBaths_SfxGrenade05', 'EVENT_Destroy');
StopPrivateBathsFightPattern:
    Log("");
    End();
PEDEnd:
    End();
}

