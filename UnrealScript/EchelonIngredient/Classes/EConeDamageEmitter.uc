class EConeDamageEmitter extends Emitter
	NoUniqueName;

var()	float				SprayDistance;
var()	int					SprayDamage;
var()	EDamageType			DamageType;
var()	float				StopDamageTime;

var		float				ElapsedTime;
var		Pawn				InstigatorPawn;

function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Follow owner
	if (Owner != None)
		SetBase(Owner);

	// optimization
	SetCollisionSize(SprayDistance, SprayDistance);
	SetTimer(0.2f, true);
}

function FadeSound()
{
}

function Touch(Actor Other)
{
	//Log("Touch" @ Other);
	if (Other.bIsPawn)
		GotoState('s_RayTracing');
}
function UnTouch(Actor Other)
{
	local int i;
	//Log("UnTouch" @ Other);
	for (i = 0; i < Touching.Length; i++)
	{
		if (Touching[i].bIsPawn && (Other == None || Touching[i] != Other))
			return;
	}
	GotoState('');
}

function Tick(float DeltaTime)
{
	if (StopDamageTime == 0)
		return;

	ElapsedTime += DeltaTime;
	//log(Self $ " Tick " $ ElapsedTime);
	if (ElapsedTime > StopDamageTime)
	{
		GotoState('s_FadingOut');
	}
}

function StopDamage()
{
	//LOG("DAMAGE TIMER STOPPED" @ StopDamageTime);
	Disable('Tick');
	Disable('Touch');
	Disable('UnTouch');
	GotoState('');
	Kill();
}

state s_RayTracing
{
	function Timer()
	{
		local EPawn P;
		local vector EmittingDir, PawnDir;
		local float DotP;

		//Log("Timer CONE");

		EmittingDir = Vector(Rotation);

		ForEach VisibleCollidingActors(class'EPawn', P, SprayDistance, , , true)
		{
			PawnDir = Normal(P.Location - Location);
			DotP = EmittingDir Dot PawnDir;
			//log(P @ DotP);
			if (DotP > 0.5)
				P.TakeDamage(SprayDamage, InstigatorPawn, P.Location, Vect(0, 0, 0), Vect(0, 0, 0), DamageType);
		}
	}
}

state s_FadingOut
{
	function BeginState()
	{
		SetTimer(1.5f, false);
		FadeSound();
	}

	function Timer()
	{
		StopDamage();
	}
}

defaultproperties
{
    SprayDistance=150.000000
    SprayDamage=2
    DamageType=DM_Gas
    bUseSynchedRand=True
    bIgnoreStasis=True
    bDirectional=True
    bUseCollision=True
    ColFlagPlayer=ECF_Detect
    ColFlagNPC=ECF_Detect
}
