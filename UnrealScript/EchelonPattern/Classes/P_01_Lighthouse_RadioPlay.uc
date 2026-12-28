//=============================================================================
// P_01_Lighthouse_RadioPlay
//=============================================================================
class P_01_Lighthouse_RadioPlay extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_TV.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Dysfunction.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int CourtyardRadioOn;
var int KeepRadioOn;
var int SWTowerRadioOn;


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

    strOutput = strOutput @ "CourtyardRadioOn =" @ CourtyardRadioOn $ "LINE_BREAK";
    strOutput = strOutput @ "KeepRadioOn =" @ KeepRadioOn $ "LINE_BREAK";
    strOutput = strOutput @ "SWTowerRadioOn =" @ SWTowerRadioOn $ "LINE_BREAK";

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
        if (A.name == 'XLGHRadio4')
            SoundActors[0] = A;
        if (A.name == 'XLGHRadio1')
            SoundActors[1] = A;
        if (A.name == 'XLGHRadio2')
            SoundActors[2] = A;
    }

    if (!bInit)
    {
		bInit = true;
    CourtyardRadioOn = 1;
    KeepRadioOn = 1;
    SWTowerRadioOn = 1;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Controls radios in lighthouse  SoundActor 1 = Front Courtyard Radio, SoundActor 2 = Keep Radio, SoundActor 3 = Southwest Tower Radio");
    Log("");
    Log("Courtyard Radio Stuff");
CourtyardToggleRadio:
    Log("The courtyard radio is toggled");
    CheckVariables(CourtyardRadioOn, PEDOT_Equal, 0, 'CourtyardRadioOn');
    CheckVariables(CourtyardRadioOn, PEDOT_Equal, 1, 'CourtyardRadioOff');
    End();
CourtyardRadioOn:
    Log("The Courtyard radio is off and is being turned on");
    ChangeVariableValue(CourtyardRadioOn, 1, PEDVMT_SetTo);
    Jump('PlayCourtyardOff');
    End();
CourtyardRadioOff:
    Log("The Courtyard radio is on and is being turned off");
    ChangeVariableValue(CourtyardRadioOn, 0, PEDVMT_SetTo);
PlayCourtyardOff:
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Jump('ListenAll');
    Log("");
    Log("Keep Radio Stuff");
KeepToggleRadio:
    Log("The Keep radio is toggled");
    CheckVariables(KeepRadioOn, PEDOT_Equal, 0, 'KeepRadioOn');
    CheckVariables(KeepRadioOn, PEDOT_Equal, 1, 'KeepRadioOff');
    End();
KeepRadioOn:
    Log("The Keep radio is off and is being turned on");
    ChangeVariableValue(KeepRadioOn, 1, PEDVMT_SetTo);
    Jump('PlayKeepOff');
    End();
KeepRadioOff:
    Log("The Keep radio is on and is being turned off");
    ChangeVariableValue(KeepRadioOn, 0, PEDVMT_SetTo);
PlayKeepOff:
	LatentPlaySound(1, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Jump('ListenAll');
    Log("");
    Log("SWTower Radio Stuff");
SWTowerToggleRadio:
    Log("The SWTower radio is toggled");
    CheckVariables(SWTowerRadioOn, PEDOT_Equal, 0, 'SWTowerRadioOn');
    CheckVariables(SWTowerRadioOn, PEDOT_Equal, 1, 'SWTowerRadioOff');
    End();
SWTowerRadioOn:
    Log("The SWTower radio is off and is being turned on");
    ChangeVariableValue(SWTowerRadioOn, 1, PEDVMT_SetTo);
    Jump('PlaySWTowerOff');
    End();
SWTowerRadioOff:
    Log("The SWTower radio is on and is being turned off");
    ChangeVariableValue(SWTowerRadioOn, 0, PEDVMT_SetTo);
PlaySWTowerOff:
	LatentPlaySound(2, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Jump('ListenAll');
    Log("MUSIC RADIO");
ListenMusic:
    Log("The radio plays music");
    CheckVariables(CourtyardRadioOn, PEDOT_Equal, 0, 'SkipCourtyard');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioFrontCourtyardAudible, PEDOT_Equal, 0, 'SkipCourtyard');
	LatentPlaySound(0, Sound'SCX_TV.Play_Sfx_RadioMusicIntro', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
	SoundActors[0].PlaySound(Sound'SCX_TV.Play_Sfx_Radio_Classic_2', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
SkipCourtyard:
    Log("");
    CheckVariables(KeepRadioOn, PEDOT_Equal, 0, 'SkipKeep');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioKeepAudible, PEDOT_Equal, 0, 'SkipKeep');
	LatentPlaySound(1, Sound'SCX_TV.Play_Sfx_RadioMusicIntro', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
	SoundActors[1].PlaySound(Sound'SCX_TV.Play_Sfx_Radio_Jazz_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
SkipKeep:
    Log("");
    CheckVariables(SWTowerRadioOn, PEDOT_Equal, 0, 'SkipSWTower');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioSWTowerAudible, PEDOT_Equal, 0, 'SkipSWTower');
	LatentPlaySound(2, Sound'SCX_TV.Play_Sfx_RadioMusicIntro', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
	SoundActors[2].PlaySound(Sound'SCX_TV.Play_Sfx_Radio_Classic_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
SkipSWTower:
    Log("");
    Sleep(30 + FRand() * (90 - 30));
StopRadios:
    Log("Stop the sound of the radios");
    CheckVariables(CourtyardRadioOn, PEDOT_Equal, 0, 'StopKeepRadio');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioFrontCourtyardAudible, PEDOT_Equal, 0, 'StopKeepRadio');
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
StopKeepRadio:
    CheckVariables(KeepRadioOn, PEDOT_Equal, 0, 'StopSWTower');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioKeepAudible, PEDOT_Equal, 0, 'StopSWTower');
	LatentPlaySound(1, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
StopSWTower:
    CheckVariables(KeepRadioOn, PEDOT_Equal, 0, 'RestartRadioLoop');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioKeepAudible, PEDOT_Equal, 0, 'RestartRadioLoop');
	LatentPlaySound(2, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
RestartRadioLoop:
    Jump('ListenAll');
    Log("");
    Log("NEWS RADIO");
ListenNews:
    Log("The radio plays news");
    CheckVariables(CourtyardRadioOn, PEDOT_Equal, 0, 'SkipCourtyardNews');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioFrontCourtyardAudible, PEDOT_Equal, 0, 'SkipCourtyardNews');
	LatentPlaySound(0, Sound'SCX_TV.Play_Sfx_Radio_NewsIntro', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    JumpRandom('FCODellA', 0.50, 'FCODellB', 1.00, , , , , ,);
FCODellA:
	LatentPlaySound(0, Sound'SCX_Voice_01LightHouse.Play_SPC_01_020_01ODe', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('StopRadios');
FCODellB:
	LatentPlaySound(0, Sound'SCX_Voice_01LightHouse.Play_SPC_01_020_03ODe', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('StopRadios');
SkipCourtyardNews:
    Log("Front Courtyard Radio skipped");
    CheckVariables(KeepRadioOn, PEDOT_Equal, 0, 'SkipKeepNews');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioKeepAudible, PEDOT_Equal, 0, 'SkipKeepNews');
	LatentPlaySound(1, Sound'SCX_TV.Play_Sfx_Radio_NewsIntro', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    JumpRandom('KODellA', 0.50, 'KODellB', 1.00, , , , , ,);
KODellA:
	LatentPlaySound(1, Sound'SCX_Voice_01LightHouse.Play_SPC_01_020_01ODe', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('StopRadios');
KODellB:
	LatentPlaySound(1, Sound'SCX_Voice_01LightHouse.Play_SPC_01_020_03ODe', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('StopRadios');
SkipKeepNews:
    Log("Keep Radio skipped");
    CheckVariables(SWTowerRadioOn, PEDOT_Equal, 0, 'SkipSWTowerNews');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioSWTowerAudible, PEDOT_Equal, 0, 'SkipSWTowerNews');
	LatentPlaySound(2, Sound'SCX_TV.Play_Sfx_Radio_NewsIntro', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    JumpRandom('SWODellA', 0.50, 'SWODellB', 1.00, , , , , ,);
SWODellA:
	LatentPlaySound(2, Sound'SCX_Voice_01LightHouse.Play_SPC_01_020_01ODe', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('StopRadios');
SWODellB:
	LatentPlaySound(2, Sound'SCX_Voice_01LightHouse.Play_SPC_01_020_03ODe', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('StopRadios');
SkipSWTowerNews:
    Log("SWTower Radio skipped");
    Jump('StopRadios');
    Log("");
ListenAll:
    Log("First Check if anything is playing");
    MultipleCheck(2, 2, 2, 0, 2, 2, 2, 0, CourtyardRadioOn, KeepRadioOn, SWTowerRadioOn, 0, 0, 0, 0, 0, 'OutOfHere');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V01_Lighthouse(Level.VarObject).gRadioFrontCourtyardAudible, V01_Lighthouse(Level.VarObject).gRadioKeepAudible, V01_Lighthouse(Level.VarObject).gRadioSWTowerAudible, 0, 0, 0, 0, 0, 'OutOfHere');
    JumpRandom('ListenMusic', 0.80, 'ListenNews', 1.00, , , , , ,);
    Log("");
    Log("Destroyed Courtyard RADIO");
CourtyardRadioDestroy:
    Log("The Courtyard radio destroyed");
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    ChangeVariableValue(CourtyardRadioOn, 0, PEDVMT_SetTo);
    End();
    Log("Malfunction Courtyard RADIO");
CourtyardRadioMalfunction:
    Log("The Courtyard radio malfunctions");
	LatentPlaySound(0, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
	SoundActors[0].PlaySound(Sound'SCX_Dysfunction.Play_random_Sfx_Dys_Radio', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(30);
	SoundActors[0].PlaySound(Sound'SCX_Dysfunction.Stop_random_Sfx_Dys_Radio', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('ListenAll');
    Log("");
    Log("Destroyed Keep RADIO");
KeepRadioDestroy:
    Log("The Keep radio destroyed");
	LatentPlaySound(1, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    ChangeVariableValue(KeepRadioOn, 0, PEDVMT_SetTo);
    End();
    Log("Malfunction Keep RADIO");
KeepRadioMalfunction:
    Log("The Keep radio malfunctions");
	LatentPlaySound(1, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
	SoundActors[1].PlaySound(Sound'SCX_Dysfunction.Play_random_Sfx_Dys_Radio', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(30);
	SoundActors[1].PlaySound(Sound'SCX_Dysfunction.Stop_random_Sfx_Dys_Radio', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('ListenAll');
    Log("");
    Log("Destroyed SWTower RADIO");
SWTowerRadioDestroy:
    Log("The SWTower radio destroyed");
	LatentPlaySound(2, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    ChangeVariableValue(SWTowerRadioOn, 0, PEDVMT_SetTo);
    End();
    Log("Malfunction RADIO");
SWTowerRadioMalfunction:
    Log("The SWTower radio malfunctions");
	LatentPlaySound(2, Sound'SCX_TV.Stop_radio_Generic', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
	SoundActors[2].PlaySound(Sound'SCX_Dysfunction.Play_random_Sfx_Dys_Radio', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(30);
	SoundActors[2].PlaySound(Sound'SCX_Dysfunction.Stop_random_Sfx_Dys_Radio', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Jump('ListenAll');
    Log("");
OutOfHere:
    Log("No radios playing.  End pattern.");
    End();
PEDEnd:
    End();
}

