class EOilDrum extends ELiquidContainer;

/*function Destructed()
{
	//Log("Destructed");
	GotoState('s_Flying');

	Super.Destructed();
}
*/
function ProcessFlaskTrigger(Pawn EventInstigator)
{
	Super.TakeDamage(HitPoints, EventInstigator, Location, Vect(0, 0, 1), Vect(0, 0, 0), DM_None);
}
/*
//------------------------------------------------------------------------
// Final life stage for the barrel
//------------------------------------------------------------------------
state s_Flying
{
	Ignores TakeDamage;

	function BeginState()
	{
		local int i;
		local int j;

		//Log("EOilDrum .. flying beginState");

		Super.BeginState();

		Velocity = Vect(0, 0, 1200);
		RotationRate.Pitch = 40000;
		RotationRate.Yaw = 25000;
		RotationRate.Roll = 15000;
	}

	function Tick(float DeltaTime)
	{
		if (Velocity.Z < 0)
		{
			Disable('Tick');
			SetTimer(0.5, false);
		}
	}

	function Timer()
	{
		HitWall(Vect(0, 0, 0), None);
	}

}
*/

defaultproperties
{
    IsFlammable=True
    iDirtynessFactor=5
    HitPoints=500
    Begin Object Class=ExplosionComponent Name=ExplosionComponent0
    End Object
    ExplosionComponent=ExplosionComponent'EchelonIngredient.ExplosionComponent0'
    bCollides=True
    DrawScale=0.800000
    CollisionRadius=28.000000
    CollisionHeight=46.000000
    ColFlagNPC=ECF_Block
}
