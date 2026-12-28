//=============================================================================
// PhysicsVolume:  a bounding volume which affects actor physics
// Each Actor is affected at any time by one PhysicsVolume
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class PhysicsVolume extends Volume
	native
	NotPlaceable;

var()		vector		ZoneVelocity;
var()		vector		Gravity;
var()		float		GroundFriction;
var()		float		TerminalVelocity;
var()		float		DamagePerSec;
var()		EDamageType	DamageType;
var()		int			Priority;	// determines which PhysicsVolume takes precedence if they overlap
var()	class<Emitter> SplashClass;
var()		float  FluidFriction;
var()		bool	bPainCausing;	 // Zone causes pain.
var()		bool	bMoveProjectiles;// this velocity zone should impart velocity to projectiles and effects
var()		bool	bSplitJump;
var()		bool	bWaterVolume;
var()		bool	bIsRoom;

var	Info PainTimer;

// Distance Fog
var()(VolumeFog) bool   bDistanceFog;	// There is distance fog in this physicsvolume.
var()(VolumeFog) color DistanceFogColor;
var()(VolumeFog) float DistanceFogStart;
var()(VolumeFog) float DistanceFogEnd;
var()(VolumeFog) byte DistanceFogDensity;

function PostBeginPlay()
{
	Super.PostBeginPlay();

	if (bPainCausing)
		PainTimer = Spawn(class'VolumeTimer', self);

	if (bIsRoom)
		Level.Rooms[Level.Rooms.length] = self;

	// load default splash if needed
	if (SplashClass == None && bWaterVolume)
		SplashClass = class<Emitter>(DynamicLoadObject("EchelonEffect.XEM_WaterTrail",  class'Class'));
}

event ActorEnteredVolume(Actor Other);
event ActorLeavingVolume(Actor Other);

event PawnEnteredVolume(Pawn Other)
{
	if (Other.IsPlayerPawn())
		TriggerEvent(Event, Other, Other);
}

event PawnLeavingVolume(Pawn Other)
{
	if (Other.IsPlayerPawn())
		UntriggerEvent(Event, Other, Other);
}

/*
TimerPop
damage touched actors if pain causing.
since PhysicsVolume is static, this function is actually called by a volumetimer
*/
function TimerPop(VolumeTimer T)
{
	local actor A;

	if (T == PainTimer)
	{
		if (!bPainCausing)
			return;

		ForEach TouchingActors(class'Actor', A)
			CausePainTo(A);
	}
}

function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
{
	Super.Trigger(Other, EventInstigator, EventID);

	switch (EventID)
	{
		case 'Toggle':
		case '':
			SetCollision(!bUseCollision);
			break;
		case 'Activate':
			SetCollision(true);
			break;
		case 'Deactivate':
			SetCollision(false);
			break;
	}

	// turn zone damage on and off
	if (DamagePerSec != 0)
	{
		bPainCausing = !bPainCausing;
		if (bPainCausing && (PainTimer == None))
			PainTimer = spawn(class'VolumeTimer', self);
	}
}

event touch(Actor Other)
{
	Super.Touch(Other);
	if (bMoveProjectiles && (ZoneVelocity != vect(0, 0, 0)))
	{
		//if (Other.Physics == PHYS_Projectile)
		//	Other.Velocity += ZoneVelocity;
	}
	if (bPainCausing)
	{
		CausePainTo(Other);
	}
}

function CausePainTo(Actor Other)
{
	local float Depth;
	local Pawn P;

	// FIXMEZONE figure out depth of actor, and base pain on that!!!
	depth = 1;
	P = Pawn(Other);
	if (P == None)
		return;

	if (DamagePerSec > 0)
	{
		if (Level.bMultiplayerMap)
		{
			if (!P.ApplyPhysicVolumeDamage)
				return;
		}
		Other.TakeDamage(int(DamagePerSec * depth), None, Location, vect(0, 0, 0), vect(0, 0, 0), DamageType);
		if ((P != None) && (P.Controller != None))
			P.Controller.PawnIsInPain(self);
	}
	else
	{
		if ((P != None) && (P.Health < P.Default.Health))
			P.Health = Min(P.Default.Health, P.Health - depth * DamagePerSec);
	}
}

defaultproperties
{
    Gravity=(X=0.0000000,Y=0.0000000,Z=-1500.0000000)
    GroundFriction=8.0000000
    TerminalVelocity=2500.0000000
    FluidFriction=0.3000000
    bIsPhysicsVolume=True
}