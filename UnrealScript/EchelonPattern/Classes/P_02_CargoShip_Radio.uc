//=============================================================================
// P_02_CargoShip_Radio
//=============================================================================
class P_02_CargoShip_Radio extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_TV.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Dysfunction.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int RadioOnOff;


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

    strOutput = strOutput @ "RadioOnOff =" @ RadioOnOff $ "LINE_BREAK";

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
        if (A.name == 'XLGHRadio0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    RadioOnOff = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern manages the radio gameplay object in the office lounge");
    Log("Radio State");
StartRadio:
    Log("P_Radio******************************(Label)**********StartRadio");
    SendUnrealEvent('StartRadioVolume1');
    SendUnrealEvent('StartRadioVolume2');
    SendUnrealEvent('StartRadioVolume3');
    SendUnrealEvent('Radio', 'ToggleUse');
    End();
ToggleRadio:
    Log("P_Radio******************************(Label)**********ToggleRadio*********(The radio is toggled)");
    CheckVariables(RadioOnOff, PEDOT_Equal, 0, 'RadioOn');
    CheckVariables(RadioOnOff, PEDOT_Equal, 1, 'RadioOff');
    End();
RadioOn:
    Log("P_Radio******************************(Label)******RadioOn****The radio is off and is being turned on");
    ChangeVariableValue(RadioOnOff, 1, PEDVMT_SetTo);
    Jump('ListenMusic');
    End();
RadioOff:
    Log("P_Radio******************************(Label)******RadioOff*******The radio is on and is being turned off");
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    ChangeVariableValue(RadioOnOff, 0, PEDVMT_SetTo);
    End();
    Log("WORKING RADIO");
ListenMusic:
    Log("P_Radio******************************(Label)*****ListenMusic********The radio plays music");
	LatentPlaySound(0, Sound'SCX_TV.Play_Sfx_RadioMusicIntro', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
ListenMusicNoIntro:
    SendPatternEvent('OfficerQuarters', 'FootTap');
	SoundActors[0].PlaySound(Sound'SCX_TV.Play_Sfx_Radio_RockMetal_2', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Sleep(30 + FRand() * (90 - 30));
	LatentPlaySound(0, Sound'SCX_TV.Stop_Sfx_Radio_RockMetal_2', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    JumpRandom('ListenMusic', 0.90, 'ListenNews', 1.00, , , , , ,);
    End();
ListenNews:
    Log("P_Radio******************************(Label)*****ListenNews******The radio plays news");
	LatentPlaySound(0, Sound'SCX_TV.Play_Sfx_Radio_NewsIntro', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    JumpRandom('ODellA', 0.50, 'ODellB', 1.00, , , , , ,);
ODellA:
	LatentPlaySound(0, Sound'SCX_Voice_05Displace.Play_SPC_05_000_01ODe', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Jump('ListenMusic');
ODellB:
	LatentPlaySound(0, Sound'SCX_Voice_05Displace.Play_SPC_05_000_03ODe', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Jump('ListenMusic');
    End();
    Log("Destroyed RADIO");
RadioDestroy:
    Log("P_Radio******************************(Label)*****RadioDestroy******The radio destroyed");
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    ChangeVariableValue(RadioOnOff, 0, PEDVMT_SetTo);
    End();
    Log("Malfunction RADIO");
RadioMalfunction:
    Log("P_Radio******************************(Label)*****RadioMalfunction************The radio malfunctions");
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
	SoundActors[0].PlaySound(Sound'SCX_Dysfunction.Play_random_Sfx_Dys_Radio', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(30);
	SoundActors[0].PlaySound(Sound'SCX_Dysfunction.Stop_random_Sfx_Dys_Radio', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    CheckVariables(RadioOnOff, PEDOT_Equal, 1, 'ListenMusicNoIntro');
    End();
PEDEnd:
    End();
}

