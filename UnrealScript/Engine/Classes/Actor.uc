//=============================================================================
// Actor: The base class of all actors.
// Actor is the base class of all gameplay objects.
// A large number of properties, behaviors and interfaces are implemented in Actor, including:
//
// -	Display
// -	Animation
// -	Physics and world interaction
// -	Making sounds
// -	Networking properties
// -	Actor creation and destruction
// -	Triggering and timers
// -	Actor iterator functions
// -	Message broadcasting
//
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class Actor extends Object
	abstract
	native;

// Imported data (during full rebuild).
#exec Texture Import File=Textures\S_Actor.pcx Name=S_Actor Mips=Off MASKED=1 NOCONSOLE


// Bool Flag section
var			  const bool	bStatic;			// Does not move or change over time. Don't let L.D.s change this - screws up net play
var					bool	bAnimFinished;		// Unlooped animation sequence has finished.
var			  const	bool	bDeleteMe;			// About to be deleted.
var					bool	bIsLight;			// Memory/Performance optimization
var		            bool    bIsOceanWaterInfo;
var transient const bool	bTicked;			// Actor has been updated.
var	notextexport	bool	bDynamicLight;		// Temporarily treat this as a dynamic light.
var					bool	bTimerLoop;			// Timer loops (else is one-shot).
var			  const	bool	bAlwaysTick;		// Update even when players-only.
var					bool	bStasis;			// In StandAlone games, turn off if not in a recently rendered zone turned off if  bStasis  and physics = PHYS_None or PHYS_Rotating.
var					bool	bEnableRendering;
var(Advanced)		bool	bNotAffectingZoning;
var					bool	bTrailerSameRotation; // If PHYS_Trailer and true, have same rotation as owner.
var					bool	bTrailerPrePivot;	// If PHYS_Trailer and true, offset from owner by PrePivot.
var					bool	bBSPGeometry;		// Collision and Physics treats this actor as world geometry
var					bool	bDisableSpecularLighting;	// Obsolete
var notextexport const bool bEnabledForStreaming;
var					bool	bRemote;
var					bool	bIsAffectedActor;
var bool							IsMasking;			// Actor is currently producing masking sounds
var bool							PlayMasking;
var bool							bInAmbientRange;	// Are we within the radius?
var bool					bUseVertexLighting;
var bool	 bIsInRain;
var notextexport bool bHasOpaqueRenderPass;
var notextexport bool bHasTransparentRenderPass;
var notextexport bool bHasGlowRenderPass;
var				bool			bAttachViaSkel;
var			  bool		bHurtEntry;				// keep HurtRadius from being reentrant
var			  bool		bTravel;				// Actor is capable of travelling among servers.
var			  bool		bPendingDelete;			// set when actor is about to be deleted (since endstate and other functions called
var	bool	bNoCollidePawn;
var	bool	bNoCollideMover;
var bool		bLightCachingValid;				// Are the previous arrays valid ?
var const	bool	bIsSoftBody;
var const	bool	bIsRope;
var const	bool	bIsPawn;
var	const	bool	bIsPlayerPawn;
var	const	bool	bIsNPCPawn;
var const	bool	bIsMover;
var const	bool	bIsTrapMover;
var const	bool	bIsVolume;
var const	bool	bIsPhysicsVolume;
var const	bool	bIsSpecialVolume;
var const	bool	bIsNavPoint;
var const	bool	bIsNavMesh;
var const	bool	bIsEchelonLight;
var const	bool	bIsGamePlayObject;
var const   bool	bIsProjectile;
var	const	bool	bIsCollisionMesh;
var const	bool	bIsDoor;
var			bool	bIsNPCGrabInteract; // Hack for GrabTru
var const	bool	bIsEInfoPoint;
var	const	bool	bRenderLast;
var			bool	bLuminosityCalculated;		// if in this tick, the visibility has already been calculated
var		bool			bDontAddChangedActor;
var           bool        bInterpolating;    // Performing interpolating.
var			  const bool  bJustTeleported;   // Used by engine physics - not valid for scripts.
var notextexport const bool bSelected;     // Selected in UnrealEd.
var transient bool		  bEdSelectedInLight; // Selected in certain light.
var transient bool        bEdSnap;       // Should snap to grid in UnrealEd.
var transient const bool  bTempEditor;   // Internal UnrealEd.
var transient bool		  bPathTemp;	 // Internal/path building
var	bool				  bScriptInitialized; // set to prevent re-initializing of actors spawned during level startup
var bool		          bRenderAtEndOfFrame;
var bool				  bRenderViewport; // for splitscreen
var transient bool bLightChanged;	// Recalculate this light's lighting now.
var bool bForceDynamicVertexLights;	// Used to force dynamic lighting
var(Advanced) bool		bCollideWhenPlacing;	// This actor collides with the world when placing.
var(Advanced) bool		bMovable;				// Actor can be moved.
												// during deletion process before bDeleteMe is set).
var(Advanced) bool		bEnablePunchThroughDecals;	// use punch through decal system for that object
var(Advanced)		bool	bHidden;			// Is hidden during gameplay.
var(Advanced) const bool	bNoDelete;			// Cannot be deleted during play.
var(Advanced)		bool	bIgnoreStasis;		// Always tick the actor wherever it is.
var(Advanced)		bool	bIsSpecial;	// Property window will be red if true
var(Advanced)		bool	bForceOwnZoneVisibility;	// Actor is forced to be part of own zone only even if the bounding volume intersects other zones
var(Advanced)		bool	bDisableEnvironment;		// Disable environment lighting passes for the actor
var(Advanced)		bool	bDisableSpecular;			// Disable specular lighting passes for the actor
var(Advanced) bool        bHiddenEd;     // Is hidden during editing.
var(Advanced) bool        bHiddenEdGroup;// Is hidden by the group brower.
var(Advanced) bool        bDirectional;  // Actor shows direction arrow during editing.
var(Advanced) bool        bEdShouldSnap; // Snap to grid in editor.
var(AI)		bool	bDynamicAvoidance;	//If false, don't try to avoid dynamically this actor
var(Collision)			bool	bDestroyStickyCam;
var(Collision)			bool	bNoSideToWall;
var(Collision)			bool	bCollides;
var(Collision)			bool	bMoveAsProj;
var(Collision)			bool	bMoveAsPlayerPawn;
var(Collision)			bool	bMoveAsNPCPawn;
var(Collision)	const	bool	bUseCollision;
var(Collision)			bool	bUseSimpleCol;
var(Collision)			bool	bCollideSB;
var(Collision)			bool	bClimbable;
var(Collision)			bool	bNoCamInterpol;
var(Collision)			bool	bDontBlockGrabInteract; // Hack for GrabTru
var(Collision)			bool	bIgnoreEncroach; // for movers
var						bool	bJustInGlow;     // Just render in  glow.
var						bool	bGlowDisplay;     //just display for the glow
var(Display) bool       bInvalidateLightCachingIfMoved;     //for moving flashlights
var(Display) 			bool	bSpecialLit;	// Only affects special-lit surfaces.
var(DL)					bool	bIsStreamable;
var(DL)					bool	bDynSkinOverwrite;
var(EchelonHeat)		bool	bSideFadeEffect;
var(Havok)				bool	bUsePhysic;
var(Movement)			bool	bBounce;           // Bounces when hits ground fast.
var(Sound) SoundData	bool    m_bPlayIfSameZone;  // Play the sounds only if the object is in the same zone
var(Sound)(Masking) SoundData bool  bStaticMasking;
var(Sound) SoundData	bool	UsingOcclusion;
var(Sound) SoundData	bool	LowerVolumeWhenStress;
var(Sound) SoundData	bool	StopSoundsWhenKilled;	 // Should we kill the sounds from an actor when it's destroyed
var(Sound)(Occlusion) SoundData bool	DynamicOccluder;
var(Sound) SoundData	bool	KeepSoundsWhenLoaded;
var(Display)			bool	bIsLookable;	//true if Sam can look at this object
var(Display)			bool	bAffectedByRain;
var(Display)			bool	bFlipNormals;			// Flip surface normals
var(Display)			bool	bUnlit;					// Lights don't affect actor.
var(Display)			bool	bShadowCaster;			// Casts static shadows.
var(Display)			bool	bStaticPerPixelShadows;	// Uses raytraced shadows for per-pixel lights.
var(Display)			bool	bDontAffectEchelonLighting;
var(Display)			bool	bJustVisibleNight;
var(Display)			bool	bJustVisibleHeat;

var(DL) notextexport array<ZoneInfo> ExtraVisibleZones;     // extra zones from which this actor should be streamed

var(Advanced)		float	RainTurnOffDistancePercentageFadeIn;
var(Advanced)		float	RainTurnOffDistance;

enum ETraceType
{
	ETT_None,
	ETT_AsPlayer,
	ETT_AsNPC,
	ETT_AsProj,
	ETT_AsVision,
	ETT_AsEEV,
	ETT_AsNPCandPlayer
};

// Priority Parameters
// Actor's current physics mode.
var(Movement) const enum EPhysics
{
	PHYS_None,
	PHYS_Walking,
	PHYS_Falling,
	PHYS_Flying,
	PHYS_Rotating,
	PHYS_MovingBrush,
	PHYS_Trailer,
	PHYS_RootMotion,
	PHYS_Linear,
	PHYS_Fence,
	PHYS_Havok,
	PHYS_HavokRagdoll,
} Physics;

// Drawing effect.
var(Display) const enum EDrawType
{
	DT_None,
	DT_Sprite,
	DT_Mesh,
	DT_Brush,
	DT_RopeSprite,
	DT_VerticalSprite,
	DT_Terraform,
	DT_SpriteAnimOnce,
	DT_StaticMesh,
	DT_DrawType,
	DT_Particle,
	DT_AntiPortal,
	DT_Rain,
} DrawType;

var const enum ELightingSet
{
	LGS_Other,
	LGS_Characters,
	LGS_Particles,
} LightingSet;	// Should be less than 32 because getLightSetMask return a 32bit shifted value
					// based on lighting class

var(Sound)(Masking) SoundData ESoundMaskingIntensity MaskingIntensity;

enum EDamageType
{
	DM_None,
	DM_Electrostatic,
	DM_Ambient,
	DM_Fire,
	DM_Electrocution,
	DM_Knock,
	DM_Gas,
	DM_Stun,
	DM_Crush,
	DM_Knife,
	DM_GasStickyCam,
};

enum ESplitterType
{
	SPLIT_X,
	SPLIT_Y,
	SPLIT_Z
};

enum EObjectState
{
	EObjectState_default,
	EObjectState_off,
	EObjectState_damaged
};

var	notextexport float			LastRenderTime;	// last time this actor was rendered.
var(Events) NoUcExport name			Tag;			// Actor's tag name.

// Execution and timer variables.
var				float       TimerRate;		// Timer event, 0=no timer.
var		const	float       TimerCounter;	// Counts up until it reaches TimerRate.
var(Advanced)	float		LifeSpan;		// How old the object lives before dying, 0=forever.

var transient MeshInstance MeshInstance;	// Mesh instance.
var AnimInfo AnimInfo;

// Owner.
var         const Actor   Owner;			// Owner actor.
var(Object) name InitialState;
var(Object) name Group;

const SBD_ROT   = 0x0001;
const SBD_TRANS = 0x0002;
const SBD_BOTH  = 0x0003;//(SBD_ROT | SBD_TRANS)
const SBD_LOCK  = 0x0004;
const SBD_TOANIM = 0x0008;

//-----------------------------------------------------------------------------
// Structures.

// Identifies a unique convex volume in the world.
struct PointRegion
{
	var zoneinfo Zone;       // Zone.
	var int      iLeaf;      // Bsp leaf.
	var byte     ZoneNumber; // Zone number.
};

//-----------------------------------------------------------------------------
// Major actor properties.

// Scriptable.
var notextexport const LevelInfo	Level;				// Level this actor is on.
var transient const Level			XLevel;				// Level object.
var(Events) name					Event;				// The event this actor causes.
var Pawn							Instigator;			// Pawn responsible for damage caused by this actor.
var(Sound) SoundData sound          AmbientPlaySound;	// Ambient sound effect.
var(Sound) SoundData sound          AmbientStopSound;	// Ambient sound effect.
var(Sound) SoundData array<ZoneInfo> m_ListOfZoneInfo;  // Play the sounds only if the object is NOT in one of those zone
var(Sound)(Masking) SoundData float			MaskingRadiusMultiplier;
var(Sound)(Masking) SoundData float			MaskingFadeIn;
var(Sound)(Masking) SoundData float			MaskingFadeOut;
var const Actor						Base;				// Actor we're standing on.
var notextexport const PointRegion	Region;				// Region this actor is in.
var transient array<int>			Leaves;				// BSP leaves this actor is in.

// Internal.
var const float						LatentFloat;		// Internal latent function use.
var notextexport const array<Actor> Touching;			// List of touching actors.
var const actor						Deleted;			// Next actor in just-deleted chain.

// Internal tags.
var const native int CollisionTag, LightingTag, ActorTag;

// The actor's position and rotation.
var notextexport const	PhysicsVolume	PhysicsVolume;	// physics volume this actor is currently in
var(Movement) NoUcExport const vector	Location;		// Actor's location; use Move to set.
var(Movement) NoUcExport const rotator Rotation;		// Rotation.
var(Movement) vector		Velocity;		// Velocity.
var			  vector        Acceleration;	// Acceleration.



// Attachment related variables
var(Movement)	name	AttachTag;
var notextexport const array<Actor>  Attached;			// array of actors attached to this actor.
var const vector		RelativeLocation;	// location relative to base/bone (valid if base exists)
var const rotator		RelativeRotation;	// rotation relative to base/bone (valid if base exists)
var const name			AttachmentBone;		// name of bone to which actor is attached (if attached to center of base, =='')
var const int			AttachmentAnimation;// index of the dummyattach animation that we want the thing to be set to.
var const int			AttachmentAnimationChannel;//which channel to attach to animation
var const name			AttachmentDASource;		// source of the dummy attach animation
var const name			AttachmentDATarget;		// target of the dummy attach animation
var const name			AttachmentDATransition;	// the attachment will be snap to the DATransition during the dummy attach animation, normally DASource is use with DATarget OR DATransition with DATarget.  Once the dummyattach anim is done it will snap on DATarget
var const vector		AttachmentRelPos;	// if using a DATransition, this is the relative location that can be different from current RelativeLocation
var const rotator		AttachmentRelRot;	// if using a DATransition, this is the relative location that can be different from current RelativeRotation

// Projectors
var const array<ProjectorRenderInfo> Projectors;// Projected textures on this actor
var(Display) Material		Texture;			// Sprite texture.if DrawType=DT_Sprite

//-----------------------------------------------------------------------------
// Display properties.
var(Display) EObjectState   ObjectState;
var			 byte			AmbientGlow;		// Ambient brightness, or 255=pulsing.
var          EMaterialState prevMaterState;
var          EMaterialState nextMaterState;
var(Display) mesh			Mesh;				// Mesh if DrawType=DT_Mesh.
var(Display) const StaticMesh		StaticMesh;			// StaticMesh if DrawType=DT_StaticMesh
var StaticMeshInstance		StaticMeshInstance; // Contains per-instance static mesh data, like static lighting data.
var const export model		Brush;				// Brush if DrawType=DT_Brush.
var(Display) const float	DrawScale;			// Scaling factor, 1.0=normal size.
var(Display) const vector	DrawScale3D;		// Scaling vector, (1.0,1.0,1.0)=normal size.
var			 vector			PrePivot;			// Offset from box center for drawing.
var(Display) array<Material> Skins;				// Multiple skin support - not replicated.
var(Display) array<Material> SkinsFallback;     //
var(Display) ConvexVolume	AntiPortal;
// Actor's own material state (to work with local weather like sprinklers or rainvolumes)
var notextexport LinInterpol    materStateInterpol;
var int      nInRainCount;
struct native MaterTransit
{
	var EMaterialState  materStateTarget;
	var float           time;
};
var array<MaterTransit> pendingMaterTransits;



// Style for rendering sprites, meshes.
var(Display) enum ERenderStyle
{
	STY_None,
	STY_Normal,
	STY_Masked,
	STY_Translucent,
	STY_Modulated,
	STY_Alpha,
	STY_Particle
} Style;
var(Sound)(Occlusion) SoundData ESoundOccluderType  OccluderType;
var(Surface)	SoundData ESurfaceType	SurfaceType;

// Display.
var(Display)  array<Actor> DontAffectEchelonLighting;
var			  INT		impactID;
//-----------------------------------------------------------------------------
// Sound.

// ***********************************************************************************************
// * BEGIN UBI MODIF mlaforce
// ***********************************************************************************************
var(Sound)		SoundData float			SoundRadiusSaturation;	 // Radius of full volume for a sound, it decrases when farther
var(Sound)		SoundData float			SoundRadiusBackground;
var(Sound)		SoundData float			SoundRadiusInaudible;
var(Sound)		SoundData float			SoundRadiusTransitLinear;
var float	CurrentVolumeLevel;
var int		DynOccId;

// look for DEBUGSTUFF to re-activate
/*
//DEBUG ONLY TO BE REMOVED
var float	LastNoiseRadius;
var float	LastNoiseTime;
var vector	LastNoisePos;
*/

var const native int ReflectionActorTag, ReflectionLightingTag;
// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************

enum EQuickLoadType
{
	EQLoad_None,
	EQLoad_Slot1,
	EQLoad_Slot2,
	EQLoad_Slot3,
	EQLoad_MapStart
};

// Sound slots for actors.
enum ESoundSlot
{
	SLOT_SFX,
	SLOT_Barks,
	SLOT_Voice,
	SLOT_Interface,
	SLOT_Music,
	SLOT_Ambient,
	SLOT_VoiceHQ,
	SLOT_40Amb,
	SLOT_SFXNoOcc,
	SLOT_BarksSync
};

// ***********************************************************************************************
// * UBI MODIF Transient variables deleted
// ***********************************************************************************************

//-----------------------------------------------------------------------------
// Collision.

struct native OrientedBox
{
	var() vector Pos;
	var() rotator Rot;
	var() vector Size;
};

var(Collision)	const	float	CollisionRadius;		// Radius of collision cyllinder.
var(Collision)	const	float	CollisionHeight;		// Half-height cyllinder.
var(Collision)	const	StaticMesh	CollisionPrimitive;

// For editing collision flags
var(Collision) enum EColType
{
	CT_None,
	CT_VisualMesh,
	CT_CollMesh,
	CT_VisualCollPrim,
	CT_BlockAll,
	CT_SeeTruBreakable,
	CT_SeeTruUnBreakable,
	CT_Touchable,
} ColType;

enum EColFlag
{
	ECF_None,
	ECF_Detect,
	ECF_DetectCP,
	ECF_Block,
	ECF_BlockCP,
};

// collision flags
var(CollFlag)	EColFlag	ColFlagPlayer;
var(CollFlag)	EColFlag	ColFlagHavok;
var(CollFlag)	EColFlag	ColFlagNPC;
var(CollFlag)	EColFlag	ColFlagProj;
var(CollFlag)	EColFlag	ColFlagCamera;
var(CollFlag)	EColFlag	ColFlagNPCShot;
var(CollFlag)	EColFlag	ColFlagNPCVision;
var(CollFlag)	EColFlag	ColFlagEEV;

var		AIEventType		ChangeType;

enum ERenderPriority
{
	RP_LOW,
	RP_01,
	RP_02,
	RP_03,
	RP_04,
	RP_05,
	RP_06,
	RP_07,
	RP_MID,
	RP_09,
	RP_10,
	RP_11,
	RP_12,
	RP_13,
	RP_14,
	RP_15,
	RP_HIGH
};

var(Display)  ERenderPriority  RenderPriority;

// LightLeaves is now in ALight
var notextexport array<int>  LightZones;						// BSP zones this light actor affects.
// LightNodes is now in ALight

var(EchelonHeat) float
	HeatOpacity,
	HeatRadius,
	HeatIntensity;

var(Wind) notextexport editinline WindMaker Wind;

////////////////////////////////////////////////////////////
/// Other Echelon specific vars
////////////////////////////////////////////////////////////

enum EValidToActorReturn
{
	EVAR_True,
	EVAR_False,
	EVAR_Pending
};

enum eFurnitureKind
{
	FK_None,
	FK_Chair,
	FK_Bed,
};

enum eScannedActorType
{
	SCAN_PlayerAndChangedPawns,		// player + pawns in ChangedActor list
	SCAN_ChangedActors,				// ChangedActor list
	SCAN_ChangedActorsAndPlayers,	// ChangedActor list + player
	SCAN_ChangedActorsAndPawns,		// ChangedActor list + player + Controller list
};

enum eGOMsgEvent
{
	GOEV_Trigger,
	GOEV_TakeDamage,
	GOEV_Destructed,
	GOEV_Malfunction,
	GOEV_OBSOLETEDistantTrigger,
	GOEV_HackFailed,
	GOEV_HackSuccess,
	GOEV_Detection,
	GOEV_EEVScan,
	GOEV_EEVLaserDesignation,
	GOEV_EEVLaserMic,
	GOEV_EEVInterrupted,
	GOEV_Exit,
	GOEV_Enter,
	GOEV_EEVActionStart,
};

enum eEEVActions
{
	eEEVActions_None,
	eEEVActions_Scan,
	eEEVActions_RemoteAccess,
	eEEVActions_DistanceHack,
	eEEVActions_LaserDesignation,
};

enum eHackLevel
{
	eHACKLevel_1,
	eHACKLevel_2,
	eHACKLevel_3,
	eHACKLevel_4,
	eHACKLevel_5,
	eHACKLevel_6,
	eHACKLevel_7,
	eHACKLevel_8,
	eHACKLevel_9,
};

enum eInstigType
{
	ITYPE_NoRestriction,
	ITYPE_Player,
	ITYPE_NPC,
	ITYPE_Pawn,
};

struct native stPatternEvent
{
	var() eGOMsgEvent	EventType;
	var() name			PatternID;
	var() name			PatternLabel;
	var() eInstigType	InstigatorType;
	var() bool			SendJustOnce;
};

enum eBulletType
{
	BU_Standard,
	BU_Sniper,
	BU_Shotgun,
	BU_Shocker,
};

struct native stAmmoPool
{
	var int			ClipAmmo;
	var int			ClipCapacity;
	var int			TotalAmmo;
	var eBulletType	BulletType;
};

enum ePickLockQuadrant
{
	PL_UpLeft,
	PL_UpRight,
	PL_DownLeft,
	PL_DownRight,
	PL_None,
};

struct native stPickLockInfo
{
	var() ePickLockQuadrant	Combinaison[6];
	var() float				TimePerQuadrant;
	var() int				TiltPerQuadrant;
	var() float				MoveThreshold;
};


enum EVolumeSize
{
	EVS_Normal,
	EVS_Small,
	EVS_Tiny,
};

enum eOpenDoorType
{
	ODT_Normal,
	ODT_Side,
	ODT_Cautious,
	ODT_Kick,
};

// possible general transition types for designers to specify
enum ETransitionType
{
	TRAN_None,
	TRAN_Investigate,
	TRAN_Alert,
	TRAN_Surprised
};

const NUMVOLUMESIZE = 3;
const NUMCAMMODE = 34;

enum ECamMode
{
	ECM_Walking,
	ECM_STWPeek,
	ECM_FirstPerson,
	ECM_FirstPersonCr,
	ECM_Grab,
	ECM_GrabFP,
	ECM_Carry,
	ECM_CarryCr,
	ECM_Throw,
	ECM_ThrowCr,
	ECM_Sniping,
	ECM_EEV,
	ECM_HSphere,
	ECM_FSphere,
	ECM_HOH,
	ECM_HOHFU,
	ECM_HOHFP,
	ECM_Rapel,
	ECM_RapelFP,
	ECM_DoorPeekRight,
	ECM_DoorPeekLeft,
	ECM_SplitJump,
	ECM_SplitJumpFP,
	ECM_Vent,
	ECM_VentEEV,
	ECM_Dead,
	ECM_HOHFUFP,
	ECM_TeamShoulder,
	ECM_HangOver,
	ECM_TomoeNage,
	ECM_Shetland,
	ECM_ShetAndSam,
	ECM_SplitJumpEEV,
	ECM_TeamShoulderSniping,
};

struct native ECamParam
{
	var()	vector	offset[NUMVOLUMESIZE];
	var()	float	Distance[NUMVOLUMESIZE];
	var()	int		minYaw;
	var()	int		maxYaw;
	var()	int		minPitch;
	var()	int		maxPitch;
	var()	float	Damping;
	var()	float	interSpeed;
	var()	float	collInterSpeed;
	var()	float	targetXYSpeed;
	var()	float	targetZSpeed;
	var()	float	twigX;
	var()	float	twigY;
	var()	float	twigZ;
	var()	float	biasCut;
	var()	float	biasSlope;
	var()	float	offsetSpeed;

	// usage
	var()	bool	useAngles;
	var()	bool	alignPawn;
	var()	bool	usePitchCurve;
	var()	bool	useCollTarget;
	var()	bool	useCylColl;
	var()	bool	useColl;
	var()	bool	useVertTwig;
	var()	bool	useHoriTwig;
	var()	bool	useCamFlag;
};

enum eLookAtType
{
	LANORMAL,
	LAHOH,
	LAMULT,
	LAHOHPM
};

enum eAimAtType
{
	AAFULL,
	AAVERT,
	AAHOH
};

enum eClimbingHand
{
	CHNONE,
	CHLEFT,
	CHRIGHT
};

enum eFishEyeType
{
	eFishEyeType_Optic,
	eFishEyeType_Cam,
	eFishEyeType_NV,
	eFishEyeType_None
};

var         Vector  LastPointCalculated;
var notextexport        float   LastValueCalculated;

// Lighting.


// Reaction Animation Groups -- AI Controller specifies one or many animations to play for each of the following:

enum eReactionAnimGroup
{
	REACT_None,
	REACT_CuriousNoise,
	REACT_AlarmingNoise,
	REACT_DistantThreat,
	REACT_ImmediateThreat,
	REACT_CuriousObject,
	REACT_MovingObject,
	REACT_BrokenObject,
	REACT_SeeUnknownPerson,
	REACT_SeeBody,
	REACT_SeeGrenade,
	REACT_SeeWallMine,
	REACT_SeeLightsOut,
	REACT_Blinded,
	REACT_SearchFailed,
	REACT_SeeInterrogation,
	REACT_Surprised,
	REACT_AboutToDie,
	REACT_TempA,
	REACT_TempB,
	REACT_TempC,
	REACT_TempD
};

enum eRateOfFireMode
{
	ROF_Single,
	ROF_Burst,
	ROF_Auto,
};

// Visibility flags
enum VisibilityRating
{
	VIS_Invisible,
	VIS_Barely,
	VIS_Partially,
	VIS_Mostly,
	VIS_Fully
};

enum MapCountry
{
	MC_LatinAmerica,
	MC_USA,
	MC_Korea,
	MC_Japan
};

var float				LuminosityFactor;			// base luminosity (0..255)


var(Sound) SoundData float		AmbientPlayRadius;
var(Sound) SoundData float		AmbientStopRadius;

/////////////////////////////////////////AI////////////////////////////////////////////////////////////
const NPC_RADIUS		= 35.0f;
const ALERTLEVELS		= 4;
const INVALID_TRIANGLE	= -1;

enum ETriggingType
{
	TriggerAfterOpening,
	TriggerAfterClosing,
};

struct native EAIEvent
{
	var AIEventType		EventType;
	var Name			Label;
	var Vector			EventLocation;
	var Vector			EventLocationB;
	var Vector			EventNormal;
	var Vector          EventGenericUsage;
	var Actor			EventTarget;
	var Actor			EventActor;
	var Actor			EventActorB;
	var BroadCastType	EventBroadcastType;
	var	float			ReceivedTime;
	var Controller		Instigator;
	var bool			bFollowSearch;
	var bool			bJogSearch;
	var bool			bValue;
	var bool			bValueB;
	var int				iValue;
	var	int				iValueB;
	var AIEventType     eValue;
	var bool			bLocationFound;
	var bool			bShouldNotMakeReaction;
	var float			fValue;

	//behaviors
	var Name			StateName;
	var bool			bOrganic;
	var int				Zone;
	var int				BehaviorID;
	var int				OwnerID;
	var bool			bFinished;
	var bool			bFinishedBecauseCleanUp;

	//Follower & Leader
	var Actor			Follower;
	var AIEventType		EventTypeB;
	var bool			bChangedActor;

	//stress info
	var bool			bNotifyStepChanged;
	var int				StressStep;
	var float			TimeSinceLastOrganicEvent;

};

//AI Dynamic Events
struct native sAffectedActor
{
	var Actor	TheActor;
	var vector	InitialLocation;
	var rotator	InitialRotation;
	var vector	LocationAfter;
	var rotator	RotationAfter;
};

struct native sDynamicEvent
{
	var Name					ID;
	var NavMeshActor			AffectedNavMeshActor;
	var array<sAffectedActor>	AffectedActors;
	var array<Name>				GEtoEnable;
	var array<Name>				GEtoDisable;
	var array<int>				TrianglesToEnable;
	var array<int>				TrianglesToDisable;
	var array<int>				TrianglesToSetJump;
	var array<int>				TrianglesToSetCrouch;
	var array<int>				TrianglesToRemoveInfo;
	var array<int>				BorderInfo;
	var bool					NPCSpecialCover;
	var bool					UsePhysic;
	var bool					bDone;
	var float					LinearDelta;

};

struct native sDefaultBehavior
{
	var GoalType		GType;		//Goal (Patrol OR Guard)
	var Actor			PointId;	//Guard Point (Rotation of actor is used)
	var Name			NameId;		//Patrol Name
	var Name			Anim;		//Animation Name
	var Actor			Focus;		//Turn Head to look this Actor->location
	var NavMeshActor	Nav;		//Assign the Pawn to an other NavMesh
	var Name			SubNavMesh;	//SubNavMesh to be used
	var bool			bTeleport;	//Teleport to Guard Point
	var	MoveFlags		WaitFlag;	//quessé t'en pense?
};

struct native sSpecialSearchInfo
{
	var()	EInfoPoint	aEInfoPoint;	//The location the NPC as to go and the focus he as to have before playing the SpecialSearchAnimation
	var()	Name		Animation;		//The animation the NPC is going to play when he reaches the SpecialSearchLocation
};

var		Actor			nextChangedActor;				// next pointer in ChangedActorsList
var		array<Actor>	AknowledgedChangedActors;
///////////////////////////////////////////////////////////////////////////////////////////////////////

var(Interaction) class<EInteractObject> InteractionClass;
var EInteractObject Interaction;

// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************


//-----------------------------------------------------------------------------
// Physics.
var(Movement) editinline export RotationComponent RotationComponent;

// Physics properties.
var(Movement) float				Mass;				// Mass of this actor.
var notextexport const vector   ColLocation;		// Actor's old location one move ago. Only for debugging
var notextexport const rotator	ColRotation;		// Actor's old rotation one move ago. Only for debugging

const MAXSTEPHEIGHT = 35.0; // Maximum step height walkable by pawns

// UNREAL_HAVOK
var(Havok) export editinline EHkObject HavokData; // Havok Dynamics info


//-----------------------------------------------------------------------------
// Forces.

enum EForceType
{
	FT_None,
	FT_DragAlong,
};

// Options.

var(Display) bool bForceLightList;

//-----------------------------------------------------------------------------
// Enums.

// Travelling from server to server.
enum ETravelType
{
	TRAVEL_Absolute,	// Absolute URL.
	TRAVEL_Partial,		// Partial (carry name, reset server).
	TRAVEL_Relative,	// Relative URL.
};

const BITOP_NONE = 0;
const BITOP_NOTEQUAL = 1;
const BITOP_OREQUAL = 2;
const BITOP_AND = 3;
const BITOP_OR = 4;
const BITOP_CLEAR = 5;

const NOISEMOTION_NONE    			= 0x00000;
const NOISEMOTION_BREATH  			= 0x00001;
const NOISEMOTION_STOPWALKSLOW		= 0x00002;
const NOISEMOTION_INTERRUPTSTOPWALK	= 0x00004;
const NOISEMOTION_SCARED			= 0x00008;
const NOISEMOTION_COOP_HANGOVER		= 0x00010;
const NOISEMOTION_CAMERA_SHAKE		= 0x00020;
const NOISEMOTION_BREATH_NOARMS		= 0x00040;
const NOISEMOTION_HEADNOISE			= 0x00080;
const NOISEMOTION_EXTENDRIGHTARM	= 0x00100;
const NOISEMOTION_MAINGUNUP			= 0x00200;
const NOISEMOTION_GUNUP				= 0x00400;
const NOISEMOTION_GRABCOLONEL		= 0x00800;
const NOISEMOTION_OPENDOORMIRROR	= 0x01000;
const NOISEMOTION_EEV				= 0x02000;
const NOISEMOTION_EEV_VENT			= 0x04000;
const NOISEMOTION_SPLIT_TARGETING	= 0x08000;
const NOISEMOTION_GUNUP_GRAB		= 0x10000;
const NOISEMOTION_MAKE_NPC_TALK		= 0x20000;

var		int			iNoiseMotion;	//is he able to breath ?

//Animation channel
const BASEMOVEMENTCHANNEL			= 0;
const EXTRABASEMOVEMENTCHANNEL		= 1;
const FADEBASEMOVEMENTCHANNEL		= 2;
const FADEEXTRABASEMOVEMENTCHANNEL	= 3;
const BLENDMOVEMENTCHANNEL			= 4;
const FADEBLENDMOVEMENTCHANNEL		= 5;
const REFPOSECHANNEL				= 6;
const ACTIONCHANNEL					= 7;
const FLASHLIGHTCHANNEL				= 8;
const RELAXCHANNEL					= 9;
const TRANSITIONCHANNEL				= 10;
const FACIALPERMCHANNEL				= 11;
const FADEFACIALPERMCHANNEL			= 12;
const FACIALMOMENTCHANNEL			= 13;
const FADEFACIALMOMENTCHANNEL		= 14;
const MOVEMENT_OVERLAY_CHANNEL		= 15;
const FADE_ADDITIVE_FLASHLIGHT		= 16;
const ADDITIVE_LOOK_AT_CHANNEL		= 17;
const OBJECT_OVERRIDE_CHANNEL		= 18;


//-----------------------------------------------------------------------------
// natives.

// Execute a console command in the context of the current level and game engine.
native function string ConsoleCommand(string Command);
native(1180) final function ScreenLog(coerce string S);
native(1190) final function ApplyDamageImpulse(EDamageType DamageType, int PillTag, vector Impulse, vector Center, optional bool HighImpact);
native(1193) final function RemoveDamageImpulse();

//=============================================================================
// Actor error handling.

// Handle an error and kill this one actor.
native(233) final function Error(coerce string S);

//=============================================================================
// General functions.

// Latent functions.
native(256) final latent function Sleep(float Seconds);
native(1371) final latent function FinishSequence();

//function to help debugging
native(2228) final function BreakPoint(int BreakNumber);

// Collision.
native(262) final function SetCollision(bool NewUseCollision);
native(283) final function bool SetCollisionSize(float NewRadius, float NewHeight);
native final function SetDrawScale(float NewScale);
native final function SetDrawScale3D(vector NewScale3D);
native final function SetDrawType(EDrawType NewDrawType);

// Movement.
native(266) final function bool Move(vector Delta);
native(267) final function bool SetLocation(vector NewLocation, optional bool NoCheck);
native(299) final function bool SetRotation(rotator NewRotation);

// SetRelativeRotation() sets the rotation relative to the actor's base
native final function bool SetRelativeRotation(rotator NewRotation);
native final function bool SetRelativeLocation(vector NewLocation);

native(3969) final function bool MoveSmooth(vector Delta);
native(3971) final function AutonomousPhysics(float DeltaSeconds);

// Relations.
native(298) final function SetBase(actor NewBase, optional vector NewFloor);
native(1144) final function FindBase();
native(272) final function SetOwner(actor NewOwner);

//=============================================================================
// Animation.

// Animation functions.
native(259) final function PlayAnim(name Sequence, optional float Rate, optional float TweenTime, optional int Channel, optional bool bBackward, optional bool bContinueAtFrame);
native(260) final function LoopAnim(name Sequence, optional float Rate, optional float TweenTime, optional int Channel, optional bool bBackward, optional bool bContinueAtFrame);
native(294) final function TweenAnim(name Sequence, float Time, optional int Channel);
native(282) final function bool IsAnimating(optional int Channel);
native(261) final latent function FinishAnim(optional int Channel);
native(263) final function bool HasAnim(name Sequence);
native final function StopAnimating();
native final function bool IsTweening(int Channel);
native(1260) final function bool IsAnimBackward(optional int Channel);

native(1110) final function PauseAnim(INT Channel, bool bState);
native(1550) final function SetAnimFrame(INT Channel, float in_frame);
native(1168) final function ForceFrame(INT Channel, float forceFrame);
native(1218) final function ForceBackward(INT Channel, bool bBackward);
native(1160) final function SetAnimRate(int Channel, float AnimRate);
native(1540) final function bool IsSequenceInCurrentAnim(name AnimSequence);

// Animation notifications.
event AnimEnd(int Channel);
native final function EnableChannelNotify(int Channel, int Switch);
native final function int GetNotifyChannel();
native(2514) final function int BitOp(int inflag, int inwidth, int inop);

// Skeletal animation.
native final function SetMesh(mesh NewMesh, optional bool bKeepAnim);
native final function LinkSkelAnim(MeshAnimation Anim);
native final function AnimBlendParams(int Stage, optional float BlendAlpha, optional float InTime, optional float OutTime, optional name BoneName);
native final function AnimBlendToAlpha(int Stage, float TargetAlpha, float TimeInterval);

native final function coords  GetBoneCoords(name BoneName, optional bool ForceRefresh);
native final function		  SetIKFade(float FadeIn, float FadeOut);
native final function rotator GetBoneRotation(name BoneName, optional int Space);

native(3972) final function ClearDummyAttach(actor Attachment);
native final function bool  AttachToBone(actor Attachment, name BoneName, optional int in_dummyattachindex, optional int in_channel, optional name in_DASource /*source of dummy attach, if any*/, optional name in_DATarget /*target of dummy attach, if any*/, optional name in_DATransition /*target of dummy attach, if any*/, optional Vector in_DATransitionRelPos, optional Rotator in_DATransitionRelRot);
native(1199) final function bool BackupAttachBone();
native final function bool  DetachFromBone(actor Attachment);

native final function LockRootTrack(int Lock);
native final function SetBoneScale(int Slot, optional float BoneScale, optional name BoneName);

native final function SetBoneDirection(name BoneName, rotator BoneTurn, optional vector BoneTrans, optional float Alpha, optional int Flag);
// ***********************************************************************************************
// * BEGIN UBI MODIF
// * dchabot (9 oct. 2001)
// * Purpose :
// ***********************************************************************************************
native final function SetBoneLocation(name BoneName, optional vector BoneTrans, optional float FadeIn, optional float FadeOut, optional float Alpha);
native final function SetBoneRotation(name BoneName, optional rotator BoneTurn, optional int Space, optional float FadeIn, optional float FadeOut, optional float Alpha);
native(1705) final function LockBone(name BoneName,  optional int Space, optional float FadeIn, optional float FadeOut, optional float Alpha);
// ***********************************************************************************************
// * END UBI MODIF
// * dchabot (9 oct. 2001)
// ***********************************************************************************************
native final function GetAnimParams(int Channel, out name OutSeqName, out float OutAnimFrame, out float OutAnimRate, out float NumFrame);
native(1555) final function float GetAnimCurFrame(int Channel);
native final function bool AnimIsInGroup(int Channel, name GroupName);


//=========================================================================
// Physics.

// Physics control.
native(301) final latent function FinishInterpolation();
native(3970) final function SetPhysics(EPhysics newPhysics, optional bool SimulateWalking);

//=========================================================================
// Engine notification functions.

//
// Major notifications.
//
// ***********************************************************************************************
// * BEGIN UBI MODIF
// ***********************************************************************************************
event Destroyed()
{
	// Must destroy the interaction
	ResetInteraction();

	// Must remove from ChangedActorsList here
	RemoveChangedActor();
}

native(1419) final function string GetCurrentMapName(optional bool bStripUnr);

// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************
event GainedChild(Actor Other);
event LostChild(Actor Other);
event Tick(float DeltaTime);


//
// Triggers.
//
// ***********************************************************************************************
// * BEGIN UBI MODIF
// ***********************************************************************************************
event Trigger(Actor Other, Pawn EventInstigator, optional Name EventID);
event UnTrigger(Actor Other, Pawn EventInstigator);
event HitFakeBackDrop();
// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************
event BeginEvent();
event EndEvent();

//
// Physics & world interaction.
//
event Timer();
event HitWall(vector HitNormal, actor HitWall);
event Falling();
event Landed(vector HitNormal);
event ZoneChange(ZoneInfo NewZone);
event PhysicsVolumeChange(PhysicsVolume NewVolume);
event Touch(Actor Other);
event UnTouch(Actor Other);
event Bump(Actor Other, optional int Pill);
event BaseChange();
event Attach(Actor Other);
event Detach(Actor Other);
event bool EncroachingOn(actor Other);
event EncroachedBy(actor Other);
event EndedRotation();			// called when rotation completes

event FellOutOfWorld()
{
	SetPhysics(PHYS_None);
	Destroy();
}

//
// Damage and kills.
//

event TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector HitNormal, vector Momentum, EDamageType DamageType, optional int PillTag);

//
// Trace a line and see what it collides with first.
// Takes this actor's collision properties into account.
// Returns first hit actor, Level if hit level, or None if hit nothing.
//
native(277) final function Actor Trace
(
	out vector      HitLocation,
	out vector      HitNormal,
	vector          TraceEnd,
	optional vector TraceStart,
	optional vector Extent,
	optional out material Material,
	optional ETraceType TraceType,
	optional bool   bNoPawn,
	optional int	in_RayID	//for specific pawns rays, set to 0 for all others
);

// returns true if did not hit world geometry
native(548) final function bool FastTrace(vector TraceEnd, vector TraceStart, ETraceType TraceType, optional bool bNoPawn);
native(1229) final function rotator FindSlopeRotation(vector FloorNormal, rotator NewRotation);

//
// Spawn an actor. Returns an actor of the specified class, not
// of class Actor (this is hardcoded in the compiler). Returns None
// if the actor could not be spawned (either the actor wouldn't fit in
// the specified location, or the actor list is full).
// Defaults to spawning at the spawner's location.
//
native(278) final function actor Spawn
(
	class<actor>      SpawnClass,
	optional actor	  SpawnOwner,
	optional name     SpawnTag,
	optional vector   SpawnLocation,
	optional rotator  SpawnRotation
);

//
// Destroy this actor. Returns true if destroyed, false if indestructable.
// Destruction is latent. It occurs at the end of the tick.
//
native(279) final function bool Destroy();

//=============================================================================
// Timing.

// Causes Timer() events every NewTimerRate seconds.
native(280) final function SetTimer(float NewTimerRate, bool bLoop);

//=============================================================================
// Sound functions.

// ***********************************************************************************************
// * BEGIN UBI MODIF mlaforce
// ***********************************************************************************************

/* Play a sound effect.
*/
native(264) final function bool PlaySound
(
	sound				Sound,
	optional ESoundSlot Slot,
	optional float Fade,
	optional ESoundFadeType FadeType,
	optional float dbValue,
	optional bool Mask,
	optional bool UseLipSynch
);

// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************

/* Get a sound duration.
*/
// ***********************************************************************************************
// * BEGIN UBI MODIF dchabot (15 janv. 2002)
// ***********************************************************************************************
native(1600) final function float GetSoundDuration(sound Sound);
native(1604) final function float GetSoundPosition(sound Sound);
native(1605) final function SetVolumeLineValue(int Slot, float value);
native(1606) final function float GetVolumeLineValue(int Slot);
native(1601) final function bool IsPlaying(sound Sound);
native(1603) final function bool IsPlayingAnyActor(sound Sound);
native(1607) final function bool StopAllVoicesActor(optional bool KillBarks);
native(1614) final function StopAllSoundsActor(bool bExceptAmbient, optional float Fade, optional ESoundFadeType FadeType);
native(1608) final function StopAllSounds();
native(1688) final function StopAllSoundsType(ESoundSlot Slot);
native(1609) final function AddSoundRequest(sound Sound, ESoundSlot Slot, float Fade, optional float dBValue, optional bool bMask);
native(1611) final function VerifyOcclusion();
native(1610) final function SetReverbEffect(EReverbType Effect);
native(1602) final function StopSound(sound Sound, optional float Fade, optional ESoundFadeType FadeType);
native(1130) final function vector ToWorld(vector pos);
native(1131) final function vector ToWorldDir(vector pos);
native(1132) final function vector ToLocal(vector pos);
native(1133) final function vector ToLocalDir(vector pos);
native(2120) final function SetDASkinGlowIntensity(byte  _a, byte _r, byte _g, byte _b);
native(1616) final function float DistancePointToLine(vector Point, vector Start, vector End);
native(1618) final function PauseSound(optional bool bAllSounds);
native(1619) final function ResumeSound(optional bool bAllSounds);
native(1622) final function SetLaserMicSession(bool bSession);
native(1624) final function FlushRequests();
native(1625) final function StartFadeOut(float Time);
native(1626) final function bool IsGameOver();
native(1627) final function ChangeSoundVolume(float NewVol, optional float Fade, optional ESoundFadeType FadeType);
native(1629) final function Add_dBInfo_ToSound(float dBValue, sound Sound, bool bMasking);
native(1632) final function float GetdBValueFromIntensity(ESoundMaskingIntensity MI);
native(1690) final function NotifyAudioEndConversation();
native(1691) final function bool IsAConversationPlaying();
native(1698) final function AddMaskingFadeOut();
native(1657) final function bool IsOnline();
native(1658) final function bool IsOffline();
native(1668) final function CheckForConversationInterruption(bool bStress);
native(1975) final function CheckForConversationContinuation();
// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************

//=============================================================================
// AI functions.

/* PlayerCanSeeMe returns true if any player (server) or the local player (standalone
or client) has a line of sight to actor's location.
*/
native(532) final function bool PlayerCanSeeMe();

native(3082) final function BYTE IsRainingOnLocation(Vector _Location);
native(3083) final function BYTE IsRainingOnActor(actor a);


//=============================================================================
// Regular engine functions.

// Level state.
event BeginPlay();

//=============================================================================
// Iterator functions.

// Iterator functions for dealing with sets of actors.

/* AllActors() - avoid using AllActors() too often as it iterates through the whole actor list and is therefore slow
*/
native(304) final iterator function AllActors(class<actor> BaseClass, out actor Actor, optional name MatchTag);

/* DynamicActors() only iterates through the non-static actors on the list (still relatively slow, bu
 much better than AllActors).  This should be used in most cases and replaces AllActors in most of
 Epic's game code.
*/
native(313) final iterator function DynamicActors(class<actor> BaseClass, out actor Actor, optional name MatchTag);

/* ChildActors() returns all actors owned by this actor.  Slow like AllActors()
*/
native(305) final iterator function ChildActors(class<actor> BaseClass, out actor Actor);

/* BasedActors() returns all actors based on the current actor (slow, like AllActors)
*/
native(306) final iterator function BasedActors(class<actor> BaseClass, out actor Actor);

/* TouchingActors() returns all actors touching the current actor (fast)
*/
native(307) final iterator function TouchingActors(class<actor> BaseClass, out actor Actor);

/* RadiusActors() returns all actors within a give radius.  Slow like AllActors().  Use CollidingActors() or VisibleCollidingActors() instead if desired actor types are visible
(not bHidden) and in the collision hash (bUseCollision is true)
*/
native(310) final iterator function RadiusActors(class<actor> BaseClass, out actor Actor, float Radius, optional vector Loc);

/* VisibleActors() returns all visible actors within a radius.  Slow like AllActors().  Use VisibleCollidingActors() instead if desired actor types are
in the collision hash (bUseCollision is true)
*/
native(311) final iterator function VisibleActors(class<actor> BaseClass, out actor Actor, optional float Radius, optional vector Loc);

/* VisibleCollidingActors() returns visible (not bHidden) colliding (bUseCollision==true) actors within a certain radius.
Much faster than AllActors() since it uses the collision hash
*/
native(312) final iterator function VisibleCollidingActors(class<actor> BaseClass, out actor Actor, float Radius, optional vector Loc, optional bool bIgnoreHidden, optional bool bUseProjTrace);

/* CollidingActors() returns colliding (bUseCollision==true) actors within a certain radius.
Much faster than AllActors() for reasonably small radii since it uses the collision hash
*/
native(321) final iterator function CollidingActors(class<actor> BaseClass, out actor Actor, float Radius, optional vector Loc);

//=============================================================================
// Color functions
native(549) static final operator(20) color -     (color A, color B);
native(550) static final operator(16) color *     (float A, color B);
native(551) static final operator(20) color +     (color A, color B);
native(552) static final operator(16) color *     (color A, float B);

//=============================================================================
// Scripted Actor functions.

/* RenderOverlays()
called by player's hud to request drawing of actor specific overlays onto canvas
*/
function RenderOverlays(Canvas Canvas);
//
// Called immediately before gameplay begins.
//
event PreBeginPlay();

// Called immediately after gameplay begins.
//
event PostBeginPlay()
{
	if (InteractionClass != None)
		Interaction = Spawn(InteractionClass, self);

	IsMasking = bStaticMasking;
}

// Called after PostBeginPlay.
//
event SetInitialState()
{
	bScriptInitialized = true;
	if (InitialState != '')
		GotoState(InitialState);
	else
		GotoState('Auto');
}

// Called when spawned in the editor
event SetDefaults();

/* HurtRadius()
 Hurt locally authoritative actors within the radius.
*/
final function HurtRadius(float DamageAmount, float DamageRadius, EDamageType DamageType, float Momentum, vector HitLocation)
{
	local actor Victims;
	local float damageScale, dist;
	local vector dir;

	if (bHurtEntry)
		return;

	bHurtEntry = true;
	foreach VisibleCollidingActors(class 'Actor', Victims, DamageRadius, HitLocation)
	{
		if (Victims != self)
		{
			dir = Victims.Location - HitLocation;
			dist = FMax(1, VSize(dir));
			dir = dir / dist;
			damageScale = 1 - FMax(0, (dist - Victims.CollisionRadius) / DamageRadius);
			Victims.TakeDamage
			(
				damageScale * DamageAmount,
				Instigator,
				Victims.Location - 0.5 * (Victims.CollisionHeight + Victims.CollisionRadius) * dir,
				dir,
				(damageScale * Momentum * dir),
				DamageType
			);
		}
	}
	bHurtEntry = false;
}

// Called by PlayerController when this actor becomes its ViewTarget.
//
//function BecomeViewTarget();

// Returns the string representation of the name of an object without the package
// prefixes.
//
function String GetItemName(string FullName)
{
	local int pos;

	pos = InStr(FullName, ".");
	While (pos != -1)
	{
		FullName = Right(FullName, Len(FullName) - pos - 1);
		pos = InStr(FullName, ".");
	}

	return FullName;
}

// Returns the human readable string representation of an object.
//
// CHANGED function name from GetHumanName()
function String GetHumanReadableName()
{
	return GetItemName(string(class));
}

final function ReplaceText(out string Text, string Replace, string With)
{
	local int i;
	local string Input;

	Input = Text;
	Text = "";
	i = InStr(Input, Replace);
	while (i != -1)
	{
		Text = Text $ Left(Input, i) $ With;
		Input = Mid(Input, i + Len(Replace));
		i = InStr(Input, Replace);
	}
	Text = Text $ Input;
}

// Get localized message string associated with this actor
static function string GetLocalString(optional int Switch)
{
	return "";
}

/* DisplayDebug()
list important actor variable on canvas.  HUD will call DisplayDebug() on the current ViewTarget when
the ShowDebug exec is used
*/
function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	local string T;
	local float XL;
	local int i;
	local Actor A;
	local name anim;
	local float frame, rate, numframe;

	Canvas.Style = ERenderStyle.STY_Normal;
	Canvas.StrLen("TEST", XL, YL);
	YPos = YPos + YL;
	Canvas.SetPos(4, YPos);
	Canvas.SetDrawColor(255, 0, 0);
	T = GetItemName(string(self));
	if (bDeleteMe)
		T = T $ " DELETED (bDeleteMe == true)";

	Canvas.DrawText(T, false);
	YPos += YL;
	Canvas.SetPos(4, YPos);
	Canvas.SetDrawColor(255, 255, 255);

	T = "Physics" @ GetEnum(enum'EPhysics', Physics);
	T = T $ " in physicsvolume " $ GetItemName(string(PhysicsVolume)) $ " on base " $ GetItemName(string(Base));
	if (bBounce)
		T = T $ " - will bounce";
	Canvas.DrawText(T, false);
	YPos += YL;
	Canvas.SetPos(4, YPos);

	Canvas.DrawText("Location: " $ Location, false);
	YPos += YL;
	Canvas.SetPos(4, YPos);
	Canvas.DrawText("Rotation: " $ Rotation, false);
	YPos += YL;
	Canvas.SetPos(4, YPos);
	Canvas.DrawText("Velocity: " $ Velocity $ " Speed " $ VSize(Velocity), false);
	YPos += YL;
	Canvas.SetPos(4, YPos);
	Canvas.DrawText("Acceleration: " $ Acceleration, false);
	YPos += YL;
	Canvas.SetPos(4, YPos);

	Canvas.DrawColor.B = 0;
	Canvas.DrawText("Collision Radius " $ CollisionRadius $ " Height " $ CollisionHeight);
	YPos += YL;
	Canvas.SetPos(4, YPos);

	Canvas.DrawText("Collides with Actors " $ bUseCollision $ ", world " $ bCollides);
	YPos += YL;
	Canvas.SetPos(4, YPos);
	YPos += YL;
	Canvas.SetPos(4, YPos);

	T = "Touching ";
	ForEach TouchingActors(class'Actor', A)
		T = T $ GetItemName(string(A)) $ " ";
	if (T == "Touching ")
		T = "Touching nothing";
	Canvas.DrawText(T, false);
	YPos += YL;
	Canvas.SetPos(4, YPos);

	Canvas.DrawColor.R = 0;
	T = "Rendered: ";
	Switch (Style)
	{
		case STY_None: T = T; break;
		case STY_Normal: T = T $ "Normal"; break;
		case STY_Masked: T = T $ "Masked"; break;
		case STY_Translucent: T = T $ "Translucent"; break;
		case STY_Modulated: T = T $ "Modulated"; break;
		case STY_Alpha: T = T $ "Alpha"; break;
	}

	Switch (DrawType)
	{
		case DT_None: T = T $ " None"; break;
		case DT_Sprite: T = T $ " Sprite "; break;
		case DT_Mesh: T = T $ " Mesh "; break;
		case DT_Brush: T = T $ " Brush "; break;
		case DT_RopeSprite: T = T $ " RopeSprite "; break;
		case DT_VerticalSprite: T = T $ " VerticalSprite "; break;
		case DT_Terraform: T = T $ " Terraform "; break;
		case DT_SpriteAnimOnce: T = T $ " SpriteAnimOnce "; break;
		case DT_StaticMesh: T = T $ " StaticMesh "; break;
	}

	if (DrawType == DT_Mesh)
	{
		T = T $ Mesh;
		if (Skins.length > 0)
		{
			T = T $ " skins: ";
			for (i = 0; i < Skins.length; i++)
			{
				if (skins[i] == None)
					break;
				else
					T = T $ skins[i] $ ", ";
			}
		}

		Canvas.DrawText(T, false);
		YPos += YL;
		Canvas.SetPos(4, YPos);

		// mesh animation
		GetAnimParams(0, Anim, frame, rate, numframe);
		T = "AnimSequence " $ Anim $ " Frame " $ frame $ " Rate " $ rate $ " NumFrames " $ numframe;
	}
	else if ((DrawType == DT_Sprite) || (DrawType == DT_SpriteAnimOnce))
		T = T $ Texture;
	else if (DrawType == DT_Brush)
		T = T $ Brush;

	Canvas.DrawText(T, false);
	YPos += YL;
	Canvas.SetPos(4, YPos);

	Canvas.DrawColor.B = 255;
	Canvas.DrawText("Tag: " $ Tag $ " Event: " $ Event $ " STATE: " $ GetStateName(), false);
	YPos += YL;
	Canvas.SetPos(4, YPos);

	Canvas.DrawText("Instigator " $ GetItemName(string(Instigator)) $ " Owner " $ GetItemName(string(Owner)));
	YPos += YL;
	Canvas.SetPos(4, YPos);

	Canvas.DrawText("Timer: " $ TimerCounter $ " LifeSpan " $ LifeSpan);
	YPos += YL;
	Canvas.SetPos(4, YPos);

	Canvas.DrawText("AmbientSound " $ AmbientPlaySound);
	YPos += YL;
	Canvas.SetPos(4, YPos);
}

// NearSpot() returns true is spot is within collision cylinder
// FIXME - make intrinsic

final function bool NearSpot(vector Spot)
{
	local vector Dir;

	Dir = Location - Spot;

	if (abs(Dir.Z) > CollisionHeight)
		return false;

	Dir.Z = 0;
	return (VSize(Dir) <= CollisionRadius);
}

final function bool TouchingActor(Actor A)
{
	local vector Dir;

	Dir = Location - A.Location;

	if (abs(Dir.Z) > CollisionHeight + A.CollisionHeight)
		return false;

	Dir.Z = 0;
	return (VSize(Dir) <= CollisionRadius + A.CollisionRadius);
}


// returns true if shortest rotation direction is in the positive (clockwise) direction
// from A to B
function bool PlusDir(int A, int B)
{
	A = A & 65535;
	B = B & 65535;

	if (Abs(A - B) > 32768)
		return (A - B < 0);
	return (A - B > 0);
}

/* StartInterpolation()
when this function is called, the actor will start moving along an interpolation path
beginning at Dest
*/
function StartInterpolation()
{
	GotoState('');
	SetCollision(true);
	bCollides = false;
	bInterpolating = true;
	SetPhysics(PHYS_None);
}

/*
Trigger an event
*/
event TriggerEvent(Name EventName, Actor Other, Pawn EventInstigator, optional Name EventID)
{
	local Actor A;

	if ((EventName == '') || (EventName == 'None'))
		return;

	//General stuff for all actors
	if (EventID == 'Hide')
	{
		A = GetMatchingActor(EventName);
		if (A == none)
			return;
		A.bHidden = true;
		A.SetCollision(false);
	}
	else if (EventID == 'UnHide')
	{
		A = GetMatchingActor(EventName);
		if (A == none)
			return;
		A.bHidden = false;
		A.SetCollision(true);
	}
	else if (EventID == 'UnCol')
	{
		A = GetMatchingActor(EventName);
		if (A == none)
			return;
		A.SetCollision(false);
	}
	else if (EventID == 'Col')
	{
		A = GetMatchingActor(EventName);
		if (A == none)
			return;
		A.SetCollision(true);
	}
	else
	{
		ForEach DynamicActors(class 'Actor', A, EventName)
			A.Trigger(Other, EventInstigator, EventID);
	}
}

/*
Untrigger an event
*/
function UntriggerEvent(Name EventName, Actor Other, Pawn EventInstigator)
{
	local Actor A;

	if ((EventName == '') || (EventName == 'None'))
		return;

	ForEach DynamicActors(class 'Actor', A, EventName)
		A.Untrigger(Other, EventInstigator);
}

function bool IsInVolume(Volume aVolume)
{
	local Volume V;

	ForEach TouchingActors(class'Volume', V)
		if (V == aVolume)
			return true;
	return false;
}

function bool IsInPain()
{
	local PhysicsVolume V;

	ForEach TouchingActors(class'PhysicsVolume', V)
		if (V.bPainCausing && (V.DamagePerSec > 0))
			return true;
	return false;
}

// ***********************************************************************************************
// * BEGIN UBI MODIF
// * Purpose : Echelon specifics Events and Functions
// ***********************************************************************************************

native(1501) final function int InterpolateRotatorValue(float Rate, int Source, int Target);
native(1125) final function rotator InterpolateRotator(float Alpha, rotator Source, rotator Target);

native(1231) final function SetStaticMesh(StaticMesh NewStaticMesh);
native(1232) final function SetCollisionPrim(StaticMesh NewCollPrim);
native(1233) final function vector GetVectorFrom(Rotator RotationDir, int ConeAngle);
native(1234) final function vector GetBoneLocation(name in_BoneName);

//------------------------------------------------------------------------
// Description
//		Temp while we do something else
//------------------------------------------------------------------------
event VisibilityRating VisibilityTableLookup(float BaseVisibility)
{
	if (BaseVisibility >= Level.Game.VisFullyThreshold)		return VIS_Fully;
	else if (BaseVisibility > Level.Game.VisMostlyThreshold)		return VIS_Mostly;
	else if (BaseVisibility > Level.Game.VisPartiallyThreshold)		return VIS_Partially;
	else if (BaseVisibility > Level.Game.VisBarelyThreshold)		return VIS_Barely;
	else															return VIS_Invisible;
}


//------------------------------------------------------------------------
// Description
//		Called from skeletal attachement moving
//------------------------------------------------------------------------
event AttachedMoved();

//---------------------------------------[David Kalina - 18 Dec 2000]-----
//
// Description
//		TODO:  Move to Native??
//      Performs a linear interpolation (Lerp) on each float member of
//      the source vector, given a target vector and an alpha value.
//
// Input
//          _InterpolationResult : Return - interpolated vector
//          _InterpolationSource : Source Vector
//          _InterpolationTarget : Target Vector
//          _Alpha :               Interpolation Alpha (rate of inter.)
//
//------------------------------------------------------------------------
function Interpolate(out vector _vInterpolationResult, vector _vInterpolationSource, vector _vInterpolationTarget, float _rAlpha)
{
	_vInterpolationResult.X = Lerp(_rAlpha, _vInterpolationSource.X, _vInterpolationTarget.X);
	_vInterpolationResult.Y = Lerp(_rAlpha, _vInterpolationSource.Y, _vInterpolationTarget.Y);
	_vInterpolationResult.Z = Lerp(_rAlpha, _vInterpolationSource.Z, _vInterpolationTarget.Z);
}

function Actor GetMatchingActor(Name matchTag)
{
	local Actor A;

	if (matchTag != '')
		foreach AllActors(class'Actor', A)
			if (A.Tag == matchTag)
				return A;

	return none;
}

// Get any actor BB
native(1405) final function int GetBoundingBox(out vector Min, out vector Max, optional bool bGetCollPrim);

// Force end to sleep
native(1406) final function StopSleep();

// Adding native function for getting animation time (seconds) = frame rate * total frames
native(1507) final function float GetAnimTime(name Sequence);

native(3456) final function float GetAnimNumFrame(name Sequence);

//	Blending synchronization
native(1513) final function SynchAnim(name Sequence, int Channel, bool bLoop, optional float TweenTime, optional float BlendAlpha, optional name BoneName, optional int TargetChannel, optional bool bBackward, optional bool bContinueAtFrame, optional bool bForceMatchFrame, optional bool bBlendFollowsTween);

// Quick bsp trace like old Epic FastTrace
native(1240) final function bool FastTraceBsp(vector TraceEnd, optional vector TraceStart);

// Trace with pill tag retreival
native(1107) final function Actor TraceBone
(
	out int			PillTag,
	out vector		HitLocation,
	out vector		HitNormal,
	vector			TraceEnd,
	optional vector TraceStart,
	optional out material Material,
	optional bool   bRealFire
);

native(1105) final function bool FastPointCheck
(
	optional vector CenterPoint,
	optional vector Extent,
	optional ETraceType TraceType,
	optional bool bNoPawn
);

function ResetInteraction()
{
	//Reset owner interaction reference
	if (Interaction != None)
		Interaction.Destroy();
	Interaction = None;
}

// add to / remove from ChangedActorsList in LevelInfo
native(1514) final function AddChangedActor();
native(1515) final function RemoveChangedActor();
native(1516) final function FadeAnim(INT Channel, INT TargetChannel, FLOAT BlendAlpha, FLOAT FadeOutTime, BOOL ReplaceIfSame);

//----------------------------------- ---[Frederic Blais - 21 Jul 2003]---
//
// Description
//		Replaced old MakeNoise with Echelon-specific version
//
//------------------------------------------------------------------------
native(512) final function MakeNoise(float Radius, AIEventType nType, Vector NoiseLoc, optional Actor NoiseMaker, optional Vector Direction, optional Actor NoiseSource);

//------------------------------------------------------------------------
// Description
//		Log wrapper that includes Name and StateName.
//		Only visible if LPATTERN is on.
//------------------------------------------------------------------------
function plog(coerce string S)
{
	log(Name $ " -- STATE:  " $ GetStateName() $ " -- " $ S, , LPATTERN);
}

function float GetSoundRad(float dBValue)
{
	if (dbValue <= 40.0f)
		return dbValue * 5.0f;
	else if (dbValue <= 80.0f)
		return dbValue * 10.0f;
	else
		return dbValue * 20.0f;
}
// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************

defaultproperties
{
    bJustTeleported=True
    bMovable=True
    bForceOwnZoneVisibility=True
    bGlowDisplay=True
    bIsStreamable=True
    UsingOcclusion=True
    bIsLookable=True
    bShadowCaster=True
    RainTurnOffDistancePercentageFadeIn=0.800000
    RainTurnOffDistance=1000.000000
    DrawType=DT_Sprite
    MaskingRadiusMultiplier=1.000000
    MaskingFadeIn=0.250000
    MaskingFadeOut=0.250000
    AttachmentAnimation=-1
    Texture=Texture'Engine.S_Actor'
    nextMaterState=MS_undefined
    DrawScale=1.000000
    DrawScale3D=(X=1.000000,Y=1.000000,Z=1.000000)
    Style=STY_Normal
    SoundRadiusSaturation=-1.000000
    SoundRadiusBackground=-1.000000
    SoundRadiusInaudible=-1.000000
    SoundRadiusTransitLinear=-1.000000
    CollisionRadius=22.000000
    CollisionHeight=22.000000
    RenderPriority=RP_MID
    HeatOpacity=1.000000
    Mass=100.000000
}
