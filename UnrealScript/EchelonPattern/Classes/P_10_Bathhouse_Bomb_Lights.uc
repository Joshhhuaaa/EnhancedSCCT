//=============================================================================
// P_10_Bathhouse_Bomb_Lights
//=============================================================================
class P_10_Bathhouse_Bomb_Lights extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\Coop_GCS_SFX.uax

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
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObjectLight10')
            SoundActors[0] = A;
        if (A.name == 'EGameplayObjectLight8')
            SoundActors[1] = A;
        if (A.name == 'EGameplayObjectLight35')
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
BombsLightsPattern:
    Log("This pattern handles the lights flashing on the bombs.");
SwitchOff_BombsLights:
    Log("Switch all the lights off at the beginning of the map.");
    SendUnrealEvent('EGameplayObjectLight_Bomb01', 'Deactivate');
    SendUnrealEvent('EGameplayObjectLight_Bomb02', 'Deactivate');
    SendUnrealEvent('EGameplayObjectLight_Bomb03', 'Deactivate');
    End();
Switch_BombLight01:
    Log("Switch off bomb light 01.");
    SendUnrealEvent('EGameplayObjectLight_Bomb01', 'Activate');
	SoundActors[0].PlaySound(Sound'Coop_GCS_SFX.Play_Bomb_BipSec', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(1);
    SendUnrealEvent('EGameplayObjectLight_Bomb01', 'Deactivate');
    Sleep(1);
    Jump('Switch_BombLight01');
Switch_BombLight02:
    Log("");
    SendUnrealEvent('EGameplayObjectLight_Bomb02', 'Activate');
	SoundActors[1].PlaySound(Sound'Coop_GCS_SFX.Play_Bomb_BipSec', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(1);
    SendUnrealEvent('EGameplayObjectLight_Bomb02', 'Deactivate');
    Sleep(1);
    Jump('Switch_BombLight02');
Switch_BombLight03:
    Log("");
    SendUnrealEvent('EGameplayObjectLight_Bomb03', 'Activate');
	SoundActors[2].PlaySound(Sound'Coop_GCS_SFX.Play_Bomb_BipSec', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(1);
    SendUnrealEvent('EGameplayObjectLight_Bomb03', 'Deactivate');
    Sleep(1);
    Jump('Switch_BombLight03');
SwitchOff_BombsLight01:
    Log("");
	SoundActors[0].PlaySound(Sound'Coop_GCS_SFX.Play_Bomb_CutW', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('EGameplayObjectLight_Bomb01', 'Deactivate');
    End();
SwitchOff_BombsLight02:
    Log("");
	SoundActors[1].PlaySound(Sound'Coop_GCS_SFX.Play_Bomb_CutW', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('EGameplayObjectLight_Bomb02', 'Deactivate');
    End();
SwitchOff_BombsLight03:
    Log("");
	SoundActors[2].PlaySound(Sound'Coop_GCS_SFX.Play_Bomb_CutW', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('EGameplayObjectLight_Bomb03', 'Deactivate');
    End();
PEDEnd:
    End();
}

