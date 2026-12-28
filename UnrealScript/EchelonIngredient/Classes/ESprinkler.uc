class ESprinkler extends EGameplayObject
	native;

#exec OBJ LOAD FILE=..\Sounds\SCX_Water.uax

var() export editinline Weather Weather;
var() ESprinkler			LinkedSprinkler;
var() Actor					LiquidPuddle;
var()(Time) float			ActivateLinkedDelay,	// Delay to activate linked sprinkler
							SfxKillDelay,			// Delay after TotalDuration to kill sfx
							WaterBigScaleIn,		// Big water mesh scale in/out time
							WaterBigScaleOut,
							WaterSmallScaleIn,		// Small water mesh scale in/out time
							WaterSmallScaleOut,
							TotalDuration;			// Sprinkler water time
var() array<Actor>          affectedMovers;

var()(Attenuation) float      attenuationOuterRadius;
var()(Attenuation) float      attenuationThreshold;
var()(Attenuation) float      attenuationTransitTime;

enum eSprinklerState
{
	SPRST_Dormant,
	SPRST_Activated,
	SPRST_Dead,
};

var eSprinklerState			eState;							// Current state
var ESprinkler				caller;							// Sprinkler starting the activation
var EScalingActor			WaterSmall, WaterBig;			// Water mesh effect
var() StaticMesh			WaterMeshSmall, WaterMeshBig;
var Emitter					WaterSfx;						// Water particle effect
var() class<Emitter>		WaterSfxClass;
VAR() vector				sfxLocalOffset;

//Sound stuff
var Sound					StartWater,
							StopWater;
var float					AlarmTimer;
var(Sound) SoundData bool   PlayAlarm;

native(1072) final function Activate(optional ESprinkler master);
native(1073) final function Deactivate();
native(1074) final function CheckTouching(bool bAdding, Actor other);

function TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector HitNormal, vector Momentum, EDamageType DamageType, optional int PillTag)
{
	log(self @ "TakeDamage" @ damage @ damagetype);
	Super.TakeDamage(Damage, EventInstigator, HitLocation, HitNormal, Momentum, DamageType, PillTag);
	switch (DamageType)
	{
		case DM_None:
		case DM_Fire:
		case DM_Gas:
		case DM_GasStickyCam:
		case DM_Crush:
			Activate();
			break;
	}
}

function Trigger(actor Other, Pawn EventInstigator, optional name EventID)
{
	Super.Trigger(Other, EventInstigator, EventID);
	//log(self @ "Trigger" @ EventID @ "from" @ other);
	switch (EventID)
	{
		case 'SwitchOn':
		case 'Activate':
			Activate();
	}
}

state s_Destructed
{
	function Timer()
	{
		Log(self @ "Timer" @ LinkedSprinkler);
		if (LinkedSprinkler != None)
			LinkedSprinkler.Activate(caller);
	}
	function Touch(Actor other)
	{
		Super.Touch(other);
		CheckTouching(true, other);
	}
	function UnTouch(Actor other)
	{
		Super.UnTouch(other);
		CheckTouching(false, other);
	}
	function Trigger(actor Other, Pawn EventInstigator, optional name EventID)
	{
		log(self @ "destructed.Trigger" @ EventID @ "from" @ other);
		Super.Trigger(Other, EventInstigator, EventID);

		DeActivate();
		WaterSfx.Kill();
		WaterSfx = None;

		// so it can be destructable again
		eState = SPRST_Dormant;
		HitPoints = 100;
		GotoState('');
	}


Begin:
	log(self @ "Begin:");
	// Timer to activate linked sprinkler
	SetTimer(ActivateLinkedDelay, false);

	// Sleep life time
	Sleep(TotalDuration);
	Deactivate();

	// See if there's a timer for sfx lifetime
	Sleep(SfxKillDelay);
	WaterSfx.Kill();
	WaterSfx = None;
}

cpptext
{
    virtual void PostEditChange();
    virtual void PostEditLoad();
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	virtual void CheckForErrors();
	virtual UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
    virtual void UpdateAttenuation();
    virtual void UpdateMovers();
    virtual UBOOL IsRainingActor()  { return true; }
    virtual UBOOL IsRainingOn( AActor *other );
    virtual UBOOL IsRainingOn( FVector &_loc );
    virtual void  GetRainAttenuation( AActor *other, FLOAT *_attenuate, FLOAT *_transit = NULL );
#ifndef RETAIL
    virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif
    void CheckTouching( UBOOL bAdding, AActor *other );
    void Activate( AESprinkler *linker );
    void Deactivate();
    virtual EValidToActorReturn ValidToActor(AActor* actor, INT currentStep,
                                             UBOOL bCheckLuminosity, INT* NextStep );
	virtual void LinkedChangedActor(TArray<AActor*> &LinkedChangedActor, UBOOL bRemovingFromList=false);
    virtual void ProcessDamage(INT Damage, const EDamageType &DamageType, const FVector &HitLocation, const FVector &HitNormal);
    virtual UBOOL CollectStaticMeshes(TArray<UStaticMesh*> &, const FZoneBits *_zonebits);
}

event SetDefaults()
{
	if (StaticMesh == None || StaticMesh.Name == 'g_o')
		SetStaticMesh(StaticMesh(DynamicLoadObject("Gameobjects_Obj.Sprinkler.Sprinkler_Mesh_01", class'StaticMesh')));
}

defaultproperties
{
    Begin Object Class=Weather Name=WeatherSprinkler
        RunSequence=False
        affectAllRainDropShaders=False
        weatherSequence(0)=(weatherName="Dry",duration=100000000.000000,sounds[0]=None,sounds[1]=None,sounds[2]=None,sounds[3]=None,rainAccumFactor=0.000000,humidFactor=0.000000,WeatherMaterTransit=(weatherMater=MS_normal,transitTime=60.000000,startupTime=0.000000),RainDropTransit=(rainDropFactor=0.000000,transitTime=0.000000,startupTime=0.000000),rainVolumesTransit=(transitTime=0.000000,startupTime=0.000000))
        weatherSequence(1)=(weatherName="rain",duration=0.000000,sounds[0]=None,sounds[1]=None,sounds[2]=None,sounds[3]=None,rainAccumFactor=0.000000,humidFactor=0.000000,WeatherMaterTransit=(weatherMater=MS_rain,transitTime=4.000000,startupTime=0.000000),RainDropTransit=(rainDropFactor=1.000000,transitTime=2.000000,startupTime=0.000000),rainVolumesTransit=(transitTime=0.000000,startupTime=0.000000))
        weatherSequence(2)=(weatherName="Wet",duration=60.000000,sounds[0]=None,sounds[1]=None,sounds[2]=None,sounds[3]=None,rainAccumFactor=0.000000,humidFactor=0.000000,WeatherMaterTransit=(weatherMater=MS_wet,transitTime=4.000000,startupTime=0.000000),RainDropTransit=(rainDropFactor=0.000000,transitTime=2.000000,startupTime=0.000000),rainVolumesTransit=(transitTime=0.000000,startupTime=0.000000))
    End Object
    Weather=Weather'EchelonIngredient.WeatherSprinkler'
    ActivateLinkedDelay=1.000000
    SfxKillDelay=0.500000
    WaterBigScaleIn=0.200000
    WaterBigScaleOut=1.000000
    WaterSmallScaleOut=0.100000
    TotalDuration=8.000000
    attenuationOuterRadius=100.000000
    attenuationThreshold=0.250000
    attenuationTransitTime=2.000000
    WaterSfxClass=Class'EchelonEffect.XEM_Sprinkler'
    sfxLocalOffset=(X=0.000000,Y=0.000000,Z=15.000000)
    StartWater=Sound'SCX_Water.Play_SFX_SplinklerOn'
    StopWater=Sound'SCX_Water.StopNgo_SplinklerOff'
    bDestroyWhenDestructed=False
    bUseSimpleCol=True
    CollisionRadius=400.000000
    CollisionHeight=500.000000
    ColFlagPlayer=ECF_Detect
    ColFlagNPC=ECF_Detect
    ColFlagProj=ECF_Detect
}
