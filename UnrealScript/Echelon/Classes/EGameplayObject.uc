class EGameplayObject extends Actor
	placeable
	NoAutoLoad
	native;

enum eDetectionType
{
	DETECT_Movement,
	DETECT_Heat,
};

enum eTriggType
{
	TriggType_OnDestroy,
	TriggType_OnSendUnrealEvent,
};

enum eHackingDiffLevel
{
	HDIFF_None,
	HDIFF_1,
	HDIFF_2,
	HDIFF_3,
	HDIFF_4,
};

enum ePickupHandPose
{
	PHANDP_RADIUS,	//default...uses radius of object to determine which hand pose Sam will use for this item, as well as the tag
	PHANDP_TINY,	//uses tagPickUpTiny tag and ThroStNmTi0 anim
	PHANDP_SMALL,	//uses tagPickUpSmall tag and ThroStNmSm0 anim
	PHANDP_MEDIUM,	//uses tagPickUpMedium tag and ThroStNmMd0 anim
	PHANDP_LARGE,	//uses tagPickUpLarge tag and ThroStNmLg0 anim
	PHANDP_WIDE,	//uses tagPickUpWide tag and ThroStNmSm0 anim
};

struct native SpawnInfo
{
	var() bool			SpawnAlwaysOn;				// True if we want this spawnInfo to always be considered
	var() class<Actor>	SpawnClass;					// Class name to spawn
	var() bool			SpawnOnImpact;				// True if you want the particle to be spawned on hitlocation
	var() Vector		SpawnOffset;				// Offset local to owner for a spawned object
	var() float			SpawnAtDamagePercent;		// Min. percentage at which the object will be spawned
	var() Actor			TriggerableActor;			// Trigger actor, dormant emitter or pattern emitter for any reason
	var() int			TriggerableParticleIdx;		// In case of an Emitter, this index is the ParticleSystem within the emitter
};

struct native DamagedMesh
{
	var() StaticMesh	StaticMesh;					// mesh to switch to at a certain damage percentage
	var() StaticMesh	CollPrimMesh;				// coll mesh to switch to new mesh
	var() float			Percent;					// .. certain damage percentage
};

struct native sPartInfo
{
	var() StaticMesh	PartMesh;
	var() StaticMesh	PartCollMesh;
	var() vector		PartTranslation;
	var() rotator		PartRotation;
};

var				vector				PrevLocation;		// To calculate Velocity

// Inventory
var				name				ObjectName;

// Physics
var(GOPhysics)	float				Restitution;		// rebound percentage
var(GOPhysics)	bool				bThrowable;			// Can be thrown
var(GOPhysics)	bool				bPickable;			// Can be picked up
var(GOPhysics)	ePickupHandPose		eHandPoseWhenPick;			// attach to which tag and use hand which anim


// Multiplayer
var				bool				bCheckSum;			// include it or not in checksum calculation (static versus dynamic)

var				bool				bOff;				// if the gameplay is off, for sounds..
var				bool				SwitchState;

// EEV
var(GOEEV)		eEEVActions			eEEVAction;
var(GODamage)(Electric)	byte		StaticInvIntensity;
var(GOEEV)(Hack) eHackingDiffLevel	eHackingLevel;
var(GOEEV)		bool				bEEVActive;

// Visibility calculation
var	notextexport Color				RelevantAmbientColor;
var	notextexport array<Actor>		RelevantLights;

// Electric
var						EPowerBox	PowerBox;
var(GODamage)(Electric) bool		bElectricObject;	// Object
var(GODamage)(Electric) bool		bIgnoreOCP;			// Never ever malfunction
var(GODamage)(Electric) float		MalfunctionTime;	// How long object will stay in malfunction
var(GODamage)(Electric) class<ESRA>RepairSRAClass;
var(GODamage)(Electric) class<Emitter> SparkExplosion;	// Generic electric explosion

// Propel stuff
var(GODamage)(Propel)	bool		bSelfPropel;
var(GODamage)(Propel)	float		PropelForce;
var(GODamage)(Propel)	float		PropelTime;

var float			BounceNoiseAttenuation;

// Damage stuff
var(GODamage)	bool				bDamageable;		// Object is damageable
var(GODamage)	bool				bShatterable;		// Object takes damage when hitting geometry at high speeds
var(GODamage)	bool				bDestroyWhenDestructed; // Destroy the actor when hitPoints == 0
var(GODamage)	bool				bDestroyOnlyByExplosion;// True if this object can only be destroyed by an explosion
var(GODamage)   bool				bBigShatter;		// if shatterable, tells if it's a big shatter or not
var(GODamage)	bool				bPunchable;			// EGlass & more
var(GODamage)	int					HitPoints;			// If bDamageable, its number of hit points
var				int					InitialHitPoints;	// keep track of initial to be able to see current Damage Percentage
var(GODamage)	Array<DamagedMesh>	DamagedMeshes;		// Mesh(es) replacing the original depending on damage on object
var(GODamage)	Array<SpawnInfo>	SpawnableObjects;	// Table of spawnable objects depending on damage
var(GODamage)	EGOListener			LinkedGroup;		// Hack for proto .. when an explosion, this object will notify its group

// Explosion stuff
var(GODamage)(Explosion) export editinline ExplosionComponent ExplosionComponent;

var(Sound) SoundData Float		AttackDelay;
var(Sound) SoundData Sound		AttackTurnOn;
var(Sound) SoundData Sound		TurnOnEvent;
var(Sound) SoundData Sound		TurnOffEvent;
var(Sound) SoundData Array<Sound>	HitSound;			// Noise when hit
var(Sound) SoundData Sound			ShatterSound;		// Noise when hit
var(Sound) SoundData Sound		BounceSound;			// Noise when bounces
var(Sound)(Masking) SoundData Array<Sound>		StopMalfuncSounds;
var(Sound)(Masking) SoundData Array<Sound>		PlayMalfuncSounds;
var(Sound)(Masking) SoundData Sound		MaskingLoopSound;
var(Sound)(Masking) SoundData Sound	MaskingStopLoopSound;
var(Sound)(Masking) SoundData ESoundMaskingIntensity MalfunctionMaskingIntensity;
var	Sound							BackupAmbient;
var(Sound)	float				HitNoiseRadius;

var				float				DestroyTime;
var				float				DelayToDestruction;	// Used to delay recursive explosion
var				float               DamagePercent;

var(Sound)(Masking) SoundData float	NonMaskingIntervalHigh;
var(Sound)(Masking) SoundData float	NonMaskingIntervalLow;
var(Sound)(Masking) SoundData float	MaskingIntervalHigh;
var(Sound)(Masking) SoundData float	MaskingIntervalLow;
var(Sound)(Masking) SoundData bool	DontStopAmbientWhenMalfunc;
var(Sound)			SoundData bool	HeavyObject;
var							  bool	PlayShatterOnlyWhenDestroyed;
var							  bool  SpeakerSystemMember;
var							  bool  SpeakerSystemDisabled;
var							  Sound	HeavyImpactSound;
var							  Sound	MediumImpactSound;
var							  Sound	WaterImpactSound;

var float	CycleCounter;
var bool	bStopped;

var(Display) Light	PerPixelLightsList[4];
var(Display) bool	bDisablePerPixelLights;
var(Display) editinlineuse Texture Environment;
var(Display) byte EnvironmentBrightness;
var(Display) byte HDRBrightness;

/////////////////////// AI ///////////////////////////////////////////////////////////////////////////////////////////////////////////////
var(AI)(Pattern)	array<stPatternEvent>	PatternEvents;

var(AI)				bool		bAddToHollywoodManager;	// Add this gameplay object to the Hollywood manager, so it will explode during gun fight near him
var(AI)				bool		ChangeListWhenThrown;	// place object on changed actor list when Throw() is called?  default to true
var(AI)				bool		ChangeListWhenDamaged;	// send as changeActor when damaged.
var(AI)				bool		bNoCasualReaction;
var(AI)				bool		bNoReactionToDeviceBeingHacked;

var(AI)(Action)	export editinline ActionComponent	ActionComponent;

var(AI)(TriggerDynamicEvent)	Name		DynamicEventName;
var(AI)(TriggerDynamicEvent)	eTriggType	TriggType;

var(AI)(Alarm)					EAIZone		AIZone;	// Associated AI Zone (Alarm)
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// Native functions
native(1252) final function ProcessExplode();
native(1253) final function ProcessDamage(int Damage, EDamageType DamageType, Vector HitLocation, Vector HitNormal);

native(1255) final function AddForce(vector Force, vector ForcePt);
native(1256) final function AddTorque(vector Torque);

native(1257) final function CheckSBOwner(vector Momentum);
native(1258) final function SendPattern(eGOMsgEvent event, optional Pawn instigator);

native(1259) final function SetMalfunctionning(bool bOn);

native(1281) final function SendMessage(eGOMsgEvent Event, optional EGameplayObject Sender);
native(1282) final function bool HasPower();

native(1283) final function actor GetFirstTriggeredObject();

//LPS: Hack for PC version to handle ESC command in STickyCam and OpticCable
function DoExit();

event float GetAttenuationFactor()
{
	return 1;
}

// Kept for goggle calling camera switch
event HudView(bool bIn);

event GotoStateSafe(name state, name label)
{
	GotoState(state, label);
}

//------------------------------------------------------------------------
// Description
//		Prepare object (inventory, alarm and lights)
//------------------------------------------------------------------------
function PostBeginPlay()
{
	if (bPickable)
		InteractionClass = class'EPickupInteraction';

	Super.PostBeginPlay();
	SetDefaults(); // load default properties

	if (AmbientPlaySound != None)
	{
		bOff = false;
		SwitchState = true;
	}
}

//------------------------------------------------------------------------
// Description
//		Base function for use and fire
//------------------------------------------------------------------------
function Use();
function bool Scope();

//------------------------------------------------------------------------
// Description
//		When an object is picked up on ground
//------------------------------------------------------------------------
event bool NotifyPrePickup(Controller Instigator);
event bool NotifyPickup(Controller Instigator)
{
	SetOwner(Instigator);
	GotoState('s_Selected');

	return false;
}

//------------------------------------------------------------------------
// Description
//		Changes my state and adds object to ChangedActor list IF thrown by player.
//
// Input
//		Thrower :		Controller responsible for throwing the object.
//		ThrowVelocity:  Speed applied to object immediately.
//------------------------------------------------------------------------
event Throw(Controller Thrower, vector ThrowVelocity)
{
	local vector HitLocation, HitNormal, Extent;
	local actor HitActor;
	local coords pos;

	Velocity = ThrowVelocity;

	if (!IsA('EInventoryItem'))
		Level.AddTotals(GST_numThrowGO, 1);

	// set instigator for damage
	Instigator = Thrower.Pawn;

	// Must remove object from hand if it's the current one
	// Ie. shooting a sec.ammo shouldn't change handitem.
	// Do it before the gotoState because throwing an inv.item might put the next in queue in pawn's hand
	if (Epawn(thrower.pawn).handitem == self)
		Epawn(thrower.pawn).handitem = None;

	if (Base != None)
		Base.DetachFromBone(self);


	// Set this to prevent throwing object through Actor w/ CollPrim
	//bCollides = true;

	if (Thrower.bIsPlayer)
	{
		Extent.X = CollisionRadius;
		Extent.Y = CollisionRadius;
		Extent.Z = CollisionHeight;
		HitActor = Trace(HitLocation, HitNormal, Location, Thrower.Pawn.Location, Extent, , ETT_AsProj, true);
		if (HitActor != None)
			SetLocation(HitLocation);
	}

	GotoState('s_Flying');
}

//------------------------------------------------------------------------
// Description
//		Send to object when stopped moving (PHYS_None)
//------------------------------------------------------------------------
event StoppedMoving()
{
	//Log(self @ "StoppedMoving");

	if (ChangeListWhenThrown && ChangeType == AI_CHANGED_FLYING_OBJECT)
	{
		RemoveChangedActor();
		Level.RemoveFromAllUsersAcknowledgeList(self);
	}

	// Give default interaction back to object
	if (bPickable && Interaction == None)
	{
		//Log(self $ " thrown, giving pickup interaction");
		InteractionClass = class'EPickupInteraction';
		Interaction		 = Spawn(InteractionClass, self);
	}

	SetCollision(true);
}

// From throw begin/end
function NotifyThrow(bool bStart)
{
	bHidden = false;
}

event rotator GetStillRotation(vector HitNormal)
{
	//return FindSlopeRotation(HitNormal, Rotation);
	local Rotator NewRot;
	NewRot = Rotator(HitNormal);
	NewRot.Roll = Rotation.Roll;
	NewRot.YAw = Rotation.Yaw;
	return NewRot;
}

function HitFakeBackDrop();

function BaseChange()
{
	if (Base == None &&
		(bUseCollision || default.bUseCollision) &&
		((ColFlagNPC != ECF_None || default.ColFlagNPC != ECF_None) || (ColFlagPlayer != ECF_None || default.ColFlagPlayer != ECF_None)))
	{
		bCollides = true;
		//SetCollision(true);
		//SetPhysics(PHYS_Falling);
	}
	else if (Base != None && Base.bIsPawn && !bAttachViaSkel && bUseCollision)
	{
		bCollides = true;
		SetCollision(true);
		SetPhysics(PHYS_Falling);
		SetLocation(Location + vect(0, 0, -2));
	}
}

//------------------------------------------------------------------------
// Description
//		Called when this actor has no more HitPoints
//------------------------------------------------------------------------
event Destructed()
{
	local int	i;
	local bool	bHasDestroyedMesh;

	DestroyTime = Level.TimeSeconds;

	// Send destructed msg
	SendMessage(GOEV_Destructed);
	SendPattern(GOEV_Destructed, Instigator);

	PlaySound(AmbientStopSound, SLOT_SFX);
	if (IsMasking)
	{
		PlaySound(MaskingStopLoopSound);
		PlayMasking = false;
	}

	StopAllSoundsActor(true);

	// Make all attached object lose their base(this)
	for (i = 0; i < Attached.Length; i = i)
	{
		//Log(self $ " destructed loses attach" @ Attached[i] @ Attached[i].AttachmentBone);
		if (Attached[i].bIsGameplayObject && !Attached[i].bAttachViaSkel && Attached[i].bMoveAsProj)
			EGameplayObject(Attached[i]).TakeHit();
		else
			i++;
	}

	if (ExplosionComponent != None)
	{
		Explode();
	}

	//Used to launch destruction sounds so always call...
	Shatter();

	// if actor has a 100% destroyed mesh, don't destroy it
	for (i = 0; i < DamagedMeshes.Length; i++)
	{
		if (DamagedMeshes[i].Percent == 100)
		{
			bDestroyWhenDestructed = false;
			break;
		}
	}

	GotoState('s_Destructed');
}

//------------------------------------------------------------------------
// Description
//		For objects that have bShatterable==true upon destruction.
//------------------------------------------------------------------------
final function Shatter()
{
	if (ShatterSound != None)
	{
		if (Instigator != None)
		{
			if (!Instigator.bIsPlayerPawn)
				Instigator = Instigator.Instigator;

			if (!Instigator.bIsPlayerPawn)
				PlaySound(ShatterSound, SLOT_SFXNoOcc);
			else
			{
				if (bBigShatter)
				{
					PlaySound(ShatterSound, SLOT_SFXNoOcc, 0.0, FADE_LINEAR, 100.0f, false);
					MakeNoise(GetSoundRad(100.0f), AI_HEAR_BIG_SHATTER, Location, Instigator,);
				}
				else
				{
					PlaySound(ShatterSound, SLOT_SFXNoOcc, 0.0, FADE_LINEAR, 50.0f, false);
					MakeNoise(GetSoundRad(50.0f), AI_HEAR_SMALL_SHATTER, Location, Instigator,);
				}
			}
		}
		else
			PlaySound(ShatterSound, SLOT_SFXNoOcc);
	}
}

//------------------------------------------------------------------------
// Description
//		Any explosion should call this.
//------------------------------------------------------------------------
final function Explode()
{
	ProcessExplode();
}
event bool ExploseAtTheEnd();

final event SpawnWaveBlasts()
{
	local EWaveBlast CurrBlast;
	local Vector Dir;
	local rotator Rot;
	local float BaseYaw;
	local float Sign;
	local int j, i, Mul;

	BaseYaw = (ExplosionComponent.FragmentationAngle / 360.0f) * 65536;
	Rot.Pitch = 0;
	Rot.Roll = 0;

	for (j = 0; j < Level.Game.pPlayerList.Length; j++)
	{
		if (VSize(Level.Game.pPlayerList[j].Pawn.Location - Location) < ExplosionComponent.WaveBlastDistance)
		{
			//Spawn shrapnel!!!
			for (i = 0; i < ExplosionComponent.NbWaveBlastObjects; i++)
			{
				CurrBlast = Spawn(class'EWaveBlast', self, , Location);

				if (bool(i % 2))
				{
					CurrBlast.ImpactSound = ExplosionComponent.WaveBlastimpactSoundL;
					CurrBlast.BlastSound = ExplosionComponent.WaveBlastSoundL;
				}
				else
				{
					CurrBlast.ImpactSound = ExplosionComponent.WaveBlastimpactSoundR;
					CurrBlast.BlastSound = ExplosionComponent.WaveBlastSoundR;
				}

				CurrBlast.MaxDistance = ExplosionComponent.WaveBlastDistance;
				CurrBlast.Speed = ExplosionComponent.FragmentationSpeed;
				CurrBlast.Delay = ExplosionComponent.WaveBlastDelay;
				CurrBlast.Owner = Level.Game.pPlayerList[j].Pawn;
				CurrBlast.UseSounds = !Level.Game.pPlayerList[j].bRemote;

				//Calculate direction
				Dir = Level.Game.pPlayerList[j].Pawn.Location - Location + vect(0.0, 0.0, 75.0f);

				Mul = (i + 2.0f) / 2.0f;
				Sign = pow(-1.0f, (i % 2.0f) + 2.0f);
				Rot.Yaw = (BaseYaw * Mul) * Sign;

				Dir = Dir >> Rot;
				Dir = Normal(Dir);

				CurrBlast.Direction = Dir;

				CurrBlast.Init();
			}
		}
	}
}

//------------------------------------------------------------------------
// Description
//		Manage take damage
//------------------------------------------------------------------------
function TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector HitNormal, vector Momentum, EDamageType DamageType, optional int PillTag)
{
	// Hack for GrabTru
	if (bDontBlockGrabInteract && DamageType != DM_Crush)
		return; // bDontBlockGrabInteract objects cannot be damage by anything else than explosion or sripted takedamage

	//Log(self $ " EGO takes damage[" $ damage $ "] & momentum[" $ Momentum $ "] at HitPoints[" $ HitPoints $ "] from " $ EventInstigator @ GetStateName());
	Instigator = EventInstigator;

	// Send takedamage msg
	if (DamageType != DM_Electrostatic)
	{
		SendMessage(GOEV_TakeDamage);
		SendPattern(GOEV_TakeDamage, EventInstigator);
	}

	// Transfer momentum to soft body
	Velocity += Momentum * class'EGameplayObject'.default.Mass / Mass;
	if (Momentum != vect(0, 0, 0))
		CheckSBOwner(Velocity);

	// Transfer takeDamage to Group
	if (DamageType != DM_None && LinkedGroup != None)
		LinkedGroup.PropagateDamage(HitLocation, HitNormal, Momentum);

	if (DamageType != DM_Electrostatic &&			// Velocity damage only
		Momentum != Vect(0, 0, 0) &&													// Pushes on the object
		(!bShatterable || (bShatterable && !bDamageable)) &&						// Shatterable will break without moving
		(bIsProjectile || (bUsePhysic && !(EHkRigidBody(HavokData).hkKeyframed))) && // Only for already thrown object or Havok object
		!(Base != None && Base.bIsSoftBody))		// Not on a softbody
	{
		if (TakeHit())
			ApplyDamageImpulse(DamageType, 0, Momentum, HitLocation);
	}

	// If no momentum
	if ((Base == None || !Base.bIsSoftBody) && Physics == PHYS_None)
		Velocity = vect(0, 0, 0);

	// If object is to be destroyed with this damage and not bDestroyOnlyByExplosion only
	if (bDestroyOnlyByExplosion &&
		HitPoints - Damage <= 0 &&
		(DamageType != DM_Crush && DamageType != DM_Fire))
	{
		//Log(self $ "bDestroyOnlyByExplosion true ignoring destructor damage");
		Damage = 0;
	}

	//
	// Handle different DamageType
	//
	switch (DamageType)
	{
		case DM_Electrocution:
			Damage = 0;
			break;

		case DM_Electrostatic:
			Damage = 0;
			SendInMalfunction();
			break;
	}

	ProcessDamage(Damage, DamageType, HitLocation, HitNormal);
}

// 0=center, -1=back, 1=front
event DebugArrow(vector pt, vector dir, optional int alignment, optional float LifeSpan)
{
	local EDebugArrow a;
	a = spawn(class'EDebugArrow', self, , pt, rotator(dir));
	if (alignment == 1)
		a.SetLocation(a.Location + (Vect(18, 0, 0) >> a.Rotation));
	else if (alignment == -1)
		a.SetLocation(a.Location - (Vect(18, 0, 0) >> a.Rotation));
	a.LifeSpan = LifeSpan;
}

event bool TakeHit()
{
	GotoState('s_Flying');
	return true;
}
event SendInMalfunction()
{
	if (IsOCPActive())
		Malfunction();
}
function Malfunction()
{
	GotoState('s_Malfunctioning');
}

event SetPower(bool bOn);


//------------------------------------------------------------------------
// Description
//		Wrapper around ProcessDamage
//------------------------------------------------------------------------
final event DestroyObject()
{
	// Calling this forces the object to get destroyed
	bDamageable = true;
	ProcessDamage(HitPoints, DM_None, Location, Vector(Rotation));
}

//------------------------------------------------------------------------
// Description
//		Generic trigger
//------------------------------------------------------------------------
function Trigger(actor Other, pawn EventInstigator, optional  Name EventID)
{
	// Pattern specific EventID
	switch (EventID)
	{
		// Interaction
		case 'INTERACTION_Toggle':
			if (Interaction != None)
				Interaction.SetCollision(!Interaction.bUseCollision);
			return;
		case 'INTERACTION_Activate':
			if (Interaction != None)
				Interaction.SetCollision(true);
			return;
		case 'INTERACTION_Deactivate':
			if (Interaction != None)
				Interaction.SetCollision(false);
			if (SpeakerSystemMember)
			{
				StopAllSoundsActor(false);
				SpeakerSystemDisabled = true;
			}
			return;

			// Other
		case 'EVENT_Detach':
			TakeHit();
			return;

		case 'EVENT_Destroy':
			DestroyObject();
			return;
	}

	// Send Trigger msg
	SendMessage(GOEV_Trigger);

	//if (Other != None && Other.IsA('EInteractObject'))
	SendPattern(GOEV_Trigger, EventInstigator);

	//If we have a Dynamic Event to Trigger, do it!
	if (DynamicEventName != '' && TriggType == TriggType_OnSendUnrealEvent)
	{
		Level.TriggerDynamicEvent(DynamicEventName);
	}

	if (!IsInState('s_Malfunctioning'))
	{
		if (EventID == 'SwitchOff' ||
			EventID == 'SwitchDestructed' ||
			(EventID == 'Deactivate' && (InteractionClass == None || InteractionClass.name != 'EComputerInteraction')) ||
			(EventID == 'Toggle' && SwitchState == true))
		{
			FlushRequests();

			if (TurnOffEvent != None)
				PlaySound(TurnOffEvent, SLOT_SFX);
			else
				PlaySound(AmbientStopSound, SLOT_SFX);

			PlaySound(MaskingStopLoopSound);
			bInAmbientRange = false;
			PlayMasking = false;
			bOff = true;
			SwitchState = false;
		}
		else if (EventID == 'Activate' || EventID == 'SwitchOn' || (EventID == 'Toggle' && SwitchState == false))
		{
			PlaySound(AttackTurnOn, SLOT_SFX);
			if (bStaticMasking)
				AddSoundRequest(TurnOnEvent, SLOT_SFX, AttackDelay, GetdBValueFromIntensity(MaskingIntensity), true);
			else
				AddSoundRequest(TurnOnEvent, SLOT_SFX, AttackDelay);

			SwitchState = true;

			if (TurnOnEvent == None) //To make sure the ambient sound doesn't restart...
				bOff = false;
		}
	}
}

//------------------------------------------------------------------------
// Description
//		Push if pushable upon bump
//------------------------------------------------------------------------
event HavokBump(actor other, vector hitVelocity, vector hitLocation);
function Bump(actor Other, optional int Pill);

event ReceiveMessage(EGameplayObject Sender, EGOMsgEvent Event)
{
	//Log(self $ " MSG RECEIVES == GOEvent[" $ Event $ "] from[" $ Sender $ "]");

	// Try to pass msg to owner
	SendMessage(Event, Sender);
}

function Tick(float DeltaTime)
{
	Super.Tick(DeltaTime);

	if (NonMaskingIntervalHigh != 0.0 && MaskingIntervalHigh != 0.0)
	{
		if (GetStateName() != 's_Off' && bOff == false)
			CycleCounter -= DeltaTime;

		if (CycleCounter <= 0.0f)
		{
			if (IsMasking)
			{
				IsMasking = false;
				if (NonMaskingIntervalLow != 0.0f)
					CycleCounter = RandRange(NonMaskingIntervalLow, NonMaskingIntervalHigh);
				else
					CycleCounter = NonMaskingIntervalHigh;
			}
			else
			{
				IsMasking = true;
				if (MaskingIntervalLow != 0.0f)
					CycleCounter = RandRange(MaskingIntervalLow, MaskingIntervalHigh);
				else
					CycleCounter = MaskingIntervalHigh;
			}
		}

		if (PlayMasking)
		{
			if (IsMasking && bStopped == true)
			{
				bStopped = false;
				PlaySound(MaskingLoopSound, SLOT_SFX, 0.0f, FADE_LINEAR, GetdBValueFromIntensity(MaskingIntensity), true);
			}
			else if (!IsMasking && bStopped == false)
			{
				bStopped = true;
				PlaySound(MaskingStopLoopSound, SLOT_SFX);
			}
		}
		else if (bStopped == false)
		{
			bStopped = true;
			PlaySound(MaskingStopLoopSound, SLOT_SFX);
		}
	}
}

state s_Selected
{
	function BeginState()
	{
		bCollides = false;
		SetCollision(false);
		ResetInteraction();
	}
}

//------------------------------------------------------------------------
// Object is thrown in the air
//------------------------------------------------------------------------
state s_Flying
{
	function BeginState()
	{
		bHidden	= false;

		// NOT USED UNTIL WE FIGURE A SOLUTION
		//bUsePhysic = true;
		//log(self @ bUsePhysic @ bIsProjectile);
		if (bUsePhysic && !bIsProjectile)
		{
			SetPhysics(PHYS_Havok);
			return;
		}
		bMoveAsProj = true;
		bCollides = true;
		bBounce	= true;

		// Set rotation stuff
		if (RotationComponent == None)
			RotationComponent = new(Level) class'RotationComponent';
		RotationComponent.bFixedRotationDir	= true;
		if (abs(RotationComponent.RotationRate.Pitch) < 10000)
			RotationComponent.RotationRate.Pitch = 10000;
		if (abs(RotationComponent.RotationRate.Roll) < 10000)
			RotationComponent.RotationRate.Roll = 10000;

		SetCollision(true);
		SetPhysics(PHYS_Falling);

		if (ChangeListWhenThrown && Instigator.bIsPlayerPawn)
		{
			ChangeType = AI_CHANGED_FLYING_OBJECT;
			Level.AddChange(self, AI_CHANGED_FLYING_OBJECT);
		}
	}

	function bool TakeHit()
	{
		BeginState();
		return true;
	}
	function HitFakeBackDrop()
	{
		if (Physics != PHYS_Flying)
			return;
		Log(self @ "HitFakeBackDrop");
		Destroy();
	}
}

//------------------------------------------------------------------------
// Hit by an electrostatic bullet
//------------------------------------------------------------------------
event ReturnFromMalfunctionning();
event bool IsOCPActive(optional bool bJammer)
{
	return bElectricObject && bEEVActive && !bIgnoreOCP;
}
event OCPEffect(vector pos)
{
	spawn(class'XImpactOcp', self, , pos);
}

state s_Malfunctioning
{
	function BeginState()
	{
		SetMalfunctionning(true);
		// Set timer to get back to normal state (ReturnFromMalfunctionning())
		SetTimer(MalfunctionTime, false);
	}
	function EndState()
	{
		// Cancel timer
		SetTimer(0, false);
		SetMalfunctionning(false);
	}
	function bool IsOCPActive(optional bool bJammer)
	{
		return bJammer;
	}
	function SendInMalfunction()
	{
		// Re-Set timer to get back to normal state (ReturnFromMalfunctionning())
		MakeNoise(GetSoundRad(GetdBValueFromIntensity(MalfunctionMaskingIntensity)), AI_HEAR_DISFUNCTION, Location, Instigator);
		SetTimer(MalfunctionTime, false);
	}
	function ReturnFromMalfunctionning()
	{
		GotoState('');
	}

	function Tick(float DeltaTime)
	{
		local float DistFromPawnA, DistFromPawnB;
		local int i, j;
		local bool bFound;
		local ZoneInfo ZoneA, ZoneB;

		DistFromPawnA = VSize(Location - Level.Game.pPlayerList[0].Pawn.Location);
		ZoneA = Level.Game.pPlayerList[0].Pawn.Region.Zone;

		if (Level.Game.pPlayerList.Length > 1)
		{
			DistFromPawnB = VSize(Location - Level.Game.pPlayerList[1].Pawn.Location);
			ZoneB = Level.Game.pPlayerList[1].Pawn.Region.Zone;
		}
		else
		{
			DistFromPawnB = DistFromPawnA;
			ZoneB = ZoneA;
		}

		if (PlayMalfuncSounds.Length > 0)
		{
			if (!IsPlaying(PlayMalfuncSounds[0]) && (AmbientPlayRadius <= 0.0f || DistFromPawnA < (AmbientPlayRadius * MaskingRadiusMultiplier) || DistFromPawnB < (AmbientPlayRadius * MaskingRadiusMultiplier)))
			{
				for (j = 0; j < PlayMalfuncSounds.Length; j++)
					PlaySound(PlayMalfuncSounds[j], SLOT_SFX, 0.0f, FADE_LINEAR, GetdBValueFromIntensity(MalfunctionMaskingIntensity), true);
			}
			else if (IsPlaying(PlayMalfuncSounds[0]) && ((AmbientStopRadius > 0.0f && DistFromPawnA > (AmbientStopRadius * MaskingRadiusMultiplier) && DistFromPawnB > (AmbientStopRadius * MaskingRadiusMultiplier)) || (m_bPlayIfSameZone && Region.Zone != ZoneA && Region.Zone != ZoneB) || m_ListOfZoneInfo.Length != 0))
			{
				if (m_ListOfZoneInfo.Length == 0)
				{
					for (j = 0; j < StopMalfuncSounds.Length; j++)
						PlaySound(StopMalfuncSounds[j]);
				}
				else
				{
					bFound = false;

					for (i = 0; i < m_ListOfZoneInfo.Length; i++)
					{
						if (ZoneA == m_ListOfZoneInfo[i] || ZoneB == m_ListOfZoneInfo[i])
						{
							bFound = true;
							break;
						}
					}

					if (!bFound)
					{
						for (j = 0; j < StopMalfuncSounds.Length; j++)
							PlaySound(StopMalfuncSounds[j]);
					}
				}
			}
		}
	}

	function Timer()
	{
		ReturnFromMalfunctionning();
	}
}

//------------------------------------------------------------------------
// Destroy() only when player can't see them anymore
//------------------------------------------------------------------------
state s_Dying
{
	function BeginState()
	{
		SetTimer(1.f + FRand(), true);
		SetCollision(true);
		bEEVActive = false;
	}

	function EndState()
	{
		SetTimer(0, false);
	}

	function Timer()
	{
		if (!PlayerCanSeeMe())
			Destroy();
	}
}

//------------------------------------------------------------------------
// Object is destroyed. Only for simple object with no states
//------------------------------------------------------------------------
state s_Destructed
{
	Ignores Malfunction, Destructed;

	function BeginState()
	{
		ResetInteraction();
		bEEVActive = false;
		if (bDestroyWhenDestructed)
			Destroy();

		//Stop all sounds
		if (!IsInState('s_Malfunctioning'))
		{
			if (TurnOffEvent != None)
				PlaySound(TurnOffEvent, SLOT_SFX);
			else if (AmbientStopSound != None)
				PlaySound(AmbientStopSound, SLOT_SFX);
		}

		PlaySound(MaskingStopLoopSound);
		bInAmbientRange = false;
		PlayMasking = false;
		bOff = true;
		SwitchState = false;
	}
	function Trigger(actor Other, pawn EventInstigator, optional Name EventID);

	function Tick(float DeltaTime)
	{
		// Reduce heat to 0
		if (HeatIntensity > 0)
			HeatIntensity -= deltaTime / 10.f/*seconds*/;
		else
		{
			HeatIntensity = 0.f;
			Disable('Tick');
		}
	}
}

cpptext
{
	virtual AActor* GetFirstTriggeredObject(){return NULL;};
	virtual EValidToActorReturn ValidToActor(AActor* actor, INT currentStep=0, UBOOL bCheckLuminosity=true, INT* NextStep=NULL );
	virtual FLOAT   GetPointLuminosity(FVector& Point);
	virtual FLOAT   GetActorLuminosity(UBOOL bCalculateAllPointsNow=false);
	void SetActorLightInformation(TArray<AActor*>& ActorLights, FColor& AmbientColor);

	virtual UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
	virtual UBOOL CollectTextures(TArray<UTexture*> &tex, const FZoneBits *_zonebits = NULL);
	virtual UBOOL CollectStaticMeshes(TArray<UStaticMesh*> &smeshes, const FZoneBits *_zonebits = NULL);
	static  UBOOL CollectStaticMeshes(FsPartInfo &, TArray<UStaticMesh*> &smeshes);
	virtual class ALight** GetPerPixelLightList(bool bForceGetList = false);
	virtual bool IsPerPixelLightDisable(){return bDisablePerPixelLights;}
	virtual UBOOL hasAltEnvironmentMap() const	{return Environment!=NULL;}
	virtual UTexture *getAltEnvironmentMap() {return Environment;}
	virtual float GetEnvironmentBrightness() const  {return float(EnvironmentBrightness)/255.0f;}
	virtual float GetHDRBrightness() const          {return float(HDRBrightness)/64.0f;}

	virtual void CheckForErrors();
#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif

	virtual void Spawned();
	virtual void PostScriptDestroyed();

	PROTECTABLE_FUNCTION virtual void PostBeginPlay();
	virtual void PostEditChange();
	virtual void PostEditMove();
	virtual void PostLoad();
	virtual void SelectLinked(TArray<AActor*> &LinkedActors);
	virtual UBOOL HasPatternInfo(const FString &id);

	virtual void RefreshAllParts();
	static AEGameplayColl* CreateColl( UStaticMesh *mesh, AActor *owner, const FName &bone );
	void SendMessage( const eGOMsgEvent &event, AEGameplayObject *sender=NULL );
	void SendPattern( const eGOMsgEvent &event, APawn *instigator=NULL );

	virtual void ApplyDamageImpulse(BYTE DamageType, INT PillIndex, const FVector &Impulse, const FVector &Center, UBOOL HighImpact = false, UBOOL SemiHighImpact = false);
	virtual void ProcessDamage(INT Damage, const EDamageType &DamageType, const FVector &HitLocation, const FVector &HitNormal);
	virtual void SetMalfunctionning( UBOOL bOn );
	virtual void Destructed();

	void ProcessExplode();
	virtual void ExplosionEffect( AActor *actor, const FLOAT &fDistance, const FVector &incomingDir ){};

	virtual UBOOL HasPower();
	virtual void SetPower( UBOOL bOn, APawn *pawnInstigator );

	virtual void AccSetup( AEPawn *pawn, const struct FstAccessoryInfo &info );
	virtual void EEVed( const eEEVActions &action, APlayerController *epc );
	virtual void EEVAborted( APlayerController *epc );
	virtual void Hacked( const eGOMsgEvent &event, AEPlayerController *hacker );
	virtual BYTE isStaticEmissive();
	virtual BYTE getEEVFlags();
	virtual BYTE getInvStatic()	{return StaticInvIntensity;}
	virtual void CustomizeViewPosRot( FVector &relPos, FRotator &relRot ){};

	ESurfaceType GetSurfaceInfo( FVector HitNormal );
	void GenerateAINoise( USound* Snd, ESurfaceType Surf );

	virtual void	SetAIZone(AEAIZone* aEAIZone);

	// PHYS_Flying stuff
	UBOOL IsBasedOnSoftbody( AActor *base ) const;
	UBOOL IsBasedOnPawn( AActor *base ) const;
	void HardContact(AActor *other, const FVector &hitNormal);
	virtual void NotifyBump(AActor *Other, int Pill);
	virtual void processHitWall(FVector HitNormal, AActor *HitActor);
	virtual void processLanded(FVector HitNormal, AActor *HitActor, FLOAT remainingTime, INT Iterations);


	virtual UPrimitive* ShouldBeTraceBy( AActor *SourceActor, DWORD TraceFlags,UBOOL &bProjHit );

#ifdef UNREAL_HAVOK
	hkRigidBody* getHavokRigidBodyPtr(AActor* a);
	virtual void HavokListenerActivation();
	virtual void HavokListenerDeactivation();
	virtual void HavokListenerContactAdded(hkContactPointAddedEvent &event);
#endif

	AEPlayerController *getClosestPlayer(const FVector &location);
	UBOOL IsMainCharacter(AEPawn *pawn);
	FLOAT GetOpeningFactor(UBOOL DontCheckOther = false);
	virtual FVector GetVisualLocation();

	void SEC_GO_PBP();
}

defaultproperties
{
    ObjectName="DefaultObject"
    Restitution=0.250000
    bCheckSum=True
    bIgnoreOCP=True
    MalfunctionTime=3.000000
    SparkExplosion=Class'EchelonEffect.XExplosionElectric'
    PropelForce=10.000000
    PropelTime=5.000000
    BounceNoiseAttenuation=1.000000
    bDamageable=True
    bDestroyWhenDestructed=True
    HitPoints=100
    HeavyImpactSound=Sound'SCX_ThrowObject.Play_random_Sfx_Carpet_Heavy_Imp'
    MediumImpactSound=Sound'SCX_ThrowObject.Play_random_Sfx_Carpet_Medium_Im'
    WaterImpactSound=Sound'SCX_ThrowObject.Play_Sfx_Gen_Water_Imp'
    EnvironmentBrightness=255
    HDRBrightness=64
    ChangeListWhenThrown=True
    ChangeListWhenDamaged=True
    bIsGamePlayObject=True
    bEdShouldSnap=True
    bUseCollision=True
    bSideFadeEffect=True
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'Ingredients_obj.Misc.G_O'
    ColFlagProj=ECF_Block
    ColFlagEEV=ECF_Block
}
