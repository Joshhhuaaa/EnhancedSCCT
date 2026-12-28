//=============================================================================
// P_10_Bathhouse_PublicBathsValve01
//=============================================================================
class P_10_Bathhouse_PublicBathsValve01 extends EPattern;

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
        if (P.name == 'EJapaneseServant3')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject29')
            SoundActors[0] = A;
        if (A.name == 'ESoundTrigger1')
            SoundActors[1] = A;
        if (A.name == 'ESoundTrigger0')
            SoundActors[2] = A;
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
StartPublicBathsValve01Pattern:
    Log("This pattern handles the logic of the valve controlling the pressure steam in the main public bath.");
    CheckVariables(SteamON, PEDOT_Equal, 0, 'StartSteam');
    CheckVariables(SteamON, PEDOT_Equal, 1, 'StopSteam');
StartSteam:
    Log("Start the steam.");
	SoundActors[0].PlaySound(Sound'SCX_SoundEvent.Play_random_Sfx_tubeGrate', SLOT_SFX);
	SoundActors[1].PlaySound(Sound'SCX_Machine.Play_Sfx_Gaz_ReleaseL_1', SLOT_SFX);
	SoundActors[2].PlaySound(Sound'SCX_Machine.Play_SFX_Gaz_ReleaseR_1', SLOT_SFX);
    SetDistanceFog('EZoneInfo_PublicBaths_Bath02', 100, 400, 254, 10);
    SetDistanceFog('EZoneInfo_TunnelEnd', 100.000000, 400.000000, 250, 10);
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath02_E01', 'Toggle');
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath02_E02', 'Toggle');
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath02_E03', 'Toggle');
    ChangeVariableValue(SteamON, 1, PEDVMT_SetTo);
    End();
StopSteam:
    Log("Stop the steam.");
	SoundActors[0].PlaySound(Sound'SCX_SoundEvent.Play_random_Sfx_tubeGrate', SLOT_SFX);
    SetDistanceFog('EZoneInfo_PublicBaths_Bath02', 100, 400, 0, 10);
    SetDistanceFog('EZoneInfo_TunnelEnd', 100.000000, 400.000000, 0, 10);
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath02_E01', 'Toggle');
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath02_E02', 'Toggle');
    SendUnrealEvent('XSmokeCloud_PublicBaths_Bath02_E03', 'Toggle');
    ChangeVariableValue(SteamON, 0, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

