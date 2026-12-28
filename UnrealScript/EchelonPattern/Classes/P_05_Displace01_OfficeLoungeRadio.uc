//=============================================================================
// P_05_Displace01_OfficeLoungeRadio
//=============================================================================
class P_05_Displace01_OfficeLoungeRadio extends EPattern;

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
        if (A.name == 'ESwitchObject22')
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
ToggleRadio:
    Log("The radio is toggled");
    CheckVariables(RadioOnOff, PEDOT_Equal, 0, 'RadioOn');
    CheckVariables(RadioOnOff, PEDOT_Equal, 1, 'RadioOff');
    End();
RadioOn:
    Log("The radio is off and is being turned on");
    ChangeVariableValue(RadioOnOff, 1, PEDVMT_SetTo);
    Jump('ListenMusic');
    End();
RadioOff:
    Log("The radio is on and is being turned off");
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    ChangeVariableValue(RadioOnOff, 0, PEDVMT_SetTo);
    End();
    Log("WORKING RADIO");
ListenMusic:
    Log("The radio plays music");
	LatentPlaySound(0, Sound'SCX_TV.Play_Sfx_RadioMusicIntro', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
ListenMusicNoIntro:
    SendPatternEvent('OpsRandomLoop', 'FootTap');
	SoundActors[0].PlaySound(Sound'SCX_TV.Play_Sfx_Radio_Jazz_1', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(30 + FRand() * (90 - 30));
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    JumpRandom('ListenMusic', 0.75, 'ListenNews', 1.00, , , , , ,);
    End();
ListenNews:
    Log("The radio plays news");
    SendPatternEvent('OpsRandomLoop', 'NewsWait');
	LatentPlaySound(0, Sound'SCX_TV.Play_Sfx_Radio_NewsIntro', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    JumpRandom('ODellA', 0.50, 'ODellB', 1.00, , , , , ,);
ODellA:
	LatentPlaySound(0, Sound'SCX_Voice_05Displace.Play_SPC_05_000_01ODe', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendPatternEvent('OpsRandomLoop', 'NewsStop');
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('ListenMusic');
ODellB:
	LatentPlaySound(0, Sound'SCX_Voice_05Displace.Play_SPC_05_000_03ODe', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendPatternEvent('OpsRandomLoop', 'NewsStop');
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('ListenMusic');
    End();
    Log("Destroyed RADIO");
RadioDestroy:
    Log("The radio destroyed");
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    ChangeVariableValue(V05_Displace01(Level.VarObject).RadioDestroy, 1, PEDVMT_SetTo);
    End();
    Log("Malfunction RADIO");
RadioMalfunction:
    Log("The radio malfunctions");
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
	SoundActors[0].PlaySound(Sound'SCX_Dysfunction.Play_random_Sfx_Dys_Radio', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(30);
	SoundActors[0].PlaySound(Sound'SCX_Dysfunction.Stop_random_Sfx_Dys_Radio', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    CheckVariables(RadioOnOff, PEDOT_Equal, 1, 'ListenMusicNoIntro');
    End();
PEDEnd:
    End();
}

