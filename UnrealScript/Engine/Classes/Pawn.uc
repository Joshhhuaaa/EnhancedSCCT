//=============================================================================
// Pawn, the base class of all actors that can be controlled by players or AI.
//
// Pawns are the physical representations of players and creatures in a level.
// Pawns have a mesh, collision, and physics.  Pawns can take damage, make sounds,
// and hold weapons and other inventory.  In short, they are responsible for all
// physical interaction between the player or AI and the world.
//
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class Pawn extends Actor
	abstract
	native
	placeable;

#exec Texture Import File=Textures\Pawn.pcx Name=S_Pawn Mips=Off MASKED=1 NOCONSOLE

//-----------------------------------------------------------------------------
// Pawn variables.

const IKCOMP_NOTHING		= 0x0000;
const IKCOMP_LEFTFEET		= 0x0001;
const IKCOMP_RIGHTFEET		= 0x0002;
const IKCOMP_LEFTARM		= 0x0004;
const IKCOMP_RIGHTARM		= 0x0008;
const IKCOMP_USEANIMDIFF	= 0x0010;
const IKCOMP_USEBLENDTO		= 0x0020;
const IKCOMP_USEWORLDTARGET	= 0x0040;

var Controller Controller;

// Physics related flags.
var bool		bWantsToCrouch;		// if true crouched (physics will automatically reduce collision height to CrouchHeight)
var const bool	bIsCrouched;		// set by physics to specify that pawn is currently crouched
var const bool	bIsProne;
var const bool	bIsStuck;			// stuck in collision
var	const bool	bIsDog;
var bool		bBodyArmor;
var bool		m_bHelmetOn;
var bool		bInvisible;
var bool		bProjHit;

var() bool		bCanCrouch;			// if true, this pawn is capable of crouching
var	bool		bCanJump;			// movement capabilities - used by AI
var	bool 		bCanWalk;
var	bool		bCanFallWalk;	// Can go into falling when walking
var	bool		bIgnorePawnsCollision;
var(Volume) bool		ApplyPhysicVolumeDamage;
var	bool		RDActive; // if ragdoll island is active
var bool		bRemoveJesusPose;		//flag to remove Jesus pose to avoid glitchs

// AI basics.
var		float	DesiredSpeed;
var		float	MaxDesiredSpeed;
var		vector					m_prevPos;	// start location at begin of frame
var		rotator					m_prevRot;	// start location at begin of frame

var const float	AvgPhysicsTime;		// Physics updating time monitoring (for AI monitoring reaching destinations)
var		float	MeleeRange;			// Max range for melee attack (not including collision radii)
var NavigationPoint Anchor;			// current nearest path;

// Movement.
var float   GroundSpeed;    // The maximum ground speed.
var float   AirSpeed;		// The maximum flying speed.
var float	AccelRate;		// max acceleration rate
var float	JumpZ;      	// vertical acceleration w/ jump
var float   AirControl;		// amount of AirControl available to the pawn
var float	WalkingPct;		// pct. of running speed that walking speed is
var float	MaxFallSpeed;	// max speed pawn can land without taking damage (also limits what paths AI can use)
var float	MovementRatio;
var float	SoundWalkingRatio;


// Player info.
var float      		BaseEyeHeight; 	// Base eye height above collision center.
var float        	EyeHeight;     	// Current eye height, adjusted for stairs.
var	const vector	Floor;			// Normal of floor pawn is standing on (only used by PHYS_Spider and PHYS_Walking)
var float			CrouchHeight;	// CollisionHeight when crouching
var float			CrouchRadius;	// CollisionRadius when crouching
var float			StandHeight;
var float			StandRadius;
var float			ProneHeight;
var float			ProneRadius;
var float			OldZ;			// Old Z Location - used for eyeheight smoothing

var class<AIController> ControllerClass;	// default class to use when pawn is controlled by AI
var EPhysics OldPhysics;
var int OldRotYaw;			// used for determining if pawn is turning
var vector OldAcceleration;

// ***********************************************************************************************
// * BEGIN UBI MODIF
// ***********************************************************************************************
var				float			LinearSpeed;					// Linear speed for use in physLinear
var				float			AngularSpeed;					// Angular speed for use in physLinear

// Used for MoveToDestination
var		vector					m_locationStart;
var		vector					m_locationEnd;
var		rotator					m_orientationStart;
var		rotator					m_orientationEnd;

// Echelon specific reach flags
var		 bool		m_validFence;

//TEMPTEMP
var bool				NONoisewhenCrouched;
var(DL) editconst array<ZoneInfo> ExtraReachableZones;
var array<int>      ReachableZones;     // All zones where pawn can go (computed once upon save map)

//Trace calls cached values (to avoid call 2 trace of same type in the same frame
const RAYSID_NONE		= 0;
const RAYSID_LEFTFEET	= 1;
const RAYSID_RIGHTFEET	= 2;
const RAYSID_COUNT		= 3;

var (RAYS)	vector			m_TraceHitLocation[RAYSID_COUNT]; //array of RAYSID
var (RAYS)	vector			m_TraceHitNormal[RAYSID_COUNT];//array of RAYSID
var (RAYS)	Material		m_TraceHitMaterial[RAYSID_COUNT];//array of RAYSID
var (RAYS)	Actor			m_TraceHitActor[RAYSID_COUNT];//array of RAYSID
var (RAYS)	Primitive		m_TraceHitPrimitive[RAYSID_COUNT];//array of RAYSID
var (RAYS)	float			m_TraceLastTick[RAYSID_COUNT];//array of RAYSID

///////////////////////////////////////AI/////////////////////////////////////////////////////////////////////////////////////////////////
struct native SPatternTrigger
{
	var()  Name	PatternID;
	var()  Name	JumpLabel;
};

struct native sAction
{
	var()  Actor			ObjectRef;
	var()  bool				Unbreakable;
};

struct MeshBoneDirector
{
	var byte		Bone;
	var byte		IsTransFadingIn;
	var byte		IsTurnFadingIn;
	var int			Flags;
	var name		BoneName;
	var rotator		Turn;
	var vector		Trans;
	var float		TurnAlpha;
	var float		TransAlpha;
	var float		TurnFadeIn;
	var float		TransFadeIn;
	var float		TurnFadeOut;
	var float		TransFadeOut;
	var Coords		SavedCoords;
	var Coords		Trafo;
};

//General
var(AI)(General)	int				Health;         // Health: 100 = normal maximum
var(AI)(General)	bool			m_bIgnoreGas;

var				bool				bDisableAI;
var				bool				bGhost;
var				EAIZone				CurrentEAIZone;
var				bool				bCanTriggerAlarmWithoutPanel;
var				bool				bCanUseFlashlight;
var				bool				bUseNightVision;

//Team
var				byte				GroupID;	//1 to 5
var				byte				InitialGroupID;

//Behavior
var				sDefaultBehavior	Default;
var				sDefaultBehavior	PostSearch;
var				sDefaultBehavior	PostAttack;
var				bool				bNewBehaviorAsBeenApplied;

//PrePostTrigger
var editinline	SPatternTrigger		PreSearchT;
var	editinline	SPatternTrigger		PostSearchT;
var	editinline	SPatternTrigger		PreAttackT;
var	editinline	SPatternTrigger		PostAttackT;

//PrePostAction
var	editinline	Array<sAction>		PreSearchA;
var	editinline	Array<sAction>		PostSearchA;
var	editinline	Array<sAction>		PreAttackA;
var	editinline	Array<sAction>		PostAttackA;

//Navigation
var(AI)(Navigation)	bool			bCanUseRetinalScanner;
var(AI)(Navigation)	bool			bCanUseKeyPad;
var(AI)(Navigation)	bool			bCanClimbLadders;		// from unreal - allowing it to be designer specified
var(AI)(Navigation)	bool			bCanOpenDoors;

//Other NPC enemies
var(AI)(Enemies) array<Pawn>		NPCEnemies;

// SkeletalMeshInstance recycling
var	EPhysics						BackupPhysics;
var		Mesh						BackupMesh;
var array<MeshBoneDirector>			BackUpWD;
var array<MeshAnimation>			BackUpMA;

// Don't merge the following - i use them for my own purposes now..
var(AI)(Hearing)					bool					bLOSHearing;			// can hear sounds from line-of-sight sources (which are close enough to hear) bLOSHearing=true is like UT/Unreal hearing
var(AI)(Hearing)					bool					bSameZoneHearing;		//can hear any sound in same zone (if close enough to hear)
var(AI)(Hearing)					bool					bAdjacentZoneHearing;	// can hear any sound in adjacent zone (if close enough to hear)
var(AI)(Hearing)					bool					bMuffledHearing;		// can hear sounds through walls (but muffled - sound distance increased to double plus 4x the distance through walls
var(AI)(Hearing)					bool					bAroundCornerHearing;	// Hear sounds around one corner (slightly more expensive, and bLOSHearing must also be true)
var(AI)(Hearing)					float					HearingThreshold;		// max distance at which ANY noise can be heard (DAK ECHELON)
var(AI)(Hearing)					float					TeammateHearingBoost;	// boost for loudness of players on same team as this pawn
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


//Used for GeomatricEvent detection
var()	vector		m_NormalArmsZone;
var()	float		m_NormalArmsRadius;
var()	vector		m_CrouchedArmsZone;
var()	float		m_CrouchedArmsRadius;
var()	vector		m_LedgeGrabArmsZone;
var()	float		m_LedgeGrabArmsRadius;
var()	vector		m_HandOverHandArmsZone;
var()	float		m_HandOverHandArmsRadius;
var()	vector		m_NarrowLadderArmsZone;
var()	float		m_NarrowLadderArmsRadius;
var()	vector		m_PipeArmsZone;
var()	float		m_PipeArmsRadius;
var()	vector		m_ZipLineArmsZone;
var()	float		m_ZipLineArmsRadius;
var()	vector		m_FenceArmsZone;
var()	float		m_FenceArmsRadius;
var()	vector		m_NormalFeetZone;
var()	float		m_NormalFeetRadius;
var()	vector		m_CrouchedFeetZone;
var()	float		m_CrouchedFeetRadius;
var		vector		m_CurrentArmsZone;
var		float		m_CurrentArmsRadius;
var		vector		m_CurrentFeetZone;
var		float		m_CurrentFeetRadius;
var		bool		m_LegdeInFeet;
var		bool		m_LegdePushing;

var     transient float       mUseTargetRightHand;
var     transient vector      mTargetRightHand;

var     transient float       mUseTargetLeftHand;
var     transient vector      mTargetLeftHand;

var		bool		mUseHumanIK;	//to refresh this pawn using humanIK, must not forget to uncomment de #define SC-HUMANIK in unskeletalmesh.cpp when setting this var to true
var		bool		mUse2DIK;		//to refresh this pawn using 2DIK
// *****************************************
// Foot IK
var     transient bool        mFeetIkInited; // If it was inite

var     float       mFootIKGlobalWeight;

var     float       mFootIKGlobalWeightFadeTo;
var     float       mFootIKGlobalWeightFadeToInTime;
var     float       mFootIKGlobalWeightFadeToCurTime;
var     float       mFootIKGlobalWeightFadeToFrom;

var     transient float       mWriteWorldLeftAnkle;
var     transient float       mWriteWorldRightAnkle;
var     transient float       mWriteWorldLeftToe;
var     transient float       mWriteWorldRightToe;

var     transient float       mWriteSpaceBaseDeltaLeftAnkle;
var     transient float       mWriteSpaceBaseDeltaRightAnkle;
var     transient float       mWriteSpaceBaseDeltaLeftToe;
var     transient float       mWriteSpaceBaseDeltaRightToe;

var		transient bool		  mLeftFootOnGround;
var		transient bool		  mRightFootOnGround;

var		float		mLeftFootFadeOutBeginAtGround;
var		float		mRightFootFadeOutBeginAtGround;

var     float       mLeftFootTimedFadeOut;
var     float       mRightFootTimedFadeOut;

var		float		mLastLeftHipToAnkleLength;
var		float		mLastRightHipToAnkleLength;

var		float		mLastLeftAnkleAnimToIkLength;
var		float		mLastRightAnkleAnimToIkLength;


// *****************************************
// Turn IK
var     float       mTurntIKGlobalWeight;

var     float       mLockHead;
var     float       mLockUpperChest;

var     float       mHipsRealOrientation;

var     transient float     mHipsRotationDelayAngle;
var     transient float     mLeftHipRotationDelayAngle;
var     transient float     mRightHipRotationDelayAngle;

var     transient float     mHipsFadeCoef;
var     transient float     mLeftHipFadeCoef;
var     transient float     mRightHipFadeCoef;

var     float       mCrouchToStandFade;

// *********************************************

//var		byte		iStopWalkFlag;	//is he doing a stopwalk anim ?
var		byte		iStopWalkSlowFlag;	//is he doing a stopwalk anim ?
var		float		fVeloAtStop;		//keeps the velocity when he wants to stop

var(EPawn)(IK)	int LeftArmChainIKID;
var(EPawn)(IK)	int RightArmChainIKID;
var(EPawn)(IK)	int LeftLegChainIKID;
var(EPawn)(IK)	int RightLegChainIKID;
var(EPawn)(IK)  bool mbFeetIKActive;
var(EPawn)(IK)  bool mbHandIKActive;
var(EPawn)(IK)	bool mbSnapLeftHand;	//will snap left hand to a certain delta from current position
var(EPawn)(IK)	bool mbSnapRightHand;	//will snap right hand to a certain delta from current position
var(EPawn)(IK)  bool mbSkipHipAdj;		//will not adjust hip for special moves.

//stop walk constants
var(EPawn)(StopWalk) byte useang;
var(EPawn)(StopWalk) float angvelofactor;
var(EPawn)(StopWalk) float angfadeinbase;
var(EPawn)(StopWalk) float angfadeoutbase;
var(EPawn)(StopWalk) byte usedis;
var(EPawn)(StopWalk) float disvelofactor;
var(EPawn)(StopWalk) float disfadeinbase;
var(EPawn)(StopWalk) float disfadeoutbase;

// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************


/* PossessedBy()
 Pawn is possessed by Controller
*/
function PossessedBy(Controller C)
{
	Controller = C;
	//if (C.IsA('PlayerController'))
	//	BecomeViewTarget();

	SetOwner(Controller);
	Eyeheight = BaseEyeHeight;
}

function UnPossessed()
{
	SetOwner(None);
	Controller = None;
}

/*function BecomeViewTarget()
{
	bUpdateEyeHeight = true;
}*/

/*function SetWalking(bool bNewIsWalking)
{
	if (bNewIsWalking != bIsWalking)
	{
		bIsWalking = bNewIsWalking;
	}
}*/

event float GetHealthPCT()
{
	return (float(Health) / float(default.Health));
}

function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	local string T;
	Super.DisplayDebug(Canvas, YL, YPos);

	Canvas.SetDrawColor(255, 255, 255);

	Canvas.SetPos(4, YPos);

	//T = "Floor " $ Floor $ " DesiredSpeed " $ DesiredSpeed $ " Crouched " $ bIsCrouched $ " Try to uncrouch " $ UncrouchTime;
	Canvas.DrawText(T);
	YPos += YL;
	Canvas.SetPos(4, YPos);
	//Canvas.DrawText("EyeHeight " $ Eyeheight $ " BaseEyeHeight " $ BaseEyeHeight $ " Physics Anim " $ bPhysicsAnimUpdate);
	YPos += YL;
	Canvas.SetPos(4, YPos);
	Canvas.SetDrawColor(255, 0, 0);

	if (Controller == None)
	{
		Canvas.DrawText("NO CONTROLLER");
		YPos += YL;
		Canvas.SetPos(4, YPos);
	}
	else
		Controller.DisplayDebug(Canvas, YL, YPos);
}

//***************************************
// Interface to Pawn's Controller

// return true if controlled by a Player (AI or human)
function bool IsPlayerPawn()
{
	return ((Controller != None) && Controller.bIsPlayer);
}

// return true if controlled by a real live human
function bool IsHumanControlled()
{
	return (PlayerController(Controller) != None);
}

function rotator GetViewRotation()
{
	if (Controller == None)
		return Rotation;
	else
		return Controller.Rotation;
}

function SetViewRotation(rotator NewRotation)
{
	if (Controller != None)
		Controller.SetRotation(NewRotation);
}

function bool PressingFire()
{
	return ((Controller != None) && (Controller.bFire != 0));
}

final function bool PressingAltFire()
{
	return ((Controller != None) && (Controller.bAltFire != 0));
}

/*function bool LineOfSightTo(actor Other)
{
	return ((Controller != None) && Controller.LineOfSightTo(Other));
} */

function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
{
	if (Controller != None)
		Controller.Trigger(Other, EventInstigator, EventID);
}

//***************************************

function bool CanTrigger(Trigger T)
{
	return true;
}

/*event FellOutOfWorld()
{
	Health = -1;
	SetPhysics(PHYS_None);
	Died(None, DM_Crush, Location);
}*/

/* ShouldCrouch()
Controller is requesting that pawn crouch
*/
function ShouldCrouch(bool Crouch)
{
	bWantsToCrouch = Crouch;
}

event SetHumanIK(bool in_state)
{
	mUseHumanIK = in_state;
}

event Force2DIK(bool in_state)
{
	mUse2DIK = in_state;
	if (in_state == false)
	{
		mbFeetIKActive = false;	//don't necessarily turn feetik on when 2dik is set to on but turn it off when 2dik is off
		mbHandIKActive = false;	//don't necessarily turn handik on when 2dik is set to on but turn it off when 2dik is off
	}
}

event SetHandIK(bool in_activate, optional float in_fade)
{
}

// Stub events called when physics actually allows crouch to begin or end
// use these for changing the animation (if script controlled)
event EndCrouch(float HeightAdjust)
{
	EyeHeight += HeightAdjust;
	BaseEyeHeight = Default.BaseEyeHeight;
}

event StartCrouch(float HeightAdjust)
{
	EyeHeight -= HeightAdjust;
	BaseEyeHeight = 0.8 * CrouchHeight;
}

function RestartPlayer();

/*function KilledBy(pawn EventInstigator)
{
	local Controller Killer;

	Health = 0;
	if (EventInstigator != None)
		Killer = EventInstigator.Controller;
	Died(Killer, DM_Crush, Location);
}*/

function ClientReStart()
{
	Velocity = vect(0, 0, 0);
	Acceleration = vect(0, 0, 0);
	BaseEyeHeight = Default.BaseEyeHeight;
	EyeHeight = BaseEyeHeight;
}

//==============
// Encroachment
event bool EncroachingOn(actor Other)
{
	if ((Other.Brush != None) || (Brush(Other) != None))
		return true;

	if (((Controller == None) || !Controller.bIsPlayer) && (Pawn(Other) != None))
		return true;

	return false;
}

//Base change - if new base is pawn or decoration, damage based on relative mass and old velocity
// Also, non-players will jump off pawns immediately
function JumpOffPawn()
{
	Velocity += (100 + CollisionRadius) * VRand();
	Velocity.Z = 200 + CollisionHeight;
	SetPhysics(PHYS_Falling);
	Controller.SetFall();
}

singular event BaseChange();
/*{
	local float decorMass;

	if (bInterpolating)
		return;
	if ((base == None) && (Physics == PHYS_None))
		SetPhysics(PHYS_Falling);
	else if (Pawn(Base) != None)
	{
		Base.TakeDamage((1 - Velocity.Z / 400) * Mass / Base.Mass, Self, Location, vect(0, 0, 1), 0.5 * Velocity, DM_Crush);
		JumpOffPawn();
	}
}*/

/*event UpdateEyeHeight(float DeltaTime)
{
	local float smooth;
	local float OldEyeHeight;

	if (Controller == None)
	{
		EyeHeight = 0;
		return;
	}

	// smooth up/down stairs
	smooth = FMin(1.0, 10.0 * DeltaTime);
	If (Physics == PHYS_Walking)
	{
		OldEyeHeight = EyeHeight;
		EyeHeight = FClamp((EyeHeight - Location.Z + OldZ) * (1 - smooth) + BaseEyeHeight * smooth,
							-0.5 * CollisionHeight,
							CollisionHeight + FClamp((OldZ - Location.Z), 0.0, MAXSTEPHEIGHT));
	}
	else
	{
		EyeHeight = EyeHeight * (1 - smooth) + BaseEyeHeight * smooth;
	}
	Controller.AdjustView(DeltaTime);
}*/

/* EyePosition()
Called by PlayerController to determine camera position in first person view.  Returns
the offset from the Pawn's location at which to place the camera
*/
function vector EyePosition()
{
	return EyeHeight * vect(0, 0, 1);
}

//=============================================================================

event Destroyed()
{
	/*if (Shadow != None)
		Shadow.Destroy();*/
	if (Controller != None)
		Controller.PawnDestroyed();

	Super.Destroyed();
}

//=============================================================================
//
// Called immediately before gameplay begins.
//
event PreBeginPlay()
{
	local int i;
	local vector l_vect0;

	Super.PreBeginPlay();
	Instigator = self;
	//DesiredRotation = Rotation;
	if (bDeleteMe)
		return;

	if (DrawScale != Default.Drawscale)
	{
		SetCollisionSize(CollisionRadius * DrawScale / Default.DrawScale, CollisionHeight * DrawScale / Default.DrawScale);
		Health = Health * DrawScale / Default.DrawScale;
	}

	if (BaseEyeHeight == 0)
		BaseEyeHeight = 0.8 * CollisionHeight;
	EyeHeight = BaseEyeHeight;

	for (i = 0; i < RAYSID_COUNT; ++i)
	{
		m_TraceHitLocation[i] = l_vect0;
		m_TraceHitNormal[i] = l_vect0;
		m_TraceHitMaterial[i] = None;
		m_TraceHitPrimitive[i] = None;
		m_TraceHitActor[i] = None;
		m_TraceLastTick[i] = 0;
	}
	//if (menuname == "")
	//	menuname = GetItemName(string(class));
}

event PostBeginPlay()
{
	Super.PostBeginPlay();
	//SplashTime = 0;
	EyeHeight = BaseEyeHeight;
	OldRotYaw = Rotation.Yaw;

	// automatically add controller to pawns which were placed in level
	// NOTE: pawns spawned during gameplay are not automatically possessed by a controller
	if (Level.bStartup && (Health > 0) /*&& !bDontPossess*/)
	{
		if ((ControllerClass != None) && (Controller == None))
			Controller = spawn(ControllerClass);
		if (Controller != None)
			Controller.Possess(self);
	}
}

/*function SetMesh()
{
	mesh = default.mesh;
}*/

/*function Died(Controller Killer, EDamageType DamageType, vector HitLocation)
{
	if (bDeleteMe)
		return; //already destroyed

	Health = Min(0, Health);
	Level.Game.Killed(Killer, Controller, self, DamageType);

	if (Killer != None)
		TriggerEvent(Event, self, Killer.Pawn);
	else
		TriggerEvent(Event, self, None);

	Velocity.Z *= 1.3;
	PlayDying(DamageType, HitLocation);
}*/

event Falling()
{
	//SetPhysics(PHYS_Falling); //Note - physics changes type to PHYS_Falling by default
	if (Controller != None)
		Controller.SetFall();
}

//=============================================================================
// Animation interface for controllers

/* PlayXXX() function called by controller to play transient animation actions
*/
/*event PlayDying(EDamageType DamageType, vector HitLoc)
{
	GotoState('Dying');
	if (bPhysicsAnimUpdate)
	{
		SetPhysics(PHYS_Falling);
	}
}*/

// ***********************************************************************************************
// * BEGIN UBI MODIF
// ***********************************************************************************************

native(1321) final function float GetStepDamping();
native(1322) final function SetStepDamping(float stepDamp);
native(1104) final function bool CheckFence(out vector normal, out actor wall, vector pos, rotator rot);
native(1115) final function Crouch(bool bTest);
native(1116) final function UnCrouch(bool bTest);
native(1121) final function bool IsCrouch();
native(1183) final function Prone();
native(1184) final function UnProne(optional bool toCrouch, optional bool noTest);
native(1109) final function MirrorAnim(optional bool mirror, optional bool mirrorlegonly);
native(1177) final function bool IsMirrorAnim();
native(1123) final function int CreateBoneChain();
native(1124) final function AddBoneToChain(int in_chain, name in_bonename);
native(1112) final function ActivateBoneChain(int in_chain, bool in_state, optional float in_time);
native(1114) final function SetBoneChainTarget(int in_chain, vector in_worldposdelta, vector in_worldpos, vector in_normal);
native(1122) final function CalculateIKValues(INT in_compflag, FLOAT in_BlendToAlpha, FLOAT in_BlentToTime);
native(1127) final function SetIKWalkZValues(int in_chain, float in_lowzval, float in_collisionzdelta);
native(1128) final function SetIKCompFlag(int in_chain, INT in_IKCOMPFlag);
native(1129) final function int GetIKCompFlag(int in_chain);
native(1373) final function SetIKFullExtensionDelta(int in_chain, float in_delta);
native(2511) final function ValidateFeetIK(bool in_walking);
native(2512) final function BlendIKTo(INT in_bonechainID, FLOAT in_value, FLOAT in_time, optional bool in_forcereset);
native(2513) final function BlendIKAnimDiffTo(INT in_bonechainID, FLOAT in_value, FLOAT in_time, optional bool in_forcereset);
native(1369) final function Actor CastFeetRay(out vector HitLocation, out vector HitNormal, vector ToePos, out material out_Material, out primitive out_Primitive, int in_rayid);
native(1370) final function ResetHumanIKVars(byte in_beginend);
native(1372) final function AddDeltaToHumanik(vector in_vect);
native(1378) final function bool IsFadeHumanikDone();
native(1379) final function FadeHumanik(float in_fadeto, float in_fadetime);
native(1380) final function GetBoneChainBlendVal(int in_chain, out float outVal, out float outTime, out float outTarget);

// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************

defaultproperties
{
    bCanWalk=True
    bIgnorePawnsCollision=True
    ApplyPhysicVolumeDamage=True
    RDActive=True
    DesiredSpeed=1.000000
    MaxDesiredSpeed=1.000000
    AvgPhysicsTime=0.100000
    GroundSpeed=600.000000
    AirSpeed=600.000000
    AccelRate=2048.000000
    JumpZ=420.000000
    AirControl=0.050000
    MaxFallSpeed=1200.000000
    BaseEyeHeight=64.000000
    EyeHeight=54.000000
    CrouchHeight=40.000000
    CrouchRadius=34.000000
    ControllerClass=Class'Engine.AIController'
    Health=100
    GroupID=1
    bSameZoneHearing=True
    HearingThreshold=2800.000000
    mUse2DIK=True
    mLeftFootTimedFadeOut=1.000000
    mRightFootTimedFadeOut=1.000000
    mLastLeftHipToAnkleLength=-1.000000
    mLastRightHipToAnkleLength=-1.000000
    mLastLeftAnkleAnimToIkLength=-1.000000
    mLastRightAnkleAnimToIkLength=-1.000000
    mCrouchToStandFade=1.000000
    LeftArmChainIKID=-1
    RightArmChainIKID=-1
    LeftLegChainIKID=-1
    RightLegChainIKID=-1
    mbFeetIKActive=True
    useang=1
    angvelofactor=4.000000
    angfadeinbase=10.000000
    angfadeoutbase=3.000000
    disvelofactor=-0.020000
    disfadeinbase=10.000000
    disfadeoutbase=3.000000
    bIsPawn=True
    bIgnoreStasis=True
    bDirectional=True
    bCollides=True
    bUseCollision=True
    bCollideSB=True
    bSideFadeEffect=True
    DrawType=DT_Mesh
    LightingSet=LGS_Characters
    Texture=Texture'Engine.S_Pawn'
    nextMaterState=MS_normal
    CollisionRadius=34.000000
    CollisionHeight=78.000000
    ColFlagPlayer=ECF_Block
    ColFlagNPC=ECF_Block
    ColFlagProj=ECF_Block
    ColFlagNPCShot=ECF_Block
    ColFlagNPCVision=ECF_Block
    HeatIntensity=1.000000
}
