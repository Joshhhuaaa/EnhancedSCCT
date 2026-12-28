class EAlarmLight extends EGameplayObjectLight
	native;

var()	float			fMinPercent;
var()	float			fFadeTime;
var		float			fIncrementer;
var		array<BYTE>		MinBrightness, MaxBrightness;
var		bool			bTickMe;

native(1288) final function ResetLights();

auto state s_Off
{
	function BeginState()
	{
		// Turn lights off
		TurnOff(AI_CHANGED_LIGHT_SWITCHED);
		Skins[1] = None;
		HeatIntensity = 0;
		bTickMe = false;
	}

	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);

		if (EventID == 'Activate')
		{
			GotoState('s_On');
		}
	}
}

state s_On
{
	function BeginState()
	{
		// Turn lights on
		TurnOn();
		Skins[1] = EchelonLevelInfo(Level).Led_Red_ON;
		bTickMe = true;

		//log(Self $ " TurnedOn");

		if (!IsPlayingAnyActor(EchelonLevelInfo(Level).AlertSound))
			PlaySound(EchelonLevelInfo(Level).AlertSound, SLOT_Ambient);
		//MakeNoise(GetSoundRad(120.0f), AI_HEAR_ALARM, Location);
		SetTimer(8.0f, false);
	}
	function EndState()
	{
		PlaySound(EchelonLevelInfo(Level).AlertStopSound, SLOT_Ambient);
	}
	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);

		if (EventID == 'Deactivate')
		{
			GotoState('s_Off');
		}
	}
	function Timer()
	{
		PlaySound(EchelonLevelInfo(Level).AlertStopSound, SLOT_Ambient);
	}
}

cpptext
{
	PROTECTABLE_FUNCTION virtual void PostBeginPlay();
	virtual UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
}

event SetDefaults()
{
	if (StaticMesh == None || StaticMesh.Name == 'g_o')
		SetStaticMesh(StaticMesh(DynamicLoadObject("Ingredients_Obj.AlarmLight.SCX_AlarmLight", class'StaticMesh')));
}

defaultproperties
{
    fMinPercent=0.500000
    fFadeTime=3.000000
    bIgnoreOCP=True
    bDamageable=False
    bIsStreamable=False
    SurfaceType=SURFACE_BreakingGlass
}
