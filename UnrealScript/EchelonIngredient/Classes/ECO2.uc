class ECO2 extends EConeDamageEmitter;
state s_RayTracing
{
	function Timer()
	{
		local EPawn P;
		local vector EmittingDir, PawnDir;
		local float DotP;


		EmittingDir = Vector(Rotation);

		ForEach VisibleCollidingActors(class'EPawn', P, SprayDistance, , , true)
		{
			PawnDir = Normal(P.Location - Location);
			DotP = EmittingDir Dot PawnDir;
			//log(P @ DotP);
			if (DotP > 0.5)
			{
				P.TakeDamage(SprayDamage, InstigatorPawn, P.Location, Vect(0, 0, 0), Vect(0, 0, 0), DamageType);
			}
		}
	}
}

defaultproperties
{
    SprayDistance=200.000000
    SprayDamage=4
    DamageType=DM_GasStickyCam
    StopDamageTime=5.000000
    Begin Object Class=SpriteEmitter Name=SpriteEmitter
        Acceleration=(X=0.000000,Y=0.000000,Z=40.000000)
        FadeOutStartTime=-1.000000
        FadeOut=True
        MaxParticles=40
        UseRotationFrom=PTRS_Actor
        SpinParticles=True
        SpinCCWorCW=(X=0.500000,Y=0.000000,Z=0.500000)
        SpinsPerSecondRange=(X=(Min=0.000000,Max=0.100000),Y=(Min=0.000000,Max=0.000000),Z=(Min=0.000000,Max=0.000000))
        RotationNormal=(X=1000.000000,Y=0.000000,Z=0.000000)
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeTime=0.000000,RelativeSize=0.200000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=3.000000)
        StartSizeRange=(X=(Min=20.000000,Max=20.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=1.000000,Max=1.000000))
        UniformSize=True
        InitialParticlesPerSecond=5.000000
        AutomaticInitialSpawning=False
        Material=SCX_particle_material'SFX_Tex.smoke.GFX_GazGrenade'
        LifetimeRange=(Min=2.000000,Max=3.000000)
        StartVelocityRange=(X=(Min=50.000000,Max=50.000000),Y=(Min=0.000000,Max=0.000000),Z=(Min=10.000000,Max=10.000000))
        VelocityLossRange=(X=(Min=0.000000,Max=0.000000),Y=(Min=0.000000,Max=0.000000),Z=(Min=1.000000,Max=2.000000))
        bUseSynchedRand=True
    End Object
    Emitters(0)=SpriteEmitter'EchelonIngredient.SpriteEmitter'
}
