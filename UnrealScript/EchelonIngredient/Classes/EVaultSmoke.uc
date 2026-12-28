class EVaultSmoke extends Emitter;

var() float OpenTime;
var() float	LifetimeAfterOpen;
var float	rangePerTimer;
var int		nbTimer;

function PostBeginPlay()
{
	Super.PostBeginPlay();

	rangePerTimer = abs(Emitters[0].StartVelocityRange.Y.Min * 2);
	rangePerTimer /= OpenTime;
	//log("rangePerTimer=" $ rangePerTimer);
}

function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
{
	//log("Trigger");
	Super.Trigger(Other, EventInstigator, EventID);
	SetTimer(1.0f, true);
}

function Timer()
{
	Emitters[0].StartVelocityRange.Y.Max += rangePerTimer;
	//Log("Timer: vel now @" @ Emitters[0].StartVelocityRange.Y.Max);

	nbTimer++;
	if (nbTimer > OpenTime)
	{
		nbTimer = -1;
		SetTimer(LifetimeAfterOpen, false);
	}
	else if (nbTimer == -1)
	{
		//log("Dead");
		Kill();
		SetTimer(0, false);
	}
}

defaultproperties
{
    OpenTime=9.0000000
    Begin Object Class=SpriteEmitter Name=VaultSmoke0
        UseCollision=True
        DampingFactorRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=0.000000,Max=0.000000))
        ColorMultiplierRange=(X=(Min=0.600000,Max=0.600000),Y=(Min=0.600000,Max=0.600000),Z=(Min=0.600000,Max=0.600000))
        FadeOutStartTime=1.000000
        FadeOut=True
        FadeInEndTime=0.500000
        FadeIn=True
        MaxParticles=100
        RespawnDeadParticles=False
        Disabled=True
        StartLocationRange=(X=(Min=0.000000,Max=0.000000),Y=(Min=-50.000000,Max=50.000000),Z=(Min=0.000000,Max=0.000000))
        SpinParticles=True
        SpinsPerSecondRange=(X=(Min=0.000000,Max=0.200000),Y=(Min=0.000000,Max=0.000000),Z=(Min=0.000000,Max=0.000000))
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeTime=0.000000,RelativeSize=2.000000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=5.000000)
        StartSizeRange=(X=(Min=20.000000,Max=20.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=1.000000,Max=1.000000))
        UniformSize=True
        InitialParticlesPerSecond=8.000000
        AutomaticInitialSpawning=False
        Material=SCX_particle_material'SFX_Tex.smoke.GFX_Smoke_Brighten'
        LifetimeRange=(Min=15.000000,Max=15.000000)
        StartVelocityRange=(X=(Min=-40.000000,Max=-40.000000),Y=(Min=-15.000000,Max=-15.000000),Z=(Min=-20.000000,Max=-20.000000))
    End Object
    Emitters(0)=SpriteEmitter'EchelonIngredient.VaultSmoke0'
    Begin Object Class=SpriteEmitter Name=VaultSmoke1
        FadeOutStartTime=12.000000
        FadeOut=True
        FadeInEndTime=1.000000
        FadeIn=True
        MaxParticles=50
        RespawnDeadParticles=False
        Disabled=True
        StartLocationRange=(X=(Min=0.000000,Max=900.000000),Y=(Min=-150.000000,Max=150.000000),Z=(Min=-50.000000,Max=-50.000000))
        SpinParticles=True
        SpinsPerSecondRange=(X=(Min=0.000000,Max=0.050000),Y=(Min=0.000000,Max=0.000000),Z=(Min=0.000000,Max=0.000000))
        StartSizeRange=(X=(Min=150.000000,Max=150.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=1.000000,Max=1.000000))
        UniformSize=True
        InitialParticlesPerSecond=10.000000
        AutomaticInitialSpawning=False
        Material=SCX_particle_material'SFX_Tex.smoke.GFX_Smoke_Brighten'
        LifetimeRange=(Min=15.000000,Max=15.000000)
    End Object
    Emitters(1)=SpriteEmitter'EchelonIngredient.VaultSmoke1'
    bUnlit=False
}