//=============================================================================
// P_10_Bathhouse_PublicBathsValve02
//=============================================================================
class P_10_Bathhouse_PublicBathsValve02 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_SoundEvent.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Machine.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int SteamON;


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

    strOutput = strOutput @ "SteamON =" @ SteamON $ "LINE_BREAK";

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
        if (A.name == 'ESoundTrigger10')
            SoundActors[0] = A;
        if (A.name == 'ESoundTrigger11')
            SoundActors[1] = A;
    }

    if (!bInit)
    {
		bInit = true;
    SteamON = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartPublicBathsValve02Pattern:
    Log("This pattern handles the logic of the valve controlling the pressure steam in the warm damp bath.");
    CheckVariables(SteamON, PEDOT_Equal, 0, 'StartSteam');
    CheckVariables(SteamON, PEDOT_Equal, 1, 'StopSteam');
StartSteam:
    Log("Start the steam.");
	SoundActors[0].PlaySound(Sound'SCX_SoundEvent.Play_random_Sfx_tubeGrate', SLOT_SFX);
	SoundActors[1].PlaySound(Sound'SCX_Machine.Play_Sfx_Gaz_ReleaseL_1', SLOT_SFX);
    SetDistanceFog('EZoneInfo_PublicBaths_Bath03', 10, 400, 254, 10);
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath03_E01', 'Toggle');
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath03_E02', 'Toggle');
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath03_E03', 'Toggle');
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath03_E04', 'Toggle');
    SendUnrealEvent('ECollisionSteam_Turret03_A', 'Col');
    SendUnrealEvent('ECollisionSteam_Turret03_B', 'Col');
    SendUnrealEvent('ECollisionSteam_Turret03_C', 'Col');
    ChangeVariableValue(SteamON, 1, PEDVMT_SetTo);
ExitStarSteam:
    End();
StopSteam:
    Log("Stop the steam.");
	SoundActors[0].PlaySound(Sound'SCX_SoundEvent.Play_random_Sfx_tubeGrate', SLOT_SFX);
    SetDistanceFog('EZoneInfo_PublicBaths_Bath03', 100, 400, 27, 10);
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath03_E01', 'Toggle');
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath03_E02', 'Toggle');
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath03_E03', 'Toggle');
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath03_E04', 'Toggle');
    SendUnrealEvent('ECollisionSteam_Turret03_A', 'UnCol');
    SendUnrealEvent('ECollisionSteam_Turret03_B', 'UnCol');
    SendUnrealEvent('ECollisionSteam_Turret03_C', 'UnCol');
    ChangeVariableValue(SteamON, 0, PEDVMT_SetTo);
ExitStopSteam:
    End();
PEDEnd:
    End();
}

