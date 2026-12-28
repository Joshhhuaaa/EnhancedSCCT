//=============================================================================
// P_02_Seoulthree_hotel
//=============================================================================
class P_02_Seoulthree_hotel extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\Coop_Seoul_Amb.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Mus_Common.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int opened;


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

    strOutput = strOutput @ "opened =" @ opened $ "LINE_BREAK";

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
        if (A.name == 'EGameplayObject52')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    opened = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
openlight:
    Log("We open the light.");
	SoundActors[0].PlaySound(Sound'Coop_Seoul_Amb.Play_Sfx_C02_PowerUp', SLOT_SFX);
    SendUnrealEvent('ELightSwitch7');
    Sleep(1);
    SendUnrealEvent('EPowerBox0', 'activate');
    End();
timer_tanks:
    Log("We set the timer for the tanks( no other place to do it )");
    SendPatternEvent('Lambertcomms', 'destroytanks');
    Sleep(60);
    SendPatternEvent('Lambertcomms', 'tank_fourmin');
    Sleep(60);
    SendPatternEvent('Lambertcomms', 'tank_threemin');
    Sleep(60);
    SendPatternEvent('Lambertcomms', 'tank_twomin');
    Sleep(30);
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.Play_theme_Mus_Gen_Shetland1', SLOT_Ambient);
    Sleep(30);
    SendPatternEvent('Lambertcomms', 'tank_onemin');
    Sleep(30);
	SoundActors[0].PlaySound(Sound'Coop_Seoul_Amb.Play_Sfx_C02_Plane2_30s', SLOT_Ambient);
    Sleep(30);
    SendPatternEvent('Lambertcomms', 'tank_nomoretime');
    End();
timer_tanks_over:
    Log("We stop the timer because the tanks have been destroyed");
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.Stop_theme_Mus_Gen_Shetland1', SLOT_Ambient);
    End();
fake_time_tanks:
    Log("We put a fake timer on the tanks so the players have enough time to destroy both tanks.");
    Sleep(240);
    Jump('timer_tanks');
    End();
PEDEnd:
    End();
}

