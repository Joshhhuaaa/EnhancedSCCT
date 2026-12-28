class ESensor extends EGameplayObject
	abstract
	native;

#exec OBJ LOAD FILE=..\Animations\Ingredients_skel.ukx

enum eSensorState
{
	STATE_Idle,				// No movement, will wake to STATE_Alert upon detection
	STATE_Patrol,			// Movement, will wake to STATE_Alert upon detection
	STATE_Alert,			// Target valid, will try to reach it for identification
	STATE_Malfunctioning,	// OCP
	STATE_Deactivated,		// Do nothing
	STATE_Destructed,
	STATE_WarmUp,			// Test mode
};

struct native DegRot
{
	var() int PitchDegreeModifier;
	var() int YawDegreeModifier;
	var() int RollDegreeModifier;
};

var()(Displacement)	DegRot	NeutralRotation;		// Starting point for the head in degree modicier before doing actual patrol angle
var()(Displacement) bool	bFixedPosition;			// True = Camera will not patrol + will come back to neutral position when back to patrol
var()(Displacement)	int     PatrolAngle;            // Patrol Angle in degree (max angle to search a target)
var()(Displacement)	int     PatrolSpeed;            // Patrol Speed - Number of seconds for a complete rotation
var()(Displacement)	int     RotationVelocity;		// Max speed at which this sensor can rotate on all angles
var()(Displacement)	int     PatrolAngleStartAngle;            // Patrol Angle in degree (increment for sensor)

var()(Detection)	vector	VisionOffset;			// Offset from headbone bone
var()(Detection)	float   VisibilityConeAngle;
var()(Detection)	float	VisibilityMaxDistance;

var()(Detection)	eDetectionType		SensorType;
var()(Detection)	float				SensorThreshold;	// Depending on SensorType, minimum variation for detection (min. heat intensity, min. movement delta, ...)
var()(Detection)	EScannedActorType	SensorDetectionType;// detect : only player / only pawns / all changed actors?

var()(Detection)	float	AlarmDetectionDelay;	// Number of seconds elapsing from the time the Target is detected before sending a message to group AI
var()(Detection)	bool    FollowUponDetection;    // True if the sensor will target and follow detected actor

var()(Detection)	EPawn			NPCMaster;		//if NPCMaster is there, he will give hint to the sensor for aiming (used on tank)

var()				float	CameraShakeTime;

// Collision detection primitive
var()(Parts) EGameplayColl	HeadColl, BaseColl;
var()(Parts) StaticMesh		SensorHeadMesh, SensorBaseMesh;

// INTERNAL VARS.
var const eSensorState	eState;
var Rotator			InitialRotation,		// Object's initial rotation
					PrevRotation;			// To track sound playing

var	int				RealPatrolAngleStartAngle;            // Patrol Angle in Rotator
var	int				RealRotationSpeed;      // Object's real Rotation speed in engine basis for one second
var	int				RealPatrolAngle;        // Object's real PatrolAngle in engine basis (base 65535)
var float			ConeAngleRadian;		// Radian angle to prevent recalculation
var	Actor			Target;                 // Current target
var array<Actor>	ValidTargets;			// From the changedActorManager
var	float			fDetectionElapsedTime;	// Time elapsed since Target was acquired
var bool			bDesperateFire;			// when just lost sight of target, may fire a bullet or two near the last known location
var	float			fGrower;

var	name			HeadBone,
					BodyBone,
					ArmBone;
var	Rotator			CurrentRotation;

struct native stDPInfo // detected pawn info
{
	var Actor		Actor;
	var AIEventType	ChangeType;
};
var array<stDPInfo> DetectedActors;		// Already detected pawns are saved and ignored

// Audio
var	Sound		Sound_Rot_Loop,
				Sound_Rot_End,
				SoundAlert,
				SoundZoom,
				SoundReverse,
				SoundDisable;
var bool		bRotationSoundPlaying;
var material    BulletMaterial;

native(2090) final function EnteredState(eSensorState newState);

function SpawnShellCase();

// Aim at head
event float GetHeightFactor()
{
	return 0.4;
}

function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
{
	Super.Trigger(Other, EventInstigator, EventID);

	switch (EventID)
	{
		case 'Toggle':
		case 'Deactivate':
			ChangeListWhenDamaged = false;
			GotoState('s_Deactivated');
			break;

		case 'CONSOLE_Toggle':
			GotoState('s_Deactivated');
			break;
	}
}

//--------------------------------------------------------------------------
//  waiting for something before going into s_Patrol mode
//--------------------------------------------------------------------------
state() s_Idle
{
	function BeginState()
	{
		EnteredState(STATE_Idle);
		//Log("ESensor is s_Idle:" @ self.name);
	}
}

//--------------------------------------------------------------------------
//  patrolling area determined by variables
//--------------------------------------------------------------------------
auto state() s_Patrol
{
	function BeginState()
	{
		//Log(self @ "************************************ BEGIN s_patrol");
		EnteredState(STATE_Patrol);
	}
}

//--------------------------------------------------------------------------
//  detected an object inside its Field Of View. Will try to
//      target(orient) on player according to its physical limit
//--------------------------------------------------------------------------
state s_Alert
{
	function BeginState()
	{
		//Log(self @ "************************************ BEGIN s_Alert by" @ Target);
		EnteredState(STATE_Alert);
		fDetectionElapsedTime = 0.0f;

		PlaySound(Sound_Rot_End, SLOT_SFX);
		bRotationSoundPlaying = false;

		if (!IsPlaying(SoundZoom))
			PlaySound(SoundZoom, SLOT_SFX);

		if (!IsPlaying(SoundAlert))
			PlaySound(SoundAlert, SLOT_SFX);
	}

	function EndState()
	{
		if (!IsPlaying(SoundZoom))
			PlaySound(SoundZoom, SLOT_SFX);

		StopSound(SoundAlert);
	}
}

//--------------------------------------------------------------------------
//  Test mode or perhaps an ingame testmode. Movement is sinuidal
//--------------------------------------------------------------------------
state() s_Test
{
	function BeginState()
	{
		EnteredState(STATE_WarmUp);
		fGrower = 0.0f;
	}
}

//--------------------------------------------------------------------------
//--------------------------------------------------------------------------
state s_Malfunctioning
{
	function BeginState()
	{
		Super.BeginState();
		PlaySound(Sound_Rot_End, SLOT_SFX);
		bRotationSoundPlaying = false;
		EnteredState(STATE_Malfunctioning);
	}
	function EndState()
	{
		Super.EndState();
		//iNoiseMotion = BitOp(iNoiseMotion, NOISEMOTION_CAMERA_SHAKE, BITOP_CLEAR);
	}
	function ReturnFromMalfunctionning()
	{
		//	log("From ReturnFromMalfunctionning to patrol");
		GotoState('s_Patrol');
	}
}

//--------------------------------------------------------------------------
//--------------------------------------------------------------------------
state() s_Deactivated
{
	Ignores TakeDamage, Malfunction;

	function BeginState()
	{
		EnteredState(STATE_Deactivated);
		PlaySound(Sound_Rot_End, SLOT_SFX);
		bRotationSoundPlaying = false;
		PlaySound(SoundDisable);

		// Should always be deactivated from Player for this AddChange to be valid
		// Will be false from EBaseCam Trigger from Pattern
		//if (ChangeListWhenDamaged)
			//Level.AddChange(self, CHANGE_DisabledTurret);
		ChangeListWhenDamaged = true;
	}
	function EndState()
	{
		// Remove it when not deactivated anymore ...
		RemoveChangedActor();
	}

	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);

		switch (EventID)
		{
			case 'Toggle':
			case 'Activate':
			case 'CONSOLE_Toggle':
				GotoState('s_Patrol');
				break;
		}
	}
}

//--------------------------------------------------------------------------
//--------------------------------------------------------------------------
state s_Destructed
{
	function BeginState()
	{
		Super.BeginState();
		StopSound(Sound_Rot_Loop);
		bRotationSoundPlaying = false;
		EnteredState(STATE_Destructed);
	}
}

cpptext
{
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	virtual UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
	virtual UBOOL CheckVisibilityCone( FVector& Point );
	virtual UBOOL SeePoint( FVector& Point, AActor* TargetActor );
	virtual void CheckForErrors();
#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif
    virtual void AIEventCallBack(const FEAIEvent &pAEAIEvent);
	void ProcessAndOrderTargets( AActor *newTarget );
	void RemoveTarget( AActor *newTarget );
	virtual UBOOL ProcessDetectMovement( AActor *newTarget, FLOAT &out_fDetectionValue );
	virtual UBOOL ProcessDetectHeat( AActor *newTarget , FLOAT &out_fDetectionValue );

	virtual FVector GetSensorPosition();
	virtual FVector GetSensorDirection();
	virtual void SetSensorRotation( const FRotator &NewRotation );
	virtual UBOOL ProcessDetectedPawn();
	virtual void EnteredState( const eSensorState &newState );

	virtual AActor* GetDefaultTarget();
	virtual void TargetNotVisible();
	virtual UBOOL IsWithinRotationRange( const FRotator &WantedRotation );
	virtual void RotateIntoValidRange( FLOAT DeltaTime );
	virtual void AdjustTrajectory( FLOAT DeltaTime, FRotator WantedRotation, UBOOL PlayScan );
	virtual void ClampWantedRotPitch(INT &in_rot);
	virtual void NoiseMotion(FLOAT DeltaSeconds);

	virtual UBOOL CollectStaticMeshes(TArray<UStaticMesh*> &, const FZoneBits *_zonebits);
}

defaultproperties
{
    NeutralRotation=(PitchDegreeModifier=0,YawDegreeModifier=0,RollDegreeModifier=0)
    PatrolAngle=90
    PatrolSpeed=15
    RotationVelocity=5000
    VisionOffset=(X=0.000000,Y=0.000000,Z=0.000000)
    VisibilityConeAngle=40.000000
    VisibilityMaxDistance=500.000000
    InitialRotation=(Pitch=0,Yaw=0,Roll=0)
    PrevRotation=(Pitch=0,Yaw=0,Roll=0)
    HeadBone="Head"
    CurrentRotation=(Pitch=0,Yaw=0,Roll=0)
    bEEVActive=True
    bElectricObject=True
    bIgnoreOCP=False
    MalfunctionTime=12.000000
    bDamageable=False
    bDestroyWhenDestructed=False
    PlayShatterOnlyWhenDestroyed=True
    KeepSoundsWhenLoaded=True
    DrawType=DT_Mesh
    ColFlagPlayer=ECF_Block
    ColFlagNPC=ECF_Block
}
