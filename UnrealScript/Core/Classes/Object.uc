//=============================================================================
// Object: The base class all objects.
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class Object
	native
	noexport;

//=============================================================================
// UObject variables.

// Internal variables.
var native private const int ObjectInternal[6];
var native const object Outer;
var native const int ObjectFlags;
var(Object) NoUcExport native const editconst name Name;
var(Object) native const editconst class Class;

//#define USE_DNAME
// must be in sync with UnBuild.h USE_DNAME
 //var native private const int DName;
//#endif

//=============================================================================
// Unreal base structures.

// Object flags.
const RF_Transactional	= 0x00000001; // Supports editor undo/redo.
const RF_Public         = 0x00000004; // Can be referenced by external package files.
const RF_Transient      = 0x00004000; // Can't be saved or loaded.
const RF_NotForClient	= 0x00100000; // Don't load for game client.
const RF_NotForServer	= 0x00200000; // Don't load for game server.
const RF_NotForEdit		= 0x00400000; // Don't load for editor.

// ***********************************************************************************************
// * BEGIN UBI MODIF
// * dchabot (4 juin 2001)
// * Purpose : Log with flags
// ***********************************************************************************************
const LNONE				= 0x00000000;
const LAUDIO			= 0x00000001;
const LGRAPHIC			= 0x00000002;
const LRENDER			= 0x00000004;
const LD3D				= 0x00000008;
const LXBOX				= 0x00000010;
const LPAWN				= 0x00000020;
const LAICONTROLLER		= 0x00000040;
const LPLAYERCONTROLLER	= 0x00000080;
const LPHYSIC			= 0x00000100;
const LINVENTORY		= 0x00000200;
const LHUD				= 0x00000400;
const LPATTERN			= 0x00000800;
const LINGREDIENT		= 0x00001000;
const LALAIN			= 0x00002000;
const LDAVID			= 0x00004000;
const LFRED				= 0x00008000;
const LFRANC			= 0x00010000;
const LDAVE				= 0x00020000;
const LANTOINE			= 0x00040000;
const LYANNICK			= 0x00080000;
const LLEVEL1			= 0x00100000;
const LLEVEL2			= 0x00200000;
const LLEVEL3			= 0x00400000;
const LLEVEL4			= 0x00800000;
const LLEVEL5			= 0x01000000;
const LCOOP 			= 0x02000000;
const LUNUSED2			= 0x04000000;
const LUNUSED3			= 0x08000000;
const LUNUSED4			= 0x10000000;
const LUNUSED5			= 0x20000000;
const LUNUSED6			= 0x40000000;
const LUNUSED7			= 0x80000000;
const LALL				= 0xFFFFFFFF;
// ***********************************************************************************************
// * END UBI MODIF
// * dchabot (4 juin 2001)
// ***********************************************************************************************

// A globally unique identifier.
struct Guid
{
	var int A, B, C, D;
};

// A point or direction vector in 3d space.
struct Vector
{
	var() config float X, Y, Z;
};

struct Vector2
{
	var() config float X, Y;
};

struct Matrix24
{
	var() config float m00, m01, m02, m03, m10, m11, m12, m13;
};

struct Matrix22
{
	var() config float m00, m01, m10, m11;
};

// A plane definition in 3d space.
struct Plane extends Vector
{
	var() config float W;
};

// An orthogonal rotation in 3d space.
struct Rotator
{
	var() config int Pitch, Yaw, Roll;
};

// An arbitrary coordinate system in 3d space.
struct Coords
{
	var() config vector Origin, XAxis, YAxis, ZAxis;
};

// Used to generate random values between Min and Max
struct Range
{
	var() config float Min;
	var() config float Max;
};

// Vector of Ranges
struct RangeVector
{
	var() config range X;
	var() config range Y;
	var() config range Z;
};

// A scale and sheering.
struct Scale
{
	var() config vector Scale;
	var() config float SheerRate;
	var() config enum ESheerAxis
	{
		SHEER_None,
		SHEER_XY,
		SHEER_XZ,
		SHEER_YX,
		SHEER_YZ,
		SHEER_ZX,
		SHEER_ZY,
	} SheerAxis;
};

//For declaration in UC -FBlais
struct BSpline
{
	var	int		        n;
	var int		        t;
	var array<int>      u;
	var float	        increment;
	var array<vector>   control;
};

// linear interpolation
struct LinInterpol
{
	var float   m_startValue;
	var float   m_target;
	var float   m_time;
	var float   m_elapsed;
};

// ***********************************************************************************************
// * BEGIN UBI MODIF
// ***********************************************************************************************
enum EInputAction
{
	IST_None,    // Not performing special input processing.
	IST_Press,   // Handling a keypress or button press.
	IST_Hold,    // Handling holding a key or button.
	IST_Release, // Handling a key or button release.
	IST_Axis,    // Handling analog axis movement.
};

//AI stuff
enum GoalType
{
	GOAL_None,
	GOAL_Wait,
	GOAL_Patrol,
	GOAL_Follow,
	GOAL_Anim,
	GOAL_MoveTo,
	GOAL_Shoot,
	GOAL_MoveAndShoot,
	GOAL_ThrowGrenade,
	GOAL_UseMachinery,
	GOAL_PlaceWallMine,
};

enum MoveFlags
{
	MOVE_NotSpecified,
	MOVE_StandWalk,
	MOVE_StandWalkSlow,
	MOVE_StandWalkSearch,
	MOVE_StandWalkSearchStressed,
	MOVE_SearchApproach,
	MOVE_SearchApproachStressed,
	MOVE_StandJog,
	MOVE_CombatFastJog,
	MOVE_CrouchWalk,
	MOVE_CrouchJog,
	MOVE_StandWalkStressed,
	MOVE_CombatSlowJog,
	MOVE_CombatFinalApproach,
	MOVE_FollowerSearchStressed,
};

enum eAwareness
{
	EA_Normal,
	EA_Aware,
	EA_Alert
};

enum ESurfaceType
{
	SURFACE_Generic,
	SURFACE_Carpet,
	SURFACE_RoofCanevas,
	SURFACE_SnowPowder,
	SURFACE_Grass,
	SURFACE_ConcreteHard,
	SURFACE_ConcreteDirt,
	SURFACE_WoodHard,
	SURFACE_WoodBoomy,
	SURFACE_RoofTile,
	SURFACE_Scaffolding,
	SURFACE_WaterPuddle,
	SURFACE_Snow,
	SURFACE_MetalHard,
	SURFACE_MetalReverb,
	SURFACE_MetalSheet,
	SURFACE_MediumWater,
	SURFACE_BreakingGlass,
	SURFACE_Gravel,
	SURFACE_Sand,
	SURFACE_FenceMetal,
	SURFACE_FenceVine,
	SURFACE_Mud,
	SURFACE_PlasticSheet,
	SURFACE_BubbleWrap,
	SURFACE_Human,
	SURFACE_None,
	SURFACE_Plastic,
	SURFACE_SandBag,
	SURFACE_Plant
};

enum EReverbType
{
	REV_NoReverb,
	REV_PaddedCell,
	REV_RoomFlat,
	REV_RoomStone,
	REV_LivingRoomFlat,
	REV_LivingRoomStone,
	REV_BathroomSmall,
	REV_BathroomMedium,
	REV_CorridorFlat,
	REV_CorridorStone,
	REV_CorridorSewer,
	REV_CorridorCave,
	REV_HallFlat,
	REV_HallStone,
	REV_ConcertHallFlat,
	REV_ConcertHallStone,
	REV_CaveMedium,
	REV_CaveBig,
	REV_Parking,
	REV_Sewer,
	REV_HangarSmall,
	REV_HangarBig,
	REV_Plain,
	REV_Street,
	REV_Mountain,
	REV_Forest,
	REV_Quarry,
	REV_City,
	REV_Arena
};

enum ESoundOccluderType
{
	OT_DISABLED,
	OT_BRICK_WALL,
	OT_CURTAIN,
	OT_DOUBLE_WINDOW,
	OT_SINGLE_WINDOW,
	OT_STONE_WALL,
	OT_THICK_DOOR,
	OT_THIN_DOOR,
	OT_WOOD_WALL
};

enum ESoundAction
{
	SA_Sneak,
	SA_Walk,
	SA_RunCrouched,
	SA_Run,
	SA_Sprint,
	SA_QuietLand,
	SA_LandHard,
	SA_Jump,
	SA_JumpRun,
	SA_BodyFall
};

enum ESoundMaskingIntensity
{
	SM_NoMasking,
	SM_SmallMasking,
	SM_MediumMasking,
	SM_LargeMasking,
	SM_HeavyMasking
};

enum ESoundFadeType
{
	FADE_LINEAR,				// Linear fade (in intensity)
	FADE_LOG,					// Logarithmic fade (in intensity)
	FADE_POW_9,					// 1.5 is the coef used to generate the table: 64 -> -9dB
	FADE_POW_12,				// 2 is the coef used to generate the table: 64 -> -12dB
	FADE_POW_18,				// 3 is the coef used to generate the table: 64 -> -18dB
	FADE_POW_3,					// 0.5 is the coef used to generate the table: 64 -> -3dB
	FADE_POW_4,					// 0.665 is the coef used to generate the table: 64 -> -4dB
	FADE_POW_5,					// 0.831 is the coef used to generate the table: 64 -> -5dB
	FADE_SCURVE_1_5,			// 29 is the coef to generate the table use for the SCurve1: 32 -> -1.5dB  / 64-> -6db
	FADE_SCURVE_0_75,			// 24 is the coef to generate the table use for the SCurve2: 32 -> -0.75dB / 64-> -6db
	FADE_INV_SCURVE_5,			// 3 is the coef to generate the table use for the Inv-SCurve1: 32 -> -5dB / 64-> -6db
	FADE_INV_SCURVE_5_75,		// 5 is the coef to generate the table use for the Inv-SCurve2: 32 -> -5.75dB / 64-> -6db
};

enum EBulletSurfaceType
{
	BST_None,
	BST_Plaster,
	BST_Wood,
	BST_Brick,
	BST_Concrete,
};


enum AIEventType
{
	AI_NONE,
	AI_AUDIO,
	AI_VISUAL,
	AI_SEE_ENEMY_INVISIBLE,

	//ChangedActors
	AI_VALID,
	AI_INVALID,

	AI_BARKS,
		AI_BARK_SEARCH_STATUS_GENERIC_UNREACHABLE,
		AI_BARK_SEARCH_STATUS_ENEMY_END,
		AI_BARK_SECSEARCH_STATUS_ENEMY_END,
		AI_BARK_SEARCH_PRIMARY_END,
		AI_BARK_SEARCH_GIVE_DIRECTION,
		AI_BARK_SEARCH_GIVE_QUIETORDER,
		AI_BARK_SEARCH_GIVE_STATUS_ENEMY,
		AI_BARK_SEARCH_GIVE_STATUS_GENERIC,

		AI_BARK_FORM_DUO_FAR,
		AI_BARK_FORM_DUO_NEAR,

		AI_BARK_ATT_START,
			AI_BARK_ATT_SOLO_ALERT,
			AI_BARK_ATT_SOLO_CRY,
			AI_BARK_ATT_SOLO_FIRING,
			AI_BARK_ATT_SOLO_INSULT,
			AI_BARK_ATT_SOLO_HOSTAGE,

			AI_BARK_ATT_TEAM_SNIPER,
			AI_BARK_ATT_TEAM_SMOKECOVER,
			AI_BARK_ATT_TEAM_COVERFIRE,
			AI_BARK_ATT_TEAM_DEFEND,
			AI_BARK_ATT_TEAM_FLANKLEFT,
			AI_BARK_ATT_TEAM_FLANKMOVE,
			AI_BARK_ATT_TEAM_FLANKRIGHT,
			AI_BARK_ATT_TEAM_HIT,
			AI_BARK_ATT_TEAM_HITHEAVY,
			AI_BARK_ATT_TEAM_KILL,
			AI_BARK_ATT_TEAM_MANDOWN,
			AI_BARK_ATT_TEAM_NEEDHELP,
			AI_BARK_ATT_TEAM_RETREAT,
			AI_BARK_ATT_TEAM_SAMMOVING,
			AI_BARK_ATT_TEAM_SAMNOTVISIBLE,
			AI_BARK_ATT_TEAM_SAMRELOAD,
			AI_BARK_ATT_TEAM_SAMSURROUNDED,
			AI_BARK_ATT_TEAM_STOPCOVERFIRE,
			AI_BARK_ATT_TEAM_TAKECOVER,
		AI_BARK_ATT_END,

		AI_BARK_BEFORE_SHOOT_ENEMY,

		AI_BARK_LIGHT_SWITCHED_ON,
		AI_BARK_LIGHT_SWITCHED_OFF,

		AI_BARK_POKE_DEAD_RECENT,
		AI_BARK_POKE_DEAD_UNCONSCIOUS,

		AI_BARK_DOOR_BASH_WARNING,

		AI_BARK_CIV_BEGFORLIFE,
		AI_BARK_CIV_CRYFORHELP,
		AI_BARK_CIV_HITHEALTHHIGH,
		AI_BARK_CIV_HITHEALTHLOW,
		AI_BARK_CIV_NEEDHELP,
		AI_BARK_CIV_ASKHELP,

	AI_EXTERN_EVENTS,

		AI_LOW_IMPORTANCE,
			AI_HEAR_QUIET_FOOTSTEP,
			AI_SEE_ENEMY_SHADOW,
			AI_HEAR_LITTLE_VOICE,
			AI_CHANGED_MALFUNCTIONING,
			AI_HEAR_DISFUNCTION,
			AI_CHANGED_DOOR_OPENED,
			AI_HEAR_ALARM,

		AI_MEDIUM_IMPORTANCE,
			AI_CHANGED_DEVICE_ON,
			AI_CHANGED_DEVICE_OFF,
			AI_CHANGED_ROPE,
			AI_CHANGED_STICKY_CAMERA,
			AI_JAMMED_CAMERA,
			AI_SEE_ENEMY_MIRROR,
			AI_CASUAL_EVENT,
			AI_SEE_ENEMY_BARELY,
			AI_CHANGED_DOOR_BROKEN,
			AI_CHANGED_DOOR_OPENING,
			AI_CHANGED_BROKEN_GLASS,
			AI_DOOR_BLOCKED,
			AI_HEAR_DOOR,
			AI_HEAR_OBJECT,
			AI_CHANGED_OBJECT,
			AI_CHANGED_LIGHT_OUT,
			AI_CHANGED_LIGHT_SWITCHED,
			AI_CHANGED_DEVICE_HACKED,
			AI_CHANGED_MATERIAL_CUT,
			AI_CHANGED_TURRET,
			AI_CANDLE_OUT,
			AI_INTERRUPTED_CONV,
			AI_HEAR_WHISTLE,
			AI_HEAR_CAMERA_WHISTLE,
			AI_HEAR_HEAVY_FOOTSTEP,
			AI_SEE_ENEMY_PARTIALLY,
			AI_HEAR_VOICE,
			AI_CHANGED_BROKEN_OBJECT,
			AI_CHANGED_BROKEN_CAMERA,
			AI_CHANGED_FLYING_OBJECT,
			AI_SPRINKLER_ON,
			AI_SPRINKLER_WET,
			AI_HEAR_FIRE_ALARM,
			AI_HEAR_SMALL_SHATTER,
			AI_HEAR_GUN_RELOAD,
			AI_HEAR_GAZ,
			AI_SEE_ENEMY_MOSTLY,
			AI_CHANGED_ENEMY_DEAD,

		AI_HIGH_IMPORTANCE,
			AI_HIT_BY_OBJECT,
			AI_SEE_SMOKE,
			AI_CHANGED_MALFUNCTIONING_TURRET,
			AI_SUDDEN_PITCH_BLACK,
			AI_HEAR_SHOUT,
			AI_CHANGED_WALLMINE,
			AI_UAV_FOUND_BODY,
			AI_HEAR_SCREAM,
			AI_CHANGED_DEAD,
			AI_CHANGED_UNCONSCIOUS,
			AI_HEAR_EXPLOSION,
			AI_HEAR_BIG_SHATTER,
			AI_HEAR_FRIENDLY_GUNFIRE,
			AI_HEAR_GUNFIRE,
			AI_HEAR_WHISPER,
			AI_HEAR_GRENADE,
			AI_SHOT_JUST_MISSED,
			AI_HEAR_RICOCHET,
			AI_SEE_ENEMY_ALERT,
			AI_SEE_ENEMY_SURPRISED,
			AI_CHANGED_GRENADE,
			AI_STRESSLEVEL_CHANGED,
			AI_TAKE_DAMAGE,
			AI_NPC_GRABBED,


	AI_INTERN_EVENTS,

		AI_REMOVE_FROM_LIST,
		AI_GRABBED,
		AI_CHANGED_FOG,
		AI_BACKUP_SEARCH,
		AI_NEED_RELOAD,
		AI_REVIVED,
		AI_RELEASED,
		AI_LOST_ENEMY,
		AI_SHOT_BLOCKED,
		AI_GET_DOWN,
		AI_REQUEST_FINALA,
		AI_JOIN_FINAL,
		AI_STOP_FINAL,
		AI_STOP_ATTACK,
		AI_ALARM_REQUEST,
		AI_ENEMY_DEAD,
		AI_COOP_DEAD,
		AI_OUT_OF_SIGHT,
		AI_ENEMY_CHANGED,
		AI_SEE_OTHER_ENEMY,
		AI_HEAR_OTHER_ENEMY,
		AI_TAKE_DAMAGE_OTHER_ENEMY,
		AI_SWITCH_ALARM,
		AI_FOUND_DEAD_BODY,
		AI_HELP_REQUEST,
		AI_INCOMING_PAWN,
		AI_HIT_ENEMY,
		AI_SEE_SEARCHING_FRIEND,
		AI_RECOVER_FROM_STUNNED,
		AI_REQUEST_SWITCH_BRAIN,
		AI_REACHED_ALARMCALL,

	AI_INTERN_EVENTS_CASUAL,
		AI_RAIN_WET,
		AI_MEET_NPC,
		AI_ACKNOWLEDGE,
		AI_GO_STATE_DOOR,
		AI_GO_OUT_STATE_DOOR,
		AI_GO_STATE_LADDER,
		AI_GO_OUT_STATE_LADDER,
		AI_LEADER_DOOR_START,
		AI_LEADER_DOOR_END,
		AI_DESTINATION_OCCUPIED,
		AI_FOLLOWER_READY,
		AI_LEADER_CHANGED_EVENT,
		AI_FOLLOWER_REACT,
		AI_STOP_FOLLOW,
		AI_GO_STATE_FOLLOWER_FROMSCRIPTEDPATTERN,
		AI_PANEL_TOUCHED,
		AI_GOAL_COMPLETE,
		AI_GOAL_FAILURE,
		AI_NAVMESH_CHANGED,
		AI_PATH_BLOCKED,
		AI_HAND_SIGNAL_OVER,
		AI_STEP_BACK,
		AI_WAIT_FOLLOWER,
		AI_GET_OUT_LADDER_RADIUS,

	AI_INTERN_EVENTS_THATBREAKSCRIPTEDPATTERNS,

		AI_ALARM,
		AI_BACKUP_ATTACK,
		AI_GO_STATE_FOLLOWER,
		AI_GO_STATE_PROVIDE_HELP,
		AI_DEAD,
		AI_UNCONSCIOUS,
};

//AI Broadcast
enum BroadCastType
{
	BC_SELF_DIRECTED,
	BC_INFO_BARK_AWARE,
	BC_INFO_BARK_ALERT,
	BC_BACKUP_BARK_INVESTIGATE,
	BC_BACKUP_BARK_ATTACK,
	BC_INFO_RADIO_AWARE,
	BC_INFO_RADIO_ALERT,
	BC_BACKUP_RADIO_INVESTIGATE,
	BC_BACKUP_RADIO_ATTACK,
	BC_INFO_BARK_COVER
};

// For echelon noise propagation system
enum NoiseType
{
	NOISE_None,
	NOISE_LightFootstep,
	NOISE_HeavyFootstep,
	NOISE_DoorOpening,
	NOISE_Object_Falling,
	NOISE_Object_Breaking,
	NOISE_GrenadeWarning,
	NOISE_Alarm,
	NOISE_WallMineTick,
	NOISE_InfoBarkAware,
	NOISE_InfoBarkAlert,
	NOISE_DogBarking,
	NOISE_BackupBarkInvestigate,
	NOISE_TurretGunfire,
	NOISE_Scream,
	NOISE_DyingGasp,
	NOISE_TakeCover,
	NOISE_BackUpBarkAttack,
	NOISE_Explosion,
	NOISE_Gunfire,
	NOISE_Ricochet
};

//Barks
enum EBarkChoice
{
	BaC_NONE,
	BaC_SINGLE_BARK,
	BaC_BARK_STEPS,
	BaC_COUNT
};

enum EBarkRestriction
{
	BR_NONE,
	BR_TEAMONLY,
	BR_SOLOONLY
};


// ***********************************************************************************************
// * BEGIN UBI MODIF adesjardins (7 août 2003)
// ***********************************************************************************************
// Mission Objective Status
enum ePSObjectiveStatus
{
	PSOS_NotCompleted,
	PSOS_Completed,
	PSOS_Canceled,
};

// Mission Objective type
enum ePSObjectiveType
{
	PSOT_Primary,
	PSOT_Secondary,
	PSOT_Opportunity,
	PSOT_Fallback,
	PSOT_Bonus,
};

enum eMMStatAction
{
	STAT_EnemyKnocked,
	STAT_EnemyInjured,
	STAT_EnemyKilled,
	STAT_CivilianKnocked,
	STAT_CivilianInjured,
	STAT_CivilianKilled,
	STAT_EnemyKnockedDeadFound,
	STAT_PlayerIdentified,
	STAT_AlarmTriggered,
};

// Coop objective rule
enum ePSObjectiveRule
{
	PSOT_Objective_Everyone,		// added to all player, one complete for all
	PSOT_Objective_Singular,		// added to that player only, one complete not for all
	PSOT_Objective_Everyone_Timed,	// added to all player, timed == must be completed within a specific time interval
	PSOT_Objective_Singular_Timed	// added to that player, timed == must be completed within a specific time interval
};

// NPC State (Pattern Editor Check)
enum eNPCState
{
	NPCState_Dead,
	NPCState_Alive,
	NPCState_Unconscious,
	NPCState_Grabbed,
	NPCState_InAttack,
	NPCState_InSearch,
	NPCState_InChair,
	NPCState_InBed,
	NPCState_Stressed,
	NPCState_Moving,
	NPCState_Default,
};

//Pattern Editor Variable Modification Type
enum PEDVarModType
{
	PEDVMT_SetTo,
	PEDVMT_IncreaseBy,
	PEDVMT_DecreaseBy,
};

//Pattern Editor Check Variable Operator Type
enum PEDOperatorType
{
	PEDOT_Equal,
	PEDOT_NotEqual,
	PEDOT_GreaterThen,
	PEDOT_GreaterThenOrEqual,
	PEDOT_LessThen,
	PEDOT_LessThenOrEqual,
};
// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************

// enums of weather material state
enum EWeatherMaterial
{
	WS_Dry,
	WS_SlightRain,
	WS_HeavyRain,
	WS_Wet,
	WS_Pause
};

enum EMaterialState
{
	MS_normal,
	MS_wet,
	MS_rain,
	MS_undefined
};

enum EGameStatType
{
	GST_time,
	GST_numDead,
	GST_numAlarm,
	GST_numSaveGame,
	GST_numLoadGame,
	GST_timeTouchLStick,
	GST_timeTouchRStick,
	GST_timeMoving,
	GST_timeStandStill,
	GST_timeNightVision,
	GST_timeThermalVision,
	GST_timeEEV,
	GST_distanceTraveled,
	GST_damageTaken,
	GST_damageDone,
	GST_numHitLightFN7,
	GST_numHitLightF2000,
	GST_numHitLightSniper,
	GST_numHitLightShotGun,
	GST_numHitLightEbeam,
	GST_numQuickInv,
	GST_numFullInv,
	GST_numOpsatInv,
	GST_numJump,
	GST_numCrouch,
	GST_numCarry,
	GST_numSwitchHandness,
	GST_numRoll,
	GST_numOnGroundAiming,
	GST_numGrab,
	GST_numReload,
	GST_numSideToWall,
	GST_numSideToWallMissed,
	GST_numSRAttackKill,
	GST_numSRAttackKnock,
	GST_numSRAttackMiss,
	GST_numThrow,
	GST_numThrowGO,
	GST_numSniping,
	GST_numSwitchAttachment,
	GST_numHackSucceed,
	GST_numHackFailed,
	GST_numDistHackSucceed,
	GST_numDistHackFailed,
	GST_numDropAttack,
	GST_numRappelTargeting,
	GST_numRappelSniping,
	GST_numSplit,
	GST_numSplitTargeting,
	GST_numSplitSniping,
	GST_numSplitJumpMissed,
	GST_numHOHFeetUp,
	GST_numHOHTargeting,
	GST_numGrabTargeting,
	GST_numGrabTru,
	GST_numLedgeAttack,
	GST_numProMove,
	GST_numSwitchHeadSet,
	GST_numNightVision,
	GST_numThermalVision,
	GST_numEEV,
	GST_numOpticCable,
	GST_numPickLock,
	GST_numLaserMic, // not hooked
	GST_numFireFN7,
	GST_numHitNPCFN7,
	GST_numHitGOFN7,
	GST_numFireF2000,
	GST_numHitNPCF2000,
	GST_numHitGOF2000,
	GST_numFireSniper,
	GST_TimeHoldBreath,
	GST_numHitNPCSniper,
	GST_numHitGOSniper,
	GST_numFireShotGun,
	GST_numHitNPCShotGun,
	GST_numHitGOShotGun,
	GST_numFireEbeam,
	GST_numHitGOEbeam,
	GST_numFireStickyShocker,
	GST_numHitNPCStickyShocker,
	GST_numFireRingAirFoil,
	GST_numHitNPCRingAirFoil,
	GST_numFireStickyCamera,
	GST_numFireGazGrenade,
	GST_numThrowFlashGrenade,
	GST_numThrowFragGrenade,
	GST_numPickUp,
	GST_numMedKit,
	GST_numDoorOpen,
	GST_numDoorClose,
	GST_numDoorBash,
	GST_numDoorStealth,
	GST_numOpenWindow,
	GST_numVent,
	GST_numRappel,
	GST_numCutSB,
	GST_numSBRopeClimb,
	GST_numLadder,
	GST_numPipe,
	GST_numZipLine,
	GST_numPoutre,
	GST_numLedge,
	GST_numHoisting,
	GST_numFence,
	GST_numNarrowGap,
	GST_numKeyPadInteract,
	GST_numComputer,
	GST_numInteraction,
	GST_numHOH,
	GST_numMayFall,
	GST_numCoopEndMission,
	GST_numCoopButton,
	GST_numCoopLandOn,
	GST_numCoopRevive,
	GST_numCoopShare,
	GST_numCoopInitScale,
	GST_numCoopCompletScale,
	GST_numCoopInitFlip,
	GST_numCoopCompletFlip,
	GST_numCoopInitHoist,
	GST_numCoopCompletHoist,
	GST_numCoopInitTomoe,
	GST_numCoopCompletTomoe,
	GST_numCoopHitWallTomoe,
	GST_numCoopInitHangOver,
	GST_numCoopCompletHangOver,
	GST_numCoopInitDualRappel,
	GST_numCoopCompletDualRappel,
	GST_numCoopInitTeamShoulder,
	GST_numCoopCompletTeamShoulder
};

struct HavokPointer
{
	var int ptr; // a pointer to a hkSerializable
};

// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************


// A color.
struct Color
{
	var() config byte B, G, R, A;
};

// A bounding box.
struct Box
{
	var vector Min, Max;
	var byte IsValid;
};

// A bounding box sphere together.
struct BoundingVolume extends Box
{
	var plane Sphere;
};

// a 4x4 matrix
struct Matrix
{
	var() Plane XPlane;
	var() Plane YPlane;
	var() Plane ZPlane;
	var() Plane WPlane;
};

//=============================================================================
// Constants.

const MaxInt = 0x7fffffff;
const Pi     = 3.1415926535897932;

//=============================================================================
// Basic native operators and functions.

// Bool operators.
native(129) static final preoperator  bool  !  (bool A);
native(242) static final operator(24) bool  == (bool A, bool B);
native(243) static final operator(26) bool  != (bool A, bool B);
native(130) static final operator(30) bool  && (bool A, skip bool B);
native(131) static final operator(30) bool  ^^ (bool A, bool B);
native(132) static final operator(32) bool  || (bool A, skip bool B);

// Byte operators.
native(133) static final operator(34) byte *= (out byte A, byte B);
native(134) static final operator(34) byte /= (out byte A, byte B);
native(135) static final operator(34) byte += (out byte A, byte B);
native(136) static final operator(34) byte -= (out byte A, byte B);
native(137) static final preoperator  byte ++ (out byte A);
native(138) static final preoperator  byte -- (out byte A);
native(139) static final postoperator byte ++ (out byte A);
native(140) static final postoperator byte -- (out byte A);

// Integer operators.
native(141) static final preoperator  int  ~  (int A);
native(143) static final preoperator  int  -  (int A);
native(144) static final operator(16) int  *  (int A, int B);
native(145) static final operator(16) int  /  (int A, int B);
native(146) static final operator(20) int  +  (int A, int B);
native(147) static final operator(20) int  -  (int A, int B);
native(148) static final operator(22) int  << (int A, int B);
native(149) static final operator(22) int  >> (int A, int B);
native(196) static final operator(22) int  >>>(int A, int B);
native(150) static final operator(24) bool <  (int A, int B);
native(151) static final operator(24) bool >  (int A, int B);
native(152) static final operator(24) bool <= (int A, int B);
native(153) static final operator(24) bool >= (int A, int B);
native(154) static final operator(24) bool == (int A, int B);
native(155) static final operator(26) bool != (int A, int B);
native(156) static final operator(28) int  &  (int A, int B);
native(157) static final operator(28) int  ^  (int A, int B);
native(158) static final operator(28) int  |  (int A, int B);
native(159) static final operator(34) int  *= (out int A, float B);
native(160) static final operator(34) int  /= (out int A, float B);
native(161) static final operator(34) int  += (out int A, int B);
native(162) static final operator(34) int  -= (out int A, int B);
native(163) static final preoperator  int  ++ (out int A);
native(164) static final preoperator  int  -- (out int A);
native(165) static final postoperator int  ++ (out int A);
native(166) static final postoperator int  -- (out int A);

// Integer functions.
native(167) static final Function     int  Rand(int Max);
native(249) static final function     int  Min(int A, int B);
native(250) static final function     int  Max(int A, int B);
native(251) static final function     int  Clamp(int V, int A, int B);

// Float operators.
native(169) static final preoperator  float -  (float A);
native(170) static final operator(12) float ** (float A, float B);
native(171) static final operator(16) float *  (float A, float B);
native(172) static final operator(16) float /  (float A, float B);
native(173) static final operator(18) float %  (float A, float B);
native(174) static final operator(20) float +  (float A, float B);
native(175) static final operator(20) float -  (float A, float B);
native(176) static final operator(24) bool  <  (float A, float B);
native(177) static final operator(24) bool  >  (float A, float B);
native(178) static final operator(24) bool  <= (float A, float B);
native(179) static final operator(24) bool  >= (float A, float B);
native(180) static final operator(24) bool  == (float A, float B);
native(210) static final operator(24) bool  ~= (float A, float B);
native(181) static final operator(26) bool  != (float A, float B);
native(182) static final operator(34) float *= (out float A, float B);
native(183) static final operator(34) float /= (out float A, float B);
native(184) static final operator(34) float += (out float A, float B);
native(185) static final operator(34) float -= (out float A, float B);

// Float functions.
native(186) static final function     float Abs(float A);
native(187) static final function     float Sin(float A);
native(188) static final function     float Cos(float A);
native(189) static final function     float Tan(float A);
native(190) static final function     float Atan(float A);
native(191) static final function     float Exp(float A);
native(192) static final function     float Loge(float A);
native(193) static final function     float Sqrt(float A);
native(194) static final function     float Square(float A);
native(195) static final function     float FRand();
native(197) static final function     float LocalFRand();
native(244) static final function     float FMin(float A, float B);
native(245) static final function     float FMax(float A, float B);
native(246) static final function     float FClamp(float V, float A, float B);
native(247) static final function     float Lerp(float Alpha, float A, float B);
native(248) static final function     float Smerp(float Alpha, float A, float B);

// ***********************************************************************************************
// * BEGIN UBI MODIF
// * dkalina (5 Apr 2001)
// * Purpose : It was missing
// ***********************************************************************************************

native(1502) static final function float	Acos(float A);
native(1103) static final function float	Asin(float A);
native(1524) static final function float	Bias(float b, float t);
native(1525) static final function float	RandBias(float bias, float maxvalue);
native(1526) static final function float	Gain(float g, float t);
native(1302) static final function float	Pow(float Base, float Exponent);
native(1134) static final function float	DampFloat(float value, float targetValue, float speed, float dt);
native(1135) static final function int		DampInt(int value, int targetValue, float speed, float dt);
native(1136) static final function vector	DampVec(vector value, vector targetValue, float speed, float dt);

// ***********************************************************************************************
// * END UBI MODIF
// * dkalina (5 Oct 2001)
// ***********************************************************************************************



// Vector operators.
native(211) static final preoperator  vector -     (vector A);
native(212) static final operator(16) vector *     (vector A, float B);
native(213) static final operator(16) vector *     (float A, vector B);
native(296) static final operator(16) vector *     (vector A, vector B);
native(214) static final operator(16) vector /     (vector A, float B);
native(215) static final operator(20) vector +     (vector A, vector B);
native(216) static final operator(20) vector -     (vector A, vector B);
native(275) static final operator(22) vector <<    (vector A, rotator B);
native(276) static final operator(22) vector >>    (vector A, rotator B);
native(217) static final operator(24) bool   ==    (vector A, vector B);
native(218) static final operator(26) bool   !=    (vector A, vector B);
native(219) static final operator(16) float  Dot   (vector A, vector B);
native(220) static final operator(16) vector Cross (vector A, vector B);
native(221) static final operator(34) vector *=    (out vector A, float B);
native(297) static final operator(34) vector *=    (out vector A, vector B);
native(222) static final operator(34) vector /=    (out vector A, float B);
native(223) static final operator(34) vector +=    (out vector A, vector B);
native(224) static final operator(34) vector -=    (out vector A, vector B);

// Vector functions.
native(225) static final function float  VSize(vector A);
native(228) static final function float  VSize2D(vector A);
native(226) static final function vector Normal(vector A);
native(227) static final function        Invert(out vector X, out vector Y, out vector Z);
native(252) static final function vector VRand();
native(300) static final function vector MirrorVectorByNormal(vector Vect, vector Normal);

// Rotator operators and functions.
native(142) static final operator(24) bool ==     (rotator A, rotator B);
native(203) static final operator(26) bool !=     (rotator A, rotator B);
native(287) static final operator(16) rotator *   (rotator A, float    B);
native(288) static final operator(16) rotator *   (float    A, rotator B);
native(289) static final operator(16) rotator /   (rotator A, float    B);
native(290) static final operator(34) rotator *=  (out rotator A, float B);
native(291) static final operator(34) rotator /=  (out rotator A, float B);
native(316) static final operator(20) rotator +   (rotator A, rotator B);
native(317) static final operator(20) rotator -   (rotator A, rotator B);
native(318) static final operator(34) rotator +=  (out rotator A, rotator B);
native(319) static final operator(34) rotator -=  (out rotator A, rotator B);
native(229) static final function GetAxes(rotator A, out vector X, out vector Y, out vector Z);
native(230) static final function GetUnAxes(rotator A, out vector X, out vector Y, out vector Z);
native(320) static final function rotator RotRand(optional bool bRoll);
native      static final function rotator OrthoRotation(vector X, vector Y, vector Z);
native      static final function rotator Normalize(rotator Rot);

// String operators.
native(112) static final operator(40) string $  (coerce string A, coerce string B);
native(168) static final operator(40) string @  (coerce string A, coerce string B);
native(115) static final operator(24) bool   <  (string A, string B);
native(116) static final operator(24) bool   >  (string A, string B);
native(120) static final operator(24) bool   <= (string A, string B);
native(121) static final operator(24) bool   >= (string A, string B);
native(122) static final operator(24) bool   == (string A, string B);
native(123) static final operator(26) bool   != (string A, string B);
native(124) static final operator(24) bool   ~= (string A, string B);

// String functions.
native(125) static final function int    Len(coerce string S);
native(126) static final function int    InStr(coerce string S, coerce string t);
native(127) static final function string Mid(coerce string S, int i, optional int j);
native(128) static final function string Left(coerce string S, int i);
native(234) static final function string Right(coerce string S, int i);
native(235) static final function string Caps(coerce string S);
native(236) static final function string Chr(int i);
native(237) static final function int    Asc(string S);

// Object operators.
native(114) static final operator(24) bool == (Object A, Object B);
native(119) static final operator(26) bool != (Object A, Object B);

// Name operators.
native(254) static final operator(24) bool == (name A, name B);
native(255) static final operator(26) bool != (name A, name B);

//=============================================================================
// General functions.

// Logging.
// ***********************************************************************************************
// * BEGIN UBI MODIF
// ***********************************************************************************************
native(231) final static function Log(coerce string S, optional name Tag, optional int Flag);
// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************
native(232) final static function Warn(coerce string S);
native static function string Localize(string SectionName, string KeyName, string PackageName);

// Goto state and label.
native(113) final function GotoState(optional name NewState, optional name Label);
native(281) final function bool IsInState(name TestState);
native(284) final function name GetStateName();

// Objects.
native(258) static final function bool ClassIsChildOf(class TestClass, class ParentClass);
native(303) final function bool IsA(name ClassName);

// Probe messages.
native(117) final function Enable(name ProbeFunc);
native(118) final function Disable(name ProbeFunc);

// Properties.
native final function string GetPropertyText(string PropName);
native final function SetPropertyText(string PropName, string PropValue);
native static final function name GetEnum(object E, int i);
native static final function object DynamicLoadObject(string ObjectName, class ObjectClass, optional bool MayFail);
native static final function object FindObject(string ObjectName, class ObjectClass);

// Configuration.
native(536) final function SaveConfig();
native static final function StaticSaveConfig();
native static final function ResetConfig();

// Return a random number within the given range.
final function float RandRange(float Min, float Max)
{
	return Min + (Max - Min) * FRand();
}

final function vector tmpVect(float X, float Y, float Z)
{
	local vector res;
	res.X = X;
	res.Y = Y;
	res.Z = Z;
	return res;
}

final function rotator tmpRot(int inPitch, int inYaw, int inRoll)
{
	local rotator res;
	res.Pitch = inPitch;
	res.Yaw = inYaw;
	res.Roll = inRoll;
	return res;
}
//=============================================================================
// Engine notification functions.

//
// Called immediately when entering a state, while within
// the GotoState call that caused the state change.
//
event BeginState();

//
// Called immediately before going out of the current state,
// while within the GotoState call that caused the state change.
//
event EndState();

