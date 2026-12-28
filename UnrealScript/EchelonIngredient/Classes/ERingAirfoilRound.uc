class ERingAirfoilRound extends ESecondaryAmmo
	native;
var EDetect DetectionZone;
var Sound	ImpactSound;
var bool	ImpactPlayed;

function rotator GetStillRotation(vector HitNormal)
{
	return Super(EGameplayObject).GetStillRotation(HitNormal);
}

state s_Flying
{
	function BeginState()
	{
		Super.BeginState();

		ImpactPlayed = false;

		//detection volume
		DetectionZone = Spawn(class'EDetect', self);

		// No pickup once thrown
		bPickable = false;
		Level.AddTotals(GST_numFireRingAirFoil, 1);
	}

	function EndState()
	{
		DetectionZone.Destroy();
	}
}

function Select(EInventory Inv)
{
	Super.Select(Inv);
	EPlayerController(Controller).ePawn.PlaySound(Sound'Interface.Play_FisherEquipSpMunition', SLOT_Interface);
}
cpptext
{
	virtual void NotifyBump(AActor *Other, int Pill);
}

defaultproperties
{
    ImpactSound=Sound'FisherEquipement.Play_FN2000AirFoilRing'
    eAmmoType=ESECT_LowVelocity
    ItemName="RingAirfoilRound"
    bShareable=True
    bIsProjectile=True
    StaticMesh=StaticMesh'Ingredients_obj.Equipment_SAM.20mmRing_SAM'
    SoundRadiusSaturation=1000.000000
}
