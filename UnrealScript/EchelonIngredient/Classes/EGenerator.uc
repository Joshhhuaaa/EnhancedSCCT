class EGenerator extends EGameplayObject
	native;

enum eGeneratorHeat
{
	eGeneratorHeat_None,
	eGeneratorHeat_HeatUp,
	eGeneratorHeat_HeatDown,
};

var() float							fPowerUpTime,
									fPowerDownTime,
									fPierceDownTime,
									fDamageTolerance;
var() Array<EGameplayObjectLight>	PoweredObjects;		// All Objects to be triggered by generator
var	  bool							bPierced;
var	  eGeneratorHeat				eGenHeat;

native(1950) final function MakeAllFlicker(bool b);

function TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector HitNormal, vector Momentum, EDamageType DamageType, optional int PillTag)
{
	local Emitter spill;
	Super.TakeDamage(Damage, EventInstigator, HitLocation, HitNormal, Momentum, DamageType, PillTag);

	if (DamageType == DM_Knife)
	{
		spill = spawn(class'XLiquidSpill', self, , HitLocation, Rotator(HitNormal));
		spill.SetTimer(6, false);
		bPierced = true;
		bOff = true;
		Trigger(self, EventInstigator, 'SwitchOff');
	}
	else if ((float(HitPoints) / InitialHitPoints) <= fDamageTolerance)
		GotoState('s_Destructed');
}

function TriggerAll(bool bOn)
{
	local int	i;
	local name	event;

	if (bOn)
		event = 'SwitchOn';
	else
		event = 'SwitchOff';

	for (i = 0; i < PoweredObjects.Length; i++)
		PoweredObjects[i].Trigger(self, Instigator, event);
}

function Malfunction()
{
	GotoState('s_On', 'SlowStopMalfunction');
}
function bool ExploseAtTheEnd()
{
	return true;
}

auto state() s_On
{
	function BeginState()
	{
		//Log("Generator ON");
		TriggerAll(true);
	}
	function EndState()
	{
		MakeAllFlicker(false);
		TriggerAll(false);
	}

	function Trigger(Actor Other, Pawn EventInstigator, optional name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
		Instigator = EventInstigator;
		if (eGenHeat != eGeneratorHeat_HeatDown &&
			(EventID == 'SwitchOff' || EventID == 'Toggle' || EventID == 'Deactivate'))
			GotoState(, 'SlowStop');
		else if (eGenHeat == eGeneratorHeat_HeatDown &&
			(EventID == 'SwitchOn' || EventID == 'Toggle' || EventID == 'Activate'))
			GotoState(, 'SlowStart');
	}

	function Tick(float deltaTime)
	{
		local float speed;
		Super.Tick(deltaTime);
		//screenlog(getenum(enum'eGeneratorHeat', egenheat) @ "HEat:" $ HeatIntensity @ "default" $ default.HeatIntensity);
		if (eGenHeat == eGeneratorHeat_None)
			return;
		if (eGenHeat == eGeneratorHeat_HeatUp)
			speed = fPowerUpTime;
		else if (eGenHeat == eGeneratorHeat_HeatDown)
		{
			if (bPierced)
				speed = -fPierceDownTime;
			else
				speed = -fPowerDownTime;
		}
		HeatIntensity = FClamp(HeatIntensity + DeltaTime / speed, 0, default.HeatIntensity);
		StaticInvIntensity = 255 * (1 - (HeatIntensity / default.HeatIntensity));
	}

SlowStart:
	//log("SlowStart" @ fPowerUpTime);
	if (fPowerUpTime > 0)
	{
		eGenHeat = eGeneratorHeat_HeatUp;
		bEEVActive = false;
		MakeAllFlicker(true);
		Sleep(fPowerUpTime);
		bEEVActive = true;
		HeatIntensity = default.HeatIntensity;
		MakeAllFlicker(false);
	}
	eGenHeat = eGeneratorHeat_None;
	Stop;

SlowStop:
	//log("SlowStop" @ fPowerDownTime);
	if (bPierced)
	{
		if (fPierceDownTime > 0)
		{
			eGenHeat = eGeneratorHeat_HeatDown;
			bEEVActive = false;
			MakeAllFlicker(true);
			Sleep(fPierceDownTime);
		}
	}
	else if (fPowerDownTime > 0)
	{
		eGenHeat = eGeneratorHeat_HeatDown;
		bEEVActive = false;
		MakeAllFlicker(true);
		Sleep(fPowerDownTime);
	}
	eGenHeat = eGeneratorHeat_None;
	GotoState('s_Off');

SlowStopMalfunction:
	if (fPowerDownTime > 0)
	{
		eGenHeat = eGeneratorHeat_HeatDown;
		bEEVActive = false;
		MakeAllFlicker(true);
		Sleep(fPowerDownTime);
	}
	eGenHeat = eGeneratorHeat_None;
	GotoState('s_Malfunctioning');
}

state() s_Off
{
	Ignores Malfunction;

	function BeginState()
	{
		//Log("Generator OFF");
		HeatIntensity = 0;
		StaticInvIntensity = 0;
		bEEVActive = false;
	}

	function Trigger(Actor Other, Pawn EventInstigator, optional name EventID)
	{
		if (bPierced)
			return;
		Super.Trigger(Other, EventInstigator, EventID);
		Instigator = EventInstigator;
		if (EventID == 'SwitchOn' || EventID == 'Toggle' || EventID == 'Activate')
			GotoState('s_On', 'SlowStart');
	}
}

state s_Malfunctioning
{
	function Trigger(Actor Other, Pawn EventInstigator, optional name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
		Instigator = EventInstigator;
		if (EventID == 'SwitchOff')
			GotoState('s_Off');
	}
	function ReturnFromMalfunctionning()
	{
		GotoState('s_On', 'SlowStart');
	}
}

event SetDefaults()
{
	if (StaticMesh == None || StaticMesh.Name == 'g_o')
		SetStaticMesh(StaticMesh(DynamicLoadObject("01_LightHouse_OBJ.Details.Generator_LGH", class'StaticMesh')));
}

cpptext
{
	PROTECTABLE_FUNCTION virtual void PostBeginPlay();
#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif
	virtual void LinkedChangedActor(TArray<AActor*> &LinkedChangedActor, UBOOL bRemovingFromList);
}

defaultproperties
{
    fPowerUpTime=3.000000
    fPowerDownTime=1.000000
    fPierceDownTime=5.000000
    fDamageTolerance=0.200000
    bEEVActive=True
    bElectricObject=True
    bIgnoreOCP=False
    MalfunctionTime=8.000000
    bDestroyWhenDestructed=False
    bDestroyOnlyByExplosion=True
    HitPoints=700
    CollisionRadius=30.000000
    CollisionHeight=15.000000
    ColFlagPlayer=ECF_Block
    ColFlagNPC=ECF_Block
    ColFlagNPCShot=ECF_Block
    HeatIntensity=0.700000
    InteractionClass=Class'EchelonIngredient.EGeneratorInteraction'
}
