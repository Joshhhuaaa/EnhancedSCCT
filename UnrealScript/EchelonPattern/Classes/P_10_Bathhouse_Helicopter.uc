//=============================================================================
// P_10_Bathhouse_Helicopter
//=============================================================================
class P_10_Bathhouse_Helicopter extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax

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
        if (A.name == 'EGameplayObject72')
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
StartHelicopterPattern:
    Log("This pattern handles the behviour of the helicopter circling on the roof during the memorable moment.");
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.Play_Sfx_10Helico_Fly_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    SendUnrealEvent('Helico');
    ChangeNavigationMesh(1, 'NavmeshActor_Roof', ,);
    Teleport(1, 'EInfoPoint_Roof_ShetlandStartPoint', false, false,);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Helicopter", "POPUPMESSAGE_0001", false, false);
    End();
CompleteKillShetlandObjective:
    Log("");
    SendUnrealEvent('EGameplayObject_HelicopterLightCone', 'UnHide');
    SendPatternEvent('P_10_Bathhouse_Objectives', 'OBJ_10_P_40_Completed');
    End();
StopHelicopterPattern:
    Log("This pattern handles the behviour of the helicopter circling on the roof during the memorable moment.");
    End();
PEDEnd:
    End();
}

