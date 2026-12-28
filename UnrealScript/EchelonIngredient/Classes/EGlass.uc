class EGlass extends EGameplayObject
	native;

var(Glass) int ImpactResistance;

function TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector HitNormal, vector Momentum, EDamageType DamageType, optional int PillTag)
{
	// Hack for human punch
	if (DamageType == DM_Crush && Damage == 5) // KEEP IN SYNCH WITH EPlayerController::PunhcThrough
		Damage = HitPoints;

	// Set this for the breakemitter
	Velocity = Momentum;
	if (DamageType != DM_None)
		Momentum /= 10.f;

	// if max hit or bad luck
	Super.TakeDamage(Damage, EventInstigator, HitLocation, HitNormal, Momentum, DamageType, PillTag);
}

function Destructed()
{
	// Removed any attached object
	// Double loop needed because the Go gets detach in falling physics,
	//    thus messing with the array while looping
	while (Attached.Length > 0)
	{
		//Log(self $ " broken loses attach" @ Attached[i]);
		if (Attached[0].bIsGameplayObject)
			EGameplayObject(Attached[0]).TakeHit();
		else
			Attached[0].SetBase(None);
	}

	Super.Destructed();
}

cpptext
{
	virtual void NotifyBump(AActor *Other, int Pill);
	FLOAT GetOpeningFactor(UBOOL DontCheckOther = false);
}

defaultproperties
{
    ImpactResistance=300
    bCheckSum=False
    bShatterable=True
    bPunchable=True
    SpawnableObjects(0)=(SpawnAlwaysOn=False,SpawnClass=Class'EchelonEffect.XGlassParticle',SpawnOnImpact=False,SpawnOffset=(X=0.000000,Y=0.000000,Z=0.000000),SpawnAtDamagePercent=100.000000,TriggerableActor=None,TriggerableParticleIdx=0)
    PlayShatterOnlyWhenDestroyed=True
    CollisionRadius=1.000000
    CollisionHeight=1.000000
    ColFlagPlayer=ECF_Block
    ColFlagCamera=ECF_Block
    HeatOpacity=0.300000
}
