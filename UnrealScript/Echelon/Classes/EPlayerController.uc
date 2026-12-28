//=============================================================================
// EPlayerController
//
// PlayerController specific for EchelonGameType
//=============================================================================
class EPlayerController extends PlayerController
	config(SplinterCell3Settings)
	native;

#exec OBJ LOAD FILE=..\Sounds\FisherFoley.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_SamOrganic.uax
#exec OBJ LOAD FILE=..\Sounds\FisherVoice.uax
#exec OBJ LOAD FILE=..\Sounds\FisherEquipement.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

const LAST_FRAME		= -1;

const POUTREMINSPEED = 25.0;
const POUTREMAXSPEED = 100.0;
const POUTREMAXMIDSPEED = 50.0;

const THROWPITCHCUT = -3000.0;
const THROWLOBDELAY = 0.5;

const INTEREST_FLAGS_EXCLUDEALL					= 0;
const INTEREST_FLAGS_INCLUDEDEADBODIES			= 1;
const INTEREST_FLAGS_INCLUDEUNCONSCIOUSBODIES	= 2;
const INTEREST_FLAGS_INCLUDEOTHERPLAYERS		= 4;
const INTEREST_FLAGS_USEMAXRADIUS				= 8;
const INTEREST_FLAGS_DETECTWALLS				= 16;
const INTEREST_FLAGS_INFRONT					= 32;
const INTEREST_FLAGS_USE_CTE_FLAG				= 64; //won't include the pawn if bNoCTE_OnMe is true
const INTEREST_FLAGS_ONLY_PAWNS					= 128;//won't include pickup object or non-pawn object

const STWSPEEDCR = 90.0;
const STWSPEEDST = 115.0;
const STWDAMPING = 4.0;

enum ePlayerView
{
	ePlayerView_Normal,
	ePlayerView_Targeting,
	ePlayerView_Camera,
	ePlayerView_OpticCable,
	ePlayerView_Sniper,
	ePlayerView_EEV,
	ePlayerView_Opsat,
	ePlayerView_Hacking,
	ePlayerView_Computer,
	ePlayerView_TomoeNage,
};

// multiplayer
enum eDynCoopMoves
{
	DynCoopNone,
	DynCoopScale,
	DynCoopPlanchette,
	DynCoopHoist,
	DynCoopBackFlip,
	DynCoopMax
};

enum eObjectType
{
	EOBJTYPE_None,
	EOBJTYPE_Hacking,
	EOBJTYPE_Lockpick,
	EOBJTYPE_Keypad,
	EOBJTYPE_Elevator,
	EOBJTYPE_Detonator,
	EOBJTYPE_CryoTank,
	EOBJTYPE_MissileHead,
	EOBJTYPE_Crane,
};

enum eEEVFromState
{
	eEEVFrom_None,
	eEEVFrom_Vent,
	eEEVFrom_Split,
};

struct native stObjectInfo
{
	var() eObjectType	ObjectType;
	var() EDynamicLight	ObjectLight;
	var() vector		RelativeLocation;
	var() rotator		RelativeRotation;
};

var(Gameplay)			array<stObjectInfo> ObjectInfos;
var EPawn				ePawn;                          // reference to our ePawn - use this instead of Pawn
var EchelonGameInfo		eGame;							// reference to our GameInfo - use to store the gloabl variables and constantes
var EEEV				EEV;
var eEEVFromState		eEEVFrom;
var	eObjectType			eCurrentGUIType;
var EGameplayObject		HighResHacking,					// High res model (spawned one time, kept all the game)
						HighResLockpick,
						HighResKeypad,
						HighResElevator,
						HighResDetonator,
						HighResCryoTank,
						HighResMissileHead,
						HighResCrane;
var EGameplayObject		HandCuffs;						// Specific per map objects
var rotator				rot_startDirection;				// when turning 180 degrees
var rotator				rot_endDirection;				// when turning 180 degrees
var float				rot_force;						// at what force did it want to turn
var vector				vPushingDir;					// when turning 90 degrees
var int					iCurSubState;					// used to do things step by step in a state

var actor				GrabThruActor;
var actor				GrabThruActor2;
var ESoftBodyActor		touchedSB;
var ePlayerView			m_eActiveView;

// Save Game
var ESList              ProfileList;

var String              CurrentGoal;
var String              CurrentGoalSection;
var String              CurrentGoalKey;
var String              CurrentGoalPackage;

enum ePawnTransition
{
	PAWNTRANS_None,
	PAWNTRANS_Drawing,
	PAWNTRANS_Sheathing,
	PAWNTRANS_AltFiring,
	PAWNTRANS_Reloading,
	PAWNTRANS_Switching,
	PAWNTRANS_Other,
};

// For save game
var Array<int>			m_arrMenus;

var bool				bInTransition;                  // am I in the middle of a non-interruptible anim?
var bool				bInProMove;
var bool				bNoProMove;
var bool				bPeeking;
var bool				bInGrabPut;
var bool				bProKill;
var bool				bGenericAttack;
var bool				bWasLeftHand;
var bool				bIsCollidingAWall;
var bool				bPendingCamera;
var bool				bMemorablyInvincible;

// Inventory Stuff
var bool				bFlipKnife;
var bool				bInGunTransition;
var bool				bDrawWeapon;					// Since draw and sheath animation is the same.
var bool				bDrawKnife;						// for knife purpose
var bool				bLeftHandness;
var bool				bThrowLob;
var bool				bStripped;
var bool				bIgnoreSwitchAnims;

// Stuff for GEO
var bool				m_HOHAimUpsideDown;
var bool				m_LedgeTurnRight;
var bool				m_GECanGoLeft;
var bool				m_GECanGoRight;
var bool				m_GECanGoForward;
var bool				m_GECanGoBackward;
var bool				m_GEgoingUp;
var bool				m_GEgoingDown;
var bool				m_GECanSlide;
var bool				m_GECanGetOut;
var bool				m_GECanHoist;
var bool				m_LedgeElongated;
var bool				m_PipeInFeet;

var bool				m_GrabTargeting;
var bool				bInterruptedInteraction;
var bool				m_didSpecialTrans;
var bool				m_SMInTrans;
var bool				m_CrStart;
var bool				m_SkipHasFloor;
var bool				m_SkipOn;
var	bool				m_holdingBreath;
var bool				m_rollScope;
var bool				m_rollGetUp;
var bool				m_rollCrouch;
var	bool				bThrowTargeting;
var	bool				bHideSam;
var	bool				bNoLedgePush;
var	bool				bCrouchInteruptible;
var	bool				bSlideOpenCarry;
var	bool				RapelRewindUp;
// DEBUGGING VARS
var bool				bDebugNavPoints;				// turned on by exec statement:
var bool				bDebugInput;                    // turned on by exec statement:  SHOWINPUT
var bool				bDebugStealth;					// turned on by exec statement:  STEALTH
var bool				bInvincible;					// turned on by exec statement:  INVINCIBLE
var					bool	m_Start180_ForceTurnNoInterrupt;
var bool						bInCinematic;
var bool						m_useTarget;
var bool bShowController;
var bool bIsPlaying;
var bool bQuickLoad;
var config bool			m_UseNewThrow;
var config bool			CanBeGameOver;


// Multiplayer
var bool				bAltComReady;

var ePawnTransition		eTransition;

var ESList				GoalList;
var EWeapon				MainGun,						// Main two handed weapon
						HandGun,						// Leg weapon
						ActiveGun,						// Currently active gun
						AnimatedGun;					//  when sheating and drawing weapon, gun may be animated while another one is in use
var EKnife				Knife;
var EInventoryItem		OpticCable;
var EGoggle				Goggle;							// Sam's head gear

var float				GunUpTimer;						//avoids checking every frame for a wall in front

var float				VelocityAvg[10];
var int					VelCurIdx;

var EInteractObject		ProInteract;
var Sound				BeepComm;

// LPS: Used to keep track of the number of objects having set bStopInput to true
var transient private int iStopInputStack;

// LPS: Hack to use the mouse wheel to zoom in Sticky cam mode
// Note that this fix emulates the way Pandora PC did it.
var bool				bMustZoomIn;
var bool				bMustZoomOut;

var float				fRepeatFireTick;

enum eSwitchAttachPart
{
	WPART_Scope,
	WPART_Grip,
	WPART_Stock,
};

enum eReloadStep
{
	RS_Init,	// Start animating
	RS_Ammo,	// Notify for a bullet in
	RS_End,		// Animation ended, call next
	RS_1,
	RS_2,
	RS_3,
	RS_4,
};

enum eRopeMode
{
	Rope_Rappelling,
	Rope_DualRappelling,
	Rope_DualHacking
};

var EMissionManager		MISSION;

// Interaction
var vector				RapelNear;
var vector				RapelNormal;
var vector				RopeTarget;
var vector				RopeFloatVertLocation;
var eRopeMode			RappelRopeMode;
var bool				bResetRopeTarget;

// OUR INPUTS
var input byte bScope, bInteraction, bJump, bJumpHold, bAnalogLeft, bStrafeLeft, bStrafeRight, bDPadUp, bDPadDown, bDPadLeft, bDPadRight;
var input byte bRightButtonDown; //[jjtaoko]: rotate the camera in the minimap

// STATE VARS
var ERopeActor			RapelRope;
var EPawn				m_AttackTarget;					// Target Actor for attack (short range/kick)
var Actor				m_targetObject;
var Actor				m_LookInterestObject;			//this is the object same must look at, set by priority object system
//var Actor				m_SwitchObject;
var vector				m_WallHitNormal;
var vector				m_EnterDir;
var vector				m_tmpDirection;
var int					RapelRopeType;
var float				prevWalkingRatio;

var name				SpecialWaitAnim;
var name				JumpLabel;
var name				JumpLabelPrivate;

// Timer tracking var
var float				m_LPStartTime;					// Timer stamp for pushing against ladders and pipes
var float				m_LastLedgeFenceTime;			// Timer stamp for letting go geo
var float				m_LastHOHTime;					//
var float				m_LastNLPipeTime;				//
var float				m_LastZipLineTime;				//
var float				m_SMTemp;
var float				m_HoistDeltaTime;
var float				m_HoistingDelta;
var float				m_HoistingBlend;
var name				m_HoistSt;
var name				m_HoistStB;
var name				m_HoistCr;
var float				m_RapelEdgeZ;
var vector				m_HoistStOffset;
var vector				m_HoistCrOffset;
var vector				m_NewFloor;

var vector				m_ThrowSpeed;
var float				m_ThrowLobExtra;
var(Throw) config vector m_ThrowMinSpeed;
var(Throw) config vector m_ThrowMidSpeed;
var(Throw) config vector m_ThrowMaxSpeed;
var(Throw) config float	m_ThrowVarSpeed;

var vector				m_FallGrabDir;
var float				m_Elongation;
var float				m_SplitBlend;
var float				m_GenericFrame;
var int					m_PType;

var vector				m_HoistAnimOffset;
var name				m_HoistingAnim;
var name				m_HoistingAnimB;

// AI Special zones
var EVolume				CurrentVolume;
var EPattern			CurrentPattern;

// Sam speeds
var(Speed)	config	float	m_speedSmallStep;
var(Speed)	config	float	m_speedSmallStepCr;
Var(Speed)	config	float	m_speedFadeSmallStepToWalk;
var(Speed)	config	float	m_speedWalk;
var(Speed)	config	float	m_speedRun;
var(Speed)	config	float	m_speedWalkCr;
var(Speed)	config	float	m_speedRunCr;
var(Speed)	config	float	m_speedActionWalk;
var(Speed)	config	float	m_speedActionRun;
var(Speed)	config	float	m_speedActionWalkCr;
var(Speed)	config	float	m_speedActionRunCr;
var(Speed)	config	float   m_speedWalkFP;
var(Speed)	config	float	m_speedWalkFPCr;
var(Speed)	config	float	m_speedWalkSniping;
var(Speed)	config	float	m_speedFence;
var(Speed)	config	float	m_speedGrab;
var(Speed)	config	float	m_speedGrabFP;
var(Speed)	config	float	m_speedCarry;

var(Turning) config	float	m_turnMul;

var(turn180) config float	m_Start180_ToWalkTween;
var(turn180) config float	m_Start180_AnimAlphaRate;
var(turn180) config float	m_Start180_AnimRate;
var(turn180) config float	m_Start180_AnimTweenFromWait;
var(turn180) config float	m_Start180_AnimTween;
var(turn180) config float	m_Start180_PawnRotationSpeed;
var(turn180) config float	m_Start180_PawnRotationEndDegree;
var(turn180) config float	m_Start180_TweenFromBrake;
var(turn180) config float	m_End180_AnimRate;
var(turn180) config float	m_End180_AnimTween;
var(turn180) config float	m_End180_AnimTweenPushing;
var(turn180) config float	m_End180_NoReturnFramePct;
var(turn180) config float	m_End180_AlphaToWalk;
var(turn180) config float	m_BrakeTurn_AnimRate;
var(turn180) config float	m_BrakeTurn_AnimTween;
var(turn180) config float	m_BrakeTurn_AnimAlphaRate;
var(turn180) config float	m_BrakeTurn_Timer;
var(turn180) config float	m_BrakeTurn_AlphaToTurn;
var(CTE)	 config float	m_CTE_MaxDistToLookAt;
var(CTE)	 config float	m_CTE_DistToGCTE;
var(CTE)	 config float	m_CTE_DistToICTE;
var(CTE)	 config float	m_CTE_DistToTCTE;

var(Facing) config	float	m_towardAngle;
// New Camera
var					EPlayerCam	m_camera;
var	float						m_lastRotationTick;
var	float						m_lastLocationTick;
var vector						m_targetLocation;
var Actor						m_targetActor;
var rotator                     hoistTargetRot;

// Used for Camera & Streaming
var Rotator                     backupRotation;
var int							backupZoneNum;

//Look at system section
const LOOKAT_GENERAL			= 0;	//states that ManageLookAt is called from
const LOOKAT_NARROWGAP			= 1;	//states that ManageLookAt is called from
const LOOKAT_HandOverHand		= 3;	//states that ManageLookAt is called from
const LOOKAT_HandOverHandFeetUp = 4;	//states that ManageLookAt is called from
const LOOKAT_HandOverHandFeetUpProMove = 5;//states that ManageLookAt is called from
const LOOKAT_HandOverHandHoist	= 6;
const LOOKAT_Lookup				= 7;	//used with ELOOK_LookDir
const LOOKAT_LookDown			= 8;	//used with ELOOK_LookDir
const LOOKAT_LookLeft			= 9;	//used with ELOOK_LookDir
const LOOKAT_LookRight			= 10;	//used with ELOOK_LookDir
const LOOKAT_SIDETOWALL			= 11;	//sidetowall

//eLookatStates, for special head movements
const ELOOK_Normal				= 0;		//managestate, use for normal lookat and object of interest
const ELOOK_SplitJumpZone		= 1;		//Sam looks up left and loop up right to show this is a split jump zone
const ELOOK_HOHFULookAtPipe		= 2;		//When Sam is on a pipe with feetup, he must look at it for a second when starting to move on it
const ELOOK_Anim				= 3;		//use when anim overwrite the current lookat (like if there is no look at to do)
const ELOOK_LookDir				= 4;		//used to make Sam look in a direction instead of an interest object
const ELOOK_SayNO				= 5;		//used to make Sam say NO with the head

//splitjumps steps to make the look
const ELOOKSJ_UPLEFT			= 0;	//sequence of the lookat, first look up left
const ELOOKSJ_WAITUPLEFT		= 1;	//sequence of the lookat, wait a bit there
const ELOOKSJ_UPRIGHT			= 2;	//sequence of the lookat, than look up right
const ELOOKSJ_WAITUPRIGHT		= 3;	//sequence of the lookat, wait a bit there
const ELOOKSJ_TONORMAL			= 4;	//make head go back to normal

//SayNO steps to make the No
const ELOOKNO_LEFT				= 0;	//sequence of the lookat, first look left
const ELOOKNO_WAITLEFT			= 1;	//sequence of the lookat, wait a bit there
const ELOOKNO_RIGHT				= 2;	//sequence of the lookat, than look right
const ELOOKNO_WAITRIGHT			= 3;	//sequence of the lookat, wait a bit there
const ELOOKNO_TONORMAL			= 4;	//make head go back to normal

//splitjumps steps to make the look
const ELOOKHOHFU_TOPIPE			= 0;	//sequence of the lookat, first look at pipe
const ELOOKHOHFU_WAITPIPE		= 1;	//sequence of the lookat, wait a bit there
const ELOOKHOHFU_TONORMAL		= 2;	//make head go back to normal

var vector						m_LookAtDirState;		//sometimes used in states as cached values
const DEC_LOOKATCOUNTER			= 2;					//speed of decrement of the wait in changes of look at target
var byte						m_LookatCurState;		//one of eLookatStates, represents which state we are now
var byte						m_LookatDesiredState;	//one of eLookatStates, represents which state we want to go to (manages transition)
var byte						lookatcounter;			//the counter
var byte						m_LookAtSubState;		//manages the substates steps
var float						m_LookAtSubStateCount;	//manages the substates steps counter

//var BYTE				IsHandIKOnSwitch;	//0, no hand, 1 = lefthand, 2 = righthand


enum e_RelativeLocation
{
	e_RelativeFront,
	e_RelativeBehind
};

struct native stCameraInfo
{
	var Actor		Owner;
	var int			iPriority;
	var	float		FOV;
	var int			RendMap;
	var ePlayerView eView;
};

var array<stCameraInfo> CamControllers;

//used to minimize raycasts of NPC lookat and distance for CTE anims
struct native NearestTrace
{
	var Actor  FromNPC;				//who did we tracefrom
	var Actor  TargetNPC;			//who did we traceto
	var Actor  HitTarget;			//what di we hit ?
	var float  TimedAccum;			//when this reached TimeUntilNextRay, we need to refresh the Trace call
	var float  TimeUntilNextRay;	//random value for next Trace call (normally somewhere between 0.1 and 1.0 seconds
};
var array<NearestTrace> NearTraces;

// AI - Smell stuff //
var vector	SmellArray[20];
var int		CurrentSmellIndex;
var float	LastSmellUpdate;

var ESurfaceType LastFenceType;

// Player Info //
var EPlayerInfo playerInfo;
var EPlayerInfo bkplayerInfo;


//BreathSounds variables
var float ElapsedActionTime;

var int iGameOverMsg;
var int iCheatMask;

const MAX_REGULAR_MAP = 13;
const OTHERSIDE_TURN_MIN_ANGLE = 130;
const MAX_VELO_FOR_BRAKINGANIM = 250;
const SQUARE_TURN_MIN_ANGLE = 70;

var float VentHeights[3];

// Memorables specific
var EWeapon		ShetMp7, ShetEagle;
var EGameplayObject	OtomoKnife;

native(1290) final function SetCameraFOV(actor Owner, float NewFOV);
native(1291) final function SetCameraMode(actor Owner, int NewRendMap);
//native(1292) final function SetCameraView(actor Owner, ePlayerView NewView);
native(1292) final function PopCamera(actor Owner);

native(1293) final function AddNote(string pack, string sect, string key);
native(1294) final function AddDocument(byte type, Object pContent, string from, string file);

//LPS: Hack for PC sticky cam view sharing
native(1295) final function float GetCameraFOV(actor Owner);
native(1296) final function int   GetCameraMode(actor Owner);

native(1148) final function FlipCameraLocalTarget();
native(1078) final function GEOUnCrouch();
native(1079) final function bool CanFitNarrowGap(bool crouched, vector locationEnd, rotator orientationEnd);

native(1149) final function KillPawnSpeed();
native(1161) final function PlayOnGround(float waitTween);
native(1179) final function PlayOnGroundSniping(bool bMoving, float Speed, bool bBlendRefPose, optional float animRate, optional bool bPauseWhenNotMoving, optional bool bUseNormalWalk);
native(1394) final function PlayCarryDoors(bool bCrouched, bool bLeftSide, bool bSlide);
native(1395) final function bool CheckLedgeTrans(bool rightSide);

native(1150) final function float ArrivalTimeApprox(float scale);
native(1187) final function TryJump();
native(1139) final function bool CheckSideToWall();
native(1142) final function bool ValidateSTW(vector destPos, rotator destRot, eClimbingHand side);
native(1166) final function bool ValidateSTWPeek(vector destPos, rotator destRot, eClimbingHand side);
native(2533) final function int CheckJumpStance();
native(1111) final function bool CheckPreHoist();
native(1297) final function DuckRelease();
native(1298) final function bool CheckAttack();
native(1029) final function CalculateThrow(out vector throwSpeed);

native(1151) final function bool IsPushing();
native(1152) final function bool IsPushingGentle();
native(1153) final function bool IsPushingFull();
native(1154) final function bool IsPushingToward(vector dir, float angle);
native(1155) final function bool IsPushingTowardFront(float angle);
native(1156) final function bool IsPushingTowardBack(float angle);
native(1157) final function float GetPushingForce();
native(1158) final function vector GetPushingDir();

native(1165) final function ListItemsNative();

native(1162) final function int CheckFallGrab();
native(1171) final function bool CanGetOutTopLadder();
native(1163) final function bool TryHoisting(vector locationEnd, rotator orientationEnd, vector offsetCrouch, name animCrouch);
native(1178) final function bool ShouldReleaseNPC();
native(1147) final function bool CalculateLadderDestination();
native(1172) final function int CanGetOutTopPipe(vector preferedCheckLocation, vector otherCheckLocation);
native(1146) final function bool CalculatePipeDestination();
native(1182) final function bool CheckNarrowGapExit();

native(1188) final function PlayDoorAnim(name action, optional float tweenTime, optional bool invert, optional bool continueAtFrame, optional bool mirrorlegonly);
native(1189) final function ComputeDoorAnim(float DeltaTime);

native(1203) final function float GetDegreeAngleYaw(float in_fromyaw, float  in_toyaw);
native(1204) final function UpdatePlayerList();
native(1205) final function EPawn CheckNearestNPCDist(out FLOAT Distance, int flags, optional FLOAT MaxRadius, optional FLOAT AngleDegree);

native(1206) final function NotifyMenu(SCMagmaInteraction.eMenuEvent eMenuEvent, optional int iParam1, optional int iParam2);
native(1207) final function NotifyInterestObject(Actor inActor, bool in_added);
native(1208) final function bool IsInMainMenu();
native(1209) final function bool IsStreaming();
native(1219) final function bool IsPendingOperation();

event PipeVToPipeH(float locationEndZ);
event PipeHToPipeV();
event LedgeToLadder();

event CheckRepeatFire(float fDeltaSeconds);

native(2500) final function GetRelativeLocation(Vector direction, Rotator InRotation, out int relLocation, out float CosAngle);
native(2510) final function RefreshHumanIK(FLOAT DeltaTime);

// multiplayer
native(1201) final function SendLandWarriorView();
native(1202) final function bool ClearLandWarriorView();
native(2522) final function ManagePawnLookAt(int inMode);
native(3500) final function bool CheckNGCrouchExit();
native(3501) final function AdjustHandItem();
native(3502) final function ChooseAttachTag(Actor Obj);
native(3503) final function ResetAllRumble();

//LPS: Currently not implemented or used
event PC_SendLandWarriorView();
event PC_ClearLandWarriorView();

event EnableViewSharingInteraction();
event RemoveViewSharingInteraction();

event PerformCoopAction();
event bool PerformWalkCoopAction()
{
	return false;
}
//native(2527) final function string ConvertKeyReferences(string _szActionKey);

event NotifyTouchWall(vector HitNormal, actor Wall);
event NotifySwitchObject(Actor switchobject);

// Joshua - True only while a medkit checkpoint save is running
native(4001) final function bool IsCheckpointSaving();

event bool CanSaveGame()
{
//LPS: bStopInput is always true in the pause menu. Why prevent players of saving when this is true ?
	return ((Pawn != None) &&							// Player has to be alive
			(Pawn.Health > 0) &&
			(Level.m_eMissionDifficulty != EMISSIONDIFFICULTY_ELITE || IsCheckpointSaving()) && // Joshua - Solo Elite, checkpoint saves only
//			(!bStopInput) &&							// Has control of input
			MISSION != None &&								// In a mission
			MISSION.m_eMissionStatus == eMissionStatus_none && // Mission isn't complete yet (success or failure)
			eCurrentGUIType == EOBJTYPE_None &&			// Not in GUI mode
			(m_camera.GetStateName() == 's_Following'));
}

event bool CanLoadGame()
{
	return true; // no restriction yet...
}
event bool EscapeView()
{
	return false;
}
event ActorGotoState(actor a, name newStateName, optional name newLabelName, optional name newJumpLabelName)
{
	JumpLabel = newJumpLabelName;
	a.GotoState(newStateName, newLabelName);
}

function PlayCamAnim(INT in_mode)
{
}
function name GetCamReturnState()
{
	return 's_PlayerWalking';
}

function TagAnimHandOverHandFeetUp(bool in_set)
{
}

function SetPawnToWaitPose()
{
	//log("SetPawnToWaitPose, state " $ GetStateName());
	// Force to go in wait
	ePawn.ForceWaitingPose(PHYS_NONE, true, -1, -1, -1);
}

function PrepareGetOut()
{
}

function CheckWallInFrontForGunUp(float deltatime)
{
	epawn.m_GunupNoiseTarget = 0.0f;
	epawn.m_MainGunupNoiseTarget = 0.0f;
}

function ResetButtons()
{
	Super.ResetButtons();
	bScope = 0;
	bInteraction = 0;
	bJump = 0;
	bJumpHold = 0;
	bDPadUp = 0;
	bDPadDown = 0;
	bDPadLeft = 0;
	bDPadRight = 0;
	bRightButtonDown = 0;
	bAnalogLeft = 0;
	bStrafeLeft = 0;
	bStrafeRight = 0;
	bStrafe = 0;
}

event ResetButtonEvents()
{
	ResetButtons();
}

// leave this function empty to prevent warning logs.
function NotifyVibrate()
{
}

function FlipUpperHand()
{
	if (ePawn.m_currentHand == CHRIGHT)
		ePawn.m_currentHand = CHLEFT;
	else
		ePawn.m_currentHand = CHRIGHT;
}

function ResetClimbFlags()
{
	ePawn.m_topHanging = false;
	ePawn.m_topClimbing = false;
}

function float GetSniperPosVar()
{
	return 1.0;
}

function SlowIKFade()
{
	ePawn.SetIKFade(2.0, 2.0);
}

function NormalIKFade()
{
	ePawn.SetIKFade(4.0, 4.0);
}

function FastIKFade()
{
	ePawn.SetIKFade(8.0, 8.0);
}

function ResetCTE()
{
	if (epawn.eCTEMode != ECTEM_Normal)
	{
//		Log("ResetCTE = " $ epawn.eCTEMode);
		epawn.eCTEMode = ECTEM_Normal;
		epawn.bCTEModeSwitch = true;
		epawn.AssignAnimStPack(epawn.ABaseStAnim);
		epawn.AssignAnimCrPack(epawn.ABaseCrAnim);
	}
}

event ReduceCameraSpeed(out float turnMul)
{
	turnMul = 1.0;
}

function NotifyRumbleBash()
{
	RumbleShake(1.0, 1.0, -1.0);
}

function RumbleLeft()
{
	RumbleShake(0.1, 0.5, 0.0);
}

function RumbleRight()
{
	RumbleVibrate(0.1, 0.5, 0.0);
}

event RumbleShake(float duration, float Strenth, float Buildup)
{
//	log("RumbleShake, dur=" $ duration $ " str=" $ Strenth $ " build=" $ Buildup $ " mission=" $ MISSION $ " rumble=" $ Rumble);
	if (MISSION != None)
	{
		if (MISSION.m_eMissionStatus != eMissionStatus_none)	//don't shake when mission is failed or succeeded
		{
//			log("no rumbleshake, missionstatus = " $ MISSION.m_eMissionStatus);
			return;
		}
	}
	if (Rumble != None)
		Rumble.Shake(duration, Strenth, Buildup);
}

event RumbleVibrate(float duration, float Strenth, float Buildup)
{
//	log("RumbleVibrate, dur=" $ duration $ " str=" $ Strenth $ " build=" $ Buildup $ " mission=" $ MISSION $ " rumble=" $ Rumble);
	if (MISSION != None)
	{
		if (MISSION.m_eMissionStatus != eMissionStatus_none)	//don't shake when mission is failed or succeeded
		{
//			log("no rumblevibration, missionstatus = " $ MISSION.m_eMissionStatus);
			return;
		}
	}
	if (Rumble != None)
		Rumble.Vibrate(duration, Strenth, Buildup);
}

function NotifyObjectIsThrown()
{
}

function ForceGunAway(optional bool forceAway)
{
//	log("Forcegunaway " $ forceAway $ " state" $ GetStateName());
	if (bInGunTransition || forceAway)
	{
		DoSheath();
		DoSheathK();
		bInGunTransition = false;
	}
}

function UpdateCameraRotation(actor ViewActor)
{
	local vector		HitLocation, HitNormal, StartTrace, EndTrace;
	local rotator		ViewRotation;
	local int			PillTag;
	local EMainGun		mainGun;

	mainGun = EMainGun(ePawn.HandItem);
	if (mainGun != None && mainGun.IsInScopeMode(ViewRotation) && !bStopInput)
		ViewRotation = ViewRotation;
	else
		ViewRotation = Rotation;

	if (m_lastRotationTick != Level.TimeSeconds)
		m_camera.UpdateRotation(ViewActor);

	if (m_useTarget)
	{
		StartTrace	= GetFireStart();
		EndTrace	= StartTrace + 10000 * (Vect(1, 0, 0) >> ViewRotation);
		m_targetActor = ePawn.TraceBone(PillTag, HitLocation, HitNormal, EndTrace, StartTrace);

		if (m_targetActor == None)
			m_targetLocation = EndTrace;
		else
			m_targetLocation = HitLocation;
	}
	else
	{
		m_targetActor = None;
	}

	m_lastRotationTick = Level.TimeSeconds;
}

event AddMultiMapInformation()
{
	local EPattern startPattern;

	if (EchelonLevelInfo(Level).StartPatternClass != None)
	{
		startPattern = Spawn(EchelonLevelInfo(Level).StartPatternClass, Level);
		startPattern.InitPattern();
		startPattern.GotoPatternLabel('Begin');
	}
}

event StartInitialPattern()
{
	EchelonPlayerStart(StartSpot).SendInitialPattern();
}

function PawnLookAt()
{
	ManagePawnLookAt(LOOKAT_GENERAL);
}

function SetFeetIK(bool in_activate, optional float in_fade)
{
	//default to 0.0
	if ((in_fade == 0.0) && ((epawn.mbFeetIKActive == false) && in_activate))
		in_fade = 0.1f;//blend in slowly if was off
	if (epawn.mUse2DIK)
	{
		//will be unset automatically when blend gets to 0, but we need it to be off right now...
		if (in_activate)
		{
			if (epawn.mbFeetIKActive == false)
				epawn.mbFeetIKActive = in_activate;
		}
		epawn.ActivateBoneChain(epawn.LeftLegChainIKID, in_activate, in_fade);
		epawn.ActivateBoneChain(epawn.RightLegChainIKID, in_activate, in_fade);
	}
	else
	{
		epawn.mbFeetIKActive = false;
		epawn.ActivateBoneChain(epawn.LeftLegChainIKID, false, 0.0f);
		epawn.ActivateBoneChain(epawn.RightLegChainIKID, false, 0.0f);
	}
}

event SetHandIK(bool in_activate, optional float in_fade)
{
	if (in_fade == 0.0f)
		in_fade = 0.1f;	//default to 0.1
	if (in_fade < 0.0f)
		in_fade = 0.0f;	//a real 0

	if (epawn.mUse2DIK)
	{
		//will be unset automatically when blend gets to 0, but we need it to be off right now...
		if (in_activate)
			epawn.mbHandIKActive = in_activate;
		epawn.ActivateBoneChain(epawn.LeftArmChainIKID, in_activate, in_fade);
		epawn.ActivateBoneChain(epawn.RightArmChainIKID, in_activate, in_fade);
	}
	else
	{
		epawn.mbHandIKActive = false;
		epawn.ActivateBoneChain(epawn.LeftArmChainIKID, false, in_fade);
		epawn.ActivateBoneChain(epawn.RightArmChainIKID, false, in_fade);
	}
}

function SetHandIKFadeout(float in_fadeout)
{
	SetHandIK(false, in_fadeout);
}

function SetHandIKTarget(vector in_worldtargetpos, float in_fadetime, bool in_lefthand)
{
	local vector l_vec0;
	local vector l_vecup;
	l_vecup.Z = 1.0f;
	//will fade the hand IK to this in_worldtargetpos in in_fadetime sec.
	SetHandIK(true, in_fadetime);
	//now set the flag of IK to use a precalculated world target
	if (in_lefthand)
	{
		epawn.SetBoneChainTarget(epawn.LeftArmChainIKID, l_vec0, in_worldtargetpos, l_vecup);
		epawn.SetIKCompFlag(epawn.LeftArmChainIKID, epawn.IKCOMP_LEFTARM | epawn.IKCOMP_USEWORLDTARGET);
	}
	else
	{
		epawn.SetBoneChainTarget(epawn.RightArmChainIKID, l_vec0, in_worldtargetpos, l_vecup);
		epawn.SetIKCompFlag(epawn.RightArmChainIKID, epawn.IKCOMP_RIGHTARM | epawn.IKCOMP_USEWORLDTARGET);
	}
}

function SetupOutHalfTurn()
{
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.m_locationStart = ePawn.Location;
	ePawn.m_locationEnd = ePawn.Location;
	ePawn.m_orientationStart = ePawn.Rotation;
	ePawn.m_orientationEnd = ePawn.Rotation + rot(0, 32768, 0);
}

function PlayerMove(float DeltaTime)
{
}

function CheckForCTE()
{
}

function CheckForStoppingAnim()
{
}

function CheckForBreath()
{
}

function CheckForLookAtInterest()
{
	local float l_distanceToNPC;
	local int flags;
	local Actor l_actor;

	flags = INTEREST_FLAGS_INCLUDEDEADBODIES;				//may look at dead bodies
	flags = flags | INTEREST_FLAGS_INCLUDEUNCONSCIOUSBODIES;//may look at unconscious bodies
	flags = flags | INTEREST_FLAGS_USEMAXRADIUS;			//will not detect for npc outside this radius
	flags = flags | INTEREST_FLAGS_DETECTWALLS;				//will not return npc if there is a wall between Sam and NPC
	flags = flags | INTEREST_FLAGS_INFRONT;					//will not return npc if he's behind sam

	l_actor = CheckNearestNPCDist(l_distanceToNPC, flags, m_CTE_MaxDistToLookAt, 90);
	//TODO should check for nearest thing to look at ! instead of only pawns
	if (l_actor != None)
		m_LookInterestObject = l_actor;
	else
	{
		if (m_LookInterestObject != None)
			if (m_LookInterestObject.bIsPawn)
				m_LookInterestObject = None;

	}
}

function bool SetPawnRotation(float rotSpeed, float deltatime)
{
	//returns true if the rotation is completed
	local rotator newRot;
	local vector pushingDir;

	pushingDir = GetPushingDir();
	if (VSize(pushingDir) > 0.0)
	{
		newRot.Yaw = Rotation.Yaw + Rotator(pushingDir).Yaw;
		return ePawn.RotateTowardsRotator(newRot, rotSpeed / 0.5, 0.5);
	}
	return true;
}

function SetPawnAccel(vector X, float accel)
{
	local rotator targetRot;
	local vector NewAccel;

	if (IsPushing())
	{
		targetRot = Rotation + Rotator(GetPushingDir());
		targetRot.Pitch = 0;
		targetRot.Roll = 0;
		if (X dot Vector(targetRot) > 0.5)
			NewAccel = X;
	}
	NewAccel.Z          = 0;
	ePawn.Acceleration  = NewAccel;
	ePawn.Acceleration *= accel;
}

function bool IsAlphaAnimated(int Channel)
{
	return ePawn.IsAnimating(Channel) && epawn.GetAnimBlendAlpha(Channel) > 0.001f;
}


function HandleBreathSounds(float deltaTime)
{
	if (VSize(ePawn.Velocity) != 0.0f)
		ElapsedActionTime += deltaTime;
	else
		ElapsedActionTime = 0.0f;

	if (ElapsedActionTime > 5.0f)
	{
		if (!bIsPlaying)
		{
			if (!Level.bMultiplayerMap)
				ePawn.PlaySound(Sound'FisherVoice.Play_Sq_FisherBreathLong', SLOT_SFX);
			else
				ePawn.PlaySound(Sound'FisherVoice.Play_CO_LongBreath', SLOT_SFX);

			bIsPlaying = true;
		}
	}
	else
	{
		if (bIsPlaying)
		{
			if (!Level.bMultiplayerMap)
			{
				ePawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Tired', SLOT_Barks);
				ePawn.PlaySound(Sound'FisherVoice.Stop_Sq_FisherBreathLong', SLOT_SFX);
			}
			else
			{
				ePawn.PlaySound(Sound'FisherVoice.Stop_CO_LongBreath', SLOT_SFX);
			}
			bIsPlaying = false;
		}
	}
}

function float ArrivalSpeedApprox(float scale)
{
	return FMax(eGame.m_minInterpolSpeed * scale, VSize(ePawn.Velocity));
}

//
// Multiplayer AltCom stuff
//
event AltComReady(bool bPlaySound)
{
	//log(self @ "PlayAltComReady ready?" $ bAltComReady $ " Peer?" $ GetPeerEPC() @ EPlayerController(GetPeerEPC()).bAltComReady);
	// Whether that is a question or an answer, set my flag to say Go next time.
	bAltComReady = true;
	if (!bPlaySound)
		return;

	// Ask the question to the peer or answer
	if (!EPlayerController(GetPeerEPC()).bAltComReady)
		PlayAltComReadyQuestion();
	else
		PlayAltComReadyAnswer();
}
event AltComCancel(bool bPlaySound)
{
	if (bPlaySound && bAltComReady)
		ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Can', SLOT_Ambient);

	// Make sure to cancel
	bAltComReady = false;
}
event PlayAltComReadyQuestion()
{
	ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Act_Syn_A', SLOT_Ambient);
}
event PlayAltComReadyAnswer()
{
	ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Act_Syn_B', SLOT_Ambient);
}
event PlayAltComGo()
{
	ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Act_Syn_C', SLOT_Ambient);
}
event PlayAltComMove(bool forward, bool back, bool left, bool right, bool raise, bool lower, bool stop)
{
	if (forward)
		ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Mov_For', SLOT_Ambient);
	if (back)
		ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Bac', SLOT_Ambient);
	if (left)
		ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Lef', SLOT_Ambient);
	if (right)
		ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Rig', SLOT_Ambient);
	if (raise)
		ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Hig', SLOT_Ambient);
	if (lower)
		ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Low', SLOT_Ambient);
	if (stop)
		ePawn.PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Stp', SLOT_Ambient);
}

event NoGE();
event bool FeetLedge(vector locationEnd, rotator orientationEnd);
event bool WaistLedge(vector locationEnd, rotator orientationEnd);
event bool Ledge(vector locationEnd, rotator orientationEnd, int LType);
event bool HandOverHand(vector locationEnd, rotator orientationEnd);
event bool NarrowLadder(vector locationEnd, rotator orientationEnd, int NLType);
event bool TopNarrowLadder(vector locationEnd, rotator orientationEnd);
event bool Pipe(vector locationEnd, rotator orientationEnd);
event bool TopPipe(vector locationEnd, rotator orientationEnd);
event bool NarrowGap(vector locationEnd, rotator orientationEnd);
event bool ZipLine(vector locationEnd, rotator orientationEnd, int ZLType);
event bool Poutre(vector locationEnd, rotator orientationEnd, int PType);

event bool SetPause(BOOL bPause)
{
	if (bPause)
		ResetAllRumble();
	return Super.SetPause(bPause);
}

event bool PauseGame(bool bPause, optional bool bPauseAllSounds)
{
	if (bPause)
	{
		if (IsGamePaused())
		{
			return false;
		}

		PauseSound(bPauseAllSounds);
		ResetAllRumble();
	}
	else
	{
		if (!IsGamePaused())
		{
			return false;
		}

		ResumeSound(bPauseAllSounds);
	}

	return Level.Game.SetPause(bPause, self);
}

event bool PauseGameNotSound(bool bPause)
{
	if (bPause)
	{
		if (IsGamePaused())
		{
			return false;
		}
	}
	else
	{
		if (!IsGamePaused())
		{
			return false;
		}
	}

	return Level.Game.SetPause(bPause, self);
}

event bool IsGamePaused()
{
	return Level.Game.GetPause();
}

event QuitComputer();

function PostBeginPlay()
{
	//Init SubObject
	GoalList    = new class'ESList';
	ProfileList = new class'ESList';
	MISSION		= new class'EMissionManager';
	IManager	= new class'EInteractionManager';

	iGameOverMsg = -1;

	Super.PostBeginPlay();

	if (Level.Game.UseRumble)
	{
		Rumble = new class'ERumble';
		if (Rumble == None)
			Log("Cant create ERumble actor in %s" $ self);
		else
			Rumble.ownerCtrl = self;
	}

	m_camera = Spawn(class'EPlayerCam', self);
	m_camera.m_EPC = self;

	ProInteract = Spawn(class'EProMoveInteraction', self);

	if (EEV == None)
		EEV = new class'EEEV';

	playerInfo = new class'EPlayerInfo';
	bkplayerInfo = new class'EPlayerInfo';

	// Set current value to desired value from ini
	SetCameraFOV(self, DesiredFov);

	// add into pPlayerList; needed by AIController at object initialization
	UpdatePlayerList();
}

event PlayerGiven()
{
	if (Player == None)
		Log(self $ " Player shouldn't be None");


	// Give HUD after all epc and pawn setup and before InitialPattern
	myHUD = spawn(class'HUD', self);

}

event OnInventoryChanged()
{
	if (HandGun != None)
		AttachObject(HandGun, HandGun.AttachAwayTag, -1, 0);

	// Try to give one of the guns
	SelectWeapon();

	if (MainGun != None)
	{
		DoSheath();
	}

}
event Possess(Pawn aPawn)
{
	local int i, j, Index;

	// Get the EPawn
	ePawn = EPawn(aPawn);       // set our ePawn reference
	eGame = EchelonGameInfo(Level.Game);

	if (ePawn == none)
		Log("ECHELON--WARNING!!  Possessed Pawn NOT an ePawn!!");

	ePawn.Tag = 'ESam';			// set our pawn's tag


	MISSION.PreFillInventory(ePawn);

	// Joshua - Solo Elite
	if (Level.m_eMissionDifficulty == EMISSIONDIFFICULTY_ELITE)
	{
		bDisableCheat = true;
		CheatManager = None;
	}

	Super.Possess(aPawn);

	//
	// Init Inventory stuff
	//

	// Give Sam's Goggle
	Goggle = spawn(class'EGoggle', self);

	// Give knife
//	log("Possess'''''''''''''''''''''''''''''''''''''''''");
	Knife = spawn(class'EKnife', self);
	AttachObject(Knife, 'tagKnifeAway', -1, 0);

	// Set weapon
	MISSION.SetupPlayer(self);

	if (HandGun != None)
		AttachObject(HandGun, HandGun.AttachAwayTag, -1, 0);

	// Try to give one of the guns
	SelectWeapon();

	if (MainGun != None)
	{
		DoSheath();
	}

	// Init animation
	ePawn.PlayAnim(ePawn.AWait);

	// Init PlayerInfo Stuff (TEMP for debuging) (Yanick Mimee)
	/*if (playerInfo != None)
	{
		playerInfo.PlayerName = "ALAKAZOO_Profile";
		playerInfo.ControllerScheme = 1;
		playerInfo.Difficulty = 0;

		if (eGame != None)
		{
			if (eGame.bDemoMode)
				playerInfo.GameSave[0] = "LAST CHECKPOINT";
			else
				playerInfo.GameSave[0] = "";
		}

		playerInfo.GameSave[1] = "";
		playerInfo.GameSave[2] = "";
		playerInfo.MapCompleted = 22;
		iCheatMask = 1;
	}*/

	m_camera.m_prevTargetZ = ePawn.Location.Z + ePAwn.CollisionHeight;
}

function Destroyed()
{
	m_camera.Destroy();

	Super.Destroyed();
}

function SetCameraDead()
{
	m_camera.SetMode(ECM_Dead);
}

function PawnDied()
{
	// Set dead camera mode
//	log("pawndied");
	SetCameraDead();

	// Reset Interaction
	if (Interaction != None)
		Interaction.PostInteract(self);
	Interaction = None;

	// Make sure states process death before forcing change state
	ProcessPawnLostIt();

	bInTransition = true; //don't sheathweapon
	GotoState('s_Dead'); // can respawn
}
function ProcessPawnLostIt();

function EnterStartState()
{
	GotoState('s_PlayerWalking');
}

//
//	DDDD    EEEEE   BBBB    UU  U    GGGG            AAA    N   N   DDDD             CCCC   HH  H   EEEEE    AAA    TTTTT
//	DD DD   EE      BB  B   UU  U   GG              AA  A   NN  N   DD DD           CC      HH  H   EE      AA  A    TT
//	DD  D   EEEE    BBBB    UU  U   GG GG           AAAAA   N N N   DD  D           CC      HHHHH   EEEE    AAAAA    TT
//	DD DD   EE      BB  B   UU  U   GG  G           AA  A   N  NN   DD DD           CC      HH  H   EE      AA  A    TT
//	DDDD    EEEEE   BBBB    UUUUU    GGGG           AA  A   N   N   DDDD             CCCC   HH  H   EEEEE   AA  A    TT
//
function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	Canvas.SetDrawColor(255, 0, 0);
	Super.DisplayDebug(Canvas, YL, YPos);

	Canvas.DrawText("Target " $ m_TargetActor $ " ActiveView " $ GetEnum(enum'ePlayerView', m_eActiveView));
	YPos += YL;
	Canvas.SetPos(4, YPos);
	Canvas.DrawText("Camera state:" $ m_camera.GetStateName() $ " Mode:" $ GetEnum(enum'ECamMode', m_camera.m_camMode));
	YPos += YL;
	Canvas.SetPos(4, YPos);
	Canvas.DrawText
		("bInTransition:" @ bInTransition @
		"bInGunTransition:" @ bInGunTransition @
		"Interaction:" @ Interaction);
	YPos += YL;
	Canvas.SetPos(4, YPos);

	if (bDebugInput)
	{
		Canvas.DrawText
			("AFORWARD:" @ aForward @
			"ASTRAFE:" @ aStrafe @
			"ATURN:" @ aTurn @
			"ALOOKUP:" @ aLookUp);
		YPos += YL;
		Canvas.SetPos(4, YPos);
		Canvas.DrawText
			("BPRESSEDJUMP:" @ bPressedJump @
			"bFire:" @ bFire @ "aFire:" @ aFire @
			"bAltFire:" @ bAltFire @ "aAltFire:" @ aAltFire @
			"ePawn.bInterpolating:" @ ePawn.bInterpolating);
		YPos += YL;
		Canvas.DrawText("Buttons: bScope=" @ bScope @
			"bInteraction=" @ bInteraction @
			"bJump="	@ bJump @
			"bJumpHold=" @   bJumpHold @
			"bDPadUp=" @		bDPadUp @
			"bDPadDown=" @	bDPadDown @
			"bDPadLeft=" @	bDPadLeft @
			"bDPadRight=" @ bDPadRight @
			"bDuck=" @         bDuck @
			"bDuckHold=" @	   bDuckHold @
			"bFire=" @		   bFire @
			"bAltFire=" @	   bAltFire
			);

		Canvas.SetPos(4, YPos);
	}
}

event function DumpDebug()
{
	log("************** cont:" $ Self $ " " $ GetStateName() $ " pawn=" $ epawn $ " " $ epawn.GetStateName());
	log("Target " $ m_TargetActor $ " ActiveView " $ GetEnum(enum'ePlayerView', m_eActiveView));
	log("Camera state:" $ m_camera.GetStateName() $ " Mode:" $ GetEnum(enum'ECamMode', m_camera.m_camMode));
	log("bInTransition:" @ bInTransition @
		"bInGunTransition:" @ bInGunTransition @
		"Animatedgun:" @ AnimatedGun @
		"etransition:" @ etransition @
		"Interaction:" @ Interaction);
	log("AFORWARD:" @ aForward @
			"ASTRAFE:" @ aStrafe @
			"ATURN:" @ aTurn @
			"ALOOKUP:" @ aLookUp);
	log("BPRESSEDJUMP:" @ bPressedJump @
			"bFire:" @ bFire @ "aFire:" @ aFire @
			"bAltFire:" @ bAltFire @ "aAltFire:" @ aAltFire @
			"ePawn.bInterpolating:" @ ePawn.bInterpolating);
	log("Buttons: bScope=" @ bScope @
			"bInteraction=" @ bInteraction @
			"bJump="	@ bJump @
			"bJumpHold=" @   bJumpHold @
			"bDPadUp=" @		bDPadUp @
			"bDPadDown=" @	bDPadDown @
			"bDPadLeft=" @	bDPadLeft @
			"bDPadRight=" @ bDPadRight @
			"bDuck=" @         bDuck @
			"bDuckHold=" @	   bDuckHold @
			"bFire=" @		   bFire @
			"bAltFire=" @	   bAltFire
			);

}

exec function DumpEchelonControlState()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	log("************** " $ Self $ " *************");
	log("Scope      : " $ bScope);
	log("Interaction: " $ bInteraction);
	log("Jump       : " $ bJump);
	log("JumpHold   : " $ bJumpHold);
	log("PadUp      : " $ bDPadUp);
	log("DPadDown   : " $ bDPadDown);
	log("DPadLeft   : " $ bDPadLeft);
	log("DPadRight  : " $ bDPadRight);
}

//exec function TestLipsync()
//{
//	// If cheats are disabled, return
//	if (bDisableCheat)
//	{
//		return;
//	}
//	EchelonLevelInfo(Level).SendPatternEvent('Lipsync', 'PEDBegin');
//}

//exec function TestFacial()
//{
//	// If cheats are disabled, return
//	if (bDisableCheat)
//	{
//		return;
//	}
//
//	ePawn.Emotions.SetMood(RandRange(0, ePawn.Emotions.EMT_MAX), 255, 0.0f, 0.1f, 3.0f, true);
//}

exec function FreeCam()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	m_camera.m_freeCam = !m_camera.m_freeCam;
	m_camera.m_fixeCam = false;
}

exec function FixeCam()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	m_camera.m_fixeCam = !m_camera.m_fixeCam;
	m_camera.m_freeCam = false;
}

exec function SwitchMesh()
{
	local EchelonLevelInfo elevel;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	elevel = EchelonLevelInfo(Level);
	if (ePawn.Mesh != elevel.SamMesh && elevel.SamMesh != None)
		ePawn.SetMesh(elevel.SamMesh);
	else if (ePawn.Mesh  != elevel.SamMeshAlternate && elevel.SamMeshAlternate != None)
		ePawn.SetMesh(elevel.SamMeshAlternate);
}

exec function LightMeUp()
{
	local EFlashLight f;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	f = spawn(class'EFlashLight', self);
	ePawn.AttachToBone(f, ePawn.EyeBoneName);
	f.SetRelativeLocation(vect(2.5, 0, 0));
	f.SetRelativeRotation(rot(0, -16383, 0));
}

exec function Capture()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	Trigger(None, None, 'SAM_Captured');
}

exec function CaptEvent(float i)
{
	local name eventID;
	local float r;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	r = i;
	if (r == 0)
		r = FRand() * 4;
	if (r <= 1)
		eventID = 'sam_slap';
	else if (r <= 2)
		eventID = 'SAM_Grab';
	else if (r <= 3)
		eventID = 'SAM_Out';
	else
		eventID = 'SAM_In';
	Trigger(None, None, eventID);
}

exec function Electrocute()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ePawn.TakeDamage(0, ePawn, ePawn.Location, Vect(0, 0, 0), vect(0, 0, 0), DM_Electrocution);
}

exec function HS()
{
	local EGameplayObject G;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ForEach DynamicActors(class'EGameplayObject', G)
	{
		if (G.Base == None && !G.IsA('EInventoryItem') && G.bUsePhysic)
			G.SetPhysics(PHYS_Havok);
	}
}

exec function HI(float i)
{
	local EGameplayObject G;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ForEach DynamicActors(class'EGameplayObject', G)
	{
		if (G.Base == None && !G.IsA('EInventoryItem'))
			G.ApplyDamageImpulse(DM_None, 0, i * Vect(0, 0, 1), Vect(0, 0, 0));
	}
}

exec function Blast(float force)
{
	local EGameplayObject G;
	local bool  oldInvincible;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	oldInvincible = bInvincible;

	G = spawn(class'EGameplayObject', ePawn);
	G.ExplosionComponent = new class'ExplosionComponent';
	G.ExplosionComponent.Momentum = force;
	G.ExplosionComponent.ExplosionClass = None;

	bInvincible = true;
	G.Destructed();
	bInvincible = oldInvincible;
}

exec function edit()
{
	local actor e;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	e = m_targetActor;
	if (e == None)
	{
		log("Edit :: No actor to edit");
		return;
	}
	ConsoleCommand("EA Name=" $ e.name);
	Log("= edit actor " $ e $ " ==============================");
	Log("- State:	" @ e.GetStateName());
	Log("- Physics:	" @ e.Physics);
	Log("- Region:  " @ e.Region.Zone.Name);
	Log("- Stasis:  " @ e.bStasis);
}

exec function editGUI()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ConsoleCommand("EA TAG=GUI");
}

exec function HideNotes()
{
	local EHelpNote n;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ForEach AllActors(class'EHelpNote', n)
	{
		n.bHidden = !n.bHidden;
	}
}

exec function FreezePawns()
{
	local EPawn P;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ForEach DynamicActors(class'EPawn', P)
	{
		if (!P.bIsPlayerPawn)
			P.bDisableAI = true;
	}
}

exec function ListItem()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ListItemsNative();
}

exec function Invincible()
{
//	bInvincible = !bInvincible;

	local int i;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	for (i = 0; i < Level.Game.pPlayerList.Length; i++)
	{
		EPlayerController(Level.Game.pPlayerList[i]).bInvincible = !EPlayerController(Level.Game.pPlayerList[i]).bInvincible;
	}

	if (bInvincible)
		Pawn.Style = STY_Translucent;
	else
		Pawn.style = STY_Normal;
}

exec function Health()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	if (ePawn.Health > 0)
		ePawn.Health = ePawn.InitialHealth;
}

/*
exec function StopTimer()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	if (EMainHUD(MyHud).TimerView != None)
		EMainHUD(MyHud).TimerView.Disable('Tick');
}
*/

exec function Ammo()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	if (MainGun != None)
		MainGun.AmmoPool.ClipAmmo = MainGun.AmmoPool.ClipCapacity;
	if (HandGun != None)
		HandGun.AmmoPool.ClipAmmo = HandGun.AmmoPool.ClipCapacity;
}

exec function KillSam()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ePawn.TakeDamage(2000, ePawn, vect(0, 0, 0), vect(0, 0, 0), vect(0, 0, 0), DM_Crush);
}

exec function ReviveSam()
{
	// if cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ePawn.Health = ePawn.InitialHealth;
	ePawn.HavokReturnSkeletalActorToAnimationSystem(vect(0, 0, 0));
	m_camera.StopFixeTarget();
	m_camera.StopFixeLocation();
	GotoState('s_PlayerWalking');
	ePawn.GotoState('DefaultState');
	ePawn.SwitchAnims();
	iGameOverMsg = -1;
}

exec function KillTarget()
{
	// if cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	m_AttackTarget.TakeDamage(2000, ePawn, vect(0, 0, 0), vect(0, 0, 0), vect(0, 0, 0), DM_Crush);
}

exec function Rev(float i)
{
	local EAIPawn p;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ForEach DynamicActors(class'EAIPawn', p)
	{
		if (i == 0)
			p.TakeDamage(0, ePawn, p.Location, p.Location,  Vect(0, 0, 0), DM_Knock, EPawn.P_Head);
		else
			EAIController(p.Controller).Revive(ePawn);
	}
}

exec function KillAll(class<actor> aClass)
{
	local Actor A;

	// if cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	if (ClassIsChildOf(aClass, class'Pawn'))
	{
		KillAllPawns(class<Pawn>(aClass));
		return;
	}
	ForEach DynamicActors(class 'Actor', A)
		if (ClassIsChildOf(A.class, aClass))
			A.Destroy();
}

// Kill non-player pawns and their controllers
function KillAllPawns(class<Pawn> aClass)
{
	local Pawn P;

	// if cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	ForEach DynamicActors(class'Pawn', P)
		if (ClassIsChildOf(P.Class, aClass)
			&& !P.IsHumanControlled())
		{
			//P.TakeDamage(0, None, Vect(0, 0, 0), Vect(0, 0, 0), Vect(0, 0, 0), DM_Fire);
			P.TakeDamage(P.Health, None, Vect(0, 0, 0), Vect(0, 0, 0), Vect(0, 0, 0), DM_Crush);
			/*if (P.Controller != None)
				P.Controller.Destroy();
			P.Destroy();*/
		}
}

exec function KillPawns()
{
	// if cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	KillAllPawns(class'Pawn');
}

exec function Stealth()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	bDebugStealth = !bDebugStealth;
}
exec function ShowInput()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	bDebugInput = !bDebugInput;
}

exec function IM()
{
	local int i;

	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	Log("* IM [" $ IManager.Interactions.Length $ "]");
	for (i = 0; i < IManager.Interactions.Length; i++)
		Log("	" $ IManager.Interactions[i].name @ IManager.Interactions[i].iPriority);
}

exec function CamInfo()
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	log("*** CamInfo ************");
	log("State:" @ m_camera.GetStateName());
	log("Mode:" @ GetEnum(enum'ECamMode', m_camera.m_camMode));
	log("***********************");
}

exec function Miss(optional float i)
{
	// If cheats are disabled, return
	if (bDisableCheat)
	{
		return;
	}

	EndMission(i == 0, 4);
}
//
//	EEEEE   N   N   DDDD            DDDD     &&&     CCCC
//	EE      NN  N   DD DD           DD DD   && &&   CC
//	EEEE    N N N   DD  D           DD  D    &&&    CC
//	EE      N  NN   DD DD           DD DD   &  &&   CC
//	EEEEE   N   N   DDDD            DDDD     && &    CCCC
//
function SpawnHugeSplashUnderLeftFeet()
{
	//will spawn a splash under left feet (costly cpu function, use wisely!)
	//	log("SpawnSplashUnderLeftFeet");
	if (epawn != None)
		epawn.SpawnHugeSplashUnderLeftFeet();
}

function SpawnHugeSplashUnderRightFeet()
{
	//will spawn a splash under left feet (costly cpu function, use wisely!)
	//	log("SpawnSplashUnderLeftFeet");
	if (epawn != None)
		epawn.SpawnHugeSplashUnderRightFeet();
}

function SpawnSplashUnderLeftFeet()
{
	//will spawn a splash under left feet (costly cpu function, use wisely!)
	//	log("SpawnSplashUnderLeftFeet");
	if (epawn != None)
		epawn.SpawnSplashUnderLeftFeet();
}

function SpawnSplashUnderRightFeet()
{
	//will spawn a splash under right feet (costly cpu function, use wisely!)
	//	log("SpawnSplashUnderRightFeet");
	if (epawn != None)
		epawn.SpawnSplashUnderRightFeet();
}

function NotifyStartCrouch();
function NotifyEndCrouch();

function AdjustFirePos(out vector pos)
{
	// consider Pawn's velocity
	pos += (EPawn.Velocity * Level.m_dt);

	// consider Base's velocity
	if (EPawn.Base != None)
		pos += (EPawn.Base.Velocity * Level.m_dt);
}

event vector GetFireStart()
{
	local vector offset, startPos;
	offset.X = m_camera.GetCurrentDistance();

	// normal start pos
	startPos = ToWorld(offset);

	AdjustFirePos(startPos);

	return startPos;
}

//------------------------------------------------------------------------
// Description
//      Called in every frame so that the player can calculate the appropriate position
//      for the camera.
//------------------------------------------------------------------------
event PlayerCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation)
{
	local EMainGun		mainGun;

	if ((ViewTarget == None) || ViewTarget.bDeleteMe)
	{
		if ((ePawn != None) && !ePawn.bDeleteMe)
			SetViewTarget(ePawn);
		else
			SetViewTarget(self);
	}

	ViewActor = ViewTarget;

	// assign anyway
	CameraLocation = Location;
	CameraRotation = Rotation;

	// if in Followong mode, will overwrite Location and Rotation with camera values
	if (m_camera.CalcView(ViewTarget, CameraLocation, CameraRotation))
		m_lastLocationTick = Level.TimeSeconds;

	// will not be modified if not in sniper mode
	mainGun = EMainGun(ePawn.HandItem);
	if (mainGun != None && !bStopInput)
		mainGun.IsInScopeMode(CameraRotation);
}

exec function DisableHud()
{
	NotifyMenu(eMenuEvent_DisableHud);
}

exec function ShowInGameChat()
{
	NotifyMenu(eMenuEvent_ShowInGameChat);
}

exec function QuickInventory()
{
	if (Level.Pauser != None)
		return;
	if (MISSION.m_eMissionStatus != eMissionStatus_none)
		return;
	ProcessQuickInventory();
}

function ProcessQuickInventory()
{
	// Cancel altfiring
	if (ePawn.PressingAltFire())
		bAltFire = 0;

	// Inform menus
	Level.AddTotals(GST_numQuickInv, 1);
	NotifyMenu(eMenuEvent_QuickInventory);
}

exec function OpsatMenu()
{
	//Log("OpsatMenu");
	DumpDebug();
	if (Level.Pauser != None || bStripped || bPendingCamera)
		return;
	if (MISSION.m_eMissionStatus != eMissionStatus_none)
		return;
	if (!Goggle.CanToggle())
		return;
	ProcessOpsat();
}
function ProcessOpsat()
{
	// Inform menus

	Level.AddTotals(GST_numOpsatInv, 1);
	NotifyMenu(eMenuEvent_Opsat);
}

exec function PauseMenu()
{
	if (MISSION.m_eMissionStatus != eMissionStatus_none)
		return;
	if (!Goggle.CanToggle())
		return;

	ProcessPauseMenu();
}
function ProcessPauseMenu()
{
   // Inform menus
	Level.AddTotals(GST_numFullInv, 1);
	NotifyMenu(eMenuEvent_Pause);
}

exec function SideToWall()
{
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessSideToWall();
}
function ProcessSideToWall();

exec function Whistle()
{
	if (Level.Pauser != None || bStopInput || Level.bMultiplayerMap)
		return;
	if (ePawn.IsPlaying(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Whistle') || ePawn.IsPlaying(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Psst'))
		return;
	ProcessWhistle();
}
function ProcessWhistle()
{
	if (EchelonLevelInfo(Level).MusicObj != None && EchelonLevelInfo(Level).MusicObj.GetClosestDistance() <= 300.0f)
		ePawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Psst', SLOT_Interface, 0.0f, FADE_LINEAR, 70.0f);
	else
		ePawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Whistle', SLOT_Interface, 0.0f, FADE_LINEAR, 70.0f);

	ePawn.MakeNoise(GetSoundRad(70.0f), AI_HEAR_WHISTLE, ePawn.Location, ePawn);
	epawn.ValidateFacial(epawn.Emotions.EMT_Whistle, 0.0f);
}

exec function Fire(optional float F)
{
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessFire();
}
function ProcessFire()
{
	if (ePawn.HandItem == None || bInGunTransition)
		return;
	if (ePawn.HandItem == ActiveGun || !ePawn.HandItem.bIsProjectile)
		ePawn.HandItem.Use();
	else
		DiscardPickup(, true);
}

exec function AltFire(optional float F)
{
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessAltFire();
}
function ProcessAltFire()
{
	if (ePawn.HandItem == None || bInGunTransition)
		return;
	if (ePawn.HandItem == ActiveGun)
		ActiveGun.AltFire();
}

exec function SwitchHandness()
{
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessSwitchHandness();
}
function ProcessSwitchHandness(optional bool forceIt);

exec function Scope()
{
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessScope();
}
function ProcessScope();

exec function Interact()
{
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessInteract();
}
function ProcessInteract();

function SwitchEEV()
{
	if (Level.bMultiplayerMap)
		return;
	if (Level.Pauser != None || bStopInput)
		return;
	if (bInTransition || bInGunTransition || bStripped)
		return;
	if (!Goggle.CanToggle())
		return;
	ProcessEEV();
}
function ProcessEEV();
event ResetFOV();

function bool MayReload()
{
	return ActiveGun != None && ePawn.HandItem == ActiveGun && !bInGunTransition;
}

exec function Reload()
{
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessReload();
}
function ProcessReload()
{
	// Interact can call reload with a ActiveGun and no Interactions in the Mngr.
	if (MayReload())
	{
		Level.AddTotals(GST_numReload, 1);
		ActiveGun.Reload();
	}
}

function UsePalm(bool bUse)
{
//	Log("Global UsePalm" $ bUse $ " state" $ GetStateName());
	if (bUse)
	{
		bPendingCamera = true;
		GotoState('s_Camera');
	}
	else
		OnGroundScope();
}

event ReturnFromInteraction()
{
	GotoState('s_PlayerWalking');
}
// Grab - Force interrogating
event ShakeNpc();

function NotifyGrabColonel()
{
	if (epawn != None)
		epawn.m_GrabColonelNoiseTarget = 0.0f;
}

function NotifyDoorBashNoise()
{
	if (epawn != None)
		epawn.m_MirrorNoiseTarget = 0.0f;
}

function NotifyHandOnGun()
{
	SetHandIK(true);
}

function NotifyHandOffGun()
{
	SetHandIK(false);
}

function NotifyFiring()
{
	// Will always get here for mainGun
	if (ActiveGun != None)
	{
		RumbleVibrate(0.07, 0.75, 0.0);
		if (ActiveGun.eROFMode == ROF_Auto)
			RumbleShake(0.07, 0.5, 0.0);
		ePawn.Recoil(vector(Rotation), ActiveGun.RecoilStrength, ActiveGun.RecoilAngle,
									   ActiveGun.RecoilStartAlpha, ActiveGun.RecoilFadeIn, ActiveGun.RecoilFadeOut);
	}
}
event NotifyAltFiring()
{
	//log("NotifyAltFiring");
	RumbleShake(1.0, 1.0, -2.0);

	bInGunTransition = true;
	eTransition = PAWNTRANS_AltFiring;

	ePawn.AnimBlendParams(EPawn.ACTIONCHANNEL, 1.0f, 0.0f, 0.0f, ePawn.UpperBodyBoneName);
	ePawn.PlayAnim(GetRecoilAnim(), , 0.02f, EPawn.ACTIONCHANNEL);
}
function name GetRecoilAnim()
{
	return 'ShoGStSpFd2';
}

function NotifyReloading()
{
	//log("NotifyReloading");
	bInGunTransition = true;
	eTransition = PAWNTRANS_Reloading;

	ePawn.PlayReload(true);
}

event NotifySwitchItem(EInventoryItem newItem);

function NotifyGoggleActivated()
{
	//log("Global NotifyGoggleActivated" @ GetEnum(enum'ePlayerView', m_eActiveView) @ Goggle.HasAvailableCam());
	if (Goggle.HasAvailableCam())
		Goggle.SwitchCam(CAM_InOut);
	else
		UsePalm(false);
}

exec function SwitchROF()
{
	if (Level.Pauser != None || bStopInput)
		return;
	if (ePawn.HandItem != ActiveGun || bInGunTransition || bInTransition)
		return;
	if (ActiveGun != None)
	{
		ActiveGun.SwitchROF();
	}
}

exec function ZoomInOut()
{

	if (Level.Pauser != None || bStopInput)
		return;
	ProcessZoomInOut();
}
function ProcessZoomInOut();

exec function ZoomIn()
{
	if (bStopInput && bOverrideStopInput) // [jjtaoko]: Minimap mouse wheel zoom in/out
	{
		ProcessZoomIn();
		return;
	}
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessZoomIn();
}
function ProcessZoomIn()
{
	bMustZoomIn = true;
}

exec function ZoomOut()
{
	if (bStopInput && bOverrideStopInput) // [jjtaoko]: Minimap mouse wheel zoom in/out
	{
		ProcessZoomOut();
		return;
	}
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessZoomOut();
}
function ProcessZoomOut()
{
	bMustZoomOut = true;
}

exec function ZoomToggle()
{
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessZoomToggle();
}
function ProcessZoomToggle()
{
	SwitchEEV();
}

exec function SwitchCam()
{
//	log("SwitchCam " $ GetStateName());
	if (Level.Pauser != None || bStopInput)
		return;
	ProcessSwitchCam();
}
function ProcessSwitchCam()
{
//	log("ProcessSwitchCam " $ GetStateName());
	// In transition or no cams are available
	if (bInGunTransition || !Goggle.HasAvailableCam() || bStripped)
		return;
	// Already playing a goggle animation
	if (!Goggle.CanToggle())
		return;
	if (!Goggle.IsInCamMode())
		UsePalm(true);
	else
		Goggle.SwitchCam(CAM_InOut);
}

exec function SwitchHeadset(optional float i)
{
	if (Level.Pauser != None /*|| bStopInput*/ || IsInMainMenu())
		return;
	//LPS: PC version lets user switch visions in the ingame menus.
	//if (IsPendingOperation())
	//	return;
	ProcessHeadset(i);
}
function ProcessHeadSet(float i)
{
	// Quick switch goggle mode
	if (bInGunTransition || bStripped)
		return;
	Goggle.SwitchMode(i);
}

exec event bool SwitchAttachment()
{
	if (Level.Pauser != None)
		return false;
	if (Goggle.CanToggle() == false)
		return false;	//cannot switch attachment if the goggle animation is playing, causes visual glitch especially if mirror targeting
	if (ePawn.HandItem != ActiveGun || bInGunTransition || bInTransition || Level.bMultiplayerMap)
		return false;
	ProcessSwitchAttachment();
	return true;
}
function ProcessSwitchAttachment();

exec function Jump(optional float F)
{
	if (Level.Pauser != None || bStopInput)
	{
		return;
	}
	bPressedJump = true;
}

function GetRelativeLocationA(Vector Origin, Rotator InRotation, Vector Destination, out int relLocation, out float CosAngle)
{
	local vector direction;

	direction = Destination - Origin;

	GetRelativeLocation(direction, InRotation, relLocation, CosAngle);
}

function bool ToggleCinematic(EPattern CinematicPattern, bool bStart)
{
	// Make sure to never start a cinematic delayed
	if (iGameOverMsg != -1)
		return false;

	//Log("ToggleCinematic" @ bStart @ bInCinematic);
	if (bStart && !bInCinematic)
	{
		//EMainHUD(myHUD).SaveState();
		//myHUD.GoToState('s_Cinematic');

		bInCinematic	= true;

		SetCameraMode(CinematicPattern, 5/*REN_DynLight*/);
		SetCameraFOV(CinematicPattern, DesiredFOV);
		backupRotation	= Rotation;

		CurrentPattern	= CinematicPattern;

		// Reset input (move to function if needed)
		ProcessToggleCinematic();

		m_camera.GoToState('s_Fixed');
	}
	else if (!bStart && bInCinematic)
	{
		bInCinematic	= false;
		PopCamera(CinematicPattern);
		SetRotation(backupRotation);

		CurrentPattern	= None;

		m_camera.GoToState('s_Following');
	  //  myHUD.GotoState(EMainHUD(myHUD).RestoreState());
	}

	bStopInput = bInCinematic;
	return true;
}
function ProcessToggleCinematic()
{
	bFire = 0;
}

event EndMissionCoop(bool bMissionComplete, int iFailureType)
{
	EndMission(bMissionComplete, iFailureType);
}

//------------------------------------------------------------------------
// Description
//		Called as soon as a mission is game over/failed. No state changes
//------------------------------------------------------------------------
event EndMission(bool bMissionComplete, int iFailureType)
{
	// Stop player input
	bStopInput = true;

	//and reset rumbling on all pads
	ResetAllRumble();

	// Check if wouldn't be already in mission state
	// Or allow the same for timer
	if (iGameOverMsg != -1 && iGameOverMsg != iFailureType)
		return;

	if (MISSION.m_eMissionStatus == eMissionStatus_failed) // dont bother setting again if already failed
		return;

	// Sound Fade Out
	StartFadeOut(4.0f);

	// Extra stuff
	ProcessEndMission();

	// Set failure type
	iGameOverMsg = iFailureType;

	// Update mission status
	if (bMissionComplete && Pawn.Health > 0)
	{
		MISSION.m_eMissionStatus = eMissionStatus_success;
		MISSION.m_eMissionFailureReason = eMissionFailureReason_none; // Reset

	}
	else
	{
		MISSION.m_eMissionStatus = eMissionStatus_failed;
		switch (iFailureType)
		{
			default:
				MISSION.m_eMissionFailureReason = eMissionFailureReason_General;
				break;
		};
	}

	// Inform menus
	NotifyMenu(eMenuEvent_EndMission);
}

function ProcessEndMission();

//------------------------------------------------------------------------
//
// Description
//		Returns the position at which we are aiming.
//------------------------------------------------------------------------
function vector GetTargetPosition()
{
	local vector targetPos;

	targetPos = m_targetLocation;

	AdjustFirePos(targetPos);

	return targetPos;
}

//---------------------------------------[ Alain Turcotte @ 18 mai 2001 ]-
// Prototype		CheckForCrouch
//
// Description		Quick switch to Crouching / Uncrouching
//------------------------------------------------------------------------
function CheckForCrouch()
{
	if (bDuck > 0)
	{
		ePawn.bWantsToCrouch = !ePawn.bWantsToCrouch;
		Level.AddTotals(GST_numCrouch, 1);
		bDuck = 0;
	}
}

function bool SlowGunBack();

event function bool CanAccessQuick();

//------------------------------------------------------------------------
// Description
//		Catch all animEnd
//------------------------------------------------------------------------
function AnimEnd(int Channel)
{
	local float blendTime;
	//Log("AnimEnd" $ Channel $ " " $ ePawn.GetAnimName(EPawn.ACTIONCHANNEL) $ " " $ Epawn);

	// action channel ends
	if (Channel == EPawn.ACTIONCHANNEL)
	{
		if (!ePawn.IsAnimating(EPawn.ACTIONCHANNEL))
		{
			//Log("AnimEnd Resetting Channel=" $ EPawn.ACTIONCHANNEL $ " alpha" @ bIgnoreSwitchAnims);
			if (SlowGunBack())
				blendTime = 0.25;
			else
				blendTime = 0.25;
			ePawn.AnimBlendToAlpha(EPawn.ACTIONCHANNEL, 0, blendTime);
		}

		if (bInGunTransition)
		{
			//Log("AnimEnd EPawn.ACTIONCHANNEL .. not in scope transition anymore");
			bInGunTransition = false;
			if (eTransition != PAWNTRANS_None)
				ActiveGun.TransitionCallback(eTransition, false);
		}

		// If weapon in Reload state, will catch the AnimEnd
		if (ActiveGun != None && ePawn.HandItem == ActiveGun)
		{
			//log("Anim end 69");
			ActiveGun.AnimEnd(69);
		}
	}
	// Goggle stuff
	else if (Channel == EPawn.OBJECT_OVERRIDE_CHANNEL)
	{
		//Log("* * * * AnimEnd on OBJECT_OVERRIDE_CHANNEL");
		ePawn.AnimBlendToAlpha(EPawn.OBJECT_OVERRIDE_CHANNEL, 0, 0.20);
	}
}

//------------------------------------------------------------------------
// Description
//		Called from animations to perform action synch with anims
//------------------------------------------------------------------------
event NotifyAction();

//------------------------------------------------------------------------
// Description
//		Called just before a player falls from a high point
//------------------------------------------------------------------------
event MayFall()
{
	local int res;
	local vector Extent, StartPos, EndPos, HitLocation, HitNormal;
	local float extraF;
	local actor HitActor;

	// anti-shaking, anti-jesus and anti-wing-flapping patch
	extraF = 1.0;
	Extent.X = ePawn.CollisionRadius;
	Extent.Y = ePawn.CollisionRadius;
	Extent.Z = extraF;
	StartPos = ePawn.ToWorld(tmpVect(0, 0, -ePawn.CollisionHeight + extraF));
	EndPos = StartPos;
	EndPos.Z -= 10.0;
	HitActor = ePawn.Trace(HitLocation, HitNormal, EndPos, StartPos, Extent, , ETT_AsPlayer, true);
	if (HitActor != None)
		return;

	res = CheckFallGrab();
	if (res > 0)
	{
		ePawn.AnimBlendToAlpha(ePawn.ACTIONCHANNEL, 1.0, 0.1);

		if (res == 1)
			ePawn.PlayAnim('LedgStFlTl0', 1.0, , ePawn.ACTIONCHANNEL);
		else
			ePawn.PlayAnim('LedgStFlTr0', 1.0, , ePawn.ACTIONCHANNEL);
	}
	GotoState('s_PlayerJumping');
}

//-------------------------------[Francois Schelling - 14 June 2001]-----
//
//	Call this function to Add Transmission to communication boxe
//-----------------------------------------------------------------------
function SendTransmissionMessage(string TextData, EchelonEnums.eTransmissionType eType)
{
	//EMainHUD(myHUD).CommunicationBox.AddTransmission(self, eType, TextData, None);
}

//************************************************************************
//************************************************************************
//*********														   *******
//********					INVENTORY STUFF                         ******
//*********														   *******
//************************************************************************
//************************************************************************
function NotifyLostInventoryItem(EInventoryItem Item)
{
	if (Item == None)
		return;

	if (EWeapon(Item) == MainGun)
		MainGun = None;
	else if (EWeapon(Item) == HandGun)
		HandGun = None;

	if (EWeapon(Item) == ActiveGun)
		ActiveGun = None;
}

function bool CanSwitchToHandItem(EInventoryItem Item)
{
	return !bInGunTransition;
}

function bool CanSwitchGoggleManually();
function bool CanSwitchGoggleUp()
{
	return true;
}

event GoggleUp() // High
{
//   epawn.mIKEnable = epawn.mIKEnable + 1;

//    if (epawn.mIKEnable >= 2)
//    {
//        epawn.mIKEnable = 0;
//        Log("IK TOGGLE OFF");
//    }
//    else
//    {
//        Log("IK TOGGLE ON");
//    }

	Goggle.Up();
}
event GoggleDown() // Low
{
	//force the anim to blend out from here to match any arm pose Sam is having (instead of blending out at end of anim)
	ePawn.AnimBlendToAlpha(ePawn.OBJECT_OVERRIDE_CHANNEL, 0, 0.25);
	Goggle.Down();
}

function DiscardPickup(optional bool bSheathItem, optional bool bNoVelocity)
{
	local vector DropVel;

//	Log("* * DiscardPickup HAND=" $ ePawn.HandItem $ " in state " $ GetStateName() $ " Gun=" $ ActiveGun $ " SEL=" $ ePawn.FullInventory.GetSelectedItem() $ " Sheath:" $ bSheathItem);
	if (ePawn.HandItem == None)
		return;

	DropVel = ePawn.Velocity;
	if (!bNoVelocity)
		DropVel += ePawn.ToWorldDir(Vect(50, 50, 0));

	// If it's a simple g.o. so item can not be added to inventory
	if (!ePawn.HandItem.IsA('EInventoryItem'))
	{
		ePawn.SetBoneRotation('B R Hand', Rot(-2000, -8000, 0), , 10, 3, 1);
		ePawn.HandItem.Throw(self, DropVel);
	}
	else if (bSheathItem)
		SelectWeapon(, bSheathItem);

	AdjustHandItem(); //reset the hand

	epawn.ValidateFacial(epawn.Emotions.EMT_Drop, 0.0f);
}

//------------------------------------------------------------------------
// Description
//		Fall back on available weapon
//------------------------------------------------------------------------
event SelectWeapon(optional bool bForceHandGun, optional bool bChangeToNone)
{
	//Log("SelectWeapon ActiveGun[" $ ActiveGun $ "] HandItem[" $ ePawn.HandItem $ "]" $ "ChangeToNone:" $ bChangeToNone $ " in state " $ GetStateName() $ " ");

	// Force HandGun
	if (bForceHandGun && HandGun != None)
		ePawn.FullInventory.SetSelectedItem(HandGun);

	// Fallback to currently active gun
	else if (ActiveGun != None)
		ePawn.FullInventory.SetSelectedItem(ActiveGun);

	// Fallback to any available weapon
	else if (MainGun != None)
		ePawn.FullInventory.SetSelectedItem(MainGun);
	else if (HandGun != None)
		ePawn.FullInventory.SetSelectedItem(HandGun);
	else if (bChangeToNone)
		ePawn.FullInventory.UnEquipItem(ePawn.FullInventory.GetSelectedItem());
}

//------------------------------------------------------------------------
// Description
//		Do the actual handItem change, for egameplayobject
//------------------------------------------------------------------------
event ChangeHandObject(EGameplayObject Obj, optional bool bSheathItem)
{
	//Log(" * * * * CHangeHandObject to=" $ Obj $ " HAND=" $ ePawn.HandItem $ " SEL=" $ ePawn.FullInventory.GetSelectedItem() $ " in state " $ GetStateName() $ " ");

	// Do nothing for maingun and handgun
	if (Obj != MainGun && Obj != HandGun)
	{
		// if ePawn.HandItem != None .. maybe should drop it
		DiscardPickup(bSheathItem);

		ePawn.HandItem = Obj;
		if (Obj != None)
		{
			ChooseAttachTag(Obj);
//			AttachObject(Obj, 'tagF57', -1, 0);
		}
	}
	// Only notify inventory item if selecting a weapon
	else if (ePawn.HandItem != None && ePawn.HandItem.IsA('EInventoryItem'))
	{
		ePawn.HandItem = None;
	}

	// Set ActiveGun for any weapon coming in hands
	if (EWeapon(Obj) != None)
		ActiveGun = EWeapon(Obj);

	AdjustHandItem(); //will not adjust hand if object is hidden
	CheckHandObject();

	// Auto Switch to maingun
	if (Obj == None)
	{
		SelectWeapon();
	}

	NotifyMenu(eMenuEvent_WeaponChanged);
}

function CheckHandObject()
{
	if (EWeapon(ePawn.HandItem) != None)
	{
		// test case one or two handed weapon
		if (ePawn.HandItem.IsA('ETwoHandedWeapon'))
			ePawn.WeaponStance = 2;
		else
			ePawn.WeaponStance = 1;
	}
	else
		ePawn.WeaponStance = 0;

	//Log("@ calling switchanims" @ ePawn.WeaponStance @ epawn.handitem @ activegun);

	// call to set animations for each different character
	if (!bIgnoreSwitchAnims)
		ePawn.SwitchAnims();
}

//------------------------------------------------------------------------
//		Attach an object to a bone name
//------------------------------------------------------------------------
event AttachObject(EGameplayObject Obj, name AttachTag, optional INT inDummyAttachIndex, optional INT in_Channel, optional name DASource, optional name DATarget, optional name DATransition, optional Vector DATransitionRelPos, optional Rotator DATransitionRelRot)
{
	if (Obj == None)
		return;

	// Handle physic
	Obj.SetPhysics(PHYS_None);

//	Log("Attaching " $ Obj $ " to bone " $ AttachTag $ " of " $ ePawn $ " in state " $ GetStateName() $ " ");
	ePawn.AttachToBone(Obj, AttachTag, inDummyAttachIndex, in_Channel, DASource, DATarget, DATransition, DATransitionRelPos, DATransitionRelRot);
	Obj.SetRelativeLocation(Vect(0, 0, 0));
	Obj.SetRelativeRotation(Rot(0, 0, 0));
}

//------------------------------------------------------------------------
// Description
//		For sheath/draw animation, play returned anim inverted
//------------------------------------------------------------------------
function name GetWeaponAnimation()
{
	if (/*ActiveGun == None ||*/ ActiveGun.IsA('EOneHandedWeapon'))
	{
		if (!ePawn.bIsCrouched)
			return 'DrawStSpBg1';
		else
			return 'DrawCrSpBg1';
	}
	else
	{
		if (!ePawn.bIsCrouched)
			return 'DrawStSpBg2';
		else
			return 'DrawCrSpBg2';
	}
}

//------------------------------------------------------------------------
//		Restore back weapon in pawn's hands
//------------------------------------------------------------------------
function DrawWeapon(optional Name AnimName, optional bool bFullSkel, optional bool bForceHandGun, optional float tweenTime)
{
	local name BoneStart;
	//Log("* * * DrawWeapon handitem[" $ ePawn.HandItem $ "] activegun[" $ ActiveGun $ "]");

	// Select a weapon to draw
	DiscardPickup();
	SelectWeapon(bForceHandGun);

	bDrawWeapon = true;

	// Give default anim
	if (AnimName == '')
		AnimName = GetWeaponAnimation();

	bInGunTransition = true;
	eTransition = PAWNTRANS_Drawing;

	if (bFullSkel)
		BoneStart = '';
	else
		BoneStart = ePawn.UpperBodyBoneName;

	ePawn.BlendAnimOverCurrent(AnimName, 1, BoneStart, , tweenTime);
	epawn.AnimBlendParams(epawn.OBJECT_OVERRIDE_CHANNEL, 0.001f, 0.0f, 0.0f);
}

//------------------------------------------------------------------------
//		Send in hand weapon in pawn's back
//------------------------------------------------------------------------
function SheathWeapon(optional name AnimName, optional name BoneStart, optional bool bFullSkel, optional bool longblend)
{
	//Log("* * * SheathWeapon handitem[" $ ePawn.HandItem $ "] activeGun[" $ ActiveGun $ "] in state[" $ GetStateName() $ "]");

	bDrawWeapon = false;

	if (ActiveGun == None)
		Log("Trying to Sheath no active gun ..." @ ePawn.HandItem @ ActiveGun);

	else if (ActiveGun != ePawn.FullInventory.GetSelectedItem())
	{
		Log("ERROR: SheathWeapon called when ActiveGun not selected" @ ActiveGun @ ePawn.FullInventory.GetSelectedItem());
		//return; // so that we may call Sheath on a picked up main/hand gun
	}

	// Give default anim
	if (AnimName == '')
		AnimName = GetWeaponAnimation();

	bInGunTransition = true;
	eTransition = PAWNTRANS_Sheathing;

	if (bFullSkel)
		BoneStart = '';
	else if (BoneStart == '' || ePawn.bIsCrouched)
		BoneStart = ePawn.UpperBodyBoneName;

//sheathing a gun can be done by an animation that snaps the gun to a tag afterward (by a notify weapon)
//if it`s the case, AnimatedGun needs to be set to the gun that has to be animated
	if (AnimatedGun != None)
		Log("WARNING------- Gun " $ AnimatedGun $ " is animating and another animation is called throug gun " $ ActiveGun $ ". A sheath animation must be missing a notify.");
	AnimatedGun = ActiveGun;
	//use dummy attach to sheath weapon if any
	if ((ActiveGun.AttachDATag != '') && (epawn.GetNumDummyAttachs(AnimName) > 0))
	{
		AttachObject(ActiveGun, '', 0, epawn.ACTIONCHANNEL, ActiveGun.AttachTag, ActiveGun.AttachAwayTag, ActiveGun.AttachDATag, ActiveGun.AttachTransitionRelPos, ActiveGun.AttachTransitionRelRot);
	}
	if (longblend)
		ePawn.BlendAnimOverCurrent(AnimName, 1, BoneStart, , , , true, 0.5f);
	else
		ePawn.BlendAnimOverCurrent(AnimName, 1, BoneStart, , , , true, 0.2f);
	epawn.AnimBlendParams(epawn.OBJECT_OVERRIDE_CHANNEL, 0.001f, 0.0f, 0.0f);

	// Make sure gun is not in reload state here
	ActiveGun.TransitionCallback(PAWNTRANS_Sheathing, true);
}

// called from anim notify
function NotifyWeapon()
{
	//Log("NotifyWeapon [" @ bDrawWeapon $ "] in state[" $ GetStateName());
	if (bDrawWeapon)
		DoDrawW();
	else
		DoSheath();
}
function DoDrawW()
{
	//Log("DoDrawW [" @ ePawn.HandItem @ ActiveGun $ "] in state[" $ GetStateName() $ "]");
	// Grab start will call this .. do nothing if no weapon in hands
	if (ActiveGun == None)
		return;

	ActiveGun.InTargetingMode = true;

	ePawn.HandItem = ActiveGun;

	if (bLeftHandness && ePawn.IsMirrorAnim())
		AttachObject(ActiveGun, ActiveGun.AttachTagSwitch, -1, 0);
	else
	{
		if (ActiveGun.AttachDATag == '')
			AttachObject(ActiveGun, ActiveGun.AttachTag, -1, 0);
		else
			AttachObject(ActiveGun, '', 0, epawn.ACTIONCHANNEL, ActiveGun.AttachAwayTag, ActiveGun.AttachTag, ActiveGun.AttachDATag, ActiveGun.AttachTransitionRelPos, ActiveGun.AttachTransitionRelRot);
	}

	CheckHandObject();

	// Change camera?
	SwitchCameraMode();

	// Notify Weapon
	ActiveGun.TransitionCallback(PAWNTRANS_Drawing, true);
}
function DoSheath()
{
	//Log("DoSheathW [" @ ePawn.HandItem @ ActiveGun $ "] in state[" $ GetStateName() $ "]");
	// Grab release will call this .. do nothing if no weapon in hands

//sheathing a gun can be done by an animation that snaps the gun to a tag afterward (by a notify weapon)
//if it`s the case, AnimatedGun needs to be set to the gun that has to be animated
//Activegun can be null while a gun is animated to be sheathed
	if (AnimatedGun != None)
	{
		AttachObject(AnimatedGun, AnimatedGun.AttachAwayTag, -1, 0);
		AnimatedGun = None;
	}
	if (ActiveGun == None || (ePawn.HandItem != None && ActiveGun != ePawn.HandItem))
		return;

	ActiveGun.InTargetingMode = false;

	if (ActiveGun == MainGun || ActiveGun == HandGun)
		ePawn.HandItem = None;

	AttachObject(ActiveGun, ActiveGun.AttachAwayTag, -1, 0);
	CheckHandObject();

	// Notify Weapon
	ActiveGun.TransitionCallback(PAWNTRANS_Sheathing, false);
	eTransition = PAWNTRANS_None;
}

function NotifyKnife()
{
	//Log("NotifyKnife" @ bDrawKnife);

	//iugnore notify if stripped or level says not to draw it, he doesn't have the knife !
	if ((bStripped == false) && (Level.LevelSpecs == LSPECS_NORMAL))
	{
		if (bDrawKnife)
			DoDrawK();
		else
			DoSheathK();
	}
}
function DoDrawK()
{
	bDrawKnife = false;
	AttachObject(Knife, 'tagKnife', -1, 0);
	if (bFlipKnife)
	{
		// flip knife and change position because knife not exported with pivot in center of handle :o(
		Knife.SetRelativeRotation(rot(32768, 0, 0));
		Knife.SetRelativeLocation(vect(6, 0, 0));
	}
}
function DoSheathK()
{
//	log("DoSheathK''''''''''''''''''''''''''''''''''''''''''''''''''''''in state[" $ GetStateName() $ "]");
	AttachObject(Knife, 'tagKnifeAway', -1, 0);
}

function NotifySeringue()
{
	DoDrawSer();
}
function DoDrawSer()
{
	// take syringe
	ePawn.FullInventory.SetSelectedItem(ePawn.FullInventory.GetItemByClass('EReviveSyringe'));
}
function SwitchCameraMode();

// global.NotifyWeapon's are for reload
// see s_SwitchAttachment for switch
function NotifyWeapon1()
{
	ActiveGun.StepReload(1);
}
function NotifyWeapon2()
{
	ActiveGun.StepReload(2);
}
function NotifyWeapon3()
{
	ActiveGun.StepReload(3);
}
function NotifyWeapon4()
{
	ActiveGun.StepReload(4);
}

function bool CanPlayBoredSounds()
{
	return false;
}

// Toggle to prevent paying extra anim
function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
{
	//log("trigger " $ Other $ " " $ EventInstigator $ " " $ EventID $ " " $ GetStateName());
	switch (EventID)
	{
		case 'SAM_Captured':
			GotoState('s_HandCuffed');
			break;

		case 'SAM_Converse':
			ProcessConversation();
			break;

		case 'Sam_promove':
			GotoState(, 'MktPromove');//used by marketing for the promove

		default:
			SpecialWaitAnim = '';
			break;
	}
}
function ProcessConversation()
{
	GotoState('s_Conversation');
}

// Will change current state of the HUD to another state
event bool ChangeView(ePlayerView eNextPlayerView)
{

	if (IsActiveView(eNextPlayerView))
		return false;
	if (MISSION.m_eMissionStatus != eMissionStatus_none)
		return false;

//	log("ChangeView::m_eActiveView" @ GetEnum(enum'ePlayerView', m_eActiveView));
//	log("ChangeView::MISSION.m_eMissionStatus" @ GetEnum(enum'EMissionStatus', MISSION.m_eMissionStatus));

	m_eActiveView = eNextPlayerView;

	NotifyMenu(eMenuEvent_ViewChanged, m_eActiveView, 1);
	//log("ChangeView::m_eActiveView" @ GetEnum(enum'ePlayerView', m_eActiveView));
	return true;
}

// Restores HUD state to Normal view
event bool RestoreView(ePlayerView eFROMPlayerView)
{
	if (!IsActiveView(eFROMPlayerView))
		return false;

	ChangeView(ePlayerView_Normal);

	// Don't change back the view if we are not in a mission
	if (MISSION.m_eMissionStatus != eMissionStatus_none)
		return false;

	if (eFROMPlayerView != ePlayerView_TomoeNage)
		NotifyMenu(eMenuEvent_ViewChanged, eFROMPlayerView, 0);
	//log("RestoreView::m_eActiveView %i" @ GetEnum(enum'ePlayerView', m_eActiveView));
	return true;
}

event bool IsActiveView(ePlayerView eNextPlayerView)
{
	return m_eActiveView == eNextPlayerView;
}

//-----
// END
//-----

//************************************************************************
//************************************************************************
//*********														   *******
//********					      STATES                            ******
//*********														   *******
//************************************************************************
//************************************************************************

function ResetGrabAnim(vector localSpeed)
{
	if (localSpeed.X > 0.0)
	{
		ePawn.PlayAnim(ePawn.ABlendGrab.m_backward, , 0.05, 0, true);
		m_AttackTarget.PlayAnim(m_AttackTarget.ABlendGrab.m_backward, , 0.05, 0, true);
	}
	else
	{
		ePawn.PlayAnim(ePawn.ABlendGrab.m_backward, , 0.05, 0);
		m_AttackTarget.PlayAnim(m_AttackTarget.ABlendGrab.m_backward, , 0.05, 0);
	}
}

function ForceGrabTargPos()
{
	m_AttackTarget.SetRelativeLocation(vect(0, 0, 0));
	m_AttackTarget.SetRelativeRotation(rot(0, 0, 0));
}

// ----------------------------------------------------------------------
// state s_Grab
// ----------------------------------------------------------------------
state s_Grab
{
	Ignores MayReload, ProcessSwitchCam;

	function BeginState()
	{
		local vector EndPos, offset;
		m_GECanGoForward = false; // used when in label begin
		bInGrabPut = false;
		if (!m_GrabTargeting)
		{
			if (GrabThruActor != None)
				Level.AddTotals(GST_numGrabTru, 1);
			else
				Level.AddTotals(GST_numGrab, 1);
			m_didSpecialTrans = false;
			m_AttackTarget.Controller.GoTostate('s_Grabbed');
			EAIController(m_AttackTarget.Controller).LinkedPlayer = self;
			if (GrabThruActor != None)
				m_AttackTarget.SetTimer(0.9, false); // set timer longer than normal grab
			bInTransition = true;

			ePawn.UnCrouch(false);
			ePawn.bWantsToCrouch = false;

			offset = Normal(ePawn.Location - m_AttackTarget.Location);
			EndPos = m_AttackTarget.Location + offset * (m_AttackTarget.CollisionRadius + ePawn.CollisionRadius + 2.0);
			offset.Z = 0;

			ePawn.m_orientationStart	= ePawn.Rotation;
			ePawn.m_orientationEnd		= Rotator(-offset);
			ePawn.m_locationStart		= ePawn.Location;
			ePawn.m_locationEnd			= EndPos;

		}
		else
		{
			// reset the anims for syncro
			ResetGrabAnim(ePawn.ToLocalDir(ePawn.Velocity));
		}

		m_camera.SetMode(ECM_Grab);
		m_GrabTargeting = false;
		m_SMInTrans = false;

		//set a satisfied mood on Sam's face

		/////////E3 Lipsynch test
//		m_AttackTarget.BlendAnimOverCurrent('talk_prince', 1, m_AttackTarget.HeadBoneName, 1.0f, 0.0, m_AttackTarget.LIPSYNCHCHANNEL, false, 0, true);
		/////////E3 Lipsynch test end
		ePawn.bEyeAnimation = false;
		JumpLabelPrivate = '';
	}

	function EndState()
	{
//		log("Endstate grab");
		m_GECanGoForward = false; // used when in label begin
		bInGrabPut = false;
		GrabThruActor = None;
		GrabThruActor2 = None;
		bNoLedgePush = false;
		bInProMove = false;

		if (!m_GrabTargeting)
		{
			if (m_AttackTarget != None)
			{
				m_AttackTarget.SetStepDamping(0.0);
			}

			ePawn.SetStepDamping(0.0);

			bInTransition = false;
			bNoLedgePush = false;
			DoSheathK();

			if ((ePawn.Health <= 0) || ePawn.bWantsElec)
			{
				if (Level.bMultiplayerMap)
				{
					// If the player is dead and we are in a coop map, knock the NPC out in case he is out of his navmesh.
					if (m_AttackTarget != None)
					{
						m_AttackTarget.SetBase(None);
						m_AttackTarget.TakeDamage(1000, None, Vect(0, 0, 0), Vect(0, 0, 0), Vect(0, 0, 0), DM_Crush);
						m_AttackTarget = None;
					}
				}
				else
				{
					KillPawnSpeed();
					m_AttackTarget.Controller.GotoState(, 'FinishAlone');
				}
			}
			else if (m_AttackTarget != None)
			{
				m_AttackTarget.SetBase(None);
				if (JumpLabel != 'FromGrab')
					m_AttackTarget = None;
			}
		}
		m_SMInTrans = false;
		ePawn.bEyeAnimation = true;
		SetTimer(0.f, false);    // reset timer for this state

		//take off our stripped anim if any
		ePawn.AnimBlendToAlpha(ePawn.ACTIONCHANNEL, 0, 0.10);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_GRABCOLONEL, epawn.BITOP_CLEAR);
		epawn.m_GrabColonelNoiseTarget = 0.0f;
	}

	event StepDampingChanged()
	{
		if (m_AttackTarget != None)
			m_AttackTarget.SetStepDamping(ePawn.GetStepDamping());
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		local bool bTalking;
		if (m_AttackTarget != None && m_AttackTarget.Interaction != None)
			bTalking = m_AttackTarget.Interaction.GetStateName() == 's_NpcTalking';
			// Case 1 : When not conversating, any of these interactions are available
			// Case 2 : Target interaction is always valid (talking or not talking)
		if ((!bTalking &&
			 (IntObj.class.name == 'ERetinalScannerInteraction'	 ||
			  IntObj.class.name == 'EForceComputerInteraction'	||
			  IntObj.class.name == 'ECoopRetinalScannerInt'))	||
			(IntObj.Owner == m_AttackTarget))
		{
			return !bInTransition && ePawn.Physics != PHYS_Falling;
		}
		else
		{
			return false;
		}
	}

	function bool CanInteract()
	{
		return ((ePawn.Physics != PHYS_Falling) && (!bInGunTransition));
	}

	function bool SetPawnRotation(float rotSpeed, float deltatime)
	{
		local rotator newRot;
		local vector pushingDir;

		pushingDir = GetPushingDir();
		if (VSize(pushingDir) > 0.0)
		{
			if (!epawn.bStrafeback)
				newRot.Yaw = 32768;
			newRot.Yaw += Rotation.Yaw + Rotator(pushingDir).Yaw;
			return ePawn.RotateTowardsRotator(newRot, rotSpeed / 0.5, 0.5);
		}
		return true;
	}

	function ProcessFire()
	{
		if (!bInGunTransition && !bInTransition && ePawn.Physics != PHYS_Falling)
		{
			bInTransition = true;
			if (EchelonLevelInfo(Level).SamsAttacksNeverKill) // special global falgs that prevents killing NPCs
				GotoState(, 'ReleaseKnock');
			else
				GotoState(, 'Push');
		}
	}

	function ProcessAltFire()
	{
		if (!bInGunTransition && !bInTransition && ePawn.Physics != PHYS_Falling)
		{
			bInTransition = true;
			if (m_AttackTarget.bKnockKills) // always kill NPCs flaged bKnockKills=True
				GoToState(, 'Push');
			else
				GoToState(, 'ReleaseKnock');
		}
	}

	function ProcessScope()
	{
		if ((AnimatedGun != None) || bInGunTransition || bStripped || bInTransition || HandGun == None || ePawn.Physics == PHYS_Falling)
			return;

		m_GrabTargeting = true;
		GotoState('s_GrabTargeting');
	}

	event MayFall()
	{
		if (!bInTransition && ShouldReleaseNPC())
		{
			CheckFallGrab();
			GotoState(, 'Falling');
		}
		else
		{
			ePawn.Acceleration = vect(0, 0, 0);
			ePawn.SetPhysics(PHYS_Falling);
		}
	}

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		return true;
	}

	function SetPawnAccel(vector X, float accel)
	{
		local rotator targetRot;
		local vector NewAccel;
		local float l_dot;

		if (IsPushing())
		{
			targetRot = Rotation + Rotator(GetPushingDir());
			targetRot.Pitch = 0;
			targetRot.Roll = 0;
			l_dot = X dot Vector(targetRot);
			if (l_dot > 0.5)
				NewAccel = X;
			else if (l_dot < -0.7f)
			{
				epawn.bStrafeback = true;
				NewAccel = X;
				NewAccel.x *= -1;
				NewAccel.y *= -1;
			}
		}
		NewAccel.Z          = 0;
		ePawn.Acceleration  = NewAccel;
		ePawn.Acceleration *= accel;
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, NewAccel, targetDir, localSpeed, extent;
		local float dist, totRadius;

//		log("Grab " $ m_AttackTarget $ " " $ m_AttackTarget.GetStateName() $ " " $ m_SMInTrans $ " " $ bInTransition $ " " $ bNoLedgePush $ " " $ m_GECanGoForward $ " " $ bInGrabPut $ " " $ bInProMove $ " " $ ePawn.Physics);
		if (m_AttackTarget == None)
		{
			GoToState('s_PlayerWalking');
			return;
		}

		if (m_SMInTrans && m_AttackTarget != None && m_AttackTarget.GetStateName() == 's_Grabbed')
		{
			m_AttackTarget.SetPhysics(PHYS_None);
			m_AttackTarget.Velocity = vect(0, 0, 0);
			m_AttackTarget.Acceleration = vect(0, 0, 0);
			if (!m_didSpecialTrans)
				m_AttackTarget.RotateTowardsRotator(ePawn.m_orientationEnd, 70000);
			targetDir.Z = ePawn.Location.Z - m_AttackTarget.Location.Z;
			dist = FMin(Abs(targetDir.Z), 90.0f * DeltaTime);
			if (dist > 0.001)
			{
				// bring up to proper height
				m_AttackTarget.Move(Normal(targetDir) * dist);
			}
			if (m_didSpecialTrans)
			{
				targetDir = ePawn.Location - m_AttackTarget.Location;
				targetDir.Z = 0;
				m_AttackTarget.RotateTowardsRotator(Rotator(-targetDir), 50000);
				ePawn.RotateTowardsRotator(Rotator(-targetDir), 50000);
				totRadius = ePawn.CollisionRadius + m_AttackTarget.CollisionRadius + 2.0;
				if (VSize(targetDir) > (totRadius + 0.1))
				{
					dist = FMin(VSize(targetDir) - totRadius, 90.0f * DeltaTime);
					// Sam cant make it to destination so bring NPC closer
					m_AttackTarget.Move(Normal(targetDir) * dist);
				}
				if (VSize(targetDir) < (totRadius - 0.1))
				{
					dist = FMin(totRadius - VSize(targetDir), 90.0f * DeltaTime);
					// Sam cant make it to destination so bring NPC closer
					m_AttackTarget.Move(Normal(-targetDir) * dist);
				}
			}
		}

		// if Npc is on fire
		if (m_AttackTarget != None && m_AttackTarget.Base == ePawn && m_AttackTarget.IsBodyEffected())
		{
			m_AttackTarget.AttenuateEffect(0.8);
			ePawn.TakeDamage(0, None, Vect(0, 0, 0), Vect(0, 0, 0), Vect(0, 0, 0), DM_Fire);
		}

		// If npc dies while being grabbed
		// but not when being pushed
		if (m_AttackTarget != None && m_AttackTarget.GetStateName() != 's_Grabbed' && (!(bInTransition && bNoLedgePush) || m_GECanGoForward))
		{
			GoToState(, 'ReleaseDead');
			bInTransition = true;
			m_AttackTarget = None;
			return;
		}

		if (bInGrabPut)
		{
			KillPawnSpeed();
			ePawn.GroundSpeed = 0.0;
			extent = ePawn.GetExtent();
			extent.Z -= ePawn.CollisionRadius * 0.5; // avoid 45 degree slopes
			if (!ePawn.FastPointCheck(ePawn.ToWorld(tmpvect(-(ePawn.CollisionRadius * 0.5), 0, ePawn.CollisionRadius * 0.5)), extent, ETT_AsPlayer, true))
			{
				ePawn.Move(Vector(ePawn.Rotation) * (60.0 * DeltaTime)); // move backward a little
			}
		}

		if (bInTransition || bInProMove || ePawn.Physics == PHYS_Falling)
			return;

		ForceGrabTargPos();

		GetAxes(ePawn.Rotation, X, Y, Z);

		epawn.bStrafeback = false;

		// Update acceleration.
		SetPawnAccel(-X, eGame.m_onGroundAccel);
		SetPawnRotation(40000, DeltaTime);
		// For GameplayObject detection, always keep Npc Velocity in synch with player
		m_AttackTarget.Velocity = ePawn.Velocity;

		if (IsPushing())
			ePawn.GroundSpeed = m_speedGrab;
		else
			ePawn.GroundSpeed = 0.0;

		if (VSize(ePawn.Velocity) > 0)
		{
			if (bStripped)
				ePawn.AnimBlendToAlpha(ePawn.ACTIONCHANNEL, 0, 0.0);
			localSpeed = ePawn.ToLocalDir(ePawn.Velocity);
			if (localSpeed.X > 0.0)
			{
				ePawn.LoopAnimOnly(ePawn.ABlendGrab.m_backward, , 0.05, true);
				m_AttackTarget.LoopAnimOnly(m_AttackTarget.ABlendGrab.m_backward, , 0.05, true);
			}
			else
			{
				ePawn.LoopAnimOnly(ePawn.ABlendGrab.m_backward, , 0.05);
				m_AttackTarget.LoopAnimOnly(m_AttackTarget.ABlendGrab.m_backward, , 0.05);
			}
		}
		else
		{
			if (bStripped)
			{
				ePawn.AnimBlendToAlpha(ePawn.ACTIONCHANNEL, 1, 0.0);
				if (ePawn.GetAnimName() == ePawn.ABlendGrab.m_backward)
					epawn.FadeAnim(epawn.BASEMOVEMENTCHANNEL, epawn.TRANSITIONCHANNEL, 1.0f, 0.2, true);
				ePawn.LoopAnim(ePawn.AGrabWait, , 0.1);
			}
			else
				ePawn.LoopAnimOnly(ePawn.AGrabWait, , 0.2);
			m_AttackTarget.LoopAnimOnly(m_AttackTarget.AGrabWait, , 0.2);
		}
	}

	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		// Make sure to catch the global msg
		Global.Trigger(Other, EventInstigator, EventID);
		if (Interaction != None)
			Interaction.PostInteract(self);
	}

	function float GetPushAnimTime()
	{
		local vector HitLocation, HitNormal, TraceStart, TraceEnd, Extent;
		local float delayTakeDamage;

		delayTakeDamage = m_AttackTarget.GetAnimTime('grabstalpu0') * 0.95; // by default, play almost full anim

		TraceStart = ePawn.Location;
		TraceEnd = ePawn.ToWorld(vect(200, 0, 0));
		Extent = ePawn.GetExtent();
		Extent.Z *= 0.8;

		if (ePawn.Trace(HitLocation, HitNormal, TraceEnd, TraceStart, Extent, , ETT_AsPlayer) != None)
		{
			// if obstacle in front, play until hit obstacle
			delayTakeDamage *= 0.2 + (VSize(HitLocation - TraceStart) / 200.0) * 0.7;
		}
		else
		{
			// random variation
			delayTakeDamage *= 0.85 + FRand() * 0.15;
		}

		SetTimer(delayTakeDamage, false);

		if (ePawn.FastPointCheck(ePawn.ToWorld(tmpVect(ePawn.CollisionRadius * 2.0, 0, 0)), Extent, ETT_AsPlayer))
			return 0.95;
		else
			return 0.65; // obstacle in front
	}

	function Timer()
	{
		if (m_AttackTarget != None)
			m_AttackTarget.TakeDamage(2000, ePawn, m_AttackTarget.Location, ePawn.Velocity, ePawn.Velocity, DM_None, EPawn.P_Head);
	}

	event NotifyAction()
	{
		if (m_AttackTarget != None)
			m_AttackTarget.TakeDamage(m_AttackTarget.health / 2.0, ePawn, m_AttackTarget.Location, ePawn.Velocity, ePawn.Velocity, DM_Knock, EPawn.P_Head);
	}

	function NotifyWeapon1()
	{
		if (GrabThruActor != None)
			GrabThruActor.TakeDamage(6, ePawn, ePawn.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Crush); // needs to be 6 instead of 5 to prevent floating point precision problems
		if (GrabThruActor2 != None)
			GrabThruActor2.TakeDamage(6, ePawn, ePawn.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Crush);
	}

	function ProcessConversation()
	{
		JumpLabelPrivate = 'Conversation';
		GotoState(, 'ReleaseKnock');
	}
	function ShakeNpc()
	{
		// Don't do the shake unless the other one has ended.  Prevent getting stuck w/ bInProMove=true
		if (!bInProMove)
			GotoState(, 'ForceInterrogate');
	}

	function bool SafeCheckStrippedGrap()
	{
		if (ePawn.HasAnim('Lc11GrabStAlBg4_nude'))
			return true;

		log("***************************************************************************************** ");
		log("*** ERROR s_Grab Specify the proper animation set package in the level info. Missing  Lc11GrabStAlBg4_nude  *** ");
		log("***************************************************************************************** ");
	}

Falling:
//	log("Falling");
	KillPawnSpeed();
	DoSheath();
	DoSheathK();
	if (m_AttackTarget.Interaction != none)
		ENpcZoneInteraction(m_AttackTarget.Interaction).ResetInert();
	if (m_AttackTarget.bKnockKills)
		m_AttackTarget.TakeDamage(2000, ePawn, m_AttackTarget.Location, ePawn.Velocity, Vector(ePawn.Rotation) * 2000.0, DM_Crush);
	else
		m_AttackTarget.TakeDamage(m_AttackTarget.health / 2.0, ePawn, m_AttackTarget.Location, ePawn.Velocity, Vector(ePawn.Rotation) * 2000.0, DM_Knock, EPawn.P_Head);
//	m_AttackTarget.Controller.GoTostate(, 'Fall');
	GoTostate('s_PlayerJumping');

Begin:
	m_GECanGoForward = true;
	bNoLedgePush = true;
	m_AttackTarget.ResetAllAnimChannels();
	m_AttackTarget.DropDummyAttachItems();
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Linear);
	m_SMInTrans = true;
	if (GrabThruActor != None)
		GrabThruActor.ColFlagNPC = ECF_None;
	if (GrabThruActor2 != None)
		GrabThruActor2.ColFlagNPC = ECF_None;
	if (ePawn.bIsCrouched)
		MoveToDestination(200.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(200.0, true, ePawn.AWalk);
	ePawn.SetRotation(ePawn.m_orientationEnd);
	m_AttackTarget.SetRotation(ePawn.m_orientationEnd);
	KillPawnSpeed();
	m_didSpecialTrans = true;
	ePawn.SetPhysics(PHYS_Walking);
	DiscardPickup();
	if (bStripped == false)
		bDrawKnife = true;	//no knife when stripped !
	ePawn.SwitchAnims();
	if (GrabThruActor != None)
	{
		ePawn.PlayAnimOnly('GrabMdTwBg4', , 0.1);
		m_AttackTarget.PlayAnimOnly('grabsttwbg0', , 0.1);
	}
	else
	{
		ePawn.PlayAnimOnly(ePawn.AGrabStart, , 0.1);
		m_AttackTarget.PlayAnimOnly(m_AttackTarget.AGrabStart, , 0.1);
	}
	RumbleShake(2.0, 0.2, -0.2);
	if (GrabThruActor != None)
		RumbleVibrate(2.0, 0.2, -0.2);
	// Force uncrouch without collision
	m_AttackTarget.SetCollisionSize(m_AttackTarget.StandRadius, m_AttackTarget.StandHeight);
	m_AttackTarget.bWantsToCrouch = false;
	m_AttackTarget.PrePivot = vect(0, 0, 0);
	if (!m_AttackTarget.HandItem.IsA('EWeapon'))
		m_AttackTarget.DropAllItems(); // at mid anim
	Sleep(ePawn.GetAnimTime(ePawn.AGrabStart) * 0.5);
	m_AttackTarget.DropAllItems(); // at mid anim
	RumbleShake(2.0, 0.2, -0.2);
	if (GrabThruActor != None)
		RumbleVibrate(2.0, 0.5, -0.5);
	FinishAnim();
	if (bStripped)
	{
		if (SafeCheckStrippedGrap())
		{
			//done, when Sam is stripped, he needs to set his hand accordingly using the same old pose
			ePawn.BlendAnimOverCurrent('Lc11GrabStAlBg4_nude',
										1.0f, /*blendalpha*/
				'B R Clavicle', /*from bone*/
										1, /*rate*/
										0.0f, /*tween*/
				epawn.ACTIONCHANNEL,
										false, /*backward*/
				0.15f, /*blendtime*/
										false, /*loops ?*/
				0.0f /*pause at this frame*/
										);

		}
	}
	Sleep(0.15);//give time to hand to place itself
	m_AttackTarget.FinishGrabbing(ePawn);
	m_AttackTarget.bCollides = true;
	m_SMInTrans = false;
	bInTransition = false;
	bNoLedgePush = false;
	m_GECanGoForward = false;
	Stop;

ForceInterrogate:
	//Don't shake Npc if already shaking him
	if (IsAlphaAnimated(EPawn.ACTIONCHANNEL))
		Stop;

	bInProMove = true;
	KillPawnSpeed();

	ePawn.BlendAnimOverCurrent(ePawn.AGrabSqeeze, 1.0, /*'B Spine'  ePawn.UpperBodyBoneName*/, , 0.05, epawn.ACTIONCHANNEL);
	m_AttackTarget.BlendAnimOverCurrent(m_AttackTarget.AGrabSqeeze, 1.0, /*'B Spine' ePawn.UpperBodyBoneName*/, , 0.05);
	RumbleShake(1.0, 0.15, -2.0);
	if (bStripped)
	{
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_GRABCOLONEL, epawn.BITOP_OREQUAL);
		epawn.m_GrabColonelNoiseTarget = 1.0f;
	}
	FinishAnim(EPawn.ACTIONCHANNEL); //must wait because if Sam walks with NPC while interrogate, causes interpenetrations
	ePawn.AnimBlendToAlpha(ePawn.ACTIONCHANNEL, 0, 0.2);
	if (bStripped)
	{
		if (SafeCheckStrippedGrap())
		{
			//done, when Sam is stripped, he needs to set his hand accordingly using the same old pose
			ePawn.BlendAnimOverCurrent('Lc11GrabStAlBg4_nude',
				1.0f, /*blendalpha*/
				'B R Clavicle', /*from bone*/
				1, /*rate*/
				0.0f, /*tween*/
				epawn.TRANSITIONCHANNEL,
				false, /*backward*/
				0.0f, /*blendtime*/
				false, /*loops ?*/
				0.0f /*pause at this frame*/
				);

		}
	}
	epawn.m_GrabColonelNoiseTarget = 0.0f; //will clearNOISEMOTION_GRABCOLONEL
	bInProMove = false;
	Stop;

ReleaseDead:
	bNoLedgePush = true;
	m_GECanGoForward = false;
	KillPawnSpeed();
	ePawn.WeaponStance = 0;
	ePawn.SwitchAnims();
	ePawn.PlayWait(0, 0.3);
	Sleep(0.3);
	ForceGunAway(true);
	bInTransition = false;
	bNoLedgePush = false;
	GoToState('s_PlayerWalking');

//will release the body but go in the fist person targeting mode
ReleaseDeadTargeting:
	bNoLedgePush = true;
	m_GECanGoForward = false;
	KillPawnSpeed();
	bInTransition = false;
	bNoLedgePush = false;
	GoToState('s_FirstPersonTargeting');

ReleaseKnock:

	bInTransition = true;
	bNoLedgePush = true;
	m_GECanGoForward = true; //if npc dies while choking him, must satisfy condition to get out of here
	if (m_AttackTarget.Interaction != none)
		ENpcZoneInteraction(m_AttackTarget.Interaction).ResetInert();
	KillPawnSpeed();
	if (m_AttackTarget.bInexperienced)
		m_AttackTarget.PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Gra_Thr', SLOT_Barks);
	else
		m_AttackTarget.PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Gra_Thr', SLOT_Barks);
	bDrawWeapon = false;
	ePawn.PlayAnimOnly('grabstkobg4');
	m_AttackTarget.PlayAnimOnly('grabstkobgk');
	bInGrabPut = true;
	FinishAnim();
	RumbleVibrate(1.0, 0.3, -0.5);
	bInGrabPut = false;
	// Make sure to not enter here if wanna go in specific state
	if ((bAltFire != 0 || bFire != 0) &&
		JumpLabelPrivate == '')
	{
		JumpLabel = 'FromGrab';
		m_AttackTarget.BodyFallType = BF_None;
		m_GECanGoForward = false;
		GoToState('s_Carry');
	}
	else
	{
		m_GECanGoForward = false;
		m_AttackTarget.TakeDamage(m_AttackTarget.health / 2.0, ePawn, m_AttackTarget.Location, ePawn.Velocity, Vector(ePawn.Rotation) * 2000.0, DM_Knock, EPawn.P_Head);
		ePawn.PlayAnimOnly('GrabStKoEd4');
		FinishAnim();
		m_AttackTarget.BodyFallType = BF_Quiet;
		if (JumpLabelPrivate == 'Conversation')
			Global.ProcessConversation();
		else
			GoToState('s_PlayerWalking');
	}

Push:
	bInTransition = true;
	bNoLedgePush = true;
	if (m_AttackTarget.Interaction != none)
		ENpcZoneInteraction(m_AttackTarget.Interaction).ResetInert();
	KillPawnSpeed();
	m_camera.SetMode(ECM_Walking);

	ePawn.PlayAnimOnly('grabstpubg4');
	m_AttackTarget.PlayAnimOnly('grabstalpu0');
	m_SMTemp = GetPushAnimTime();
	bDrawKnife = false;
	RumbleVibrate(1.0, 0.15, 0.0);
	if (m_SMTemp < 0.9)
	{
		// push the NPC
		m_AttackTarget.ApplyHavokImpulse(0, ePawn.ToWorldDir(vect(5000.0, 0, 10000.0)));
	}
	Sleep(m_SMTemp * ePawn.GetAnimTime('grabstpubg4') * 0.55);
	RumbleShake(0.5, 0.4, -2.0);
	if (m_SMTemp < 0.9)
	{
		// push the NPC again...
		m_AttackTarget.ApplyHavokImpulse(0, ePawn.ToWorldDir(vect(5000.0, 0, 25000.0)));
	}
	Sleep(m_SMTemp * ePawn.GetAnimTime('grabstpubg4') * 0.45);
	if (m_SMTemp > 0.9)
	{
		ePawn.PlayAnimOnly('grabstpued4');
		m_AttackTarget.BodyFallType = BF_None;
		FinishAnim();
	}
	else
	{
		// push the NPC some more...
		m_AttackTarget.BodyFallType = BF_Speed;
		m_AttackTarget.ApplyHavokImpulse(0, ePawn.ToWorldDir(vect(5000.0, 0, 10000.0)));
	}
	bInTransition = false;
	bNoLedgePush = false;
	GoToState('s_PlayerWalking');

RetinalScan:
	m_camera.SetMode(ECM_HSphere);

	bInTransition = true;
	bInProMove = false;
	KillPawnSpeed();

	// Animate pawns towards InteractLocation
	ePawn.LoopAnimOnly(ePawn.ABlendGrab.m_backward, , 0.05, true);
	m_AttackTarget.LoopAnimOnly(m_AttackTarget.ABlendGrab.m_backward, , 0.05, true);

	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(200.0, true);

	ePawn.SetPhysics(PHYS_Walking);

	ePawn.PlayAnimOnly(ePawn.AGrabRetinalStart, , 0.1);
//	log("RetinalScan " $ m_AttackTarget);
	m_AttackTarget.PlayAnimOnly(m_AttackTarget.AGrabRetinalStart, , 0.1);
	FinishAnim();

	// Interact after grab start animation
	Interaction.Interact(m_AttackTarget.Controller);

	ePawn.LoopAnimOnly(ePawn.AGrabRetinalWait, , 0.1);
	m_AttackTarget.LoopAnimOnly(m_AttackTarget.AGrabRetinalWait, , 0.1);
	Stop;

RetinalEnd:
	ePawn.PlayAnimOnly(ePawn.AGrabRetinalEnd, , 0.1);
	m_AttackTarget.PlayAnimOnly(m_AttackTarget.AGrabRetinalEnd, , 0.1);
	FinishAnim();

	bInTransition = false;
	m_camera.SetMode(ECM_Grab);

	if (JumpLabel != '')
		Goto(JumpLabel);
	Stop;
FromFP:
	Stop;
}

state s_GrabTargeting
{
	Ignores MayReload, ProcessSwitchCam;

	function BeginState()
	{
		Level.AddTotals(GST_numGrabTargeting, 1);
		FastIKFade();
		m_useTarget = true;
		ePawn.MovementRatio = 0;
		ePawn.SoundWalkingRatio = 0;
		ePawn.Acceleration = vect(0, 0, 0);
		m_camera.SetMode(ECM_GrabFP);

		// Prevents looping hold animation
		ePawn.AnimBlendToAlpha(ePawn.REFPOSECHANNEL, 0, 0.10);

		ResetGrabAnim(ePawn.ToLocalDir(ePawn.Velocity));

		bDrawKnife = false;
		SelectWeapon(true);
		ePawn.WeaponStance = 1;
		ePawn.SwitchAnims();
		DrawWeapon();
		ChangeView(ePlayerView_Targeting);
		bInGunTransition = false;
	}

	event StepDampingChanged()
	{
		if (m_AttackTarget != None)
			m_AttackTarget.SetStepDamping(ePawn.GetStepDamping());
	}

	function EndState()
	{
		bInTransition = false;
		m_useTarget = false;
		RestoreView(ePlayerView_Targeting);
		ePawn.AnimBlendToAlpha(ePawn.BLENDMOVEMENTCHANNEL, 0, 0.10);

		if (m_AttackTarget != None)
			m_AttackTarget.SetStepDamping(0.0);
		ePawn.SetStepDamping(0.0);

		// If Sam dies, release Npc
		if ((ePawn.Health <= 0) || ePawn.bWantsElec)
		{
			if (Level.bMultiplayerMap)
			{
				// If the player is dead and we are in a coop map, knock the NPC out in case he is out of his navmesh.
				if (m_AttackTarget != None)
				{
					m_AttackTarget.SetBase(None);
					m_AttackTarget.TakeDamage(1000, None, Vect(0, 0, 0), Vect(0, 0, 0), Vect(0, 0, 0), DM_Crush);
					m_AttackTarget = None;
				}
			}
			else
			{
				KillPawnSpeed();
				m_AttackTarget.Controller.GotoState(, 'FinishAlone');
			}
		}
		epawn.m_GunupNoiseTarget = 0.0f;
	}

	function CheckWallInFrontForGunUp(float deltatime)
	{
		local vector HitLocation, HitNormal, from, to;
		local bool l_wallinfront;

		if ((ActiveGun == None) || (ActiveGun != HandGun))
		{
			epawn.m_GunupNoiseTarget = 0.0f;
			return;
		}

		GunUpTimer -= deltatime;
		if (GunUpTimer < 0)
		{
			GunUpTimer = 0.1 + (FRand() * 0.2);//updates every 0.1 to 0.3 secs
			if (epawn.IsMirrorAnim())
				from = ePawn.ToWorld(vect(20.0, -20.0, 40.0));
			else
				from = ePawn.ToWorld(vect(20.0, 20.0, 40.0));
			to = from + ePawn.ToWorldDir(vect(60, 0, 0));
			l_wallinfront = (ePawn.Trace(HitLocation, HitNormal, to, from, vect(0, 0, 0), , ETT_AsPlayer, true) != None);
			if (l_wallinfront)
			{
				ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_GUNUP_GRAB, epawn.BITOP_OREQUAL);
				epawn.m_GunupNoiseTarget = 1.0f;
			}
			else
				epawn.m_GunupNoiseTarget = 0.0f;
		}
	}

	function ReduceCameraSpeed(out float turnMul)
	{
		turnMul = m_turnMul;
	}

	function ProcessScope()
	{
		if ((ePawn.Physics == PHYS_Falling) || bInGunTransition || (AnimatedGun != None) || ePawn.IsAnimating(EPawn.ACTIONCHANNEL))
			return;

		GoToState(, 'UnAim');
	}

	function ProcessFire()
	{
		if (ePawn.Physics != PHYS_Falling)
			Global.ProcessFire();
	}

	event MayFall()
	{
		if (!bInTransition && ShouldReleaseNPC())
		{
			CheckFallGrab();
			GotoState('s_Grab', 'Falling');
		}
		else
		{
			ePawn.Acceleration = vect(0, 0, 0);
			ePawn.SetPhysics(PHYS_Falling);
		}
	}

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		return true;
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, NewAccel;
		local float pushingForce;

		pushingForce = GetPushingForce();

		// if Npc is on fire
		if (m_AttackTarget != None && m_AttackTarget.Base == ePawn && m_AttackTarget.IsBodyEffected())
		{
			m_AttackTarget.AttenuateEffect(0.8);
			ePawn.TakeDamage(0, None, Vect(0, 0, 0), Vect(0, 0, 0), Vect(0, 0, 0), DM_Fire);
		}

		// If npc dies while being grabbed
		if (m_AttackTarget != None && m_AttackTarget.GetStateName() != 's_Grabbed')
		{
			GoToState('s_Grab', 'ReleaseDeadTargeting');
			bInTransition = true;
			ForceGunAway(true);
			m_AttackTarget = None;
			return;
		}

		if (ePawn.Physics == PHYS_Falling)
			return;

		if (bInGunTransition && ((ePawn.Rotation.yaw & 65535) != (Rotation.yaw & 65535)))
			return;

		if (bInTransition)
			return;

		ForceGrabTargPos();

		GetAxes(Rotation, X, Y, Z);

		// Update acceleration.
		NewAccel            = aForward * X + aStrafe * Y;
		NewAccel.Z          = 0;
		ePawn.Acceleration  = NewAccel;
		ePawn.Acceleration *= eGame.m_onGroundAccel;
		// For GameplayObject detection, always keep Npc Velocity in synch with player
		m_AttackTarget.Velocity = ePawn.Velocity;

		ePawn.AimAt(AAHOH, Vector(Rotation), Vector(ePawn.Rotation), 0, 0, -30, 40);

		if (pushingForce > eGame.m_gentleForce)
		{
			ePawn.GroundSpeed = pushingForce * m_speedGrabFP;
			ePawn.MovementRatio = VSize(ePawn.Velocity / m_speedGrabFP);
			m_AttackTarget.MovementRatio = ePawn.MovementRatio;
			ePawn.PlayMove(ePawn.ABlendGrab, Rotation, ePawn.Velocity, 0.1, true, true, true);
			m_AttackTarget.PlayMove(m_AttackTarget.ABlendGrab, Rotation, ePawn.Velocity, 0.1, true, true, true);
		}
		else
		{
			ePawn.GroundSpeed = 0.0;
			ePawn.MovementRatio = 0.0;
			ePawn.SoundWalkingRatio = 0;
			m_AttackTarget.MovementRatio = 0.0;
			ePawn.LoopAnimOnly('grabstalnt1', , 0.2);
			m_AttackTarget.LoopAnimOnly(m_AttackTarget.AGrabWait, , 0.2);
		}

		//ugly fix but don't do the noise if drawingf the weapon
		if (bInGunTransition || (ePawn.GetAnimName(EPawn.ACTIONCHANNEL) == 'GrabStAlSw1'))
		{
			if (epawn.IsAnimPastFrame(EPawn.ACTIONCHANNEL, 0.65) && (ePawn.IsAnimBackward(EPawn.ACTIONCHANNEL) == false))
				CheckWallInFrontForGunUp(DeltaTime);
			else
				epawn.m_GunupNoiseTarget = 0.0f;
		}
		else
			CheckWallInFrontForGunUp(DeltaTime);
	}

	function NotifyFiring()
	{
		RumbleVibrate(0.07, 0.75, 0.0);
		if (bInGunTransition || (ePawn.GetAnimName(EPawn.ACTIONCHANNEL) != 'GrabStAlFr1'))
		{
			if (epawn.IsAnimating(EPawn.ACTIONCHANNEL))
				ePawn.BlendAnimOverCurrent('GrabStAlFr1', 1, ePawn.UpperBodyBoneName, /*rate*/, 0.2, /*channel*/, /*backward*/, 0.0);//need tweening for quick firing while draw weapon
			else
				ePawn.BlendAnimOverCurrent('GrabStAlFr1', 1, ePawn.UpperBodyBoneName, /*rate*/, 0.05);//need tweening for quick firing while draw weapon
		}
		else
			ePawn.BlendAnimOverCurrent('GrabStAlFr1', 1, ePawn.UpperBodyBoneName, /*rate*/, 0.0);//need tweening for quick firing while draw weapon
	}

	function name GetWeaponAnimation()
	{
		return 'GrabStAlSw1';
	}

UnAim:
	bInTransition = true;
	bDrawKnife = true;
	bDrawWeapon = false;
	ePawn.WeaponStance = 0;
	ePawn.SwitchAnims();
	SheathWeapon();
	GoToState('s_Grab', 'FromFP');
}

// ----------------------------------------------------------------------
// state s_Carry
// ----------------------------------------------------------------------
state s_Carry
{
	Ignores Fire, ProcessSwitchCam;

	function BeginState()
	{
		Level.AddTotals(GST_numCarry, 1);
		bInGrabPut = false;
		m_SMInTrans = false;
		DiscardPickup();
		bInTransition = true;
		JumpLabelPrivate = '';
		m_camera.SetMode(ECM_CarryCr);

		if (!Level.bMultiplayerMap)
			ePawn.AddSoundRequest(Sound'FisherVoice.Play_Random_SamCarryBody', SLOT_SFX, 1.25f);
		else
			ePawn.AddSoundRequest(Sound'FisherVoice.Play_random_CO_Car', SLOT_SFX, 1.25f);

		ePawn.SoundWalkingRatio = 0.45;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH_NOARMS, epawn.BITOP_OREQUAL);
		SetFeetIK(true);
	}

	function EndState()
	{
		bInGrabPut = false;
		bNoLedgePush = false;

		// If Sam dies, release Npc
		if ((ePawn.Health <= 0) || ePawn.bWantsElec)
		{
			if (!ePawn.bIsCrouched)
				NpcSetup(true);
			else
				NpcSetup(true);
		}

		m_AttackTarget = None;
		ElapsedActionTime = 0.0f;
		if (bIsPlaying)
		{
			if (!Level.bMultiplayerMap)
			{
				ePawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Tired', SLOT_Barks);
				ePawn.PlaySound(Sound'FisherVoice.Stop_Sq_FisherBreathLong', SLOT_SFX);
			}
			else
			{
				ePawn.PlaySound(Sound'FisherVoice.Stop_CO_LongBreath', SLOT_SFX);
			}
			bIsPlaying = false;
		}
		ePawn.SetPhysics(PHYS_Walking);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH_NOARMS, epawn.BITOP_CLEAR);
		SetFeetIK(false);
		epawn.mbSkipHipAdj = false;
	}

	event MayFall()
	{
		if (!bInTransition && ShouldReleaseNPC())
		{
			CheckFallGrab();
			GotoState(, 'Falling');
		}
		else
		{
			ePawn.Acceleration = vect(0, 0, 0);
			ePawn.SetPhysics(PHYS_Falling);
		}
	}

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		return true;
	}

	function bool CanInteract()
	{
		return !bInTransition;
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		// Allow only opendoor
		return	IntObj.class.name == 'EDoorInteraction' ||
				IntObj.class.name == 'ESlidingDoorInteraction' ||
				IntObj.class.name == 'EDetachInteraction' ||
				IntObj.class.name == 'ETriggerInteraction' ||
				(IsCarryingOtomo() && IntObj.class.name == 'EChargeInteraction');
	}

	function bool IsCarryingOtomo()
	{
		return m_AttackTarget != None &&
			   m_AttackTarget.Interaction != None  &&
			   m_AttackTarget.Interaction.IsA('EOtomoInteraction');
	}

	function ProcessScope()
	{
		// Otomo special case, no quick drop
		if (IsCarryingOtomo())
			return;
		if (!bInTransition && ePawn.Physics != PHYS_Falling)
		{
			bGenericAttack = true; // take gun out after droping
			GotoState(, 'QuickDrop');
		}
	}

	function ProcessInteract()
	{
		// Otomo special case, no quick drop
		if (IsCarryingOtomo())
			return;
		if (!bInTransition && ePawn.Physics != PHYS_Falling)
			GoToState(, 'Drop');
	}

	function ProcessAltFire()
	{
		// Otomo special case, no quick drop
		if (IsCarryingOtomo())
			return;
		if (!bInTransition && ePawn.Physics != PHYS_Falling)
			GoToState(, 'Drop');
	}

	function ProcessConversation()
	{
		JumpLabelPrivate = 'Conversation';
		GotoState(, 'QuickDrop');
	}

	function PlayerTick(float deltaTime)
	{
		Super.PlayerTick(DeltaTime);
		HandleBreathSounds(deltaTime);
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, targetDir, movement, extent;
		local float tweenTime;
		local bool wasCrouch;

//		log("grab:" $ bInGrabPut $ " trans:" $ m_SMInTrans $ " int:" $ Interaction $ " inttrans:" $ bInTransition $ " vel=" $ ePawn.Velocity $ " acc:" $ eGame.m_onGroundAccel $ " push:" $ IsPushingGentle() $ " grnd:" $ ePawn.GroundSpeed $ " speedcar:" $ ePawn.GroundSpeed);

		if (bInGrabPut)
		{
			KillPawnSpeed();
			ePawn.GroundSpeed = 0.0;
			extent = ePawn.GetExtent();
			extent.Z -= ePawn.CollisionRadius * 0.5; // avoid 45 degree slopes
			if (!ePawn.FastPointCheck(ePawn.ToWorld(tmpvect(ePawn.CollisionRadius, 0, ePawn.CollisionRadius * 0.5)), extent, ETT_AsPlayer, true))
			{
				ePawn.Move(Vector(ePawn.Rotation) * (-70.0 * DeltaTime)); // move backward a little
				if (!ePawn.FastPointCheck(ePawn.ToWorld(tmpvect(-4, 0, 0)), ePawn.GetExtent() + vect(0, 0, -4), ETT_AsPlayer, true))
				{
					LetGoNPC();
					GotoState(, 'Finish');
				}
			}
		}

		if (m_SMInTrans)
		{
			m_AttackTarget.RollPawn(0);
			targetDir = ePawn.Location - m_AttackTarget.Location;
			if (ePawn.bIsCrouched)
				targetDir.Z += ePawn.StandHeight - ePawn.CrouchHeight;
			if (VSize(targetDir) > 0.1)
			{
				movement = Normal(targetDir) * (60.0 * DeltaTime);
				if (VSize(movement) > VSize(targetDir))
					movement = Normal(movement) * VSize(targetDir);

				m_AttackTarget.Move(movement);
			}
		}

		// if Npc is on fire
		if (m_AttackTarget != None && m_AttackTarget.Base == ePawn && m_AttackTarget.IsBodyEffected())
		{
			m_AttackTarget.AttenuateEffect(0.8);
			ePawn.TakeDamage(0, None, Vect(0, 0, 0), Vect(0, 0, 0), Vect(0, 0, 0), DM_Fire);
		}

		// Possible that Interaction is a pick lock
		// So process input to Interaction
		if (Interaction != None)
			Interaction.ProcessAxis(self, aForward, aStrafe, aTurn, aLookUp);

		if (bInTransition)
			return;

		GetAxes(ePawn.Rotation, X, Y, Z);

		// Update acceleration.
		SetPawnAccel(X, eGame.m_onGroundAccel);
		SetPawnRotation(40000, DeltaTime);
		// For GameplayObject detection, always keep Npc Velocity in synch with player
		m_AttackTarget.Velocity = ePawn.Velocity;

		if (bDuck > 0)
		{
			ePawn.bWantsToCrouch = !ePawn.bWantsToCrouch;
			bDuck = 0;
			if (VSize(ePawn.Velocity) == 0)
			{
				if (ePawn.bIsCrouched)
					GoToState(, 'UnCrouch');
				else
					GoToState(, 'Crouch');
				return;
			}
		}

		if (ePawn.bIsCrouched)
			m_camera.SetMode(ECM_CarryCr);
		else
			m_camera.SetMode(ECM_Carry);

		if (IsPushingGentle())
		{
			if (ePawn.bIsCrouched)
				ePawn.GroundSpeed = m_speedCarry * 0.8;
			else
				ePawn.GroundSpeed = m_speedCarry;
		}
		else
		{
			ePawn.GroundSpeed = 0.0;
		}

		wasCrouch = ePawn.GetAnimName() == 'CaryCrAlFd0' || ePawn.GetAnimName() == 'CaryCrAlNt0';
		if (!wasCrouch && ePawn.bIsCrouched || wasCrouch && !ePawn.bIsCrouched)
			tweenTime = 0.3;
		else
			tweenTime = 0.15;

		if (VSize(ePawn.Velocity) > 0)
		{
			epawn.ValidateFeetIK(true);
			if (ePawn.bIsCrouched)
				ePawn.LoopAnimOnly('CaryCrAlFd0', , tweenTime);
			else
				ePawn.LoopAnimOnly('CaryStAlFd0', , tweenTime);
		}
		else
		{
			epawn.ValidateFeetIK(false);
			ePawn.PauseAnim(0, true);
			//if (ePawn.bIsCrouched)
			//	ePawn.LoopAnimOnly('CaryCrAlNt0', , tweenTime);
			//else
			//	ePawn.LoopAnimOnly('CaryStAlNt0', , tweenTime);
		}


		if (bPressedJump && !IsCarryingOtomo())
		{
			bInTransition = true;
			bGenericAttack = false; // dont take gun out after droping
			GotoState(, 'QuickDrop');
		}
	}

	function NpcSetup(bool quick)
	{
		local vector DropPos;
		local vector Impulse;

		bInTransition = true;
		KillPawnSpeed();
		ePawn.DetachFromBone(m_AttackTarget);
		m_AttackTarget.SetCollision(false);
		m_AttackTarget.bCollides = false;

		if (quick)
		{
			m_AttackTarget.ApplyDamageImpulse(DM_Knock, ePawn.P_Head, ePawn.ToWorldDir(vect(0, -1, 2)) * 2000.0, vect(0, 0, 0));
			m_AttackTarget.SetBase(None);
			m_AttackTarget.SetPhysics(PHYS_None);
			if (m_AttackTarget.Controller != None)
				m_AttackTarget.Controller.GoTostate('s_Unconscious');

			if (m_AttackTarget.Health > 0)
				m_AttackTarget.GoTostate('s_Unconscious');
			else
				m_AttackTarget.GoTostate('s_Dying');
		}
		else
		{
			DropPos = ePawn.Location;
			if (ePawn.bIsCrouched)
				DropPos.Z += (ePawn.StandHeight - ePawn.CrouchHeight);
			m_AttackTarget.SetLocation(DropPos);
			m_AttackTarget.SetRotation(ePawn.Rotation);
			// Make sur the NPC stays attached to Sam during DropDown anim. (for movers)
			m_AttackTarget.SetBase(ePawn);
			m_AttackTarget.SetPhysics(PHYS_None);
			m_AttackTarget.Velocity = vect(0, 0, 0);
		}

		if (m_AttackTarget.Interaction != none)
			ENpcZoneInteraction(m_AttackTarget.Interaction).ResetInert();
	}

	function LetGoNPC()
	{
		if (m_AttackTarget.Controller != None)
			m_AttackTarget.Controller.GoTostate('s_Unconscious');

		if (m_AttackTarget.Health > 0)
			m_AttackTarget.GoTostate('s_Unconscious');
		else
			m_AttackTarget.GoTostate('s_Dying');
	}

	function NotifyAction()
	{
		// On wall
		if (IsCarryingOtomo())
		{
			if (ePawn.HandItem != None)
				ePawn.HandItem.GotoState('s_PawnPlacement', 'PlaceOnWall');
		}

		// open door interaction
		else if (Interaction != None)
			Interaction.Interact(self);
	}
	function NotifyUnHideItem()
	{
		// Unhide item in hand from animation
		ePawn.HandItem.bHidden = false;
	}

	// Door pick stuff
	function ReturnFromInteraction()
	{
		bInTransition = false;
	}
	event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		returnValue = Super.KeyEvent(Key, Action, Delta, iKey);

		// Prevent
		if (Interaction != None && Level.Pauser == None)
			returnValue = Interaction.KeyEvent(Key, Action, Delta, iKey);

		return returnValue;
	}
	function bool CheckStuckDrop(float frontVal)
	{
		return (!ePawn.FastPointCheck(ePawn.ToWorld(tmpvect(frontVal, 0, 0)), ePawn.GetExtent(), ETT_AsPlayer, true));
	}

Falling:
	NpcSetup(true);
	bInTransition = false;
	GoTostate('s_PlayerJumping');

QuickDrop:
	bInTransition = true;
	bNoLedgePush = true;
	KillPawnSpeed();

	m_AttackTarget.BodyFallType = BF_Medium;

	if (!ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('CaryStAlQk0', , 0.1);
	else
		ePawn.PlayAnimOnly('CaryCrAlQk0', , 0.1);

	Sleep(ePawn.GetAnimTime('CaryCrAlQk0') * 0.4);
	RumbleShake(1.0, 0.4, -0.8);
	NpcSetup(true);


	//m_AttackTarget.bWasCarried = true;
	if (ActiveGun != None)
		Sleep(ePawn.GetAnimTime('CaryCrAlQk0') * 0.4);
	else
		FinishAnim();
	bInTransition = false;
	bNoLedgePush = false;
	// if ActiveGun, go in targeting mode automatically
	if (JumpLabelPrivate == 'Conversation')
		Global.ProcessConversation();
	else if (ActiveGun != None && !bStripped && bGenericAttack)
		OnGroundScope();
	else
		GotoState('s_PlayerWalking');
	Stop;

Drop:
	bInTransition = true;
	bNoLedgePush = true;
	KillPawnSpeed();
	m_camera.SetMode(ECM_CarryCr);
	if (!ePawn.bIsCrouched)
	{
		ePawn.PlayAnimOnly('CaryStAlBg0', 1.0, 0.1, true);
		FinishAnim();
	}
	ePawn.PlayAnimOnly('CaryCrAlDn0', , 0.1);
	Sleep(0.1);
	RumbleVibrate(2.0, 0.4, -0.4);
	bInGrabPut = true;
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;
	NpcSetup(false);
	m_AttackTarget.BodyFallType = BF_None;
	m_AttackTarget.PlayAnimOnly('CaryCrAlDn0');
	ePawn.PlayAnimOnly('CaryCrAlDn0');

	// check for stuck case
	if (CheckStuckDrop(4.0))
	{
		ePawn.Move(ePawn.ToWorldDir(vect(-4, 0, 0)));
		if (CheckStuckDrop(4.0))
		{
			LetGoNPC();
			Goto('Finish');
		}
	}

	// check first collision
	Sleep(ePawn.GetAnimTime('CaryCrAlDn0') * 0.05);
	if (CheckStuckDrop(8.0))
	{
		// not enough place, so let NPC go earlier
		LetGoNPC();
		Goto('Finish');
	}

	// check again
	Sleep(ePawn.GetAnimTime('CaryCrAlDn0') * 0.05);
	if (CheckStuckDrop(14.0))
	{
		// not enough place, so let NPC go earlier
		LetGoNPC();
		Goto('Finish');
	}

	// hmm, check again
	Sleep(ePawn.GetAnimTime('CaryCrAlDn0') * 0.05);
	if (CheckStuckDrop(20.0))
	{
		// not enough place, so let NPC go earlier
		LetGoNPC();
		Goto('Finish');
	}

	// and check again...
	Sleep(ePawn.GetAnimTime('CaryCrAlDn0') * 0.05);
	if (CheckStuckDrop(26.0))
	{
		// not enough place, so let NPC go earlier
		LetGoNPC();
		Goto('Finish');
	}

	// finally!
	Sleep(ePawn.GetAnimTime('CaryCrAlDn0') * 0.2);
	bInGrabPut = false;
	if (!ePawn.FastPointCheck(ePawn.ToWorld(tmpvect(ePawn.CollisionRadius * 2.0, 0, 0)), ePawn.GetExtent(), ETT_AsPlayer, true))
	{
		// still not enough place, so let NPC go earlier
		LetGoNPC();
		Goto('Finish');
	}
	else
	{
		Sleep(ePawn.GetAnimTime('CaryCrAlDn0') * 0.2);
		LetGoNPC();
		Sleep(ePawn.GetAnimTime('CaryCrAlDn0') * 0.2);
	}

Finish:
	RumbleShake(2.0, 0.4, -0.4);
	ePawn.ForceWaitingPose(PHYS_Walking);

	bInGrabPut = false;
	bInTransition = false;
	bNoLedgePush = false;

	GotoState('s_PlayerWalking');

Crouch:
	bInTransition = true;
	ePawn.PlayAnimOnly('CaryStAlBg0', 1.0, 0.15, true);
	FinishAnim();
	bInTransition = false;
	m_camera.SetMode(ECM_CarryCr);
	Stop;

UnCrouch:
	bInTransition = true;
	ePawn.PlayAnimOnly('CaryStAlBg0', 1.0, 0.15);
	FinishAnim();
	bInTransition = false;
	m_camera.SetMode(ECM_Carry);
	Stop;

Begin:
	bNoLedgePush = true;
	// force crouch after pickup body
	if (JumpLabel != 'FromGrab')
	{
		ePawn.Crouch(false);
		ePawn.bWantsToCrouch = true;
	}
	else
	{
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
	}
	if (JumpLabel != 'FromGrab')
	{
		// from ground
		epawn.mbSkipHipAdj = true; //avoid doing hip adjustment
		ePawn.SetPhysics(PHYS_Linear);
		ePawn.PlayAnimOnly('CaryCrAlUp0', 0.001, 0.3);
		m_SMTemp = Level.TimeSeconds;
		if (ePawn.bIsCrouched)
			MoveToDestination(200.0, true, ePawn.AWalkCrouch);
		else
			MoveToDestination(200.0, true, ePawn.AWalk);
		if ((Level.TimeSeconds - m_SMTemp) < 0.3)
			Sleep((m_SMTemp + 0.3) - Level.TimeSeconds);
		ePawn.SetRotation(ePawn.m_orientationEnd);
		ePawn.SetPhysics(PHYS_Walking);
		KillPawnSpeed();
	}
	else
	{
		// from grab
		KillPawnSpeed();
	}
	m_AttackTarget.RemoveDamageImpulse();
	RumbleShake(2.0, 0.3, -0.4);
	if (m_AttackTarget.Controller != None)
		m_AttackTarget.Controller.GoTostate('s_Carried');
	m_AttackTarget.GoTostate('s_Carried');
	m_SMInTrans = true;
	if (JumpLabel != 'FromGrab')
	{
		// from ground
		epawn.mbSkipHipAdj = true; //avoid doing hip adjustment
		m_AttackTarget.SetupNPCCarry(ePawn, m_AttackTarget.GetAnimName(0));
		ePawn.PlayAnimOnly('CaryCrAlUp0');
	}
	else
	{
		// from grab
		m_AttackTarget.SetupNPCCarry(ePawn, 'grabstkodc0');
		ePawn.PlayAnimOnly('grabstkodc0');
	}
	Sleep(ePawn.GetAnimTime(ePawn.GetAnimName()) * 0.7);
	RumbleShake(2.0, 0.4, -0.4);
	FinishAnim(0);
	epawn.mbSkipHipAdj = false; //bring back hip adjustment
	m_SMInTrans = false;
	m_AttackTarget.bCollides = true;
	m_AttackTarget.SetCollision(true);

	// if grabbed npc is on fire, player will fire up
	NotifyBump(m_AttackTarget);

	m_AttackTarget.LoopAnimOnly('CaryStAlNt0', 0.0001, 0.0);
	m_AttackTarget.SetBase(None);	// Leave this line there. It is important
	ePawn.AttachToBone(m_AttackTarget, 'tagCarryBody', -1, 0);
	if (JumpLabel == 'FromGrab')
		ePawn.LoopAnimOnly('CaryStAlNt0', , 0.1);
	else
		ePawn.LoopAnimOnly('CaryCrAlNt0', , 0.1);

	m_AttackTarget.SetRelativeRotation(rot(0, 0, 0));
	m_AttackTarget.SetRelativeLocation(vect(0.0, 0.0, 0.0));
	if (JumpLabel != 'FromGrab')
	{
		if (!ePawn.bIsCrouched)
		{
			ePawn.PlayAnimOnly('CaryStAlBg0', 1.0);
			FinishAnim();
			m_camera.SetMode(ECM_Carry);
		}
		else
			m_camera.SetMode(ECM_CarryCr);
	}
	else
		m_camera.SetMode(ECM_Carry);

	bInTransition = false;
	bNoLedgePush = false;
	Stop;

Otomo:
	bNoLedgePush = true;
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;
	if (m_AttackTarget.Controller != None)
		m_AttackTarget.Controller.GoTostate('s_Carried');
	m_AttackTarget.GoTostate('s_Carried');

	// place Sam
	ePawn.m_locationStart = ePawn.Location;
	ePawn.m_locationEnd = m_AttackTarget.Location;
	ePawn.m_locationEnd.Z = ePawn.m_locationStart.Z;
	ePawn.m_orientationStart = ePawn.Rotation;
	ePawn.m_orientationEnd = ePawn.Rotation;
	ePawn.m_orientationEnd.Yaw = m_AttackTarget.Rotation.Yaw;
	ePawn.PlayAnimOnly('CaryCrAlUp0', , 1000.0);
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(200.0, true);
	ePawn.SetPhysics(PHYS_None);
	KillPawnSpeed();

	// place Otomo
	m_AttackTarget.PlayAnimOnly('CaryCrAlUp0', , 1000.0);
	ePawn.SetPhysics(PHYS_None);
	m_AttackTarget.SetRotation(ePawn.Rotation);
	m_AttackTarget.ResetRootBone();
	m_AttackTarget.SetupNPCCarry(ePawn, 'CaryCrAlUp0', 0.3);
	ePawn.PlayAnimOnly('CaryCrAlUp0', , 0.3);
	ePawn.SetPhysics(PHYS_Walking);
	FinishAnim(0);
	m_AttackTarget.bCollides = true;
	m_AttackTarget.SetCollision(true);

	m_AttackTarget.LoopAnimOnly('CaryStAlNt0', 0.0001, 0.0);
	m_AttackTarget.SetBase(None);	// Leave this line there. It is important
	ePawn.AttachToBone(m_AttackTarget, 'tagCarryBody', -1, 0);
	ePawn.LoopAnimOnly('CaryCrAlNt0', , 0.1);

	m_AttackTarget.SetRelativeRotation(rot(0, 0, 0));
	m_AttackTarget.SetRelativeLocation(vect(0.0, 0.0, 0.0));
	m_camera.SetMode(ECM_CarryCr);
	bInTransition = false;
	bNoLedgePush = false;
	Stop;

FromAttack:
	m_AttackTarget.AInertTrans = '';
	bNoLedgePush = true;
	// force uncrouch after pickup body from attack
	ePawn.UnCrouch(false);
	ePawn.bWantsToCrouch = false;
	KillPawnSpeed();
	if (m_AttackTarget.Controller != None)
		m_AttackTarget.Controller.GoTostate('s_Carried');
	m_AttackTarget.GoTostate('s_Carried');
	// from grab
	m_AttackTarget.SetupNPCCarry(ePawn, 'atakstkodc0', 0.1);
	ePawn.PlayAnimOnly('atakstkodc0', , 0.1);
	RumbleShake(2.0, 0.4, -0.4);
	FinishAnim(0);
	m_AttackTarget.bCollides = true;
	m_AttackTarget.SetCollision(true);

	// if grabbed npc is on fire, player will fire up
	NotifyBump(m_AttackTarget);

	m_AttackTarget.LoopAnimOnly('CaryStAlNt0', 0.0001, 0.0);
	m_AttackTarget.SetBase(None);	// Leave this line there. It is important
	ePawn.AttachToBone(m_AttackTarget, 'tagCarryBody', -1, 0);
	ePawn.LoopAnimOnly('CaryStAlNt0', , 0.1);

	m_AttackTarget.SetRelativeRotation(rot(0, 0, 0));
	m_AttackTarget.SetRelativeLocation(vect(0.0, 0.0, 0.0));
	m_camera.SetMode(ECM_Carry);

	bInTransition = false;
	bNoLedgePush = false;
	Stop;

Locked:
UnLocked:
	bSlideOpenCarry = false;
	m_didSpecialTrans = false;
	Goto('DoOpen');

SlideClose:
	bSlideOpenCarry = true;
	m_didSpecialTrans = true; // special case for sliding door close
	Goto('DoOpen');

SlideOpenForceStand:
	if (ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = false;
		ePawn.UnCrouch(false);
		Sleep(0.5);
	}
SlideOpen:
	bSlideOpenCarry = true;
	m_didSpecialTrans = false;
	Goto('DoOpen');

DoOpen:
	bInTransition = true;
	if (Interaction != None)
	{
		ePawn.SetPhysics(PHYS_Linear, true);
		Interaction.SetInteractLocation(ePawn);
		if (ePawn.bIsCrouched)
			MoveToDestination(100.0, true, 'CaryCrAlFd0', , 0.2);
		else
			MoveToDestination(100.0, true, 'CaryStAlFd0', , 0.2);
		ePawn.SetPhysics(PHYS_Walking);
	}

	PlayCarryDoors(ePawn.bIsCrouched, m_didSpecialTrans != ePawn.bLeftSideDoor, bSlideOpenCarry);
	FinishAnim();
	if (Interaction != None)
		Interaction.PostInteract(self);
	bInTransition = false;
	Stop;

DoPick:
	bInTransition = true;
	Stop;

OtomoC4:
	bInTransition = true;
	if (Interaction != None)
	{
		ePawn.SetPhysics(PHYS_Linear, true);
		Interaction.SetInteractLocation(ePawn);
		MoveToDestination(100.0, true);
		ePawn.SetPhysics(PHYS_Walking);
	}
	// Place c4
	ePawn.PlayAnimOnly('Lc11StAlBg0_Mine', , 0.2);
	FinishAnim();

	ePawn.PlayAnimOnly('Lc11StAlNt0_Mine', , 0.1);
	FinishAnim();
	//Interaction.Interact(self);
	ePawn.PlayAnimOnly('Lc11StAlNt0_Mine02', , 0.1);
	FinishAnim();
	ePawn.PlayAnimOnly('Lc11StAlEd0_Mine', , 0.1);
	FinishAnim();
	bInTransition = false;
	Stop;
}

function bool OnGroundScope()
{
	if (ePawn.HandItem != None && ePawn.HandItem.bIsProjectile)
	{
		GotoState('s_Throw');
		return true;
	}

	//Log("ONGROUNDSCOPE" @ ePawn.HandItem @ ActiveGun @ bInGunTransition);

	// Do Nothing if busy with weapon or stripped
	if (bInGunTransition || bStripped)
	{
		return false;
	}

	// May draw weapon if nothing in hand
	if (ActiveGun != None && ePawn.HandItem == None)
		GotoState('s_FirstPersonTargeting');

	// Allow drawing other items than ActiveGun
	if (ePawn.HandItem != None && !ePawn.HandItem.Scope())
	{
		// only aim if we have a gun
		if (MainGun != None || HandGun != None)
			GotoState('s_FirstPersonTargeting');
	}

	// Do Nothing if no weapon in inventory
	else if (ActiveGun == None)
		return false;

	return true;
}

function bool CheckLadderFromWalk(vector locationEnd, rotator orientationEnd, int NLType)
{
	local vector HitLocation, HitNormal;
	// We hit a ladder with the arms zone. If we push long enough on it, we grab it
	if (IsPushingToward(-ePawn.m_geoNormal, m_towardAngle))
	{
		ePawn.SoundWalkingRatio = 0.0f;

		if (ePawn.bIsCrouched)
		{
			GEOUnCrouch();
		}
		else if (m_LPStartTime < (Level.TimeSeconds - eGame.m_grabbingDelay))
		{
			if (ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, ePawn.GetExtent(), , ETT_AsPlayer, true) == None)
			{
				// We grab it
				GoToState('s_GrabbingNarrowLadder', 'FromGround');
				//why is it here ??? already in the FromGround, causes a snap...
				ePawn.PlayAnimOnly('LaddStAlIOR', 0.001, 0.1);
				return true;
			}
		}
		else
			KillPawnSpeed();
	}
	else
		m_LPStartTime = 0.0;

	return false;
}

function bool CheckPipeFromWalk(vector locationEnd, rotator orientationEnd)
{
	local vector HitLocation, HitNormal;
	// We hit a pipe with the arms zone. If we push long enough on it, we grab it
	if (IsPushingToward(-ePawn.m_geoNormal, m_towardAngle))
	{
		ePawn.SoundWalkingRatio = 0.0f;

		if (ePawn.bIsCrouched)
		{
			GEOUnCrouch();
		}
		else if (m_LPStartTime < (Level.TimeSeconds - eGame.m_grabbingDelay))
		{
			if (ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, ePawn.GetExtent(), , ETT_AsPlayer, true) == None)
			{
				// We grab it
				GoToState('s_GrabbingPipe', 'FromGround');
				ePawn.PlayPipe('pipvstalior', 0.001, 0.1, , true);
				return true;
			}
		}
		else
			KillPawnSpeed();
	}
	else
		m_LPStartTime = 0.0;

	return false;
}

function bool CheckNarrowGapFromWalk(vector locationEnd, rotator orientationEnd)
{
	local vector HitLocation, HitNormal, testExtent, addHeight;
	local bool wasMirror;

	// We hit a pipe with the feet zone. If we push long enough on it, we grab it
	if (IsPushingToward(ePawn.m_geoNormal, m_towardAngle))
	{
		ePawn.Velocity *= 0.7;
		ePawn.Acceleration *= 0.7;
		if (ePawn.bIsCrouched && CanFitNarrowGap(false, locationEnd, orientationEnd))
		{
			KillPawnSpeed();
			GEOUnCrouch();
			return false;
		}
		else if (!ePawn.bIsCrouched && !CanFitNarrowGap(false, locationEnd, orientationEnd) && CanFitNarrowGap(true, locationEnd, orientationEnd))
		{
			KillPawnSpeed();
			ePawn.bWantsToCrouch = true;
			ePawn.Crouch(false);
			m_LPStartTime = Level.TimeSeconds;
			return false;
		}

		if (m_LPStartTime < (Level.TimeSeconds - (eGame.m_grabbingDelay + 0.2)))
		{
			if (CanFitNarrowGap(ePawn.bIsCrouched, locationEnd, orientationEnd))
			{
				wasMirror = ePawn.IsMirrorAnim();
				GoToState('s_NarrowGap', 'FromGround');
				ePawn.MirrorAnim(wasMirror);
				if (ePawn.bIsCrouched)
					ePawn.PlayAnimOnly('NaroCrAlFd0', 0.01, 0.3);
				else
					ePawn.PlayAnimOnly('NaroStAlFd0', 0.01, 0.3);

				return true;
			}
		}
	}
	else
		m_LPStartTime = 0.0;

	return false;
}

// ----------------------------------------------------------------------
// state s_PlayerWalking
// ----------------------------------------------------------------------
state s_PlayerWalking
{
	Ignores MayReload;

	event bool CanPerformCloseInteraction()
	{
		return true;
	}

	function ProcessSideToWall()
	{
		if (bInTransition)
			return;
		// try SideToWall
		if (CheckSideToWall())
			GotoState('s_SideToWall', 'FromGround');
	}

	function BeginState()
	{
		// make sur to reset everything related to MirrorAnim
		ePawn.MirrorAnim(false);
		bLeftHandness = false;
		bInGrabPut = false;
		if (ePawn.WeaponStance != 0 && !ePawn.IsAnimating(ePawn.ACTIONCHANNEL))
		{
			ForceGunAway(true);
			ePawn.WeaponStance = 0;
			ePawn.SwitchAnims();
			Log("ERROR - ERROR - ERROR - ERROR - ERROR - ERROR - ERROR - ERROR - ERROR");
			Log("ERROR - ERROR - ERROR - ERROR - ERROR - ERROR - ERROR - ERROR - ERROR");
			Log("ERROR - ERROR - ERROR - ERROR - ERROR - ERROR - ERROR - ERROR - ERROR");
		}
		NormalIKFade();
		ePawn.SetPhysics(PHYS_Walking);
		m_camera.SetMode(ECM_Walking);
		EPawn.TurnDegrees = 0;
		epawn.RotationSpeed = 0;
		ePawn.bCloseEyes = false;

		//start breathing
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
		// FOOT SLIDING CORRECTION
		epawn.ResetHumanIKVars(0);
		SetFeetIK(true);
		//if the movetodestination was playing, shut it off
		ePawn.AnimBlendToAlpha(EPawn.TRANSITIONCHANNEL, 0, 0.2f);

		//make sure knife is away (bug 34608, hard to reproduce, don't really know why, maybe notify is skipped for some reason)
		if (Knife != None)
		{
			if (bStripped == false)
			{
				bDrawKnife = false;
//				log("player walking");
				DoSheathK();
			}
		}
		m_LookatDesiredState = ELOOK_Normal;
		// adjust hand if any object is hold
		AdjustHandItem();

		//reset rumble on this pad
		if (Level.bMultiplayerMap)
		{
			if (Rumble != None)
				Rumble.Reset();
		}



	}

	function EndState()
	{
		m_camera.m_CTERatio = 0.0;
		ePawn.IdleTime = 0;
		prevWalkingRatio = 0.0;
		ElapsedActionTime = 0.0;
		if (bIsPlaying)
		{
			if (!Level.bMultiplayerMap)
			{
				ePawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Tired', SLOT_Barks);
				ePawn.PlaySound(Sound'FisherVoice.Stop_Sq_FisherBreathRun', SLOT_SFX);
			}
			else
			{
				ePawn.PlaySound(Sound'FisherVoice.Stop_Seq_CO_Run', SLOT_SFX);
			}
			bIsPlaying = false;
		}
		EPawn.TurnDegrees = 0;
		//stop breathing
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		//interrupt the stopwalk anim if any
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_INTERRUPTSTOPWALK, epawn.BITOP_CLEAR);
		//interrupt the extend right arm is any
		epawn.m_RightArmNoiseTarget = 0.0f;

		// FOOT SLIDING CORRECTION
		epawn.ResetHumanIKVars(1);
		SetFeetIK(false);
//		SetHandIKFadeout(0.1);
		//make sure we reset hands to anim (used on switch)
//		bHandIKJustChange = false;
//		if (IsHandIKOnSwitch > 0)
//		{
////			if (IsHandIKOnSwitch == 1)
////				ePawn.SetBoneDirection('B L Hand', HandIKTargetRot, , 0, SBD_ROT | SBD_TOANIM);
////			else
////				ePawn.SetBoneDirection('B R Hand', HandIKTargetRot, , 0, SBD_ROT | SBD_TOANIM);
//			ePawn.AnimBlendToAlpha(EPawn.TRANSITIONCHANNEL, 0, 0.1f);
//		}
//		IsHandIKOnSwitch = 0;
//		m_SwitchObject = None;
		ResetCTE();
	}

	function SetPawnAccel(vector X, float accel)
	{
		local rotator targetRot;
		local vector NewAccel;
		local float l_dot;

		if (IsPushing())
		{
			epawn.ValidateFeetIK(true);

			targetRot = Rotation + Rotator(GetPushingDir());
			targetRot.Pitch = 0;
			targetRot.Roll = 0;
			l_dot = X dot Vector(targetRot);
			if (l_dot > 0.5)
			{
				NewAccel = X;
			}
			if ((l_dot <= -0.5f) && epawn.bStrafeback)
			{
				NewAccel = X;
				NewAccel.x *= -1;
				NewAccel.y *= -1;
			}
			//Log("IsPushing Set Accel " $ NewAccel $ " | old " $ ePawn.Acceleration $ " | " $ l_dot $ " X " $ X $ " accel " $ accel $ " back " $ epawn.bStrafeback);
		}
		else
		{
			epawn.ValidateFeetIK(false);
		}
		NewAccel.Z = 0;
		if (!IsPushing() || !((VSize(NewAccel) == 0) && (VSize(ePawn.Velocity) > 0.0)))
		{
			ePawn.Acceleration  = NewAccel;
			ePawn.Acceleration *= accel;
			//Log("Set Accel " $ NewAccel $ " | old " $ ePawn.Acceleration $ " | " $ X dot Vector(targetRot) $ " X " $ X $ " accel " $ accel $ " back " $ epawn.bStrafeback);

		}
	}

	function bool SetPawnRotation(float rotSpeed, float deltatime)
	{
		local bool l_doneTurning, wasBackward;
		local rotator newRot, deltaRot, prevRot;
		local vector pushingDir;
		local float speedRatio, turnSpeedRatio, l_tmp;

		pushingDir = GetPushingDir();
		wasBackward = ePawn.bStrafeBack;
		ePawn.bStrafeBack = false;
		epawn.m_RightArmNoiseTarget = 0.0f;
		if (VSize(pushingDir) > 0.0)
		{
			epawn.RotationSpeed = FMax(epawn.RotationSpeed, rotSpeed * 0.25);
			epawn.RotationSpeed = epawn.RotationSpeed + 240000 * deltatime;
			epawn.RotationSpeed = FMin(epawn.RotationSpeed, rotSpeed);	//don't go over what has been asked
			rotSpeed = epawn.RotationSpeed;
			newRot.Yaw = Rotation.Yaw + Rotator(pushingDir).Yaw;
			prevRot = ePawn.Rotation;
//			rotSpeed = FMin(rotSpeed, rotSpeed *  (1.0 - (VSize(ePawn.Velocity) / (m_speedRun * 4.0))));
			EPawn.TurnDegrees = GetDegreeAngleYaw(prevRot.Yaw, newRot.Yaw);

			//if (epawn.mUseHumanIK == false || epawn.mFootIKGlobalWeight <= 0.0)
			//{
//				if (EPawn.TurnDegrees < OTHERSIDE_TURN_MIN_ANGLE)
//				{
					//Log("Normal turn..." $ EPawn.TurnDegrees $ " prev=" $ prevRot.Yaw $ " new=" $ newRot.Yaw);
					////it's a normal turn
					//ePawn.RotateTowardsRotator(newRot, rotSpeed / 0.5, 0.5);
					//if (Abs(prevRot.Yaw - ePawn.Rotation.Yaw) < 2)
					//{
					//	l_doneTurning = true;
					//}

					//deltaRot = ePawn.Rotation - prevRot;
					//if (ePawn.Velocity dot Vector(ePawn.Rotation) > 0.0)
					//	ePawn.Velocity = ePawn.Velocity >> deltaRot;
					//if (ePawn.Acceleration dot Vector(ePawn.Rotation) > 0.0)
					//	ePawn.Acceleration = ePawn.Acceleration >> deltaRot;
					//speedRatio = FClamp(VSize(ePawn.Velocity) / m_speedRun, 0.0, 1.0);
					//deltaRot = Normalize(deltaRot);
					//turnSpeedRatio = FClamp((float(deltaRot.Yaw) / Level.m_dt) / rotSpeed, -1.0, 1.0);
					//ePawn.RollPawn(int(speedRatio * turnSpeedRatio * 2000.0));
				//}
				//else
				//{
				//	if (IsPushing() && !IsPushingGentle())
				//	{
				//		//just strafe back instead of turning
				//		ePawn.bStrafeBack = true;
				//	}
				//	if (IsPushingGentle())
				//	{
				//		l_doneTurning = false;
				//	}
				//	else
				//		l_doneTurning = true;

				//}
			//}
			//else
			//{
				//if it's a 180 degree turn, don't do it here, there is an anim for that
			if (IsPushing() && (GetPushingForce() < eGame.m_moveBackwardThreshold) && (EPawn.TurnDegrees >= OTHERSIDE_TURN_MIN_ANGLE))
			{
				//just strafe back instead of turning
				//Log("Strafe back, " $ EPawn.TurnDegrees $ " " $ OTHERSIDE_TURN_MIN_ANGLE);
				ePawn.bStrafeBack = true;
				l_doneTurning = true;
			}
			else //if (EPawn.TurnDegrees < OTHERSIDE_TURN_MIN_ANGLE)
			{
				//Log("Normal turn..." $ EPawn.TurnDegrees $ " prev=" $ prevRot.Yaw $ " new=" $ newRot.Yaw);
				//it's a normal turn
				ePawn.RotateTowardsRotator(newRot, rotSpeed * 2.0f, 0.5);
				if (Abs(prevRot.Yaw - ePawn.Rotation.Yaw) < 2)
				{
					l_doneTurning = true;
				}

				deltaRot = ePawn.Rotation - prevRot;
				if (ePawn.Velocity dot Vector(ePawn.Rotation) > 0.0)
					ePawn.Velocity = ePawn.Velocity >> deltaRot;
				if (ePawn.Acceleration dot Vector(ePawn.Rotation) > 0.0)
					ePawn.Acceleration = ePawn.Acceleration >> deltaRot;
				speedRatio = FClamp(VSize(ePawn.Velocity) / m_speedRun, 0.0, 1.0);
				deltaRot = Normalize(deltaRot);
				turnSpeedRatio = FClamp((float(deltaRot.Yaw) / Level.m_dt) / rotSpeed, -1.0, 1.0);
				ePawn.RollPawn(int(speedRatio * turnSpeedRatio * 2000.0));

				//when Sam turns right, make the arm rotate a bit outside anim (avoid interpenetration)
				if (IsPushingGentle() && (epawn.bIsCrouched) && (epawn.eCTEMode == ECTEM_Normal) && EPawn.TurnDegrees > 5)
				{
					//
					if (prevRot.Yaw < ePawn.Rotation.Yaw)
					{
						if (((prevRot.Yaw < 0) && (ePawn.Rotation.Yaw > 0)) && (ePawn.Rotation.Yaw > 20000))
						{
							l_tmp = ePawn.Rotation.Yaw - 65536;
							if (prevRot.Yaw  < l_tmp)
							{
								//Log("Wrap Right turn " $ prevRot.Yaw $ " " $ ePawn.Rotation.Yaw);
								ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_EXTENDRIGHTARM, epawn.BITOP_OREQUAL);
								epawn.m_RightArmNoiseTarget = 1.0f;
							}
						}
						else
						{
							//Log("Right turn " $ prevRot.Yaw $ " " $ ePawn.Rotation.Yaw);
							ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_EXTENDRIGHTARM, epawn.BITOP_OREQUAL);
							epawn.m_RightArmNoiseTarget = 1.0f;
						}
					}
					else if (prevRot.Yaw > ePawn.Rotation.Yaw)
					{
						if ((prevRot.Yaw > 0 && ePawn.Rotation.Yaw < 0) && (prevRot.Yaw > 20000))
						{
							l_tmp = prevRot.Yaw - 65536;
							if (prevRot.Yaw > l_tmp)
							{
								//Log("Wrap1 Right turn " $ prevRot.Yaw $ " " $ ePawn.Rotation.Yaw);
								ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_EXTENDRIGHTARM, epawn.BITOP_OREQUAL);
								epawn.m_RightArmNoiseTarget = 1.0f;
							}
						}
					}
				}
			}
		//}
			if (wasBackward && !ePawn.bStrafeBack)
			{
				KillPawnSpeed();
				ePawn.GroundSpeed = 0;
			}
		}
		else
		{
			epawn.RotationSpeed =  0.0f;
			l_doneTurning = true;
			EPawn.TurnDegrees = 0.0f;
		}
		return l_doneTurning;
	}

	function ProcessScope()
	{
		if (!bInTransition)
			OnGroundScope();
	}

	function ProcessReload();

	function ProcessSwitchCam()
	{
//		log("ProcessSwitchCam walk " $ bInTransition);
		if ((bInTransition) || (VSize(ePawn.Velocity) > 0))
			return;
		Global.ProcessSwitchCam();
	}
	function PlayerTick(float deltaTime)
	{
		Super.PlayerTick(DeltaTime);

		if (ePawn.SoundWalkingRatio >= 0.65f && VSize(ePawn.Velocity) != 0.0f && !ePawn.bIsCrouched)
		{
			ElapsedActionTime += deltaTime;
		}
		else
		{
			ElapsedActionTime = 0.0f;
		}

		if (ElapsedActionTime > 7.0f)
		{
			if (!bIsPlaying)
			{
				if (!Level.bMultiplayerMap)
					ePawn.PlaySound(Sound'FisherVoice.Play_Sq_FisherBreathRun', SLOT_SFX);
				else
					ePawn.PlaySound(Sound'FisherVoice.Play_Seq_CO_Run', SLOT_SFX);

				bIsPlaying = true;
			}
		}
		else
		{
			if (bIsPlaying)
			{
				if (!Level.bMultiplayerMap)
				{
					ePawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Tired', SLOT_Barks);
					ePawn.PlaySound(Sound'FisherVoice.Stop_Sq_FisherBreathRun', SLOT_SFX);
				}
				else
				{
					ePawn.PlaySound(Sound'FisherVoice.Stop_Seq_CO_Run', SLOT_SFX);
				}
				bIsPlaying = false;
			}
		}
	}

//	function bool CheckForRoughTurns()
//	{
//		//updates the rough turning animations
//		if (Abs(ePawn.TurnDegrees) > OTHERSIDE_TURN_MIN_ANGLE)
//		{
//			//make sure it pushes a bit in this direction...
//			if (IsPushingGentle() && ePawn.bStrafeBack == false)
//			{
////				if (VSize(ePawn.Velocity) >= MAX_VELO_FOR_BRAKINGANIM)
////				{
////					//he's going too fast, make him brake before turning
////					GoToState('s_BrakeTurn');
////				}
////				else
////				{
//					//not enough speed to brake
//					//play the 180 degree turn anim
//					GoToState('s_Turn180', 'FromIdle');
//					return true;
////				}
//			}
////			else
////				Log("Turn 180 aborted, not enough power!");
//		}
//		return false;
//	}

	function CheckForBreath()
	{
		//stop breathing if moving
		if (IsPushing())
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		else
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
	}

	function CheckForStoppingAnim()
	{
		//check for playing a stopping anim
		if (IsPushing() == false)// && (epawn.bIsCrouched == false))
		{
			//player intends to stop Sam
			//if (VSize(ePawn.Velocity) > m_speedRun * 0.9)
			//{
			//	if (epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_STOPWALK, epawn.BITOP_AND) == 0)
			//	{
			//		//set the stop walk anim
			//		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_STOPWALK, epawn.BITOP_OREQUAL);
			//		ePawn.fVeloAtStop = VSize(ePawn.Velocity);
			//	}
			//}
			//else
			//{
			if (VSize(ePawn.Velocity) > 1)
			{
				if (epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_STOPWALKSLOW, epawn.BITOP_AND) == 0)
				{
					//set the stop walk anim
					ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_STOPWALKSLOW, epawn.BITOP_OREQUAL);
					if (epawn.bIsCrouched)
						ePawn.fVeloAtStop = VSize(ePawn.Velocity) * 0.5f;
					else
						ePawn.fVeloAtStop = VSize(ePawn.Velocity);
				}
			}
		//}
		}
		else
		{
			//interrupt the stopwalk anim
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_INTERRUPTSTOPWALK, epawn.BITOP_CLEAR);
		}

	}

	function CheckForCTE()
	{
		local float l_distanceToNPC;
		local EPawn l_pawn;
		local int flags;

		flags = INTEREST_FLAGS_EXCLUDEALL;			//will exclude deadbodies and other player of the search
		flags = flags | INTEREST_FLAGS_USEMAXRADIUS;//will not detect for npc outside this radius, use 3rd parm for distance
		flags = flags | INTEREST_FLAGS_DETECTWALLS; //will not return npc if there is a wall between Sam and NPC
		flags = flags | INTEREST_FLAGS_INFRONT;		//will not return npc if he's behind sam, angle is the 4th parm of CheckNeaarestNPDDist
		flags = flags | INTEREST_FLAGS_USE_CTE_FLAG;//will not do cte if pawn has this flag set

		m_camera.m_CTERatio = 0.0;

		l_pawn = CheckNearestNPCDist(l_distanceToNPC, flags, m_CTE_DistToGCTE, 90);
		//l_pawn is none if nothing is found...l_distance is set to -1 in this case

		// TMP - disable CTE in multiplayer while Z gap is to high
//		if (Level.bMultiplayerMap && (l_pawn != None))
		if (l_pawn != None)
		{
			if (abs(ePawn.Location.Z - l_pawn.Location.Z) > ePawn.CollisionHeight)
			{
				l_distanceToNPC = -1;
			}
			//if already grabbed by other Sam in coop
			if (l_pawn.GetStateName() == 's_Grabbed')
			{
				l_distanceToNPC = -1;
			}
		}

		if ((l_distanceToNPC < 0.0f) || (Level.LevelSpecs != LSPECS_NORMAL))
		{
			//no one is found, set to normal
			if (epawn.eCTEMode != ECTEM_Normal)
			{
//				Log("mode Normal, NPCdist = " $ l_distanceToNPC);
				epawn.eCTEMode = ECTEM_Normal;
				epawn.bCTEModeSwitch = true;
				epawn.AssignAnimStPack(epawn.ABaseStAnim);
				epawn.AssignAnimCrPack(epawn.ABaseCrAnim);
			}
			return;
		}

		// percentage of "closeness" to use by camera
		if ((l_distanceToNPC <= m_CTE_DistToGCTE) && ePawn.bIsCrouched)
		{
			m_camera.m_CTERatio = FClamp((l_distanceToNPC - 50.0) / (m_CTE_DistToGCTE - 50.0), 0.0f, 1.0f);
		}

		if (epawn.IsFading())
			return;	//don't change if we are in the process of crouch/uncrouch

		//don't go in tcte if stripped or no knife
		if ((l_distanceToNPC <= m_CTE_DistToTCTE) && (!bStripped) && (epawn.HandItem == None))
		{
			if (epawn.eCTEMode != ECTEM_TCTE)
			{
//				Log("mode TCTE, NPCdist = " $ l_distanceToNPC);
				epawn.eCTEMode = ECTEM_TCTE;
				epawn.bCTEModeSwitch = true;
				epawn.AssignAnimStPack(epawn.ATCTEStAnims);
				epawn.AssignAnimCrPack(epawn.ATCTECrAnims);
				//hand knife anim on
				//epawn.AnimBlendParams(epawn.FLASHLIGHTCHANNEL, 1.0f, 0.0f, 0.0f, EPawn.RClavicleBoneName);
				//if (EPawn.bIsCrouched)
				//	EPawn.LoopAnim('WalkCrAlFd4', 1.0f, 0.0f, epawn.FLASHLIGHTCHANNEL);
				//else
				//	EPawn.LoopAnim('WalkCrAlFd4', 1.0f, 0.0f, epawn.FLASHLIGHTCHANNEL);
				//ePawn.AnimBlendToAlpha(EPawn.FLASHLIGHTCHANNEL, 1, 0.1);

			}
		}
		//don't go in icte if stripped or no knife
		else if ((l_distanceToNPC <= m_CTE_DistToICTE) && (!bStripped) && (epawn.HandItem == None))
		{
			if (epawn.eCTEMode != ECTEM_ICTE)
			{
//				Log("mode ICTE, NPCdist = " $ l_distanceToNPC);
				epawn.eCTEMode = ECTEM_ICTE;
				epawn.bCTEModeSwitch = true;
				epawn.AssignAnimStPack(epawn.AICTEStAnims);
				epawn.AssignAnimCrPack(epawn.AICTECrAnims);
			}
		}
		else if (l_distanceToNPC <= m_CTE_DistToGCTE)
		{
			if (epawn.eCTEMode != ECTEM_GCTE)
			{
//				Log("mode GCTE, NPCdist = " $ l_distanceToNPC);
				epawn.FadeHumanik(0.0f, 0.1f); //fade out humanik for a while (avoid funny leg when Sam don't move and NPC comes in range) (will refadin by itself in player move)
				epawn.eCTEMode = ECTEM_GCTE;
				epawn.bCTEModeSwitch = true;
				epawn.AssignAnimStPack(epawn.AGCTEStAnims);
				epawn.AssignAnimCrPack(epawn.AGCTECrAnims);
			}

		}
		else
		{
			//pawn is too far, reset to normal
			if (epawn.eCTEMode != ECTEM_Normal)
			{
//				Log("mode Normal, NPCdist = " $ l_distanceToNPC);
				epawn.eCTEMode = ECTEM_Normal;
				epawn.bCTEModeSwitch = true;
				epawn.AssignAnimStPack(epawn.ABaseStAnim);
				epawn.AssignAnimCrPack(epawn.ABaseCrAnim);
			}
		}
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z;

		if (bInTransition)
			return;

		// anti-bug...
		if (ePawn.bIsProne)
			ePawn.UnProne();


		CheckForLookAtInterest();
		PawnLookAt();

		GetAxes(ePawn.Rotation, X, Y, Z);

		// Update acceleration.
		SetPawnAccel(X, eGame.m_onGroundAccel);
		SetPawnRotation(80000, DeltaTime);

		// Check if player wants to roll
		//
		// Player must not be already crouched
		// Must be going forward (Over a certain speed?)
		//
		if (bDuck > 0 &&  IsPushingFull() && (VSize(ePawn.Velocity) > (m_speedRunCr - 1.0)))
		{
			//Log("playermove walking" @ bIntransition);
			GotoState('s_Roll', 'FromWalking');
			return;
		}

		CheckForBreath();
		CheckForCrouch();
		//if (epawn.mUseHumanIK == false || epawn.mFootIKGlobalWeight <= 0.0)
		//{
		//	if (CheckForRoughTurns())
		//		return; // dont try the other code.
		//}
		CheckForCTE();
		CheckForStoppingAnim();
//		CheckForHandFade();

		if (bIsCollidingAWall == false)// && (IsHandIKOnSwitch == 0))
			epawn.FadeHumanik(1.0f, 0.1f);

		ePawn.ResetZones();

		PlayOnGround(0.4);

		if (bInGunTransition)
			return;

		if (bPressedJump)
		{
			TryJump();
		}

		if ((AnimatedGun != None) && !ePawn.IsAnimating(EPawn.ACTIONCHANNEL))
		{
//			log("ForceGunAway playermove");
			ForceGunAway(true);
		}

	}

	function ProcessAltFire()
	{
		CheckAttack();
	}

	function ProcessFire()
	{
		if (!CheckAttack())
			Global.ProcessFire();
	}

	function bool CanSwitchGoggleManually()
	{
		return true;
	}

	function bool CanAccessQuick()
	{
		return !bInTransition && !bInGunTransition && !bStripped;
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		return true;
	}

	function bool CanInteract()
	{
		return !bInGunTransition && !bInTransition;
	}

	function bool CanPlayBoredSounds()
	{
		if (bStopInput)
			return false;
		else
			return true;
	}

	event bool Poutre(vector locationEnd, rotator orientationEnd, int PType)
	{
		if (PType == 1) // pushing toward the Poutre
		{
			GoToState('s_Poutre', 'FromWalking');
			bInTransition = true;
			ePawn.SoundWalkingRatio = 0.0f;
			m_didSpecialTrans = true;
			return true;
		}
		return false;
	}

	event bool NarrowLadder(vector locationEnd, rotator orientationEnd, int NLType)
	{
		return CheckLadderFromWalk(locationEnd, orientationEnd, NLType);
	}

	event bool TopNarrowLadder(vector locationEnd, rotator orientationEnd)
	{
		local vector HitLocation, HitNormal, destination, extent;
		// We hit a ladder with the feet zone. If we push long enough on it, we grab it
		if (IsPushingToward(ePawn.m_geoNormal, m_towardAngle))
		{
			extent = ePawn.GetExtent();
			destination = locationEnd + ((vect(1, 0, 0) >> orientationEnd) * (extent.X + extent.X + 7.0));
			destination.Z -= extent.Z;
			ePawn.SoundWalkingRatio = 0.0f;

			if (m_LPStartTime < (Level.TimeSeconds - eGame.m_grabbingDelay))
			{
				if (ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, extent, , ETT_AsPlayer, true) == None &&
					ePawn.FastPointCheck(destination, extent, ETT_AsPlayer, false) &&
					ePawn.FastPointCheck(destination + vect(0, 0, 40.0), extent, ETT_AsPlayer, false))
				{
					// We grab it
					GoToState('s_GrabbingNarrowLadder', 'FromTop');
					return true;
				}
			}
			else
				KillPawnSpeed();
		}
		else
			m_LPStartTime = 0.0;

		return false;
	}

	event bool Pipe(vector locationEnd, rotator orientationEnd)
	{
		return CheckPipeFromWalk(locationEnd, orientationEnd);
	}

	event bool TopPipe(vector locationEnd, rotator orientationEnd)
	{
		local vector HitLocation, HitNormal, testPos, testExtent;
		// We hit a pipe with the feet zone. If we push long enough on it, we grab it
		if (IsPushingToward(ePawn.m_geoNormal, m_towardAngle))
		{
			ePawn.SoundWalkingRatio = 0.0f;

			if (ePawn.bIsCrouched)
			{
				GEOUnCrouch();
			}
			else if (m_LPStartTime < (Level.TimeSeconds - eGame.m_grabbingDelay))
			{
				testPos = locationEnd + (vect(35, 0, -20) >> orientationEnd);;
				testExtent = vect(5, 5, 5);
				if ((ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, ePawn.GetExtent(), , ETT_AsPlayer, true) == None) &&
					ePawn.FastPointCheck(testPos, testExtent, ETT_AsPlayer, true))
				{
					// We grab it
					GoToState('s_GrabbingPipe', 'FromTop');
					return true;
				}
			}
			else
				KillPawnSpeed();
		}
		else
			m_LPStartTime = 0.0;

		return false;
	}

	event bool NarrowGap(vector locationEnd, rotator orientationEnd)
	{
		return CheckNarrowGapFromWalk(locationEnd, orientationEnd);
	}

//	function CheckForHandFade()
//	{
//		//which hand is closest?
//		local float l_blendval, l_blendtime, l_blendtarget;
//
//		//do we have a switch object to turn on ?
//		if (m_SwitchObject == None)
//		{
//			bHandIKJustChange = false;
//			if (IsHandIKOnSwitch > 0)
//			{
////				SetHandIKFadeout(0.5);
////				ePawn.SetBoneDirection('B L Hand', HandIKTargetRot, , 0, SBD_ROT | SBD_TOANIM);
////				ePawn.SetBoneDirection('B R Hand', HandIKTargetRot, , 0, SBD_ROT | SBD_TOANIM);
////				log("switch=null");
//				ePawn.AnimBlendToAlpha(EPawn.TRANSITIONCHANNEL, 0, 0.2f);
//			}
//			IsHandIKOnSwitch = 0;
//			return;
//		}
////		log("handfade " $ bHandIKJustChange $ " " $ IsHandIKOnSwitch $ " " $ m_SwitchObject);
//		//is it the first time we detect this switch ?
//		if (bHandIKJustChange)
//		{
//			//yes, so set the target of the hand to this switch and move Sam near it
//			bHandIKJustChange = false;
//			gotostate(, 'HandIKActivation');
//		}
//		else if (IsHandIKOnSwitch > 0)
//		{
//			//check if the blend is done
//			if (epawn.IsAnimPastFrame(EPawn.TRANSITIONCHANNEL, 0.95f))
//			{
////				log("anim past frame");
//
//				//we're done
//				ePawn.AnimBlendToAlpha(EPawn.TRANSITIONCHANNEL, 0, 0.2f);
//				IsHandIKOnSwitch = 0;
////				log("Reset switchobj");
//				m_SwitchObject = None;
//			}
//
//			//blend in the hand to the target, and then blend out
////			if (IsHandIKOnSwitch == 1)
////				epawn.GetBoneChainBlendVal(epawn.LeftArmChainIKID, l_blendval, l_blendtime, l_blendtarget);
////			else
////				epawn.GetBoneChainBlendVal(epawn.RightArmChainIKID, l_blendval, l_blendtime, l_blendtarget);
////			if (l_blendtime > 0)
////			{
////				//is the blend in over ?
////				if (Abs(l_blendval - l_blendtarget) < 0.001f)
////				{
////					//yes remove target of hand
////					SetHandIKFadeout(0.5);
////					epawn.ResetHumanIKVars(1);
////				}
////				if (l_blendtarget == 0.0f)
////				{
////					if (IsHandIKOnSwitch == 1)
////						ePawn.SetBoneDirection('B L Hand', HandIKTargetRot, , l_blendval, SBD_ROT | SBD_TOANIM);
////					else
////						ePawn.SetBoneDirection('B R Hand', HandIKTargetRot, , l_blendval, SBD_ROT | SBD_TOANIM);
////				}
////			}
////			else
////			{
////				SetHandIKFadeout(0.5);
////				if (l_blendtarget == 0.0f)
////				{
////					if (IsHandIKOnSwitch == 1)
////						ePawn.SetBoneDirection('B L Hand', HandIKTargetRot, , 0, SBD_ROT | SBD_TOANIM);
////					else
////						ePawn.SetBoneDirection('B R Hand', HandIKTargetRot, , 0, SBD_ROT | SBD_TOANIM);
////					epawn.ResetHumanIKVars(0);
////					IsHandIKOnSwitch = 0;
//////					log("Reset switchobj");
////					m_SwitchObject = None;
////				}
////			}
//		}
//		else
//		{
//			//no animation started, switchobject is present
//			IsHandIKOnSwitch = 0;
//			m_SwitchObject = None;
//		}
//	}

//	function bool GetEndLocation(float in_centimetersfromtarget)
//	{
//		local vector l_targeting;
////		local vector l_finaldest;
//		local float l_dist;
//
//		if (m_SwitchObject == None)
//			return false;
//
//		l_targeting = m_SwitchObject.Location - epawn.Location;
//		l_dist = VSize(l_targeting);
//
////		l_finaldest = Normal(l_targeting);
//
////		log("dist= " $ in_centimetersfromtarget $ "l_dist " $ l_dist);
//		if ((l_dist <= in_centimetersfromtarget) &&  (l_dist > 20))
//			return false;//don't need to move!
//
////		l_dist = l_dist - in_centimetersfromtarget;
////		l_finaldest *= l_dist;
////		l_finaldest += epawn.Location;
//
//		//must not move, just change the orientation
//		ePawn.m_locationStart = ePawn.Location;
//        ePawn.m_locationEnd = ePawn.Location;//l_finaldest;
//		ePawn.m_orientationStart = ePawn.Rotation;
//		ePawn.m_orientationEnd = Rotator(m_SwitchObject.Location - ePawn.Location);
//
//		return true;
//	}
//
//	function bool IsSwitchInGoodAngle()
//	{
//		local float l_angledeg;
//		local vector l_targeting;
//
//		//if too much behind, don't do a thing, let it open magically
//		if (m_SwitchObject == None)
//			return false;
//		l_targeting = Normal(m_SwitchObject.Location - epawn.Location);
//		l_angledeg = GetDegreeAngleYaw(epawn.Rotation.Yaw, Rotator(l_targeting).Yaw);
////		log("angle " $ l_angledeg);
//		if (l_angledeg > 100)
//			return false;
//		return true;
//	}

//	function StartSwitchHandIK()
//	{
//		local float l_dist1;
//		local float l_dist2;
//
//		l_dist1 = VSize(m_SwitchObject.Location - epawn.GetBoneLocation('B L Hand'));
//		l_dist2 = VSize(m_SwitchObject.Location - epawn.GetBoneLocation('B R Hand'));
//
////		log("Start switch");
//		if (l_dist1 > l_dist2)
//		{
////			HandIKTargetRot = epawn.GetBoneRotation('B R Hand');
////			HandIKTargetRot.Pitch = Rotator(m_SwitchObject.Location - epawn.GetBoneLocation('B R Hand')).Pitch;
//			IsHandIKOnSwitch = 2;//right hand
////			SetHandIKTarget(m_SwitchObject.Location, 0.1, false);//will fade the hand IK to this object in 0.1 sec.
////			ePawn.SetBoneDirection('B R Hand', HandIKTargetRot, , 1, SBD_ROT);
//////			log("Start switch right");
//			ePawn.BlendAnimOverCurrent('LightSwchStNmFd_R',
//							1.0f,/*blendalpha*/
//							'B R Clavicle', /*ePawn.UpperBodyBoneName from bone*/
//							1,/*rate*/
//							0.0f,/*tween*/
//							epawn.TRANSITIONCHANNEL,
//							false,/*backward*/
//							0.1f,/*blendtime*/
//							false/*,loops ?*/
//							/*0.5f pause at this frame*/
//							);
//
//		}
//		else
//		{
////			HandIKTargetRot = epawn.GetBoneRotation('B L Hand');
////			HandIKTargetRot.Pitch = Rotator(m_SwitchObject.Location - epawn.GetBoneLocation('B L Hand')).Pitch;
//			IsHandIKOnSwitch = 1;//left hand
////			SetHandIKTarget(m_SwitchObject.Location, 0.1, true);//will fade the hand IK to this object in 0.1 sec.
////			ePawn.SetBoneDirection('B L Hand', HandIKTargetRot, , 1, SBD_ROT);
//////			log("Start switch left");
//			ePawn.BlendAnimOverCurrent('LightSwchStNmFd_L',
//								1.0f,/*blendalpha*/
//								'B L Clavicle', /*ePawn.UpperBodyBoneName from bone*/
//								1,/*rate*/
//								0.0f,/*tween*/
//								epawn.TRANSITIONCHANNEL,
//								false,/*backward*/
//								0.1f,/*blendtime*/
//								false/*,loops ?*/
//								/*0.5f pause at this frame*/
//								);
//
//		}
////		epawn.FadeHumanik(0.0f, 0.1f);//need to fade it out since hand bone coords are the one out of spacebases without humanik when calculating
//	}

	event NotifySwitchObject(Actor switchobject)
	{
//		bHandIKJustChange = true;
//		log("Set switchobj " $ m_SwitchObject);
//		m_SwitchObject = switchobject;
		m_LookInterestObject = switchobject;
	}

	event NotifyTouchWall(vector HitNormal, actor Wall)
	{
		//while sam touches the wall let humanik out
		bIsCollidingAWall = true;
		if (epawn.IsFadeHumanikDone() && (epawn.mFootIKGlobalWeight > 0.0001f))
			epawn.FadeHumanik(0.0f, 0.1f); //just in case!
	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		local vector normal, position;
		local rotator flatRot;

		// Because of the StepUp function in UnPhysics.cpp
		position = ePawn.Location;
		position.Z = ePawn.OldZ;

		flatRot = ePawn.Rotation;
		flatRot.Roll = 0;
		flatRot.Pitch = 0;

		bIsCollidingAWall = true;
		epawn.FadeHumanik(0.0f, 0.1f);

		if (IsPushingTowardFront(m_towardAngle) &&
			ePawn.CheckFence(normal, wall, position, flatRot) &&
			((HitNormal dot Vector(ePawn.Rotation)) < -0.707))
		{
			if (ePawn.bIsCrouched)
			{
				ePawn.bWantsToCrouch = false;
				ePawn.UnCrouch(false);
				m_LPStartTime = Level.TimeSeconds;
			}
			else if (m_LPStartTime < (Level.TimeSeconds - eGame.m_grabbingDelay))
			{
				m_EnterDir = GetPushingDir();
				ePawn.m_validFence = true;
				ePawn.SetRotation(Rotator(-normal));
				GoToState('s_Fence', 'FromGround');
				ePawn.SetBase(wall, normal);
			}
		}
		return true;  // don't notify pawn
	}

	function ProcessEEV()
	{
		GotoState('s_EEV');
	}

begin:
	if (bInTransition)
	{
		LOG("ERROR: This shouldn't be happening anymore. Each states finish his own stuff before coming back to PlayerWalking");
		//FinishAnim();           // finish any transitions from other states
		m_LPStartTime = 0.0;
	}
	bInTransition = false;
	Stop;

jumpstart:
	bInTransition = true;
	bJump = 0;

	if (ePawn.PlayJumpStart(CheckJumpStance()))
		FinishAnim();

	ePawn.DoJumping();

	GotoState('s_PlayerJumping');
	Stop;

OverObstacle:
	bInTransition = true;
	epawn.ResetHumanIKVars(1);
	SetFeetIK(false);
	ResetCTE();
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(ArrivalSpeedApprox(2.0));
	KillPawnSpeed();

	ePawn.m_locationEnd = ePawn.ToWorld(vect(84.0, 0, 0));
	m_camera.SetFixeTarget(ePawn.m_locationEnd, 125.0);

	if (m_CrStart)
		m_SMTemp = 0.3;
	else
		m_SMTemp = 0.1;

	ePawn.PlayAnimOnly(m_HoistSt, , m_SMTemp);
	ePawn.BlendAnimOverCurrent(m_HoistStB, m_HoistingBlend, , , m_SMTemp);

	if (m_SkipHasFloor)
	{
		FinishAnim();
		ePawn.AnimBlendToAlpha(EPawn.ACTIONCHANNEL, 0.0, 0.05f);
		ePawn.SetLocation(ePawn.m_locationEnd);
		m_camera.StopFixeTarget();
		ePawn.bWantsToCrouch = m_CrStart;
		epawn.ResetRootBone();
		ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
		bInTransition = false;
	}
	else
	{
		Sleep(ePawn.GetAnimTime(m_HoistSt) * 0.6 + m_SMTemp);
		ePawn.AnimBlendParams(EPawn.ACTIONCHANNEL, 0.0);
		ePawn.SetLocation(ePawn.m_locationEnd);
		m_camera.StopFixeTarget();
		epawn.ResetRootBone();
		ePawn.SetPhysics(PHYS_Falling);
		ePawn.PlayInAir();
		bInTransition = false;
		CheckFallGrab();
		GotoState('s_PlayerJumping');
	}
	epawn.ResetHumanIKVars(0);
	SetFeetIK(true);
	Stop;

OnObstacle:
	bInTransition = true;
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;
	epawn.ResetHumanIKVars(1);
	ResetCTE();
	SetFeetIK(false);
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(ArrivalSpeedApprox(2.0));
	KillPawnSpeed();

	if (m_CrStart)
		m_SMTemp = 0.3;
	else
		m_SMTemp = 0.1;

	ePawn.PlayAnimOnly(m_HoistSt, , m_SMTemp);
	ePawn.BlendAnimOverCurrent(m_HoistStB, m_HoistingBlend, , , m_SMTemp);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	ePawn.AnimBlendParams(EPawn.ACTIONCHANNEL, 0.0);
	epawn.ResetRootBone();
	epawn.ResetHumanIKVars(0);
	SetFeetIK(true);
	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);

	Stop;
}

state s_Vent
{
	Ignores ProcessSwitchCam, ProcessWhistle;

	function BeginState()
	{
		ePawn.bIsStealth = true;
		m_camera.m_forceTargetOffset = vect(0, 0, 0);
		// Once we came back, remove flag
		//log("s_Vent BeginState eEEVFrom:" $ GetEnum(enum'eEEVFromState', eEEVFrom));
		if (eEEVFrom != eEEVFrom_None)
		{
			eEEVFrom = eEEVFrom_None;
			return;
		}
		m_GECanGoForward = false;
		m_GECanGoBackward = false;
		Level.AddTotals(GST_numVent, 1);
		bInTransition = true;
		DiscardPickup();
		ForceGunAway();
		m_SMTemp = 0.0;
	}
	function EndState()
	{
		ePawn.bIsStealth = false;
		m_camera.m_forceTargetOffset = vect(0, 0, 0);
		//log("s_Vent EndState eEEVFrom:" $ GetEnum(enum'eEEVFromState', eEEVFrom));
		Interaction.PostInteract(Self);
		if (eEEVFrom != eEEVFrom_None)
			return;
		ePawn.bCollides = true; // failsafe
		ePawn.UnProne();
		if (m_camera.m_fixedTarget)
			m_camera.StopFixeTarget();
		m_camera.StopFixeRotation();
	}

	function bool CanInteract()
	{
		return !bInTransition && (!m_GECanGoForward || !m_GECanGoBackward);
	}
	function bool CanAddInteract(EInteractObject IntObj)
	{
		return !bInTransition && (!m_GECanGoForward || !m_GECanGoBackward) && (IntObj.class.name == 'EVentInteraction');
	}

	function SetCameraDead()
	{
		m_camera.SetMode(ECM_Dead);
		if (!bInTransition)
			m_camera.SetFixeLocation(Location, 0);
	}

	function PlayerMove(float DeltaTime)
	{
		local vector localSpeed, X, Y, Z, HitLocationLeft, HitLocationRight, HitNormalLeft, HitNormalRight, newX, newY, testPos, testExtent;
		local float outHeight, leftDist, rightDist;
		local bool pushFront, pushBack, playBackward;
		local float targetSpeed;

		if (bInTransition)
			return;

		pushFront = aForward > eGame.m_forwardGentle;
		pushBack = aForward < eGame.m_backwardGentle;

		testExtent = ePawn.GetExtent() + vect(0, 0, 6);
		m_GECanGoForward = !ePawn.FastPointCheck(ePawn.ToWorld(vect(71, 0, 2)), testExtent, ETT_AsPlayer, true);
		m_GECanGoBackward = !ePawn.FastPointCheck(ePawn.ToWorld(vect(-71, 0, 2)), testExtent, ETT_AsPlayer, true);

		GetAxes(ePawn.Rotation, X, Y, Z);
		targetSpeed = 40;

		if (pushFront && m_GECanGoForward)
		{
			ePawn.GroundSpeed = DampFloat(ePawn.GroundSpeed, targetSpeed, (STWDAMPING * targetSpeed), Level.m_dT);
			ePawn.Acceleration = X * (STWDAMPING * targetSpeed);
		}
		else if (pushBack && m_GECanGoBackward)
		{
			ePawn.GroundSpeed = DampFloat(ePawn.GroundSpeed, targetSpeed, (STWDAMPING * targetSpeed), Level.m_dT);
			ePawn.Acceleration = -X * (STWDAMPING * targetSpeed);
		}
		else
		{
			ePawn.GroundSpeed = DampFloat(ePawn.GroundSpeed, 0.0, (STWDAMPING * targetSpeed), Level.m_dT);
			ePawn.Acceleration = DampVec(ePawn.Acceleration, vect(0.0, 0.0, 0.0), (STWDAMPING * targetSpeed), Level.m_dT);
		}

		localSpeed = ePawn.ToLocalDir(ePawn.Velocity);

		if (Abs(localSpeed.X) > 0.1 && (pushFront || pushBack))
			m_SMTemp = DampFloat(m_SMTemp, 1.0, STWDAMPING, Level.m_dT);
		else
			m_SMTemp = DampFloat(m_SMTemp, 0.0, STWDAMPING, Level.m_dT);

		if (m_SMTemp == 0.0)
			ePawn.PauseAnim(0, true);
		else
			ePawn.PauseAnim(0, false);

		playBackward = ePawn.IsAnimBackward();
		if ((localSpeed.X < -0.01) && !playBackward)
			ePawn.LoopAnimOnly('VentPrWkFd0', , , true, true);
		else if ((localSpeed.X > -0.01) && playBackward)
			ePawn.LoopAnimOnly('VentPrWkFd0', , , false, true);

		ePawn.SetAnimRate(0, m_SMTemp);

		if (VSize(localSpeed) > 0.1 &&
			ePawn.Trace(HitLocationLeft, HitNormalLeft, ePawn.Location + Y * -45.0, ePawn.Location, , , ETT_AsPlayer, true) != None &&
			ePawn.Trace(HitLocationRight, HitNormalRight, ePawn.Location + Y * 45.0, ePawn.Location, , , ETT_AsPlayer, true) != None)
		{
			HitNormalRight.Z = 0;
			HitNormalRight = Normal(HitNormalRight);
			HitNormalLeft.Z = 0;
			HitNormalLeft = Normal(HitNormalLeft);

			if ((HitNormalLeft dot HitNormalRight) < 0.0) // must be same direction
				HitNormalLeft = -HitNormalLeft;

			newY = Normal(HitNormalLeft + HitNormalRight);
			newX = newY >> rot(0, -16384, 0);
			if ((Vector(ePawn.Rotation) dot newX) < 0.0)
				newX = -newX;
			ePawn.RotateTowardsRotator(Rotator(newX), 12000, 0.5);
			leftDist = VSize(ePawn.Location - HitLocationLeft);
			rightDist = VSize(ePawn.Location - HitLocationRight);
			if (Abs(leftDist - rightDist) > 1.0)
			{
				// deviating too much, move back to center
				if (rightDist > leftDist)
					ePawn.Move(Y * 0.1);
				else
					ePawn.Move(Y * -0.1);
			}
		}
	}

	function ProcessEEV()
	{
		eEEVFrom = eEEVFrom_Vent;
		GotoState('s_EEV');
	}

In:
	Interaction.SetInteractLocation(ePawn);
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(ArrivalSpeedApprox(2.0));
	ePawn.SetPhysics(PHYS_Walking);
	if (ePawn.bIsCrouched)
		ePawn.PlayAnimOnly(JumpLabel, , 0.1);
	else
		ePawn.PlayAnimOnly(JumpLabel, , 0.3);
	m_camera.SetFixeRotation(ePawn.Rotation);
	m_EnterDir = Interaction.ToWorld(vect(-35, 0, 0));
	m_WallHitNormal = Interaction.ToWorld(vect(35, 0, 0));
	m_camera.SetFixeTarget(m_EnterDir, (VSize(m_EnterDir - ePawn.Location) + VSize(m_WallHitNormal - m_EnterDir)) / ePawn.GetAnimTime(JumpLabel), m_WallHitNormal, ePawn.ProneHeight);
	Sleep(ePawn.GetAnimTime(JumpLabel) * 0.4);
	RumbleVibrate(2.0, 0.2, -0.2);
	m_camera.SetMode(ECM_Vent);
	FinishAnim();
	m_camera.StopFixeRotation();
	ePawn.Prone();
	ePawn.bCollides = false;
	ePawn.SetLocation(Interaction.ToWorld(vect(35, 0, 0)));
	ePawn.bCollides = true;
	ePawn.LoopAnimOnly('VentPrWkFd0');
	ePawn.PauseAnim(0, true);
	m_camera.StopFixeTarget();
	bInTransition = false;
	Interaction.PostInteract(Self);
	Stop;

InEEV:
	m_camera.SetMode(ECM_Vent);
	Stop;

OutFront:
	ePawn.PauseAnim(0, false);
	ePawn.PlayAnimOnly(JumpLabel);
	m_EnterDir = ePawn.ToWorld(vect(70, 0, 0));
	RumbleVibrate(2.0, 0.2, -0.2);
	if (m_SMInTrans)
		m_SMTemp = ePawn.CrouchHeight;
	else
		m_SMTemp = ePawn.StandHeight;

	m_camera.m_forceTargetOffset = vect(20.0, -25.0, 10.0);
	m_camera.SetFixeTarget(m_EnterDir, 700.0, ePawn.m_locationEnd + tmpVect(0, 0, m_SMTemp - ePawn.ProneHeight), ePawn.ProneHeight);
//	m_camera.SetFixeRotation(ePawn.Rotation + rot(0, 32768, 0));
	Sleep(0.1);
	m_camera.m_forcedPawnHeight = m_SMTemp;
	m_camera.SetMode(ECM_Walking);
	Sleep(0.5);
	m_camera.m_forceTargetOffset = vect(0, 0, 0);
	Sleep(0.5);

//	m_camera.StopFixeRotation();
	FinishAnim();
	m_camera.StopFixeTarget();
	ePawn.bCollides = false;
	ePawn.SetLocation(ePawn.m_locationEnd);
	if (!m_SMInTrans) // if med or high Vent exit, turn to right
		ePawn.SetRotation(ePawn.Rotation + rot(0, 16384, 0));
	ePawn.bCollides = true;
	ePawn.UnProne(m_SMInTrans, true);
	ePawn.ResetRootBone();
	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_Walking, true/*m_SMInTrans*/, -1, , -1);
	GotoState('s_PlayerWalking');

OutBack:
	RumbleVibrate(2.0, 0.2, -0.2);
	ePawn.PauseAnim(0, false);
	ePawn.bCollides = false;
	ePawn.SetLocation(ePawn.m_locationEnd);
	ePawn.bCollides = true;
	ePawn.PlayAnimOnly(JumpLabel, , , true);
	ePawn.UnProne(m_SMInTrans, true);
	m_camera.SetMode(ECM_Walking);
	FinishAnim();
	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_Walking, m_SMInTrans, -1, -1, -1);
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_Roll
// ----------------------------------------------------------------------
state s_Roll
{
	Ignores Fire, ProcessHeadSet, ProcessSwitchCam;

	function BeginState()
	{
		m_didSpecialTrans		= false;
		ePawn.bWantsToCrouch	= true;
		m_rollScope				= false;
		m_rollGetUp				= false;
		m_rollCrouch = ePawn.bIsCrouched;
	}

	function EndState()
	{
		if (m_didSpecialTrans) // was rolling
			RumbleShake(10.0, 0.0, -0.5); // fade out shake
		m_didSpecialTrans		= false;
		ePawn.bWantsToCrouch = !m_rollGetUp;
		bDuck = 0;
		SetTimer(0.f, false);    // reset timer for this state
	}

	function bool SetPawnRotation(float rotSpeed, float deltatime)
	{
		local rotator newRot;
		local vector pushingDir;

		pushingDir = GetPushingDir();
		if (VSize(pushingDir) > 0.0)
		{
			//Log("  4-SetPawnRotation, %f" $ rotSpeed $ "pushingDir = %f,%f,%f" $ pushingDir.x $ pushingDir.y $ pushingDir.z);
			newRot.Yaw = Rotation.Yaw + Rotator(pushingDir).Yaw;
			if ((Vector(newRot) dot Vector(ePawn.Rotation)) > 0.0)
			{
				return ePawn.RotateTowardsRotator(newRot, rotSpeed / 0.5, 0.5);
			}
		}
		return true;
	}

	function PlayerMove(Float DeltaTime)
	{
		local rotator prevRot, deltaRot;

		// Check to get out crouched/uncrouched
		if (bInTransition && bDuck > 0)
		{
			m_rollGetUp = !m_rollGetUp;
			bDuck = 0;
		}

		if (!bInTransition && bDuck == 0)
		{
			if (m_rollCrouch)
				m_rollGetUp = true;
			GotoState('s_PlayerWalking');
			prevWalkingRatio = ePawn.MovementRatio;
			return;
		}

		prevRot				= ePawn.Rotation;
		SetPawnRotation(15000, DeltaTime);
		deltaRot			= ePawn.Rotation - prevRot;
		ePawn.Velocity		= ePawn.Velocity >> deltaRot;
		ePawn.Acceleration	= ePawn.Acceleration >> deltaRot;
	}

	event NotifyAction()
	{
		if (!IsPushingGentle())
			KillPawnSpeed();
	}

	function Timer()
	{
		bInTransition = true;
		bDuck = 0;
		GotoState(, 'DoRoll');
	}

	function ProcessScope()
	{
		m_rollScope = true;
	}

FromWalking:
	SetTimer(0.2f, false);
	Stop;

DoRoll:
	m_didSpecialTrans = true;
	RumbleShake(100.0, 0.2, 0.0); // shake long time
	if (VSize(ePawn.Acceleration) == 0.0)
		GotoState('s_PlayerWalking');
	else
		ePawn.Acceleration = Normal(ePawn.Acceleration) * 10000;
	Level.AddTotals(GST_numRoll, 1);
	ePawn.bWantsToCrouch = true;
	ePawn.GroundSpeed = eGame.m_RollSpeed;
	ePawn.PlayRoll();
	FinishAnim();

	bInTransition = false;
	if (m_rollScope)
	{
		OnGroundScope();
	}
	else
	{
		if (m_rollGetUp)
			ePawn.bWantsToCrouch = false;
		ePawn.LoopAnim(ePawn.AWalkCrouch, 1.0, 0.0);
		ePawn.SynchAnim(ePawn.AJoggCrouch, 4, true, 0.0, 1.0);
		prevWalkingRatio = 1.0;
		ePawn.MovementRatio = prevWalkingRatio;
		ePawn.SoundWalkingRatio = prevWalkingRatio;
		GotoState('s_PlayerWalking');
	}
}

// ----------------------------------------------------------------------
// state PlayerFlying
// ----------------------------------------------------------------------
state PlayerFlying
{
	Ignores Bump, ProcessSwitchCam; // DPadDown used to move straight down

	function BeginState()
	{
		Pawn.SetPhysics(PHYS_Flying);
		m_camera.SetMode(ECM_FSphere);
	}

	// DPadUp used for moving straight up
	function ProcessHeadSet(float i)
	{
		if (i != Goggle.SWITCH_EEV)
			Global.ProcessHeadSet(i);
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z;

		GetAxes(Rotation, X, Y, Z);
		Pawn.Acceleration = (aForward * X + aStrafe * Y) * 30000;
		Pawn.Acceleration.Z += bDPadUp * 30000;
		Pawn.Acceleration.Z -= bDPadDown * 30000;

		ePawn.bLuminosityCalculated = true;
		ePawn.LuminosityFactor = 0.0f;

		if (Pawn.Acceleration == vect(0, 0, 0))
			Pawn.Velocity = vect(0, 0, 0);

		ePawn.ForceWaitingPose(PHYS_None);
	}
}

// ----------------------------------------------------------------------
// Use this for any situation where Player should use Palm
// ----------------------------------------------------------------------
state s_Camera
{
	Ignores AltFire, Fire, ProcessHeadSet, ProcessOpsat;

	function BeginState()
	{
//		log("In_Camera");
		JumpLabelPrivate = '';
		KillPawnSpeed();
		//clear out any walkin channels that may have been stcuk
		ePawn.PauseAnim(0, true);
		ePawn.AnimBlendToAlpha(EPAWN.EXTRABASEMOVEMENTCHANNEL, 0.0, 0.1);
		ePawn.AnimBlendToAlpha(EPAWN.FADEBASEMOVEMENTCHANNEL, 0.0, 0.1);
		ePawn.AnimBlendToAlpha(EPAWN.FADEEXTRABASEMOVEMENTCHANNEL, 0.0, 0.1);
		ePawn.AnimBlendToAlpha(EPAWN.BLENDMOVEMENTCHANNEL, 0.0, 0.1);
		ePawn.AnimBlendToAlpha(EPAWN.FADEBLENDMOVEMENTCHANNEL, 0.0, 0.1);
		bPendingCamera = false;
	}

	function UsePalm(bool bUse)
	{
//		log("Camera UsePalm" $ bUse);
		if (!bUse)
			Global.UsePalm(bUse);
	}

	function bool OnGroundScope()
	{
		//log("Camera OnGroundScope" @ GetEnum(enum'ECamMode', m_camera.m_camMode));
		if (m_camera.m_camMode != ECM_Walking)
		{
			//log("    JumpLabelPrivate = 'BackToTargeting' & return Global.OnGroundScope()");
			JumpLabelPrivate = 'BackToTargeting';
			return Global.OnGroundScope();
		}
		else
		{
			//log("    GotoState(,'End')");
			GotoState(, 'End');
		}
	}

	function NotifyGoggleActivated()
	{
		//log("Camera NotifyGoggleActivated" @ GetEnum(enum'ePlayerView', m_eActiveView) @ Goggle.HasAvailableCam());
		if (Goggle.HasAvailableCam())
			Goggle.SwitchCam(CAM_InOut);
		else
			GotoState(, 'End');
	}

	function PlayCamAnim(INT in_mode)
	{
		if (in_mode == 0)
			ePawn.PlayAnimOnly('PalmStNtBg0', , 0.3);
		if (in_mode == 1)
			ePawn.LoopAnimOnly('PalmCrAlNt0', , 0.4);
		if (in_mode == 2)
			ePawn.LoopAnimOnly('PalmStAlNt0', , 0.1);
	}

	function name GetCamReturnState()
	{
		return 's_PlayerWalking';
	}

	function ProcessPawnLostIt()
	{
		//log("ProcessPawnLostIt" @ Goggle.IsInCamMode());
		if (Goggle.IsInCamMode())
			Goggle.SwitchCam(CAM_InOut);
	}
	function MayFall()
	{
		ProcessPawnLostIt();
		SheathWeapon(, , , true);
		Global.MayFall();
	}

	event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		local EGameplayObject pLocCamera;
		// Escape from camera instead of going into Pause menu
		if (Level.Pauser == None && Action == IST_Press && Key == "PauseMenu")
		{
			if (Goggle.currentCamera != -1)
			{
				if (Goggle.GetCurrentCam(pLocCamera))
				{
					if (pLocCamera != None)
						pLocCamera.DoExit();
				}
			}
			// Don't process ESC key
			returnValue = true;
		}
		else
			returnValue = Super.KeyEvent(Key, Action, Delta, iKey);

		return returnValue;
	}
BackToTargeting:
	Stop;

RecoilAndHolster:
	// Finish recoil anim
	FinishAnim(EPawn.ACTIONCHANNEL);
	// Sheath weapon
	SheathWeapon();
	FinishAnim(EPawn.ACTIONCHANNEL);

Begin:
	//log("begin animation");
	// wait for end of weapon sheathing
// BEGIN USELESS BUT LEFT FOR THE CAUSE!
	if (IsAlphaAnimated(EPawn.ACTIONCHANNEL))
		FinishAnim(EPawn.ACTIONCHANNEL);
	ForceGunAway(true); //make sure it was a gun anim !
// END USELESS
	DiscardPickup();

	// Calling switch hud here fasten the process
	// to switch into cam control mode
	m_camera.SetMode(ECM_Walking);
	Goggle.SwitchMode(, eForce_In);

	if (!ePawn.bIsCrouched)
	{
		PlayCamAnim(0);
		FinishAnim();
	}
//	log("finish animation1");

	// play palm anim dynamically
	if (ePawn.bIsCrouched)
		PlayCamAnim(1);
	else
		PlayCamAnim(2);

//	log("done begin");
	Stop;

End:
	//log("[EPlayerController::End GOTO]");
	Goggle.SynchGoggleStatus();
	if (!ePawn.bIsCrouched)
	{
		ePawn.PlayAnimOnly('PalmStNtBg0', , 0.3, true);
		FinishAnim();
	}
	GotoState(GetCamReturnState());
}

function float GetGroundSpeed()
{
	if (ePawn.bIsCrouched)
		return m_speedWalkFPCr;
	else
		return m_speedWalkFP;
}

// ----------------------------------------------------------------------
// state s_Targeting (BASE STATE)
// ----------------------------------------------------------------------
state s_Targeting
{
	function BeginState()
	{
		FastIKFade();

		ePawn.SetPhysics(PHYS_Walking);
		m_useTarget	= true;
		// adjust hand if any object is hold
		AdjustHandItem();
	}

	event float StepDampingFadeOut()
	{
		// smooth step of Sam
		return 20.0f;
	}

	function ReduceCameraSpeed(out float turnMul)
	{
		turnMul = m_turnMul;
	}

	function EndState()
	{
		m_useTarget	= false;

		if (!bInTransition)
		{
			if (AnimatedGun != None)
			{
//				log("ForceGunAway");
				ForceGunAway(true);
			}
			else
			{
//				log("Sheathweapon");
				SheathWeapon(, , , true);
			}
		}
	}

	// Mission failed to bring back in 3rd person
	function ProcessEndMission()
	{
		bFire = 0; // Force this so that ProcessScope may be valid
		ProcessScope();
	}

	// Make sure we don't lose weapon while using it
	function NotifyLostInventoryItem(EInventoryItem Item)
	{
		// Force release fire
		bFire = 0;
		if (Item != None && Item == ePawn.HandItem)
			ProcessScope();
		// Reset things
		Global.NotifyLostInventoryItem(Item);
	}

	function SwitchCameraMode()
	{
		//return; // alaincamera
		if (ePawn.bIsCrouched)
			m_camera.SetMode(ECM_FirstPersonCr);
		else
			m_camera.SetMode(ECM_FirstPerson);
	}

	function float GetGroundSpeed()
	{
		if (bPeeking)
			return 30.0;
		if (ePawn.bIsCrouched)
			return m_speedWalkFPCr;
		else
			return m_speedWalkFP;
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, NewAccel;
		local float pushingForce, speed, animRate;

		speed = VSize(ePawn.Velocity);

		pushingForce = GetPushingForce();
		GetAxes(Rotation, X, Y, Z);

		// Update acceleration.
		NewAccel            = aForward * X + aStrafe * Y;
		NewAccel.Z          = 0;
		ePawn.Acceleration  = NewAccel;
		ePawn.Acceleration *= eGame.m_onGroundAccel;

		ePawn.MovementRatio = speed / GetGroundSpeed();

		CheckForCrouch();
		if (ePawn.bIsCrouched != ePawn.bWantsToCrouch)
		{
			if (ePawn.bWantsToCrouch || (ePawn.FastPointCheck(ePawn.ToWorld(tmpVect(0.0, 0.0, ePawn.StandHeight - ePawn.CrouchHeight)), vect(35, 35, 87.5), ETT_AsPlayer, true)))
				m_camera.m_flipCrouch = 2;
		}

		if (bInGunTransition)
			ePawn.SetIKFade(1.0, 1.0);
		else
			FastIKFade();
		ePawn.AimAt(AAVERT, Vector(Rotation), Vector(ePawn.Rotation), 0, 0, -90, 90);

		if (Level.bMultiplayerMap)
			animRate = 1.0;
		else
			animRate = 0.6;

		PlayOnGroundSniping(pushingForce > eGame.m_gentleForce, pushingForce * GetGroundSpeed(), true, animRate);

		if (!bInGunTransition)
			bPeeking = false;
	}

	function bool CanAccessQuick()
	{
		return !bInTransition && !bInGunTransition;
	}

	function bool CanSwitchToHandItem(EInventoryItem Item)
	{
		return Item.IsA('ESecondaryAmmo');
	}
}

// ----------------------------------------------------------------------
// state s_FirstPersonTargeting
// ----------------------------------------------------------------------
state s_FirstPersonTargeting extends s_Targeting
{
	Ignores ReturnFromInteraction; // Make sure not to go back in walkin from a Trigger Interaction

	function BeginState()
	{
		Level.AddTotals(GST_numOnGroundAiming, 1);
		Super.BeginState();

		if (!bInTransition)
			DrawWeapon();

		ePawn.SoundWalkingRatio = 0.45f;
		//start breathing
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH_NOARMS, epawn.BITOP_OREQUAL);

		SetFeetIK(true, 0.1f); //fade out instead of snapping

		bFire = 0; //funny patch for bug 47069.  Player could stay stuck in firspersontargeting if entering while pressing the trigger
		bAltFire = 0; //funny patch for bug 47069.  Player could stay stuck in firspersontargeting if entering while pressing the trigger

	}

	function EndState()
	{
		bPeeking = false; // anti-bug
//		log("out firstperson");
		RestoreView(ePlayerView_Targeting);

		// Force releasing trigger when getting out.
		bFire = 0;

		//were we reloading ?
		if (ActiveGun != None)
		{
			if (ActiveGun.GetStateName() == 's_Reloading')
				ActiveGun.ForceReload();
		}


		Super.EndState();

		// this needs to be after Super.EndState
		// make sur to reset everything related to MirrorAnim
//		log("Endstate firstperson, guntrans " $ bInGunTransition $ " left=" $ bLeftHandness $ " active=" $ ActiveGun);
		if (bInGunTransition && bLeftHandness && ActiveGun != None)
		{
			if (ActiveGun.AttachDATag == '')
			{
//				log("attach tag");
				AttachObject(ActiveGun, ActiveGun.AttachTag, -1, 0);
			}
			else
			{
//				log("attach object out");
				AttachObject(ActiveGun, '', 0, epawn.ACTIONCHANNEL, ActiveGun.AttachTagSwitch, ActiveGun.AttachAwayTag, ActiveGun.AttachDATag, ActiveGun.AttachTransitionRelPos, ActiveGun.AttachTransitionRelRot);
			}
		}
		//make sure we go back to a good pose (bug 2465, when falling while switching weapons)
		bIgnoreSwitchAnims = false;
		epawn.SwitchAnims();

		bInTransition = false;  //could happen when selecting a grenade in quick inventory while having the maingun in hand (or handgun)

		ePawn.MirrorAnim(false);
		bLeftHandness = false;
		//stop breathing
//		SetHandIK(false);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH_NOARMS, epawn.BITOP_CLEAR);
		epawn.m_MainGunupNoiseTarget = 0.0f;
		epawn.m_GunupNoiseTarget = 0.0f;
		GunUpTimer = 0.1 + (FRand() * 0.2);//updates every 0.1 to 0.3 secs on next time...

		SetFeetIK(false, 0.1f); //fade out instead of snapping
	}

	event PerformCoopAction()
	{
		PerformWalkCoopAction();
	}

	function CheckWallInFrontForGunUp(float deltatime)
	{
		local vector HitLocation, HitNormal, from, to;
		local bool l_wallinfront;

		if (ActiveGun == None)
			return;

		GunUpTimer -= deltatime;
		if (GunUpTimer < 0)
		{
			GunUpTimer = 0.1 + (FRand() * 0.2);//updates every 0.1 to 0.3 secs
			if (epawn.IsMirrorAnim())
				from = ePawn.ToWorld(vect(20.0, -20.0, 40.0));
			else
				from = ePawn.ToWorld(vect(20.0, 20.0, 40.0));
			to = from + ePawn.ToWorldDir(vect(60, 0, 0));
			l_wallinfront = (ePawn.Trace(HitLocation, HitNormal, to, from, vect(0, 0, 0), , ETT_AsPlayer, true) != None);
			if (l_wallinfront)
			{
				if (ActiveGun == MainGun)
				{
					if (epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_GUNUP, epawn.BITOP_AND) == 0)
					{
						ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_MAINGUNUP, epawn.BITOP_OREQUAL);
						epawn.m_MainGunupNoiseTarget = 1.0f;
						epawn.m_GunupNoiseTarget = 0.0f;
					}
				}
				else if (ActiveGun == HandGun)
				{
					if (epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_MAINGUNUP, epawn.BITOP_AND) == 0)
					{
						ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_GUNUP, epawn.BITOP_OREQUAL);
						epawn.m_MainGunupNoiseTarget = 0.0f;
						epawn.m_GunupNoiseTarget = 1.0f;
					}
				}
			}
			else
			{
				epawn.m_GunupNoiseTarget = 0.0f;
				epawn.m_MainGunupNoiseTarget = 0.0f;
			}
		}
	}

	function PlayerMove(float DeltaTime)
	{
		Super.PlayerMove(DeltaTime);
		if (bWasLeftHand)
		{
			ProcessSwitchHandness();
			bWasLeftHand = false;
		}
		if (Level.bMultiplayerMap == false)
			CheckWallInFrontForGunUp(DeltaTime);
		//else
		//{
		//	//keep this part commented, ugly to say no while aiming
		//	m_LookInterestObject = None;
		//	PawnLookAt();	//may say no for invalid coop move
		//}

	}

	function bool CanSwitchGoggleManually()
	{
		return true;
	}

	function CheckRepeatFire(float fDeltaSeconds)
	{
		MainGun.eROFMode = ROF_Auto;
		MainGun.PlayEmptySound = false;

		if (fRepeatFireTick >= 0.25)
			ProcessFire();
		else
			fRepeatFireTick += fDeltaSeconds;
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		if (IntObj.class.name == 'EDoorInteraction' ||
			IntObj.class.name == 'ETriggerInteraction')
			return true;
	}

	function bool CanInteract()
	{
		return !bInTransition && !bInGunTransition;
	}

	function NotifyFiring()
	{
		if (ePawn.WeaponStance == 1)
		{
			RumbleVibrate(0.07, 0.75, 0.0);
			if (!ePawn.bIsCrouched)
				ePawn.BlendAnimOverCurrent('WaitStSpFr1', 1, ePawn.UpperBodyBoneName, , , , , 0.025f);
			else
				ePawn.BlendAnimOverCurrent('WaitCrSpFr1', 1, ePawn.UpperBodyBoneName, , , , , 0.025f);
		}
		else
			Global.NotifyFiring();
	}

	function NotifySwitchItem(EInventoryItem newItem)
	{
		//log("NotifySwitchItem newItem:" $ newItem $ " ActiveGun:" $ ActiveGun);
		if (!newItem.IsA('EWeapon'))
			ProcessScope();
		// Do not process all this if the call is to switch to current ActiveGun
		// This happen from the BeginState -> DrawWeapon();
		else if (newItem != ActiveGun)
		{
			if (bLeftHandness)
				ProcessSwitchHandness();
			bIgnoreSwitchAnims = true;
			m_useTarget	= false;
			bInTransition = true;
			SheathWeapon();
			epawn.m_GunupNoiseTarget = 0.0f;
			epawn.m_MainGunupNoiseTarget = 0.0f;
			GotoState(, 'SwitchWeapon');
		}
	}

	function ProcessScope()
	{
		if (bInGunTransition)
			return;
		if (ePawn.PressingFire() || ePawn.PressingAltFire())
			return;
		GotoState('s_PlayerWalking');
	}

	function ProcessSwitchHandness(optional bool forceIt)
	{
//		log("ProcessSwitchHandness trans" $ bInTransition $ ", guntrans " $ bInGunTransition $ " left=" $ bLeftHandness $ " active=" $ ActiveGun);
		if (!bInTransition && !bInGunTransition && (!ePawn.IsTweening(ePawn.REFPOSECHANNEL) || forceIt) && !epawn.IsAnimating(epawn.OBJECT_OVERRIDE_CHANNEL))
		{
			bLeftHandness = !bLeftHandness;
			ePawn.StopAnimating();
			ActiveGun.BackupAttachBone();

			if (bLeftHandness)
				AttachObject(ActiveGun, ActiveGun.AttachTagSwitch, -1, 0);
			else
				AttachObject(ActiveGun, ActiveGun.AttachTag, -1, 0);

			ePawn.MirrorAnim(bLeftHandness);
			Level.AddTotals(GST_numSwitchHandness, 1);
			if (VSize(ePawn.Velocity) < 1.0) // play switch anim if not moving
			{
				ePawn.AnimBlendParams(ePawn.ACTIONCHANNEL, 1, 0.0, 0.0);
				if (ActiveGun == HandGun)
				{
					if (ePawn.bIsCrouched)
						ePawn.PlayAnim('waitcrspsw1', 1.0, , ePawn.ACTIONCHANNEL, true);
					else
						ePawn.PlayAnim('waitstspsw1', 1.0, , ePawn.ACTIONCHANNEL, true);
				}
				else
				{
					if (ePawn.bIsCrouched)
						ePawn.PlayAnim('waitcrspsw2', 1.0, , ePawn.ACTIONCHANNEL, true);
					else
						ePawn.PlayAnim('waitstspsw2', 1.0, , ePawn.ACTIONCHANNEL, true);
				}
			}
		}
	}

	function ProcessSwitchAttachment()
	{
		if (ActiveGun != None && ActiveGun == MainGun && EMainGun(MainGun).CanSwitchAttach())
		{
			bWasLeftHand = bLeftHandness;
			if (bLeftHandness)
				ProcessSwitchHandness(true);
			bInTransition = true;	//not to sheathweapon when exitting state
			GotoState('s_SwitchAttachment');
		}
	}

	// from cam
	function bool OnGroundScope()
	{
		ChangeView(ePlayerView_Targeting);
		return false;
	}
	function UsePalm(bool bUse)
	{
		if (bUse == false)
			Global.UsePalm(bUse);
		else
		{
			bPendingCamera = true;
			GotoState(, 'UsePalmCheck');
		}
	}

	function NotifyStartCrouch()
	{
		m_camera.SetMode(ECM_FirstPersonCr);
	}

	function NotifyEndCrouch()
	{
		m_camera.SetMode(ECM_FirstPerson);
	}

	function ProcessZoomToggle()
	{
		local bool prevLeftHand;
		// Don't come in if pushing too much to prevent
		// hitting zoom while moving by mistake
		if (aTurn > 0.7)
			return;
		if (ActiveGun == MainGun && !bInGunTransition)
		{
			mouseWheelFactorModifiable = false;
			bInTransition = true; // prevent the SheathWeapon
			prevLeftHand = bLeftHandness;
			GotoState('s_PlayerSniping');
			if (prevLeftHand)
			{
				ePawn.MirrorAnim(true);
				bLeftHandness = true;
			}
		}
	}

UsePalmCheck:
	if (bLeftHandness)
	{
		ProcessSwitchHandness();
		FinishAnim(ePawn.ACTIONCHANNEL);
		bInTransition = true;
	}
	else
		bInTransition = true;

	bPendingCamera = true;
	GotoState('s_Camera', 'RecoilAndHolster');
	Stop;

SwitchWeapon:
	FinishAnim(EPawn.ACTIONCHANNEL);
	DrawWeapon();
	epawn.AnimBlendParams(epawn.ACTIONCHANNEL, 1.f, 0.0f, 0.0f, ePawn.UpperBodyBoneName);
	bIgnoreSwitchAnims = false;
	FinishAnim(EPawn.ACTIONCHANNEL);
	m_useTarget	= true;
	bInTransition = false;
	Stop;

FromBash:
	Sleep(0.25f);//give time to camera to aim at the good direction
Begin:
	// will not happen from Sniper mode
	// DrawWeapon in BeginState to prevent a PlayerMove with bInGunTransition==false
	if (!bInTransition)
		FinishAnim(EPawn.ACTIONCHANNEL);

	bPeeking = false;

	SwitchCameraMode();
	ChangeView(ePlayerView_Targeting);
	bInTransition = false;

	// If mission failed happened during draw weapon anim
	// send after anim is over.
	if (iGameOverMsg != -1)
	{
		ProcessScope();
	}
}

// ----------------------------------------------------------------------
// state s_PlayerSniping
// ----------------------------------------------------------------------
state s_PlayerSniping extends s_Targeting
{
	Ignores ProcessSwitchCam, ProcessOpsat;

	function BeginState()
	{
		Level.AddTotals(GST_numSniping, 1);
		Super.BeginState();
		ePawn.PlaySound(Sound'FisherEquipement.Play_FN2000Zoom', SLOT_Interface);
		KillPawnSpeed();
	}

	function EndState()
	{
		Super.EndState();
		EMainGun(ActiveGun).SetSniperMode(false);
		RestoreView(ePlayerView_Sniper);
		bHideSam = false;
		bSniping = false;
		mouseWheelFactorModifiable = true;
	}

	function float GetSniperPosVar()
	{
		if (ePawn.bIsCrouched)
			return 1.2;
		else
			return 1.0;
	}

	function ReduceCameraSpeed(out float turnMul)
	{
		if (m_camera.m_camMode == ECM_FirstPerson)	// turn fast like OverShoulder while reloading
			turnMul = m_turnMul;
		else
		{
			turnMul = (EMainGun(ActiveGun).GetZoom() / DesiredFOV) * 0.5;
			//log(EMainGun(ActiveGun).GetZoom() @ EMainGun(ActiveGun).GetZoom() / DesiredFOV @ turnMul);
			if (m_holdingBreath)
				turnMul /= 2;
		}
	}

	function SwitchCameraMode()
	{
		if (bHideSam)
			m_camera.SetMode(ECM_Sniping);
		else if (ePawn.bIsCrouched)
			m_camera.SetMode(ECM_FirstPersonCr);
		else
			m_camera.SetMode(ECM_FirstPerson);
	}

	// Reload in Sniper mode stuff
	function NotifyReloading()
	{
		EMainGun(ActiveGun).SetSniperMode(false);
		bHideSam = false;
		bSniping = false;
		RestoreView(ePlayerView_Sniper);
		SwitchCameraMode();
		Global.NotifyReloading();
		GotoState(, 'Reload');
	}

	function ProcessScope()
	{
		if (!bInGunTransition && !ePawn.PressingFire())
			GotoState('s_PlayerWalking');
	}

	function ProcessHeadSet(float i)
	{
		if (ePawn.HandItem == None || bInGunTransition || bInTransition)
			return;
		Global.ProcessHeadSet(i);
	}

	// Step zoom (Deactivated)
	function ProcessZoomInOut()
	{
		if (bInGunTransition)
			return;

		EMainGun(ActiveGun).Zoom();
	}
	// Zoom In
	function ProcessZoomIn()
	{
		if (bInGunTransition)
			return;

		EMainGun(ActiveGun).ZoomIn();
	}
	// Zoom Out
	function ProcessZoomOut()
	{
		if (bInGunTransition)
			return;

		EMainGun(ActiveGun).ZoomOut();
	}
	function ProcessZoomToggle()
	{
		if (bInGunTransition)
			return;

		// Get out
		bInTransition = true; // prevent the SheathWeapon
		mouseWheelFactorModifiable = true;
		// To be overridden in s_RappellingSniping
		ReturnFromSniping();
	}
	function ReturnFromSniping()
	{
		GotoState('s_FirstPersonTargeting');
	}

	function CheckRepeatFire(float fDeltaSeconds)
	{
		if (EMainGun(ActiveGun).IsSniperActive())
			return;
		MainGun.eROFMode = ROF_Auto;
		MainGun.PlayEmptySound = false;

		if (fRepeatFireTick >= 0.25)
			ProcessFire();
		else
			fRepeatFireTick += fDeltaSeconds;
	}

	function NotifyAltFiring()
	{
		EMainGun(ActiveGun).SetSniperMode(false);
		bHideSam = false;
		bSniping = false;
		RestoreView(ePlayerView_Sniper);
		SwitchCameraMode();
		Global.NotifyAltFiring();
		GotoState(, 'Sniped');
	}

	function PlayerMove(float DeltaTime)
	{
		if (m_holdingBreath)
			Level.AddTotals(GST_timeHoldBreath, DeltaTime);

		// Movement only allowed when breathing
		if (!m_holdingBreath)
			Super.PlayerMove(DeltaTime);
		else
		{
			// Check for crouch
			CheckForCrouch();
			// Stop movement
			KillPawnSpeed();
			// Make sure animation plays in case we see Sam
			PlayOnGroundSniping(false, 0, true);
			ePawn.AimAt(AAVERT, Vector(Rotation), Vector(ePawn.Rotation), 0, 0, -90, 90);
		}
	}

	function float GetGroundSpeed()
	{
		return m_speedWalkSniping;
	}

	function bool CanAccessQuick()
	{
		return false;
	}

Sniped:
	FinishAnim(EPawn.ACTIONCHANNEL);
	bInTransition = true;
	ReturnFromSniping();
	Stop;

Reload:
	FinishAnim(EPawn.ACTIONCHANNEL);
Begin:
	if (!ChangeView(ePlayerView_Sniper))
		Stop;
	bHideSam = true;
	bSniping = true;
	SwitchCameraMode(); //needs this in coop, so watch out if you remove this line !
	EMainGun(ActiveGun).SetSniperMode(true);
	bInTransition = false;
}

state s_EEV
{
	Ignores ProcessSwitchCam, ProcessOpsat, CanSwitchGoggleUp;

	function BeginState()
	{
		//log("EEV Begin eEEVFrom:" $ GetEnum(enum'eEEVFromState', eEEVFrom));
		mouseWheelFactorModifiable = false;
		bHideSam = true;
		m_useTarget = true;
		// Kill all movement
		KillPawnSpeed();

		Level.AddTotals(GST_numEEV, 1);

		// Set m_camera mode
		if (eEEVFrom == eEEVFrom_Vent)
		{
			m_camera.SetMode(ECM_VentEEV);
			ePawn.PauseAnim(epawn.BASEMOVEMENTCHANNEL, true);
		}
		else if (eEEVFrom == eEEVFrom_Split)
			m_camera.SetMode(ECM_SplitJumpEEV);
		else
		{
			//keep feet ik as well
			SetFeetIK(true);
			m_camera.SetMode(ECM_EEV);
		}

		EEV.Init(self);
		Goggle.ForceGoggleDown();
		ChangeView(ePlayerView_EEV);
	}
	function EndState()
	{
		//log("EEV End eEEVFrom:" $ GetEnum(enum'eEEVFromState', eEEVFrom));
		mouseWheelFactorModifiable = true;
		bHideSam = false;
		m_useTarget = false;
		EEV.Desinit();
		Goggle.SynchGoggleStatus();
		NotifyMenu(eMenuEvent_Computer, 0); // When Sam die call it -- fix Bug Id 29759
		RestoreView(ePlayerView_EEV);
		SetCameraFOV(self, DesiredFOV);
		if (eEEVFrom == eEEVFrom_None)
			ePawn.ForceWaitingPose(PHYS_None, false, -1, -1, -1);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_EEV, epawn.BITOP_CLEAR);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_EEV_VENT, epawn.BITOP_CLEAR);
	}

	function ProcessZoomInOut()
	{
		// Can't zoom while doing something in EEV
		if (EEV.eCurrentAction > eEEVActions_Scan)
			return;

		EEV.EEVZoom(false);
	}
	function ProcessZoomIn()
	{
		// Can't zoom while doing something in EEV
		if (EEV.eCurrentAction > eEEVActions_Scan)
			return;

		EEV.EEVZoomIn();
	}
	function ProcessZoomOut()
	{
		// Can't zoom while doing something in EEV
		if (EEV.eCurrentAction > eEEVActions_Scan)
			return;

		EEV.EEVZoomOut();
	}
	function ProcessZoomToggle()
	{
		// Can't zoom while doing something in EEV
		if (EEV.eCurrentAction > eEEVActions_Scan)
			return;

		//log("EEV ProcessZoomToggle OUT eEEVFrom:" $ GetEnum(enum'eEEVFromState', eEEVFrom));
		EPawn.PlaySound(Sound'SCX_FisherGadget.Play_Sfx_EEV_ZoomOut', SLOT_Interface);
		ReturnFromInteraction();
	}
	function ResetFOV()
	{
		EEV.EEVZoom(true);
	}

	function ProcessWhistle()
	{
		// No whistle in vents
		if (eEEVFrom != eEEVFrom_Vent)
			Global.ProcessWhistle();
	}

	function ReturnFromInteraction()
	{
		if (eEEVFrom == eEEVFrom_Vent)
			GotoState('s_Vent', 'InEEV');
		else if (eEEVFrom == eEEVFrom_Split)
			GotoState('s_Split', 'InEEV');
		else
			GotoState('s_PlayerWalking');
	}

	function QuitComputer()
	{
		//log("EEV QuitComputer eEEVFrom:" $ GetEnum(enum'eEEVFromState', eEEVFrom));
		NotifyMenu(eMenuEvent_Computer, 0);
		if (Interaction != None)
			Interaction.PostInteract(self);
	}

	function bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		returnValue = Super.KeyEvent(Key, Action, Delta, iKey);

		// Prevent
		if (Interaction != None && Level.Pauser == None)
			returnValue = Interaction.KeyEvent(Key, Action, Delta, iKey);

		return returnValue;
	}

	function ReduceCameraSpeed(out float turnMul)
	{
		turnMul = (FOVAngle / DesiredFOV) * 0.5;
	}

	function float GetGroundSpeed()
	{
		return m_speedWalkSniping;
	}

	function PlayerTick(float deltaTime)
	{
		//LPS: Axis inputs are always blocked in the PC version when interacting in menus
		//     We can't call KillPawnSpeed since we need to process eventPlayerInput when interacting
		//     with the computer. (resets bFire when using the mouse in the menus)
		Super.PlayerTick(deltaTime);

		// Block input when EEVin' something
		//if (EEV == None || EEV.eCurrentAction <= eEEVActions_Scan)
		//	Super.PlayerTick(deltaTime);
		//else
		//	KillPawnSpeed();
	}

	function PlayerMove(float deltaTime)
	{
		local vector X, Y, Z, NewAccel;
		local float pushingForce, speed, animRate;

		if (eEEVFrom == eEEVFrom_Vent)
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_EEV_VENT, epawn.BITOP_OREQUAL);
		if (eEEVFrom != eEEVFrom_None)
			return;

		speed = VSize(ePawn.Velocity);

		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_EEV, epawn.BITOP_OREQUAL);

		pushingForce = GetPushingForce();
		GetAxes(Rotation, X, Y, Z);

		// Update acceleration.
		NewAccel            = aForward * X + aStrafe * Y;
		NewAccel.Z          = 0;
		ePawn.Acceleration  = NewAccel;
		ePawn.Acceleration *= eGame.m_onGroundAccel;

		ePawn.MovementRatio = speed / GetGroundSpeed();

		CheckForCrouch();

		if (eEEVFrom == eEEVFrom_None)
			animRate = 1.0;
		else
			animRate = 0.6f;
		PlayOnGroundSniping(pushingForce > eGame.m_gentleForce, pushingForce * GetGroundSpeed(), true, animRate, true, true);
	}

	function ProcessEndMission()
	{
		EPawn.PlaySound(Sound'SCX_FisherGadget.Stop_Sfx_EEV_Scan', SLOT_Interface);
	}
}

// ----------------------------------------------------------------------
// state s_SwitchAttachment
// ----------------------------------------------------------------------
state s_SwitchAttachment
{
	Ignores ProcessSwitchCam;

	function BeginState()
	{
		Level.AddTotals(GST_numSwitchAttachment, 1);
		KillPawnSpeed();
		bInTransition = true;
		bInGunTransition = true;
		eTransition = PAWNTRANS_Switching;
		m_camera.SetMode(ECM_Walking);
		m_camera.m_abMaxPitch = 4000;
	}

	function EndState()
	{
		m_camera.m_abMaxPitch = 0;
	}

	function bool StepSwitchAttachment(eSwitchAttachPart Part)
	{
		local EMainGun mainGun;
		mainGun = EMainGun(ActiveGun);
		return mainGun.SwitchPart(Part);
	}

	function NotifyWeapon1()
	{
		EMainGun(ActiveGun).StepSwitch(1);
	}
	function NotifyWeapon2()
	{
		EMainGun(ActiveGun).StepSwitch(2);
	}
	function NotifyWeapon3()
	{
		EMainGun(ActiveGun).StepSwitch(3);
	}
	function NotifyWeapon4()
	{
		EMainGun(ActiveGun).StepSwitch(4);
	}

	function ProcessHeadSet(float i)
	{
		// Quick switch goggle mode
		Goggle.SwitchMode(i);
	}

	// TODO fix this
	function AnimEnd(int Channel);

begin:
	// Check if needs to crouch
	if (!ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = true;
		ePawn.PlayAnimOnly(ePawn.AWaitCrouchIn, , 0.1);
		FinishAnim();
	}

	// begin anim
	ePawn.PlayAnimOnly('FN2KCrAtBg2', , 0.4);
	FinishAnim();

	if (StepSwitchAttachment(WPART_Scope))
	{
		ePawn.PlayAnimOnly('FN2KCrAtTp2', ,);
		FinishAnim();
	}
	if (StepSwitchAttachment(WPART_Grip))
	{
		ePawn.PlayAnimOnly('FN2KCrAtBm2', ,);
		FinishAnim();
	}
	// Only use end anim if mag change was not called
	else
	{
		ePawn.PlayAnimOnly('FN2KCrAtBg2', , , true);
	}
	FinishAnim();

	EMainGun(ActiveGun).SwitchAttachment();
	NotifyMenu(eMenuEvent_WeaponChanged);
	bInGunTransition = false;

	GotoState('s_FirstPersonTargeting');
}

function bool CheckInAirHoist(vector locationEnd, rotator orientationEnd, name hoistCr, vector hoistCrOffset)
{
	local vector HitLocation, HitNormal;

	m_HoistCr = hoistCr;
	m_HoistCrOffset = hoistCrOffset;

	if (!bInTransition &&
		(m_LastLedgeFenceTime + 0.2 < Level.TimeSeconds) &&
		ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, ePawn.GetExtent(), , ETT_AsPlayer, true) == None &&
		TryHoisting(locationEnd, orientationEnd, m_HoistCrOffset, m_HoistCr))
	{
		KillPawnSpeed();
		ePawn.SetPhysics(PHYS_Linear);
		bInTransition = true;
		GoToState(, 'LedgeHoist');
		return true;
	}
	return false;
}

// ----------------------------------------------------------------------
// state s_PlayerJumping
// ----------------------------------------------------------------------
state s_PlayerJumping
{
	Ignores Fire, ProcessSwitchCam;

	function BeginState()
	{
		ePawn.m_currentHand = CHNONE;
		NormalIKFade();
		ePawn.SetPhysics(PHYS_Falling);
		bInTransition = false;
		m_camera.SetMode(ECM_Walking);
		ePawn.SoundWalkingRatio = 1.0;
		SetFeetIK(false, 0.1f); //fade out instead of snapping
		if (AnimatedGun != None)
		{
			//make it faster...we must have finished the anim before touching the ground
			epawn.SetAnimRate(epawn.ACTIONCHANNEL, 1.65f);
		}
	}

	function EndState()
	{
		m_LPStartTime = 0;
		m_LastLedgeFenceTime = 0;
		m_LastHOHTime = 0;
		m_LastNLPipeTime = 0;
		m_LastZipLineTime = 0;
		m_FallGrabDir = vect(0, 0, 0);
		ePawn.SpecialAnim = '';
		m_AttackTarget = None;
		ePawn.MirrorAnim(false);
	}

	function PlayerMove(float deltaTime)
	{
		local vector X, Y, Z, NewAccel, HitNormal;
		local rotator flatRot;
		local actor wall;

		if (bInTransition)
		{
			if (VSize(m_FallGrabDir) > 0.0 && m_AttackTarget != None)
			{
				ePawn.RotateTowardsRotator(Rotator(m_FallGrabDir), 80000, 0.9);
			}

			return;
		}

		// anti-bug
		ePawn.SetPhysics(PHYS_Falling);

		CheckForLookAtInterest();
		PawnLookAt();

		if (VSize(m_FallGrabDir) > 0.0 && ePawn.m_currentHand == CHNONE)
		{
			ePawn.Velocity.X = 0.0;
			ePawn.Velocity.Y = 0.0;
			ePawn.Acceleration.X = 0.0;
			ePawn.Acceleration.Y = 0.0;
			ePawn.RotateTowardsRotator(Rotator(m_FallGrabDir), 70000, 0.9);
		}

		flatRot = ePawn.Rotation;
		flatRot.Pitch = 0;
		flatRot.Roll = 0;
		GetAxes(flatRot, X, Y, Z);

		// Update acceleration.
		SetPawnAccel(X, eGame.m_inAirAccel);

		// No turning when FallGrab
		if (VSize(m_FallGrabDir) == 0.0)
			SetPawnRotation(30000, DeltaTime);

		// will falling, we can only crouch to stealth, never uncrouch to noisy
		if (bDuck > 0)
		{
			ePawn.bWantsToCrouch = true; // always go to crouch when pressing while falling. To prevent unwanted noisy uncrouch
			Level.AddTotals(GST_numCrouch, 1);
			bDuck = 0;
		}

		ePawn.SetNormalZones(); // No Crouching zones in air

		// Look for a fence in front
		if (ePawn.Velocity.Z < eGame.m_FMaxGrabbingSpeed &&
			ePawn.Velocity.Z > eGame.m_FMinGrabbingSpeed &&
			(m_LastLedgeFenceTime + 0.3 < Level.TimeSeconds))
		{
			if (ePawn.CheckFence(HitNormal, wall, ePawn.Location, flatRot))
			{
				ePawn.m_validFence = true;
				ePawn.SetRotation(Rotator(-HitNormal));

				ePawn.PlaySound(Sound'FisherFoley.Play_Random_FisherFenceVib', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, false);
				ePawn.MakeNoise(600.0f, AI_HEAR_HEAVY_FOOTSTEP, ePawn.Location, ePawn);
				LastFenceType = SURFACE_FenceMetal;

				GoToState('s_Fence', 'FromAir');
				ePawn.SetBase(wall, HitNormal);
				return;
			}
		}

		ePawn.PlayInAir();
	}

	event bool FeetLedge(vector locationEnd, rotator orientationEnd)
	{
		// No more Standing hoist... so always use crouch
		local name /*standing, */crouch;
		local name CurrentAnimSeq;

		CurrentAnimSeq = ePawn.GetAnimName();

		if (CurrentAnimSeq == ePawn.AJumpForwardL)
		{
//			standing = 'ledgstalftl';
			crouch = 'ledgcralftl';
		}
		else
		{
//			standing = 'ledgstalftr';
			crouch = 'ledgcralftr';
		}

		// No more Standing hoist... so always use crouch
		return !bInTransition && !bInGunTransition && (m_FallGrabDir == vect(0, 0, 0)) &&
			   CheckInAirHoist(locationEnd, orientationEnd, crouch, ePawn.m_HoistFeetCrOffset);
	}

	event bool WaistLedge(vector locationEnd, rotator orientationEnd)
	{
		// No more Standing hoist... so always use crouch
		return !bInTransition && !bInGunTransition &&
			   CheckInAirHoist(locationEnd, orientationEnd, 'ledgcralqk0', ePawn.m_HoistWaistCrOffset);
	}

	event bool Ledge(vector locationEnd, rotator orientationEnd, int LType)
	{
		local vector handsPosition, handsSize, HitLocation, HitNormal;

		// We have a ledge in the arms zone.
		if (!bInTransition &&
			(m_LastLedgeFenceTime + eGame.m_grabbingDelay < Level.TimeSeconds) &&	// dont grab twice too fast
			ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, ePawn.GetExtent(), , ETT_AsPlayer, true) == None)
		{
			// Test the hands so they are not "in" an object
			handsSize.X = ePawn.CollisionRadius * 0.5;
			handsSize.Y = handsSize.X;
			handsSize.Z = ((ePawn.m_LedgeGrabArmsZone.Z - ePawn.CollisionHeight) * 0.5) + 3.0;
			handsPosition.X = handsSize.X;
			handsPosition.Y = 0;
			handsPosition.Z = ePawn.CollisionHeight + handsSize.Z;
			handsPosition = locationEnd + (handsPosition >> orientationEnd);
			if (ePawn.FastPointCheck(handsPosition, handsSize, ETT_AsPlayer, true))
			{
				GoToState('s_GrabbingLedge', 'Above');
				return true;
			}
		}
		return false;
	}

	event bool HandOverHand(vector locationEnd, rotator orientationEnd)
	{
		local vector HitLocation, HitNormal;
		// We have a hoh in the arms zone.
		if (!bInTransition &&
			(ePawn.CollisionHeight == ePawn.StandHeight) &&
			(m_LastHOHTime + eGame.m_grabbingDelay < Level.TimeSeconds) &&	// dont grab twice too fast
			(ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, ePawn.GetExtent(), , ETT_AsPlayer, true) == None))
		{
			GoToState('s_GrabbingHandOverHand', 'FromAir');
			return true;
		}
		return false;
	}

	event bool NarrowLadder(vector locationEnd, rotator orientationEnd, int NLType)
	{
		local vector HitLocation, HitNormal;
		// We have a narrowladder in the arms zone.
		if (!bInTransition &&
			(m_LastNLPipeTime + eGame.m_grabbingDelay < Level.TimeSeconds) &&	// dont grab twice too fast
			(ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, ePawn.GetExtent(), , ETT_AsPlayer, true) == None))
		{
			if (NLType == 0)
			{
				GoToState('s_GrabbingNarrowLadder', 'FromAir');
			}
			else if (NLType == 1)
			{
				GoToState('s_GrabbingNarrowLadder', 'FromUnder');
			}
			return true;
		}
		return false;
	}

	event bool Pipe(vector locationEnd, rotator orientationEnd)
	{
		local vector HitLocation, HitNormal;
		// We have a Pipe in the arms zone.
		if (!bInTransition &&
			(m_LastNLPipeTime + eGame.m_grabbingDelay < Level.TimeSeconds) &&	// dont grab twice too fast
			(ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, ePawn.GetExtent(), , ETT_AsPlayer, true) == None))
		{
			GoToState('s_GrabbingPipe', 'FromAir');
			return true;
		}
		return false;
	}

	event bool ZipLine(vector locationEnd, rotator orientationEnd, int ZLType)
	{
		local vector HitLocation, HitNormal;

		// We have a ZipLine in the arms zone.
		if (!bInTransition &&
			((m_LastZipLineTime * 2.0) + eGame.m_grabbingDelay < Level.TimeSeconds) &&	// dont grab twice too fast
			ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, ePawn.GetExtent(), , ETT_AsPlayer, true) == None)
		{
			GoToState('s_GrabbingZipLine', 'FromAir');
			return true;
		}
		return false;
	}

	// Exit Condition for this state
	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		local float damage;
		local vector hitOffset, rightSide, newFront, sideVel;
		local EPawn other;

		m_LPStartTime = 0.0;
		m_LastLedgeFenceTime = 0;			// Reset all geo timers just to be safe
		m_LastHOHTime = 0;				//
		m_LastNLPipeTime = 0;				//
		m_LastZipLineTime = 0;			//

		/* ********************************************
		Damage processing

		Quick log:

		From 400cm .. Normal=-1118, Jump=-1222, Grab=-802
		From 600cm .. Normal=-1344, Jump=-1423, Grab=-1092
		From 800cm .. Normal=-1544, Jump=-1629, Grab=
		*********************************************** */

		other = EPawn(HitActor);
		if (abs(ePawn.Velocity.Z) >= eGame.MinBeforeDamage)
		{
			damage = (Abs(ePawn.Velocity.Z) - eGame.MinBeforeDamage) / (eGame.MaxBeforeDeath - eGame.MinBeforeDamage) * (ePawn.InitialHealth);
			if (other != None)
				damage /= eGame.NPCCushionDivider;

			sideVel = tmpVect(RandRange(-50.0, 50.0), RandRange(-50.0, 50.0), 0);
			ePawn.Velocity.X = FClamp(ePawn.Velocity.X, -200, 200);
			ePawn.Velocity.Y = FClamp(ePawn.Velocity.Y, -200, 200);

			ePawn.TakeDamage(damage, ePawn, ePawn.Location, HitNormal, ePawn.Velocity + sideVel, DM_Crush);
			if (CurrentVolume == None || !CurrentVolume.bLiquid)
			{
				if (!Level.bMultiplayerMap)
					ePawn.PlaySound(Sound'FisherVoice.Play_Random_FisherHitGeometry', SLOT_SFX);
				else
					ePawn.PlaySound(Sound'FisherVoice.Play_random_CO_HitGeometry', SLOT_SFX);

				ePawn.PlaySound(Sound'FisherFoley.Play_FisherAnkleCreak', SLOT_SFX);
				ePawn.MakeNoise(200.0, AI_HEAR_QUIET_FOOTSTEP, Location, ePawn);
			}
		}

		if (other != None)
		{
			m_AttackTarget = other;
			hitOffset = m_AttackTarget.Location - ePawn.Location;
			hitOffset.Z = 0; // in 2D

			//always end up standing
			ePawn.UnCrouch(false);
			ePawn.bWantsToCrouch = false;

			RumbleShake(1.0, 1.0, -2.0); // fade out shake
			if (VSize(hitOffset) < 35.0)
			{
				// use generic kick
				ePawn.ALandAttack = 'LandStAkDn0';
				m_tmpDirection = Vector(ePawn.Rotation);
				m_tmpDirection.Z = -0.5;
				m_tmpDirection = m_tmpDirection * 7500.0;
			}
			else
			{
				// use side elbow knock
				ePawn.ALandAttack = 'LandStAkSd0';
				rightSide = ePawn.ToWorldDir(vect(0, 1, 0));
				m_tmpDirection = Normal(hitOffset);

				if ((rightSide dot m_tmpDirection) < 0.0)
				{
					m_FallGrabDir = m_tmpDirection << rot(0, -16384, 0);
					ePawn.MirrorAnim(true);
				}
				else
					m_FallGrabDir = m_tmpDirection << rot(0, 16384, 0);

				m_tmpDirection.Z = -1.0;
				m_tmpDirection = m_tmpDirection * 2000.0;
			}
			ePawn.PlayAnimOnly(ePawn.ALandAttack, 1.0);
			m_AttackTarget.ColFlagPlayer = ECF_None;

		}

		if (ePawn.Health <= 0)
			return true;

		//Log("Notify Landed");

		// Handle landing animation here to prevent losing velocity values
		if ((other == None) && ShouldRoll())
		{
			bInTransition = true;
			GotoState('s_Roll', 'DoRoll');
			return true;
		}

		bInTransition = true;

		if (HitActor.bIsPlayerPawn)
		{
			ePawn.BaseChange();
			GotoState(, 'OverAnotherPlayer');
		}
		else if (ePawn.PlayLanding())
			GotoState(, 'Land');
		else
			GotoState(, 'FinishNoLand');

		return true;           // do not pass notification to pawn
	}

	function NotifyReloading()
	{
		//don't do the reload anim here but put ammo in the gun
//		log("abort NotifyReloading state, reload anyway without anim" $ GetStateName());
		if (ActiveGun != None)
			ActiveGun.ForceReload();
	}
	event NotifyAction()
	{
		if (m_AttackTarget != None)
		{
			m_AttackTarget.TakeDamage(m_AttackTarget.Health / 2, ePawn, m_AttackTarget.Location, vect(0, 0, 1), m_tmpDirection, DM_Knock, EPawn.P_Head);
			m_AttackTarget = None;
		}
	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		if (bInTransition && ePawn.Physics == PHYS_Linear)
		{
			ePawn.Acceleration = 0.5 * ((ePawn.Acceleration dot HitNormal) * HitNormal * (-2.0) + ePawn.Acceleration);
			ePawn.Velocity = ePawn.Acceleration;
			return true;
		}
		return false;
	}

	function bool ShouldRoll()
	{
		local float forward_vel;
		forward_vel = ePawn.ToLocalDir(ePawn.Velocity).X;

		return VSize(ePawn.Acceleration) > 0 &&
			   forward_vel > 180.0 &&
			   (ePawn.bWantsToCrouch || (ePawn.Velocity.Z < -600.0)) && // crouch or falling from high
			   ePawn.Velocity.Z < -400.0 && // if crouch, need to fall from not so high
			   IsPushingGentle();
	}

LedgeHoist:
	bInTransition = true;
	m_LastLedgeFenceTime = Level.TimeSeconds;
	if (ePawn.bWantsToCrouch)
		ePawn.PlayAnimOnly(m_HoistCr, 1.0, 0.2);
	else
		ePawn.PlayAnimOnly(m_HoistSt, 1.0, 0.2);
	hoistTargetRot = ePawn.m_orientationEnd;
	ePawn.m_orientationEnd = ePawn.m_orientationStart;
	MoveToDestination(ArrivalSpeedApprox(2.0));
	bInTransition = false;
	if (TryHoisting(ePawn.Location, hoistTargetRot, m_HoistCrOffset, m_HoistCr))
		GoToState('s_HoistingAboveLedge', 'NoPlay');
	ePawn.SetPhysics(PHYS_Falling);
	Stop;

OverAnotherPlayer:
	bInTransition = false;
	ePawn.SetPhysics(PHYS_Falling);
	Stop;

Land:
	ePawn.m_currentHand = CHNONE;
	if (ePawn.Base != None) // only if not InAir
		KillPawnSpeed();
	Sleep(ePawn.GetAnimTime(ePawn.GetAnimName()) * 0.3);
	FinishAnim();
	Goto('Finish');
FinishNoLand:
	ePawn.m_currentHand = CHNONE;
	//PlayOnGround(0.1);
	Goto('Finish');
Finish:
	bInTransition = false;
	if (IsPushingGentle())
	{
		prevWalkingRatio = 1.0;
		ePawn.MovementRatio = prevWalkingRatio;
		ePawn.SoundWalkingRatio = prevWalkingRatio;
	}
	//go in the relax pose
	if (ePawn.bIsCrouched)
		ePawn.ForceWaitingPose(PHYS_None, true, -1, , -1);
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_Throw
// ----------------------------------------------------------------------
state s_Throw
{
	Ignores ProcessSwitchCam;

	function BeginState()
	{
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
		m_ThrowLobExtra = 0.0;
		bThrowLob = false;
		Level.AddTotals(GST_numThrow, 1);
		if (ePawn.HandItem != None)
			ePawn.HandItem.NotifyThrow(true);
		m_ThrowSpeed = m_ThrowMinSpeed;
		FastIKFade();
		bInTransition = true;
		bInGunTransition = false;
		if (m_UseNewThrow)
		{
			ChangeView(ePlayerView_Targeting);
			m_useTarget = true;
		}
		else
			bThrowTargeting = true;
		ePawn.WeaponStance = 1;
		ePawn.SwitchAnims();

		// adjust hand to fit the object if not already done
		AdjustHandItem();
		epawn.ResetRelax(0.1f);
	}

	function EndState()
	{
		NormalIKFade();
		CheckHandObject();
		if (ePawn.HandItem != None)
			ePawn.HandItem.NotifyThrow(false);
		if (m_UseNewThrow)
		{
			RestoreView(ePlayerView_Targeting);
			m_useTarget = false;
		}
		else
			bThrowTargeting = false;
		ePawn.AnimBlendToAlpha(EPawn.ACTIONCHANNEL, 0.0, 0.4);
		SetTimer(0.0, false);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);

		// adjust hand to fit the object if dropped or thrown
		AdjustHandItem();
	}

	function ReduceCameraSpeed(out float turnMul)
	{
		turnMul = m_turnMul;
	}

	event MayFall()
	{
		GotoState('s_PlayerWalking');
	}

	function ProcessFire()
	{
		if (!bInGunTransition && m_ThrowLobExtra == 0.0)
		{
			bThrowLob = false;
			GotoState(, 'Throw');
		}
	}

	function ProcessAltFire()
	{
		if (!bInGunTransition && m_ThrowLobExtra == 0.0)
		{
			m_ThrowLobExtra = 0.001;
			SetTimer(THROWLOBDELAY, false); // maximum time to wait before foring lob
		}
	}

	function Timer()
	{
		bThrowLob = true;
		bInTransition = true;
		bInGunTransition = true;
		GotoState(, 'Lob');
	}

	function ProcessScope()
	{
		if (!bInGunTransition)
		{
			ePawn.ForceWaitingPose(PHYS_Walking, false, -1, , -1);
			GotoState('s_PlayerWalking');
		}
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, NewAccel;
		local float pushingForce;
		local vector minSpeed;

		pushingForce = GetPushingForce();

		ePawn.AimAt(AAVERT, Vector(Rotation), Vector(ePawn.Rotation), 0, 0, -60, 80);

		// Change min speed dynamically depending on camera orientation
		if (IsOverThrow())
			minSpeed = m_ThrowMidSpeed;
		else
			minSpeed = m_ThrowMinSpeed;

		// Mouse targeting
		if (bAltFire != 0)
			m_ThrowSpeed = DampVec(m_ThrowSpeed, m_ThrowMaxSpeed, m_ThrowVarSpeed, DeltaTime);
		// Gamepad targeting
		else
			m_ThrowSpeed = DampVec(m_ThrowSpeed, ((1.0 - aAltFire) * minSpeed) + (aAltFire * m_ThrowMaxSpeed), m_ThrowVarSpeed, DeltaTime);

		if (ePawn.bIsCrouched)
			m_camera.SetMode(ECM_ThrowCr);
		else
			m_camera.SetMode(ECM_Throw);

		if (bAltFire != 0)
		{
			if (!bInGunTransition)
				m_ThrowLobExtra += DeltaTime;
			return;
		}
		else if (m_ThrowLobExtra > 0 && !bThrowLob && !bInTransition && !bInGunTransition)
		{
			SetTimer(0.0, false);
			bThrowLob = true;
			bInTransition = true;
			bInGunTransition = true;
			GotoState(, 'Lob');
			return;
		}


		if (bInGunTransition)
		{
			return;
		}

		GetAxes(Rotation, X, Y, Z);

		NewAccel            = aForward * X + aStrafe * Y;
		NewAccel.Z          = 0;
		ePawn.Acceleration  = NewAccel;
		ePawn.Acceleration *= eGame.m_onGroundAccel;

		ePawn.MovementRatio = VSize(ePawn.Velocity / GetGroundSpeed());

		CheckForCrouch();

		PlayOnGroundSniping((pushingForce > eGame.m_gentleForce), pushingForce * GetGroundSpeed(), false);

		if (bInTransition)
			return;

		ePawn.AnimBlendParams(ePawn.ACTIONCHANNEL, 1, 0.0, 0.0, ePawn.UpperBodyBoneName);
		ePawn.LoopAnim(GetThrowAnim(1), 1, 0.5, ePawn.ACTIONCHANNEL);
	}

	//0=begin, 1=neutral, 2=Throw
	function name GetThrowAnim(int a)
	{
		if (IsOverThrow())
		{
			if (ePawn.bIsCrouched)
			{
				if (a == 0)
					return 'ThroCrBgOv0';
				else if (a == 1)
					return 'ThroCrNtOv0';
				else
					return 'ThroCrEdOv0';
			}
			else
			{
				if (a == 0)
					return 'ThroStBgOv0';
				else if (a == 1)
					return 'ThroStNtOv0';
				else
					return 'ThroStEdOv0';
			}
		}
		else
		{
			if (ePawn.bIsCrouched)
			{
				if (a == 0)
					return 'ThroCrBgUd0';
				else if (a == 1)
					return 'ThroCrNtUd0';
				else
					return 'ThroCrEdUd0';
			}
			else
			{
				if (a == 0)
					return 'ThroStBgUd0';
				else if (a == 1)
					return 'ThroStNtUd0';
				else
					return 'ThroStEdUd0';
			}
		}
	}

	event NotifyAction()
	{
		local vector throwSpeed;

		if (m_UseNewThrow)
		{
			if (!IsOverThrow())
			{
				bThrowLob = false; // no lob with throw under
				ePawn.HandItem.Restitution = 0.5; // more bouncy when underthrow...
			}

			CalculateThrow(throwSpeed);
			ePawn.HandItem.Throw(self, throwSpeed);
		}
		else
			ePawn.HandItem.Throw(self, (m_ThrowSpeed >> Rotation));
	}

	function NotifyObjectIsThrown()
	{
		//Notify to tell the throw to go to playerwalking.  Not necesseraly the exact moment when the object is released but the moment when the movement is complete and ready to run
		GotoState(, 'ObjectThrown');
	}

	function bool IsOverThrow()
	{
		local vector HitLocation, HitNormal, testExt;
		local bool l_wallinfront;

		testExt.X = ePawn.CollisionRadius;
		testExt.Y = ePawn.CollisionRadius;
		testExt.Z = ePawn.StandHeight - 15;
		if (ePawn.bIsCrouched)
		{
			testExt.Z = ePawn.CrouchHeight - 15;
			l_wallinfront = !ePawn.FastPointCheck(ePawn.ToWorld(vect(20.0, 0.0, 0.0)), testExt, ETT_AsPlayer, true);
		}
		else
		{
			testExt.Z = ePawn.StandHeight - 15;
			l_wallinfront = !ePawn.FastPointCheck(ePawn.ToWorld(vect(40.0, 0.0, 0.0)), testExt, ETT_AsPlayer, true);
		}
		//always overthrow if there is a wall close to us
		return (l_wallinfront ||
				((Rotation.Pitch > THROWPITCHCUT) ||
				 (ePawn.Trace(HitLocation, HitNormal, m_targetLocation, ePawn.ToWorld(tmpVect(0, 0, -(ePawn.CollisionHeight * 0.5))), vect(0, 0, 0), , ETT_AsProj, true) != None)));
	}

	function AnimEnd(int Channel)
	{
		// make sur google anims dont stay on forever...
		if (Channel == EPawn.OBJECT_OVERRIDE_CHANNEL)
			ePawn.AnimBlendToAlpha(EPawn.OBJECT_OVERRIDE_CHANNEL, 0, 0.20);
	}

Begin:
	if (AnimatedGun != None)
		ForceGunAway(true);
	bInTransition = true;
	ePawn.AnimBlendParams(ePawn.ACTIONCHANNEL, 1, , , ePawn.UpperBodyBoneName);
	ePawn.PlayAnim(GetThrowAnim(0), , 0.05, ePawn.ACTIONCHANNEL);
	FinishAnim(ePawn.ACTIONCHANNEL);
	bInTransition = false;
	Stop;

Lob:
Throw:
	m_useTarget = false;
	bThrowTargeting = false;
	bInTransition = true;
	bInGunTransition = true;
	KillPawnSpeed();
	if (m_UseNewThrow)
	{
			// play slow when throwing near, play fast when throwing far...
		if (bThrowLob)
			m_SMTemp = FClamp(m_ThrowLobExtra / THROWLOBDELAY, 0.0, 1.0);
		else
			m_SMTemp = FClamp(VSize(m_targetLocation - Location), 0.0, 1000.0) / 1000.0;

		ePawn.PlayAnimOnly(GetThrowAnim(2), 0.7 + (0.4 * m_SMTemp)); // 0.7 is minimal rate, 1.1 is maximal rate
	}
	else
		ePawn.PlayAnimOnly(GetThrowAnim(2), 1.0 + 0.5 * ((VSize(m_ThrowSpeed) - VSize(m_ThrowMinSpeed)) / (VSize(m_ThrowMaxSpeed) - VSize(m_ThrowMinSpeed))), 0.05);
	FinishAnim();
	Goto('ObjectThrown');
ObjectThrown:
	bInGunTransition = false;
	bInTransition = false;
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_InteractWithObject (BASE STATE)
// ----------------------------------------------------------------------
state s_InteractWithObject
{
	Ignores ProcessSwitchCam, ProcessOpsat, ProcessWhistle;

	function BeginState()
	{
		NormalIKFade();
		KillPawnSpeed();

		// Force to go in wait for almost all interactions
		SetPawnToWaitPose(); //overwrite this function in derived state if not desired

		m_camera.SetMode(ECM_Walking);

		// reset flag
		bInterruptedInteraction = false;

		//keep feet ik while playing with stuff (there are more interaction that needs feet ik than the inverse)
		SetFeetIK(true);
	}

	function EndState()
	{
		bNoLedgePush = false;
		if (Interaction != None && !Interaction.bDeleteMe)
			Interaction.PostInteract(self);
		Interaction = None;
	}

	function ProcessFire();

	event NotifyAction()
	{
		// Might happen in open door for a backward anim at the end doesn't need to call this
		if (Interaction != None && !Interaction.bDeleteMe)
			Interaction.Interact(self);
	}

	event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		returnValue = Super.KeyEvent(Key, Action, Delta, iKey);

		// Prevent
		if (Interaction != None && Level.Pauser == None)
			returnValue = Interaction.KeyEvent(Key, Action, Delta, iKey);

		return returnValue;
	}

	event bool NotifyLanded(vector HitNormal, actor Wall)
	{
		log("**** PROBLEM - Not enough space to move *************");
		log("NotifyLanded wall:" $ Wall @ bInTransition);
		log("*****************************************************");
		// We cannot reach destination without collision... give up
		if (!bInTransition)
			GoToState('s_PlayerWalking');
		return true;
	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		log("**** PROBLEM - Not enough space to move *************");
		log("NotifyHitWall wall:" $ Wall @ bInTransition);
		log("*****************************************************");
		// We cannot reach destination without collision... give up
		if (!bInTransition)
			GoToState('s_PlayerWalking');
		return true;
	}
}

state s_Conversation extends s_InteractWithObject
{
	Ignores EndState;

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		ePawn.SetPhysics(PHYS_Walking);
		return true;
	}

	function bool CanSwitchGoggleManually()
	{
		return true;
	}

	function bool CanInteract()
	{
		return true;
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		// Allow only current conversation
		return IntObj.class.name == 'ENpcZoneInteraction' &&
			   IntObj.GetStateName() == 's_NpcTalking' &&
			   ENpcZoneInteraction(IntObj).EPC == self;
	}

	function PlayerMove(float DeltaTime)
	{
		// Always look toward Npc while talking
		PawnLookAt();

		if (m_LookInterestObject != None)
			ePawn.RotateTowardsRotator(Rotator(m_LookInterestObject.Location - ePawn.Location));
	}

	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		switch (EventID)
		{
			case 'SAM_ConverseEnd':
				ReturnFromInteraction();
				break;
		}
	}

Begin:
	// Make player look at conversating pawn
	if (Interaction != None)
		m_LookInterestObject = Interaction.Owner;
	else if (EchelonPlayerStart(StartSpot).ConversationTarget != None)
		m_LookInterestObject = EchelonPlayerStart(StartSpot).ConversationTarget;

	// Remove CTE
	epawn.eCTEMode = ECTEM_Normal;
	epawn.AssignAnimStPack(epawn.ABaseStAnim);
	epawn.AssignAnimCrPack(epawn.ABaseCrAnim);

	// Force relax
	ePawn.ForceWaitingPose(PHYS_None, true);
}

// ----------------------------------------------------------------------
// state s_PickUp
// ----------------------------------------------------------------------
state s_PickUp extends s_InteractWithObject
{
	function BeginState()
	{
		Super.BeginState();

	}

	function EndState()
	{
		Super.EndState();
		SetHandIKFadeout(0.1);
		m_LookInterestObject = None;
		AdjustHandItem();
	}

	event bool NotifyHitWall(Vector hitNormal, Actor Wall)
	{
		if (!bInTransition)
			GotoState(, 'Interrupted');
		return true;
	}
	event bool NotifyLanded(vector HitNormal, actor Wall)
	{
		return NotifyHitWall(HitNormal, Wall);
	}

	event NotifyAction()
	{
		Super.NotifyAction();
		//object has been picked up fade out IK to anim poses
		SetHandIKFadeout(0.2);
	}

	function PlayerMove(float DeltaTime)
	{
		// Always look toward interaction
		m_LookInterestObject = Interaction;
		PawnLookAt();
	}


Begin:
	// Move pawn over object
	bNoLedgePush = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
		MoveToDestination(200.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(200.0, true, ePawn.AWalk);
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Walking);

Interrupted:
	bInTransition = true;

	// Drop handItem within cylinder with no extra velocity
	DiscardPickup(, true);

	if (JumpLabel == '')
		Log("ERROR : JumpLabel should be defined in PickUp interaction");
	Goto(JumpLabel);

PickupHighToCrouch:
	//must go in crouch and pickuphigh
//	log("pickhightocrouch");
	if (!ePawn.bIsCrouched)
	{
		//should always be the case
		ePawn.Crouch(false);
		ePawn.bWantsToCrouch = true;
	}
	Goto('PickupHigh');

PickupHighToStand:
	//must go in stand and pickuphigh
//	log("pickhightostand");
	if (ePawn.bIsCrouched)
	{
		//should always be the case
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
	}
	Goto('PickupHigh');

PickupHigh:
//	log("pickhigh");
	if (!ePawn.bIsCrouched)
	{
//		log("pickhigh stand");
		SetHandIKTarget(Interaction.Location, 0.7, false);//will fade the hand IK to this object in 0.2 sec.
		ePawn.PlayAnimOnly('PickStAlFd0', , 0.1);
	}
	else
	{
//		log("pickhigh crouch");
		//don't do IK in this case
		if (Abs(Interaction.Location.Z - epawn.Location.Z) < 15)
			SetHandIKTarget(Interaction.Location, 0.3, false);//will fade the hand IK to this object in 0.2 sec.
		ePawn.PlayAnimOnly('PickCrAlFd0', , 0.1);
	}
	goto('Finish');

PickupLow:
//	log("picklow");
	if (!ePawn.bIsCrouched)
	{
//		log("picklow stand");
		SetHandIKTarget(Interaction.Location, 0.25, false);//will fade the hand IK to this object in 0.2 sec.
		ePawn.PlayAnimOnly('PickStAlUp0', , 0.1);
	}
	else
	{
//		log("picklow crouch");
		SetHandIKTarget(Interaction.Location, 0.3, false);//will fade the hand IK to this object in 0.2 sec.
		ePawn.PlayAnimOnly('PickCrAlUp0', , 0.1);
	}
	goto('Finish');

Finish:
	Level.AddTotals(GST_numPickUp, 1);
	FinishAnim();
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	bInTransition = false;
	GotoState('s_PlayerWalking');
}

function PullTowardSam(float DeltaTime)
{
	local vector flatMove, XDir;
	local coords spineCoord;

	// direction along body
	spineCoord = m_AttackTarget.GetBoneCoords('B Spine');
	XDir = spineCoord.XAxis;
	XDir.Z = 0.0;
	XDir = Normal(XDir);

	flatMove = ePawn.Location - m_AttackTarget.Location;
	flatMove.Z = 0.0;
	flatMove = Normal(flatMove);

	// if pulling too much along body, add some sideway force too
	if (Abs(flatMove dot XDir) > 0.8)
	{
		flatMove += spineCoord.ZAxis;
	}

	flatMove = Normal(flatMove) * ((1000.0 * DeltaTime) / 0.0333); // 1000.0 is a good value is fps is 30

	m_AttackTarget.ApplyHavokImpulse(0, flatMove);
	m_AttackTarget.ApplyHavokImpulse(3, flatMove);
}

state s_PullNPC
{
	Ignores AltFire, Fire, ProcessHeadSet, ProcessSwitchCam;

	function PlayerMove(float DeltaTime)
	{
		ePawn.RotateTowardsRotator(Rotator(Normal(m_AttackTarget.Location - ePawn.Location)), 30000);

		// apply havok impulse on the NPC, toward Sam to make fall off
		PullTowardSam(DeltaTime);
	}

Higher:
	//Sam is higher than the body, make him crouch
	if (!ePawn.bIsCrouched)
	{
		ePawn.Crouch(false);
		ePawn.bWantsToCrouch = true;
	}
	goto('Begin');

Lower:
	//Sam is higher than the body, make him crouch
	if (ePawn.bIsCrouched)
	{
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
	}
	goto('Begin');
Begin:

	if (epawn.bIsCrouched)
	{
		if ((ePawn.Location.Z + ePawn.CollisionHeight * 0.5) < m_AttackTarget.Location.Z)
		{
			ePawn.UnCrouch(false);
			ePawn.bWantsToCrouch = false;
			ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
		}
	}
	else
	{
		if ((ePawn.Location.Z + ePawn.CollisionHeight * 0.5) > m_AttackTarget.Location.Z)
		{
			ePawn.Crouch(false);
			ePawn.bWantsToCrouch = true;
			ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
		}
	}
	if (!ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('PickStAlFd0', 1.5, 0.1);
	else
		ePawn.PlayAnimOnly('PickCrAlFd0', 1.5, 0.1);
	FinishAnim();
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_KeyPadInteract
// ----------------------------------------------------------------------
state s_KeyPadInteract extends s_InteractWithObject
{
	function BeginState()
	{
		Level.AddTotals(GST_numKeyPadInteract, 1);
		ePawn.SetPhysics(PHYS_None);
		ePawn.PlayWait(0.0, 0.1);

		// Don't push magma menu for detonator interaction
		if (!Interaction.IsA('EDetonatorInteraction'))
			NotifyMenu(eMenuEvent_KeyPad, 1);

		Super.BeginState();
	}

	function EndState()
	{
		// Don't pop magma menu for detonator interaction
		if (!Interaction.IsA('EDetonatorInteraction'))
			NotifyMenu(eMenuEvent_KeyPad, 0);
		Super.EndState();
	}

	function bool CanSwitchGoggleManually()
	{
		return true;
	}

	function bool CanAccessQuick()
	{
		return false;
	}
}

// ----------------------------------------------------------------------
// state s_Computer
// ----------------------------------------------------------------------
state s_Computer extends s_InteractWithObject
{
	function EndState()
	{
		// No Super.EndState
		// Make sure we're out of this view (can happen when dying)
		Goggle.SynchGoggleStatus();
		NotifyMenu(eMenuEvent_Computer, 0, 0);
		SetHandIKFadeout(0.1);
		bInProMove = false; // grab NPC anti-bug. Always reset funky falgs used in a state when in EndState
	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		return true;
	}
	event bool NotifyLanded(vector HitNormal, actor Wall)
	{
		return NotifyHitWall(HitNormal, Wall);
	}

	function PlayerMove(float DeltaTime)
	{
		// if !bInTransition, means collision interrupted, make it go to rotation
		if (!bInTransition && Interaction != None)
			ePawn.RotateTowardsRotator(Rotator(Interaction.Location - ePawn.Location));
	}

	function MoveToDestinationFailed()
	{
		//use hand ik to make it go toward the computer if we're not able to reach the computer
		//log("move to destination failed, using hand ik");
		ePawn.RotateTowardsRotator(Rotator(Interaction.Location - ePawn.Location));
		// No ik if no keyboard animation
		if (bInProMove)
			SetHandIKTarget(Interaction.Location, 0.3, true);//will fade the hand IK to this object in 0.2 sec.
	}

	function NotifyGoggleActivated()
	{
		//log("Computer NotifyGoggleActivated");
		Interaction.KeyEvent("Change", IST_Press, 1);
	}
	function QuitComputer()
	{
		if (Goggle.CanToggle())
		{
			if (Interaction != None)
				Interaction.PostInteract(self);
		}
	}
	function ReturnFromInteraction()
	{
		GotoState(, 'ComputerEnd');
	}

	// Can't switch up as long as we're in the computer
	function bool CanSwitchGoggleUp()
	{
		return Interaction == None;
	}

	// Allow this for the Hacking gameplay
	function ProcessHeadSet(float i)
	{
		// Switch available only in transition
		//if (!bInTransition)
		//	return;
		Global.ProcessHeadSet(i);
	}

	function bool PlayBeginAnimation()
	{
		if (ePawn.bIsCrouched)
		{
			if (bInProMove)
				ePawn.PlayAnimOnly('PalmCrHkBg0', , 0.1);
			else
				return false;
		}
		else
		{
			if (bInProMove)
				ePawn.PlayAnimOnly('PalmStHkBg0', , 0.1);
			else
				ePawn.PlayAnimOnly('PalmStNtBg0', , 0.1);
		}
		return true;
	}

Begin:

	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);
	DiscardPickup();

DoInteract:
	ePawn.PlayAnim(ePawn.AWaitCrouchIn, 1.0f, 0.0f, ePawn.REFPOSECHANNEL);
	ePawn.PauseAnim(epawn.REFPOSECHANNEL, true);
	ePawn.SetAnimFrame(epawn.REFPOSECHANNEL, ePawn.GetAnimCurFrame(EPawn.BASEMOVEMENTCHANNEL));
	epawn.AnimBlendToAlpha(EPawn.REFPOSECHANNEL, 1.0, 0.2f);

	// bInProMove might be defined to FALSE here, means, no keyboard available
	// Will use standard palm - no keyboard - animation like the camera state
	if (PlayBeginAnimation())
	{
		Sleep(0.6);
		SetHandIKFadeout(0.2); //if any !
		FinishAnim();
	}
	Interaction.Interact(self);

	// Stop auto rotation
	bInTransition = true;
	if (ePawn.bIsCrouched)
	{
		if (bInProMove)
			ePawn.LoopAnimOnly('PalmCrAlNt0');
		else
			ePawn.LoopAnimOnly('PalmCrAlNt0', , 0.4);
	}
	else
		ePawn.LoopAnimOnly('PalmStAlNt0');
	Goggle.SwitchMode(, eForce_In);
	Stop;

ComputerEnd:
	//log("ComputerEnd");
	NotifyMenu(eMenuEvent_Computer, 0, 0);

	Goggle.SynchGoggleStatus();
	Level.AddTotals(GST_numComputer, 1);
	if (ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('PalmCrHkBg0', , , true);
	else
		ePawn.PlayAnimOnly('PalmStHkBg0', , , true);
	FinishAnim();

	epawn.AnimBlendToAlpha(EPawn.REFPOSECHANNEL, 0.0, 0.2f);
	// No FinishAnim to be able to start moving

	if (ePawn.bIsCrouched)
		ePawn.ForceWaitingPose(PHYS_None, true, -1, -1, -1); //force the player to be snapped in his relaxed pose, first frame, don't change physic, let it as it was

	bInTransition = false;
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_Keyboard
// (Simple interact with keyboard, turrets, computer boot, ...
// ----------------------------------------------------------------------
state s_Keyboard extends s_InteractWithObject
{

	function EndState()
	{
		SetHandIKFadeout(0.1);
		Super.EndState();
	}

	function MoveToDestinationFailed()
	{
		//use hand ik to make it go toward the computer if we're not able to reach the computer
		//log("s_Keyboard move to destination failed, using hand ik");
		ePawn.RotateTowardsRotator(Rotator(Interaction.Base.Location - ePawn.Location));
		SetHandIKTarget(Interaction.Location, 0.3, true);//will fade the hand IK to this object in 0.2 sec.
	}


Begin:
	// Move pawn over object
	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(200, true);
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Walking);
	DiscardPickup();
	Goto(JumpLabel);

Turret:
	// Crouch
	ePawn.bWantsToCrouch = true;
	ePawn.Crouch(false);
	// Begin
	ePawn.PlayAnimOnly('KbrdCrAlBg0', , 0.05);
	FinishAnim();
	// Cycle
	ePawn.LoopAnimOnly('KbrdCrAlNt0', , 0.01);
	Sleep(1.5);
	bInTransition = false;
	Interaction.Interact(self);
	// End
	ePawn.PlayAnimOnly('KbrdCrAlBg0', , 0.1, true);
	Goto('End');

ForceKeyboardStand:
	// Uncrouch
	ePawn.UnCrouch(false);
	ePawn.bWantsToCrouch = false;
	Goto('Computer');

Computer:
	// Stand
	if (!ePawn.bIsCrouched)
	{
		// Begin
		ePawn.PlayAnimOnly('KbrdStAlBg0', , 0.05);
		FinishAnim();
		bInTransition = false;
		Interaction.Interact(self);
		// Cycle
		ePawn.LoopAnimOnly('KbrdStAlNt0', , 0.01);
		Sleep(0.2);
		SetHandIKFadeout(0.2); //if any
		// End
		ePawn.PlayAnimOnly('KbrdStAlBg0', , 0.1, true);
	}
	// Crouch
	else
	{
		// Only one anim
		ePawn.PlayAnimOnly('KbrdCrMdNt0', , 0.05);
		Sleep(0.5);
		SetHandIKFadeout(0.2); //if any
	}
	Goto('End');

End:
	FinishAnim();
	SetHandIKFadeout(0.1); //if any
	bInTransition = false;
	JumpLabel = '';
	ePawn.ForceWaitingPose(PHYS_None, true, -1, -1, -1); //force the player to be snapped in his relaxed pose, first frame, don't change physic, let it as it was
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_OpticCable
// ----------------------------------------------------------------------
state s_OpticCable extends s_InteractWithObject
{
	Ignores ProcessSwitchCam, CanSwitchGoggleUp;

	function BeginState()
	{
		Super.BeginState();
		// Block goggle switch stuff
		bInTransition = true;
		DiscardPickup();
		// Discard anything in hand
		if (OpticCable == None)
			OpticCable = EPawn.FullInventory.GetItemByClass('EOpticCable');
		//stop running if he was
		ePawn.FadeAll(0, 0.2);
		ePawn.PauseAnim(0, true);
		bIsPlaying = false;
	}
	function ReturnFromInteraction()
	{
		GotoState(, 'End');
	}

	function ProcessHeadSet(float i)
	{
		if (!bInTransition)
			Global.ProcessHeadSet(i);
	}
	function NotifyGoggleActivated()
	{
		OpticCable.GotoState('s_Sneaking');
	}

	function PlayerMove(float DeltaTime)
	{
		Super.PlayerMove(DeltaTime);
		//can get out of this state at any moment after 0.5 sec of optic cable anim
		if (bIsPlaying)
		{
			if (IsPushing())
				GotoState(, 'ReallyEnd');
		}
	}

	//LPS: Function not used in PC view sharing. Call RemoveViewSharingInteraction instead
	//function OpticEndForCoop();

	function NotifyViewSharing();

	event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		// Escape from optic cable instead of going into Pause menu
		if (Level.Pauser == None && Action == IST_Press && Key == "PauseMenu")
		{
			OpticCable.DoExit();
			// Don't process ESC key
			returnValue = true;
		}
		else
			returnValue = Super.KeyEvent(Key, Action, Delta, iKey);
		return returnValue;
	}


begin:
	bIsPlaying = false;
	// Joshua - Crouches before moving, like s_BreakLock, to avoid snapping into AWalkCrouch with no tween from ForceWaitingPose
	if (!ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
		ePawn.PlayWait(0, 0);
		Sleep(0.2);	//give time to crouch down
	}
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);

	//always end up crouch
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;
	ePawn.ForceWaitingPose(PHYS_Linear, true, 0.82, -1, 0.2); //force the player to be tween to his relaxed pose, first frame, don't change physic, let it as it was

	//at the same time, make Sam take out the optic cable and wait for this to be done
	ePawn.BlendAnimOverCurrent('LockStAlBG0',
								1.0f, /*blendalpha*/
								ePawn.UpperBodyBoneName, /*from bone*/
								1, /*rate*/
								0.0f, /*tween*/
								epawn.TRANSITIONCHANNEL,
								false, /*backward*/
								0.05f/*blendtime*/);
	FinishAnim(epawn.TRANSITIONCHANNEL);
	//LPS: Still too early for PC view sharing. Let OpticCable call it when it's properly set
	//NotifyViewSharing();
	bInTransition = false;
	Goggle.SwitchMode(, eForce_In);

	Stop;

End:
	//OpticEndForCoop();
	RemoveViewSharingInteraction();
	//get out of optic mode
	bInTransition	= true;
	//make Sam put back the optic cable and wait for this to be done
	ePawn.BlendAnimOverCurrent('LockStAlBG0',
								1.0f, /*blendalpha*/
								ePawn.UpperBodyBoneName, /*from bone*/
								1.25, /*rate*/
								0.05f, /*tween*/
								epawn.TRANSITIONCHANNEL,
								true, /*backward*/
								0.00f/*blendtime*/);//set to 0, we already are at 1.0 of alpha
	Sleep(0.5);//don't wait for anim finish.
	bIsPlaying = true; //from this point, we can get out
	FinishAnim(epawn.TRANSITIONCHANNEL);

ReallyEnd:
	bIsPlaying = false;
	//clean up what we put in
	ePawn.AnimBlendToAlpha(EPawn.TRANSITIONCHANNEL, 0, 0.3f);

	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_None, true, 0.82, , -1); //force the player to be tween to his relaxed pose, first frame, don't change physic, let it as it was
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_PickLock
// ----------------------------------------------------------------------
state s_PickLock extends s_InteractWithObject
{
	Ignores NotifyHitWall; // Make sure pick lock always work (often with large door frame)

	function BeginState()
	{
		Super.BeginState();
		DiscardPickup();
		//stop running if he was
		ePawn.FadeAll(0, 0.2);
		ePawn.PauseAnim(0, true);

	}
	function EndState()
	{
		Super.EndState();
		//clean up what we put in
		ePawn.AnimBlendToAlpha(EPawn.REFPOSECHANNEL, 0, 0.2f);
		ePawn.AnimBlendToAlpha(EPawn.TRANSITIONCHANNEL, 0, 0.2f);

		//Make sure all lockpicking sounds are stopped
		StopAllSoundsType(SLOT_Interface);
		ePawn.StopSound(Sound'SCX_FisherFoleyFinal.Play_Fol_LockStAlBG0');
	}

	function PlayerMove(float DeltaTime)
	{
		epawn.ResetRelax();
		// Give Axis to interaction, move camera
		Interaction.ProcessAxis(self, aForward, aStrafe, aTurn, aLookUp);
	}

	function bool CanSwitchGoggleManually()
	{
		return true;
	}

	function ProcessToggleCinematic()
	{
		// Abort and remove lock pick interface
		Global.ProcessToggleCinematic();
		GotoState('s_PlayerWalking');
	}

PickStand:
	if (ePawn.bIsCrouched)
	{
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
		ePawn.PlayWait(0, 0);
		Sleep(0.2);	//give time to get up
	}
	Goto('begin');

PickCrouched:
	if (!ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
		ePawn.PlayWait(0, 0);
		Sleep(0.2);	//give time to crouch down
	}
	//Even if Sam is crouched, he might not be at the good relax pose to pick crouched
	//Set him to the good frame using another channel
	ePawn.BlendAnimOverCurrent(epawn.ABaseCrAnim.m_Relax,
								1.0f, /*blendalpha*/
								, /*from bone*/
								1, /*rate*/
								0.0f, /*tween*/
								epawn.REFPOSECHANNEL,
								false, /*backward*/
								0.2f, /*blendtime*/
								false, /*loops ?*/
								0.82f /*pause at this frame*/
								);
	//continue in begin:
	Goto('begin');

begin:
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);

	//make Sam take out the lockpick and wait for this to be done
	ePawn.BlendAnimOverCurrent('LockStAlBG0',
								1.0f, /*blendalpha*/
								ePawn.UpperBodyBoneName, /*from bone*/
								1, /*rate*/
								0.0f, /*tween*/
								epawn.TRANSITIONCHANNEL,
								false, /*backward*/
								0.05f/*blendtime*/);
	FinishAnim(epawn.TRANSITIONCHANNEL);
	Interaction.InitInteract(self);
}

// ----------------------------------
// s_BreakLock
// ----------------------------------
state s_BreakLock extends s_InteractWithObject
{
	Ignores NotifyHitWall; // Make sure break lock always work (often with large door frame)

	event NotifyAction()
	{
		RumbleShake(1.0, 0.4, -0.5); // fade out shake
		Super.NotifyAction();
	}

	function NotifyKnife()
	{
		// Attach knife on dummy attach 0
		if (bDrawKnife)
			AttachObject(Knife, '', 0, 0);
		else
			DoSheathK();
		bDrawKnife = false;
	}

begin:
	bInTransition = true;
	if (!ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
		ePawn.PlayWait(0, 0);
		Sleep(0.2);	//give time to crouch down
	}
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);

	DiscardPickup();
	bDrawKnife = true;
	PlayDoorAnim('Break', 0.1);
	FinishAnim();
Abort:
	ePawn.ForceWaitingPose(PHYS_None, true, -1, -1, -1); //force the player to be snapped in his relaxed pose, first frame, don't change physic, let it as it was
	bInTransition = false;
	GoToState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_HackWire
// ----------------------------------------------------------------------
state s_HackWire extends s_InteractWithObject
{
	Ignores ProcessHeadSet;

	function NotifyKnife()
	{
		// Attach knife on dummy attach 0
		if (bDrawKnife)
			AttachObject(Knife, '', 0, 0);
		else
			DoSheathK();
		bDrawKnife = false;
	}

Begin:
	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	if (ePawn.bIsCrouched)
		MoveToDestination(100.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(100.0, true, ePawn.AWalk);

	if (!ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
	}

	DiscardPickup();
	// Draw knife en dummy
	bDrawKnife = true;
	if (Knife != None)
		AttachObject(Knife, '', 0, 0);
	ePawn.PlayAnimOnly('Lc04CrDnFr1_BugCamera', , 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	AttachObject(Knife, 'tagKnifeAway', -1, 0);
	bInTransition = false;
	GoToState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_HotWire
// ----------------------------------------------------------------------
state s_HotWire extends s_InteractWithObject
{
Begin:
	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	if (ePawn.bIsCrouched)
		MoveToDestination(100.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(100.0, true, ePawn.AWalk);

	if (!ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
	}

	DiscardPickup();
	// Attach knife on dummy attach 0
	bDrawKnife = true;
	bFlipKnife = true;
	ePawn.PlayAnimOnly('LC07CrNmDn_Elev', , 0.2);
	FinishAnim();
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	bFlipKnife = false;

	bInTransition = false;
	GoToState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_HotWire
// ----------------------------------------------------------------------
state s_AltComm extends s_InteractWithObject
{
	function bool CanAddInteract(EInteractObject IntObj)
	{
		return IntObj.IsA('ECommInteraction');
	}
	function bool CanInteract()
	{
		return true;
	}
}

// 0:all, 1:maingun, 2:handgun, 3:knife
function SetHide(bool b, optional int iWho)
{
	if ((iWho == 0 || iWho == 1) && MainGun != None)
	{
		MainGun.bHidden = b;
		MainGun.Magazine.bHidden = b;
		EMainGun(MainGun).ActiveAttach.bHidden = b;
		EMainGun(MainGun).SecondaryAttach.bHidden = b;
		EMainGun(MainGun).Scope.bHidden = b;
		EMainGun(MainGun).Grip.bHidden = b;
		EMainGun(MainGun).Stock.bHidden = b;
	}
	if ((iWho == 0 || iWho == 2) && HandGun != None)
	{
		HandGun.bHidden = b;
		HandGun.Magazine.bHidden = b;
		EHandGun(HandGun).Slider.bHidden = b;
	}
	if ((iWho == 0 || iWho == 3) && Knife != None)
		Knife.bHidden = b;
}

// ----------------------------------------------------------------------
// state s_HandCuffed
// ----------------------------------------------------------------------
state s_HandCuffed extends s_InteractWithObject
{
	Ignores ProcessHeadSet, ProcessSwitchCam, ProcessOpsat;

	function BeginState()
	{
		bBlockInput = false;
		Super.BeginState();
		bInGunTransition = false;

		//Make sure no alarm is ringing
		PlaySound(EchelonLevelInfo(Level).AlertStopSound, SLOT_Ambient);

		//Stop HQ Comms
		StopAllSoundsType(SLOT_VoiceHQ);
	}
	function EndState()
	{
		Super.EndState();
		bMemorablyInvincible = false;
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		return IntObj.IsA('EHandCuffsInteraction');
	}
	function bool CanInteract()
	{
		// bInTransition when Npc event occurs
		// Interaction when already interacting
		return !bInTransition && Interaction == None;
	}
	function ReturnFromInteraction()
	{
		// if bInTransition, Means that it's been cancelled
		// When cuffs are picked, Interaction is destroyed
		log("***********************************************");
		log("***********************************************");
		log("Hancuff Stop picking");
		Log("bInTransition:" $ bInTransition);
		Log("HandCuffs.Interaction:" $ HandCuffs.Interaction);
		log("***********************************************");
		log("***********************************************");
		if (!bInTransition && HandCuffs.Interaction == None)
			GotoState(, 'Free');
	}

	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
		switch (EventID)
		{
			case 'SAM_Slap':
				GotoState(, 'Slap');
				break;

			case 'SAM_Grab':
				GotoState(, 'Grab');
				break;

			case'SAM_Out':
				GotoState(, 'Out');
				break;

			case 'SAM_In':
				GotoState(, 'In');
				break;
		}
	}

	function SafeCheckMemorableCapture()
	{
		local bool bHasAnim, bHasMesh, bHasCuffs;
		bHasAnim = ePawn.HasAnim('Lc11SiCPFr0_Wait01C');
		bHasMesh = EchelonLevelInfo(Level).SamMeshAlternate != None;
		bHasCuffs = EchelonLevelInfo(Level).HandCuffs != None;

		if (bHasAnim && bHasMesh && bHasCuffs)
			return;

		log("***************************************************************************************** ");
		if (!bHasAnim)
			log("*** ERROR s_HandCuffed Specify the proper animation set package in the level info     *** ");
		if (!bHasMesh)
			log("*** ERROR s_HandCuffed Specify an Alternate mesh for sam in the level info            *** ");
		if (!bHasCuffs)
			log("*** ERROR s_HandCuffed Lookup the handcuffs placed in the map                         *** ");
		log("***************************************************************************************** ");

		GotoState('s_PlayerWalking');
	}

	function SetupHandCuffs()
	{
		if (HandCuffs == None)
			HandCuffs = EchelonLevelInfo(Level).HandCuffs;
		HandCuffs.bHidden = false;
		HandCuffs.SetBase(ePawn);
		HandCuffs.SetRelativeLocation(vect(0, 0, 0));
		HandCuffs.SetRelativeRotation(rot(0, 0, 0));
	}

	function PlayerMove(float DeltaTime)
	{
		// Give Axis to interaction, move camera
		if (Interaction != None)
			Interaction.ProcessAxis(self, aForward, aStrafe, aTurn, aLookUp);
	}

	// Remove possibility to interact (bInTransition)
	// If interacting, cancel current pick lock interaction
	function CancelInteractionPossibility()
	{
		bInTransition = true;
		if (Interaction != None)
			Interaction.PostInteract(self);
	}

	function SetupNakedSam()
	{
		Goggle.ForceGoggleUp();

		// Set health very low
		ePawn.Health = ePawn.InitialHealth * 0.1;

		// Remove NPC collision
		ePawn.ColFlagNpc = ECF_None;

		// Change to naked mesh
		ePawn.SetMesh(EchelonLevelInfo(Level).SamMeshAlternate, true);

		SetHide(true);
		bStripped = true;

		// Force uncrouch
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
		ePawn.SetPhysics(PHYS_RootMotion);
	}

Begin:
	// Safety check to prevent going in Capture if not setup properly
	SafeCheckMemorableCapture();
	// Setup pawn
	SetupNakedSam();
	// Link handcuffs
	SetupHandCuffs();

Wait01:
	//log("Wait01");
	ePawn.LoopAnimOnly('Lc11SiCPFr0_Wait01C');
	HandCuffs.LoopAnim('Lc11SiCPFr0_Wait01CCuffs');
	Stop;

Slap:
	//log("Slap");
	CancelInteractionPossibility();
	ePawn.PlayAnimOnly('Lc11SiCPFr0_Hurt01', , 0.2);
	HandCuffs.PlayAnim('Lc11SiCPFr0_Hurt01Cuffs', , 0.2);
	FinishAnim();
	bInTransition = false;
	Goto('Wait01');

Grab:
	//log("Grab");
	CancelInteractionPossibility();
	ePawn.PlayAnimOnly('Lc11SiCPFr0_Hurt02', , 0.2);
	HandCuffs.PlayAnim('Lc11SiCPFr0_Hurt02Cuffs', , 0.2);
	FinishAnim();
	bInTransition = false;
	Goto('Wait01');

Out:
	//log("Out");
	CancelInteractionPossibility();
	ePawn.PlayAnimOnly('Lc11SiCPFr0_Sleep01', , 0.2);
	HandCuffs.PlayAnim('Lc11SiCPFr0_Sleep01Cuffs', , 0.2);
	FinishAnim();
	Goto('Sleep');

In:
	//log("In");
	ePawn.PlayAnimOnly('Lc11SiCPFr0_Sleep02', , 0.2);
	HandCuffs.PlayAnim('Lc11SiCPFr0_Sleep02Cuffs', , 0.2);
	FinishAnim();
	bInTransition = false;
	Goto('Wait01');

Sleep:
	//log("Sleep");
	ePawn.PlayAnimOnly('Lc11SiCPFr0_SleepC');
	HandCuffs.PlayAnim('Lc11SiCPFr0_SleepCCuffs');
	FinishAnim();
	Goto('Sleep');

Free:

	//log("End");
	CancelInteractionPossibility();

	// Add NPC collision
	ePawn.ColFlagNpc = ECF_Block;

	// Free Sam
	ePawn.PlayAnimOnly('Lc11CrCPFr0_Free', , 0.2);
	HandCuffs.PlayAnim('Lc11CrCPFr0_FreeCuffs', , 0.2);
	FinishAnim();

	// Detach HandCuffs
	HandCuffs.SendPattern(GOEV_Trigger, ePawn);
	HandCuffs.SetBase(None);

	// Put back collision on chair
	if (EchelonPlayerStart(StartSpot).UnconsciousRevivePoint != None)
		EchelonPlayerStart(StartSpot).UnconsciousRevivePoint.SetCollision(true);

	// Force crouch
	ePawn.bWantsToCrouch = true;
	ePawn.Crouch(false);

	// Prevent root motion pop
	ePawn.PlayWait(0, 0.2);
	ePawn.SetPhysics(PHYS_Walking);

	// Get out
	bInTransition = false;
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_GrabEquipment
// ----------------------------------------------------------------------
state s_GrabEquipment extends s_InteractWithObject
{
	function NotifyWeapon()
	{
		if (bDrawWeapon)
		{
			SetHide(false, 2);
			AttachObject(HandGun, HandGun.AttachTag, -1, 0);
		}
		else
			AttachObject(HandGun, HandGun.AttachAwayTag, -1, 0);
		bDrawWeapon = false;
	}

Begin:
	bInTransition = true;

	Interaction.SetInteractLocation(EPawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	MoveToDestination(300.0, true, ePawn.AWalk);

	// Drop handItem
	DiscardPickup();

	// Play first anim
	ePawn.PlayAnimOnly('Lc11StBgFr0_Recover', , 0.3);
	FinishAnim();
	Sleep(3);

	// Change mesh
	ePawn.SetMesh(EchelonLevelInfo(Level).SamMesh, true);
	SetHide(false, 1);
	SetHide(false, 3);
	bStripped = false;

	// Play second anim
	bDrawWeapon = true;
	ePawn.PlayAnimOnly('Lc11StEdFr0_Recover');
	FinishAnim();

	bInTransition = false;
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_MemorableShetland
// ----------------------------------------------------------------------
state s_MemorableShetland extends s_InteractWithObject
{
	Ignores ProcessHeadSet;

	function HandleDown()
	{
		if (Interaction != None)
			Interaction.KeyEvent("Handle", IST_Press, 1);
	}
	function HandleUp()
	{
		Interaction.KeyEvent("Handle", IST_Release, 1);
	}

	function SafeCheckMemorableShetland()
	{
		local bool bSamHasAnim, bHasShetland, bShetlandHasAnim;
		bSamHasAnim = ePawn.HasAnim('LC10StAlNt2_Sam_faceoff');
		bHasShetland = GetShetland() != None;
		if (bHasShetland)
			bShetlandHasAnim = GetShetland().HasAnim('LC10StAlNt2_Shetland_faceoff');

		// Safe bullet check
		log(HandGun.AmmoPool.ClipAmmo);
		if (HandGun.AmmoPool.ClipAmmo == 0)
		{
			log("Adding INFAMOUS bullet to Sam's handGun");
			EHandGun(HandGun).Slider.SetRelativeLocation(EHandGun(HandGun).Slider.AttachOffset);
			HandGun.AmmoPool.ClipAmmo = 1;
			HandGun.AmmoPool.TotalAmmo = 1;
		}

		if (bSamHasAnim && bHasShetland && bShetlandHasAnim)
			return;

		log("***************************************************************************************** ");
		if (!bSamHasAnim)
			log("*** ERROR s_MemorableShetland Specify the proper animation package for the player  ****** ");
		if (!bHasShetland)
			log("*** ERROR s_MemorableShetland Shetland link is invalid, set properly in EShetlandDoor *** ");
		if (!bShetlandHasAnim)
			log("*** ERROR s_MemorableShetland Specify the proper animation package for Shetland    ****** ");
		log("***************************************************************************************** ");

		GotoState('s_PlayerWalking');
	}

	function EPawn GetShetland()
	{
		return EPawn(Interaction.Owner.Owner);
	}
	function SetupShetlandWeapons()
	{
		local class<EWeapon> wc;
		wc = class<EWeapon>(DynamicLoadObject("EchelonIngredient.EMP7W", class'Class'));
		ShetMp7 = spawn(wc, GetShetland());
		GetShetland().AttachToBone(ShetMp7, '', 0);
		wc = class<EWeapon>(DynamicLoadObject("EchelonIngredient.EDesertEagle", class'Class'));
		ShetEagle = spawn(wc, GetShetland());
		GetShetland().AttachToBone(ShetEagle, 'OneHandAwayBone');
	}

	function ProcessScope()
	{
		//log("ProcessScope()");
		if (!bInTransition)
			GotoState(, 'Scene1LowerGun');
	}
	function ProcessFire()
	{
		//log("ProcessFire()");
		if (!bInTransition)
			GotoState(, 'Scene1ShootAndKill');
	}

	// From Sam anim when he draws his pistol
	// Anim: LC10StAlNt2_Sam_faceoff frame: 50.10
	function NotifyWeapon1()
	{
		AttachObject(HandGun, HandGun.AttachTag, -1, 0);
		GetShetland().AttachToBone(ShetEagle, 'tagDesertEagle');
	}
	// From sam anim when he goes to grab his knife
	function NotifyWeapon2()
	{
		AttachObject(HandGun, HandGun.AttachAwayTag, -1, 0);
	}

	function PlayerMove(float DeltaTime)
	{
		if (bInTransition)
			return;

		ePawn.AimAt(AAHOH, Vector(Rotation), Vector(ePawn.Rotation), -50, 50, -50, 50);
	}

	function AnimEnd(int Channel)
	{
		if (Channel != EPawn.EXTRABASEMOVEMENTCHANNEL)
			return;
		ePawn.AnimBlendToAlpha(EPawn.EXTRABASEMOVEMENTCHANNEL, 0, 0.1);
	}
	function CheckBreakerSam()
	{
		local float r;
		local name animName;
		r = Frand();
		if (r < 0.3)
			animName = 'LC10StAlNt2_faceoff_breaker01';
		else if (r < 0.6)
			animName = 'LC10StAlNt2_faceoff_breaker02';
		else
			animName = 'LC10StAlNt2_faceoff_breaker03';

		ePawn.AnimBlendParams(EPawn.EXTRABASEMOVEMENTCHANNEL, 1.0f);
		ePawn.PlayAnim(animName, , 0.01, EPawn.EXTRABASEMOVEMENTCHANNEL);
	}
	function CheckBreakerShetland()
	{
		local float r;
		local name animName;
		r = Frand();
		if (r < 0.5)
			animName = 'LC10StAlNt2_breaker01';
		else
			animName = 'LC10StAlNt2_breaker02';

		GetShetland().AnimBlendParams(EPawn.EXTRABASEMOVEMENTCHANNEL, 1.0f);
		GetShetland().PlayAnim(animName, , 0.01, EPawn.EXTRABASEMOVEMENTCHANNEL);
	}

	function AlignWeaponOnHead()
	{
		local vector headDir;
		headDir = GetShetland().GetBoneLocation(GetShetland().EyeBoneName) - Location;
		SetRotation(rotator(headDir));
	}

	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
		switch (EventID)
		{
			case 'SHETLAND_Slow':
				ePawn.SetAnimRate(ePawn.BASEMOVEMENTCHANNEL, 0.25);
				GetShetland().SetAnimRate(ePawn.BASEMOVEMENTCHANNEL, 0.25);
				break;
			case 'SHETLAND_Normal':
				ePawn.SetAnimRate(ePawn.BASEMOVEMENTCHANNEL, 1);
				GetShetland().SetAnimRate(ePawn.BASEMOVEMENTCHANNEL, 1);
				break;
		}
	}

Begin:
	// Safety check to prevent going in Shetland move if not setup properly
	SafeCheckMemorableShetland();

	bInTransition = true;
	bStripped = true;

	// Force vision out
	Goggle.ForceGoggleUp();

	// force uncrouch before using door
	ePawn.UnCrouch(false);
	ePawn.bWantsToCrouch = false;

	Interaction.SetInteractLocation(EPawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	MoveToDestination(300.0, true, ePawn.AWalk);

	// Say tho EShetland that he's in memorable
	GetShetland().bInterpolating = true;

	// Attach sam's weapon to dummyattach
	AttachObject(MainGun, '', 1, 0);
	SetupShetlandWeapons();

	ePawn.SetCollision(false);
	ePawn.bCollides = false;

	// Play door anim
	Interaction.Owner.Trigger(self, ePawn);
	// Begin testosterone driven combat
	ePawn.PlayAnimOnly('LC10StAlNt2_Sam_faceoff');
	ePawn.SetPhysics(PHYS_RootMotion);
	GetShetland().PlayAnimOnly('LC10StAlNt2_Shetland_faceoff');
	GetShetland().SetPhysics(PHYS_RootMotion);
	FinishAnim();

	// Once first faceoff is done, leave gun where they are
	// Leave maingun where it is
	ePawn.DetachFromBone(MainGun);
	GetShetland().DetachFromBone(ShetMp7);

	m_camera.SetMode(ECM_ShetAndSam);

	// Looping GunUp Anims
	ePawn.LoopAnimOnly('LC10StAlNt2_faceoff_wait_GunUp');
	GetShetland().LoopAnimOnly('LC10StAlNt2_Wait_GunUp');

	//1st Line
	CheckBreakerShetland();
	GetShetland().PlaySound(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_01She', SLOT_VoiceHQ, /*fade*/, /*fadetype*/, /*dbvalue*/, /*Mask*/, true/*uselipsynch*/);
	Sleep(GetSoundDuration(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_01She') + 0.5f);

	//2nd Line
	CheckBreakerSam();
	ePawn.PlaySound(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_02Fis', SLOT_VoiceHQ, /*fade*/, /*fadetype*/, /*dbvalue*/, /*Mask*/, true/*uselipsynch*/);
	Sleep(GetSoundDuration(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_02Fis') + 0.5f);

	//3rd Line
	CheckBreakerShetland();
	GetShetland().PlaySound(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_03She', SLOT_VoiceHQ, /*fade*/, /*fadetype*/, /*dbvalue*/, /*Mask*/, true/*uselipsynch*/);
	Sleep(GetSoundDuration(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_03She') + 0.5f);

	//4th Line
	CheckBreakerSam();
	ePawn.PlaySound(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_04Fis', SLOT_VoiceHQ, /*fade*/, /*fadetype*/, /*dbvalue*/, /*Mask*/, true/*uselipsynch*/);
	Sleep(GetSoundDuration(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_04Fis') + 0.5f);

	//5th Line
	CheckBreakerShetland();
	GetShetland().PlaySound(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_05She', SLOT_VoiceHQ, /*fade*/, /*fadetype*/, /*dbvalue*/, /*Mask*/, true/*uselipsynch*/);
	Sleep(GetSoundDuration(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_05She') + 0.5f);

	//6th Line
	CheckBreakerSam();
	ePawn.PlaySound(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_06Fis', SLOT_VoiceHQ, /*fade*/, /*fadetype*/, /*dbvalue*/, /*Mask*/, true/*uselipsynch*/);
	Sleep(GetSoundDuration(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_06Fis') + 0.5f);

	//7th Line
	CheckBreakerShetland();
	GetShetland().PlaySound(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_07She', SLOT_VoiceHQ, /*fade*/, /*fadetype*/, /*dbvalue*/, /*Mask*/, true/*uselipsynch*/);
	Sleep(GetSoundDuration(Sound'SCX_Voice_10Bathhouse.Play_SPC_10_020_07She') - 7.73f);

	//Play walk back anims
	ePawn.PlayAnimOnly('LC10StAlNt2_faceoff_walk');
	GetShetland().PlayAnimOnly('LC10StAlNt2_walk');
	GetShetland().SetPhysics(PHYS_None);
	GetShetland().SetPhysics(PHYS_RootMotion);
	FinishAnim();

	// Switch camera while holding weapon for Sam
	// while Shetland lowers his gun
	bInTransition = false;

	// Make the handGun the active one for the reticle menu
	ActiveGun = HandGun;
	ActiveGun.Accuracy = ActiveGun.default.AccuracyBase;

	ChangeView(ePlayerView_Targeting);
	m_camera.SetMode(ECM_Shetland);
	AlignWeaponOnHead();
	ePawn.LoopAnimOnly('LC10StAlNt2_faceoff_wait_GunUp');
	GetShetland().PlayAnimOnly('LC10StAlNt2_LowerGun');
	GetShetland().SetPhysics(PHYS_None);
	FinishAnim();
	Stop;

Scene1LowerGun:
	bInTransition = true;
	m_camera.SetMode(ECM_Walking);
	RestoreView(ePlayerView_Targeting);
	// Sam decides to lower gun
	ePawn.PlayAnimOnly('LC10StAlNt2_faceoff_LowerGun', , 0.1);
	FinishAnim();
	// Sam kills Shetland by knife
	AttachObject(Knife, '', 0, 0);
	ePawn.PlayAnimOnly('LC10StAlNt2_faceoff_Kill');
	// Shetland aim at Sam
	GetShetland().PlayAnimOnly('LC10StAlNt2_DeathKnife');
	GetShetland().AttachToBone(ShetEagle,  '', 0);
	FinishAnim();
	EndMission(true, 0);
	Stop;

Scene1ShootAndKill:
	//log("Scene1ShootAndKill");
	bInTransition = true;
	RestoreView(ePlayerView_Targeting);
	// Sam shoots & kills Shetland
	ePawn.PlayAnimOnly('LC10StAlNt2_faceoff_shoot');
	// Shetland falls
	GetShetland().PlayAnimOnly('LC10StAlNt2_DeathGun');
	GetShetland().AttachToBone(ShetEagle,  '', 0);
	FinishAnim();
	EndMission(true, 0);
	Stop;
}

// ----------------------------------------------------------------------
// state s_SaveOtomo
// ----------------------------------------------------------------------
state s_SaveOtomo extends s_InteractWithObject
{
	function SafeCheckOtomo()
	{
		local bool bSamHasAnim, bOtomoHasAnim;
		bSamHasAnim = ePawn.HasAnim('Lc11_SaveOtomo_Sam');
		bOtomoHasAnim = GetOtomo().HasAnim('Lc11_SaveOtomo_Otomo');
		OtomoKnife = GetOtomoKnife();

		if (bSamHasAnim && bOtomoHasAnim && OtomoKnife != None)
			return;

		log("***************************************************************************************** ");
		if (!bSamHasAnim)
			log("*** ERROR s_SaveOtomo Specify the proper animation package for the player          ****** ");
		if (!bOtomoHasAnim)
			log("*** ERROR s_SaveOtomo Specify the proper animation package for Otomo               ****** ");
		if (OtomoKnife == None)
			log("*** ERROR s_SaveOtomo Could not find Otomo knife attachment                        ****** ");
		log("***************************************************************************************** ");

		GotoState('s_PlayerWalking');
	}

	function EPawn GetOtomo()
	{
		return EPawn(Interaction.Owner);
	}
	function EGameplayObject GetOtomoKnife()
	{
		local EPawn Otomo;
		local int i;

		Otomo = GetOtomo();
		for (i = 0; i < Otomo.Attached.Length; i++)
		{
			if (Otomo.Attached[i].bIsGameplayObject)
				return EGameplayObject(Otomo.Attached[i]);
		}
	}

Begin:
	// Safety check to prevent going in Otomo move if not setup properly
	SafeCheckOtomo();

	// Force crouch
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;

	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);

	// Attaching Otomo knife to Sam's dummy attach
	AttachObject(OtomoKnife, '', 0, 0);

	ePawn.PlayAnimOnly('Lc11_SaveOtomo_Sam', , 0.1);
	ePawn.SetPhysics(PHYS_RootMotion);
	GetOtomo().PlayAnimOnly('Lc11_SaveOtomo_Otomo', , 0.1);
	FinishAnim();

	// Leave knife on floor
	ePawn.DetachFromBone(OtomoKnife);

	bInTransition = false;
	m_AttackTarget = GetOtomo();
	GotoState('s_Carry', 'Otomo');
}

// ----------------------------------------------------------------------
// state s_SaveMorgenholt
// ----------------------------------------------------------------------
state s_SaveMorgenholt extends s_InteractWithObject
{
	function SafeCheckMorgenholt()
	{
		local bool bSamHasAnim, bMorgenholtHasAnim;
		bSamHasAnim = ePawn.HasAnim('LC01StAlNt2_Dignity');
		bMorgenholtHasAnim = GetMorgenholt().HasAnim('LC01StNmNt0_Morgen_Dignity');
		if (bSamHasAnim && bMorgenholtHasAnim)
			return;

		log("***************************************************************************************** ");
		if (!bSamHasAnim)
			log("*** ERROR s_SaveMorgenholt Specify the proper animation package for the player     ****** ");
		if (!bMorgenholtHasAnim)
			log("*** ERROR s_SaveMorgenholt Specify the proper animation package for Morgenholt     ****** ");
		log("***************************************************************************************** ");


		GotoState('s_PlayerWalking');
	}

	function EPawn GetMorgenholt()
	{
		return EPawn(Interaction.Owner);
	}

Begin:
	// Safety check to prevent going in Morgenholt move if not setup properly
	SafeCheckMorgenholt();

	// Drop handItem
	DiscardPickup();

	// force uncrouch
	ePawn.UnCrouch(false);
	ePawn.bWantsToCrouch = false;

	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	MoveToDestination(300.0, true, ePawn.AWalk);

	bDrawKnife = true;
	bFlipKnife = true;
	ePawn.PlayAnimOnly('LC01StAlNt2_Dignity', , 0.1);
	GetMorgenholt().PlayAnimOnly('LC01StNmNt0_Morgen_Dignity', , 0.1);
	FinishAnim();
	bFlipKnife = false;
	bDrawKnife = false;

	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
	bInTransition = false;
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_PlaceObject
// ----------------------------------------------------------------------
state s_PlaceObject extends s_InteractWithObject
{
	function NotifyAction()
	{
		// Unhide item in hand from animation
		ePawn.HandItem.bHidden = !bInTransition;
	}

// From charge interaction
MoveToWall:
	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);

	// Telemetric (force uncrouch)
	if (ePawn.bIsCrouched)
	{
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
	}
	// Continue to Begin label

Begin:
	// Make sure to not call any obsolete interaction
	Interaction = None;

	bNoLedgePush = true;
	ePawn.SetPhysics(PHYS_None);

	// Should begin to test whether or not there's a valid surface
	ePawn.HandItem.GotoState('s_PawnPlacement');

	// Begin
	bInTransition = true;
	if (!ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('minestalbg0', , 0.1);
	else
		ePawn.PlayAnimOnly('minecralbg0', , 0.1);
	FinishAnim();
	//ePawn.HandItem.GotoState('s_PawnPlacement', 'QuickCheck');
	ePawn.HandItem.GotoState('s_PawnPlacement', 'PlaceOnWall');

	// Loop
	if (!ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('minestalnt0');
	else
		ePawn.PlayAnimOnly('minecralnt0');
	FinishAnim();
	//ePawn.HandItem.GotoState('s_PawnPlacement', 'PlaceOnWall');

	// End
	if (!ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('minestaled0');
	else
		ePawn.PlayAnimOnly('minecraled0');
	Goto('Finish');

Aborted:
	bInTransition = false;

	//Stop all sounds from anim
	ePawn.StopSound(Sound'SCX_FisherFoleyFinal.Play_Fol_minecralbg0');
	ePawn.StopSound(Sound'SCX_FisherFoleyFinal.Play_Fol_minecraled0');
	ePawn.StopSound(Sound'SCX_FisherFoleyFinal.Play_Fol_minecralnt0');

	if (!ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('minestalbg0', , 0.1, true, ePawn.GetAnimName() == 'minestalbg0');
	else
		ePawn.PlayAnimOnly('minecralbg0', , 0.1, true, ePawn.GetAnimName() == 'minecralbg0');

Finish:
	FinishAnim();
	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_DefuseObject
// ----------------------------------------------------------------------
state s_DefuseObject extends s_InteractWithObject
{
	function BeginState()
	{
		bNoLedgePush = true;
		bInTransition = true;
		DiscardPickup();
		Super.BeginState();
	}

	function MoveToDestinationFailed()
	{
		local vector flatLoc;
		local float dist;
		flatLoc = Interaction.Owner.Location;
		flatLoc.z = epawn.location.z;
		dist = Vsize(flatLoc - ePawn.Location);
		// From Wallmine placement calculation
		if (dist > ePawn.CollisionRadius + 15)
			GoToState(, 'Aborted');
	}

	function PlayerMove(float DelaTime)
	{
		Super.PlayerMove(DelaTime);

		if (bInTransition || Interaction == None)
			return;

		// Check if wallmine wouldn't be on a moving surface
		if (Interaction.Owner.Location != m_HoistStOffset)
			GotoState(, 'Aborted');
	}

	function NotifyAction()
	{
		// Hide item when defusing
		ePawn.HandItem.bHidden = true;
	}

Begin:
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
		MoveToDestination(200.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(200.0, true, ePawn.AWalk);
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Walking);

	// Keep track of wallmine distance
	m_HoistStOffset = Interaction.Owner.Location;
	bInTransition = false;

	if (JumpLabel == '')
		Log("ERROR : JumpLabel should be defined in DisableWallMine interaction");
	Goto(JumpLabel);

DefuseCrouch:
	// Check if needs to crouch
	if (!ePawn.bIsCrouched)
	{
		ePawn.Crouch(false);
		ePawn.bWantsToCrouch = true;
	}
	Goto('Defuse');

DefuseStand:
	// Check if needs to uncrouch
	if (ePawn.bIsCrouched)
	{
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
	}
	Goto('Defuse');

Defuse:
	// Begin
	if (!ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('minestaled0', , 0.1, true);
	else
		ePawn.PlayAnimOnly('minecraled0', , 0.1, true);
	FinishAnim();

	// Cycle
	if (!ePawn.bIsCrouched)
		ePawn.LoopAnimOnly('minestalnt0');
	else
		ePawn.LoopAnimOnly('minecralnt0');

	// Check if looping time has been specified
	if (m_Elongation != 0)
		Sleep(m_Elongation);
	else
		Sleep(2.0);
	m_Elongation = 0;
	bInTransition = true;
	Interaction.Interact(self);
	Stop;

SheathMine:
	// End
	if (!ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('minestalbg0', , , true);
	else
		ePawn.PlayAnimOnly('minecralbg0', , , true);
	FinishAnim();

Aborted:
	//Stop all sounds from anim
	ePawn.StopSound(Sound'SCX_FisherFoleyFinal.Play_Fol_minecralbg0');
	ePawn.StopSound(Sound'SCX_FisherFoleyFinal.Play_Fol_minecraled0');
	ePawn.StopSound(Sound'SCX_FisherFoleyFinal.Play_Fol_minecralnt0');

	JumpLabel = '';
	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_DefuseBomb
// ----------------------------------------------------------------------
state s_DefuseBomb extends s_InteractWithObject
{
	Ignores NotifyAction;

Begin:
	DiscardPickup();
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
		MoveToDestination(200.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(200.0, true, ePawn.AWalk);
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Walking);

	// Check if needs to crouch
	ePawn.bWantsToCrouch = true;
	ePawn.Crouch(false);

	// Begin
	bInTransition = true;
	bDrawKnife = true;
	bFlipKnife = true;
	ePawn.PlayAnimOnly('Lc10CrNmBg_Bomb', , 0.1);
	FinishAnim();
	ePawn.LoopAnimOnly('Lc10CrNmNt_Bomb');
	Sleep(m_Elongation);
	// End cycle
	FinishAnim();
	// End anim
	ePawn.PlayAnimOnly('Lc10CrNmEd_Bomb', , 0.1);
	FinishAnim();
	bFlipKnife = false;

Aborted:
	bInTransition = false;
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_DetonateObject
// ----------------------------------------------------------------------
state s_DetonateObject extends s_InteractWithObject
{
Begin:
	bInTransition = true;
	// Stop movement
	KillPawnSpeed();

	// Stand - begin/cycle/end
	// Crouch - Long tween to cycle
	if (!ePawn.bIsCrouched)
	{
		ePawn.PlayAnimOnly('PalmStNtBg0', , 0.3);
		FinishAnim();
	}

	// play palm anim dynamically
	if (ePawn.bIsCrouched)
		ePawn.LoopAnimOnly('PalmCrAlNt0', , 0.7);
	else
		ePawn.LoopAnimOnly('PalmStAlNt0', , 0.1);
	Sleep(1);
	Interaction.Interact(self);
	Interaction.PostInteract(Self);		// do it here instead of inside EndState. While jumped over, we'll make sure the
	Interaction = None;					// detonation always occured

	if (!ePawn.bIsCrouched)
	{
		ePawn.PlayAnimOnly('PalmStNtBg0', , 0.3, true);
		FinishAnim();
	}
	bInTransition = false;
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_Tracker
// ----------------------------------------------------------------------
state s_Tracker extends s_InteractWithObject
{
	function MoveToDestinationFailed()
	{
		GotoState(, 'Action');
	}

Begin:
	bInTransition = true;
	DiscardPickup();
	// Force crouch
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;

	Interaction.SetInteractLocation(ePawn);
	ePawn.ForceWaitingPose(PHYS_Linear, true, -1, , 0.2); //force Sam down
	MoveToDestination(200.0, true, ePawn.AWalkCrouch);

Action:
	ePawn.SetPhysics(PHYS_Walking);
	ePawn.PlayAnimOnly('LockCrAlBg0', , 0.2);
	FinishAnim();

	NotifyAction();
	ePawn.PlayAnimOnly('LockCrAlBg0', , 0.2, true);
	FinishAnim();

	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_DisableMic
// ----------------------------------------------------------------------
state s_DisableMic extends s_InteractWithObject
{
	function MoveToDestinationFailed()
	{
		GotoState(, 'Action');
	}

begin:
	bInTransition = true;
	DiscardPickup();

	// Force crouch
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;

	Interaction.SetInteractLocation(ePawn);
	ePawn.ForceWaitingPose(PHYS_Linear, true, -1, , 0.2); //force Sam down
	MoveToDestination(200.0, true, ePawn.AWalkCrouch);

Action:
//	ePawn.SetPhysics(PHYS_Walking);
	bDrawKnife = true;
	bFlipKnife = true;
	ePawn.PlayAnimOnly('MikeCrNmFd0', , 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	bFlipKnife = false;
	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);

	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_PierceObject
// ----------------------------------------------------------------------
state s_PierceObject extends s_InteractWithObject
{
	event NotifyAction()
	{
		RumbleShake(1.0, 0.5, -1.0);
		Super.NotifyAction();
	}

	function MoveToDestinationFailed()
	{
		GotoState(, 'Action');
	}
begin:
	bInTransition = true;
	DiscardPickup();

	// Force crouch
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;

	Interaction.SetInteractLocation(ePawn);
	ePawn.ForceWaitingPose(PHYS_Linear, true, -1, , 0.2); //force Sam down
	MoveToDestination(200.0, true, ePawn.AWalkCrouch);

Action:
	ePawn.SetPhysics(PHYS_Walking);
	bDrawKnife = true;
	ePawn.PlayAnimOnly('CutkCrNmFd0_gas_tank', , 0.2);
	FinishAnim();
	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);

	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_ScanFiles
// ----------------------------------------------------------------------
state s_ScanFiles extends s_InteractWithObject
{
begin:
	bInTransition = true;
	DiscardPickup();

	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
		MoveToDestination(200.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(200.0, true, ePawn.AWalk);
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Walking);

	ePawn.PlayAnimOnly('SdraCrNmFd0', , 0.4);
	FinishAnim();
	bInTransition = false;

	ePawn.bWantsToCrouch = true;
	ePawn.Crouch(false);
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);

	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_OpenDoor
// ----------------------------------------------------------------------
state s_OpenDoor extends s_InteractWithObject
{
	Ignores Fire, ProcessSwitchCam, ProcessAltFire, SetPawnToWaitPose;
	function BeginState()
	{
		SetFeetIK(true);
		DiscardPickup();
		Super.BeginState();
	}

	function EndState()
	{
		Super.EndState();
		ePawn.MirrorAnim(false);
		SetFeetIK(false);
		epawn.m_MirrorNoiseTarget = 0.0f;
	}

	function bool NotifyBump(Actor Other, optional int Pill)
	{
		if (Other.bIsPawn)
			MoveToDestinationFailed();
		return false;
	}

	function bool MayReload()
	{
		return false;
	}

	// s_OpenDoor should only complet if Sam reached destination.
	function MoveToDestinationFailed()
	{
		log("**** PROBLEM - MoveToDestinationFailed *************");
		bInTransition = false;
		if (Level.bMultiplayerMap)
			Interaction.PostInteract(Self);
		else
			Interaction.bLock = false;
		Interaction = None;
		ePawn.AnimBlendToAlpha(EPawn.TRANSITIONCHANNEL, 0, 0.1);
		ePawn.AnimBlendToAlpha(EPawn.REFPOSECHANNEL, 0, 0.2);
		JumpLabelPrivate = '';
		JumpLabel = '';
		if (ActiveGun == ePawn.HandItem)
			SheathWeapon();
		GoToState('s_PlayerWalking');
	}
	// Abort event send from door
	function EndEvent()
	{
		// Use this to prevent NotifyAction of being called if door movement is cancelled
		bInterruptedInteraction = true;
		//Interaction.KeyEvent("Interrupted", IST_Press, 1);
		GotoState(, 'Interrupted');
	}
	function NotifyAction()
	{
		if (!bInterruptedInteraction)
			Super.NotifyAction();
	}

	function bool CanInteract()
	{
		return !bInTransition;
	}
	function bool CanAddInteract(EInteractObject IntObj)
	{
		// Allow only current open door interaction
		return IntObj == Interaction;
	}

	function HandleDown()
	{
		if (Interaction != None)
			Interaction.KeyEvent("Handle", IST_Press, 1);
	}
	function HandleUp()
	{
		Interaction.KeyEvent("Handle", IST_Release, 1);
	}
Locked:
	JumpLabelPrivate = 'JmpLocked';
	Goto('DoDoor');
UnLocked:
	JumpLabelPrivate = 'JmpUnLocked';
	Goto('DoDoor');
SlideOpenForceStand:
	ePawn.bWantsToCrouch = false;
	ePawn.Crouch(false);
SlideOpen:
	JumpLabelPrivate = 'JmpSlideOpen';
	Goto('DoDoor');
SlideOpenLocked:
	JumpLabelPrivate = 'JmpSlideOpenLocked';
	Goto('DoDoor');
SlideClose:
	JumpLabelPrivate = 'JmpSlideClose';
	Goto('DoDoor');
BashLocked:
	JumpLabelPrivate = 'JmpBashLocked';
	if (JumpLabel == 'BackToFirstPerson')
	{
		//bashing a door while in first person must always be done uncrouched
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
	}
	Goto('DoDoor');
BashUnLocked:
	JumpLabelPrivate = 'JmpBashUnLocked';
	if (JumpLabel == 'BackToFirstPerson')
	{
		//bashing a door while in first person must always be done uncrouched
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
	}
	Goto('DoDoor');

DoDoor:
	bInTransition = true;
	if (AnimatedGun != None)
	{
		//make it faster...
		epawn.SetAnimRate(epawn.ACTIONCHANNEL, 1.5f);
		FinishAnim(epawn.ACTIONCHANNEL); //Sam is sheathing his gun, let him finish first
	}
	Interaction.SetInteractLocation(EPawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch, , 0.2);
	else
		MoveToDestination(300.0, true, ePawn.AWalk, , 0.2);
	Goto(JumpLabelPrivate);

JmpLocked:
	PlayDoorAnim('OpenBegin', 0.1);
	FinishAnim();
	NotifyAction();
	PlayDoorAnim('OpenBegin', , true);
	Goto('EndState');

JmpUnLocked:
	PlayDoorAnim('OpenBegin', 0.1);
	FinishAnim();
	NotifyAction();
	PlayDoorAnim('OpenEnd');
	Goto('EndState');

JmpSlideOpen:
	PlayDoorAnim('SlideBegin', 0.1);
	FinishAnim();
	PlayDoorAnim('SlideEnd');
	if (ePawn.bIsCrouched)
		Goto('EndStateRootmotion');
	Goto('EndState');

JmpSlideOpenLocked:
	PlayDoorAnim('SlideBegin', 0.1);
	FinishAnim();
	PlayDoorAnim('SlideBegin', , true);
	Goto('EndState');

JmpSlideClose:
	PlayDoorAnim('SlideClose', 0.1);
	Goto('EndState');

JmpBashLocked:
//	log("bashlock");
	bInTransition = true;
	if (JumpLabel == 'BackToFirstPerson')
	{
		//if pawn bash a door and was lefthandness with the gun, change the gun side before bashing it
		AttachObject(ActiveGun, ActiveGun.AttachTag, -1, 0);
	}
	PlayDoorAnim('BashBegin', 0.1);
	if (JumpLabel == 'BackToFirstPerson')
	{
		//noise motion is there to untwist the spine since the firstperson anim turns it left
		if (ePawn.bLeftSideDoor)
		{
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_OPENDOORMIRROR, epawn.BITOP_OREQUAL);
			epawn.m_MirrorNoiseTarget = 1.0f;
		}
		ePawn.BlendAnimOverCurrent(epawn.AWait/*gun animation*/, 1, ePawn.UpperBodyBoneName, /*rate*/, /*tween*/, epawn.REFPOSECHANNEL/*channel*/, /*backward*/, /*blendtime*/, true/*loop*/);
	}
	FinishAnim();
	NotifyAction();
	PlayDoorAnim('BashBegin', , true);
	Goto('EndState');

JmpBashUnLocked:
//	log("bashunlock");
//rumble is handled by notify	RumbleShake(1.0, 1.0, -1.0);
	bInTransition = true;
	if (JumpLabel == 'BackToFirstPerson')
	{
		//if pawn bash a door and was lefthandness with the gun, change the gun side before bashing it
		AttachObject(ActiveGun, ActiveGun.AttachTag, -1, 0);
		PlayDoorAnim('BashBegin', 0.1, , , true);
	}
	else
		PlayDoorAnim('BashBegin', 0.1);
	ePawn.SetPhysics(PHYS_RootMotion);
	if (JumpLabel == 'BackToFirstPerson')
	{
		//noise motion is there to untwist the spine since the firstperson anim turns it left
		if (ePawn.bLeftSideDoor)
		{
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_OPENDOORMIRROR, epawn.BITOP_OREQUAL);
			epawn.m_MirrorNoiseTarget = 1.0f;
		}
		ePawn.BlendAnimOverCurrent(epawn.AWait/*gun animation*/, 1, ePawn.UpperBodyBoneName, /*rate*/, /*tween*/, epawn.REFPOSECHANNEL/*channel*/, /*backward*/, /*blendtime*/, true/*loop*/);
	}
	FinishAnim();
	epawn.m_MirrorNoiseTarget = 0.0f;
	ePawn.ForceWaitingPose(PHYS_Walking, false, -1, 0.2f);
	Goto('GetOut');

Interrupted:

	if (ePawn.IsMirrorAnim())
		ePawn.MirrorAnim(false);
	ePawn.ForceWaitingPose(PHYS_Walking, false, -1, 0.2f);
	Goto('GetOutNoAnim');

GetOutNoAnim:
	bInTransition = false;
	// Check if coming from first person
	if (JumpLabel == 'BackToFirstPerson')
	{
		JumpLabel = '';
		//if we bashed a door we already are in first person anim
		if (JumpLabelPrivate == 'JmpBashLocked' || JumpLabelPrivate == 'JmpBashUnLocked')
		{
			bInTransition = true;
			ePawn.AnimBlendToAlpha(EPawn.REFPOSECHANNEL, 0, 0.2);
			JumpLabelPrivate = '';
			GotoState('s_FirstPersonTargeting', 'FromBash');
		}
		else
		{
			JumpLabelPrivate = '';
			GotoState('s_FirstPersonTargeting');
		}
	}
	else
	{
		JumpLabelPrivate = '';
		GotoState('s_PlayerWalking');
	}
	Stop;

EndStateRootmotion:
	ePawn.SetPhysics(PHYS_RootMotion);
EndState:
	FinishAnim();
	ePawn.SetPhysics(PHYS_Walking);

GetOut:
	bInTransition = false;
	// Check if coming from first person
	if (JumpLabel == 'BackToFirstPerson')
	{
		JumpLabel = '';
		//if we bashed a door we already are in first person anim
		if (JumpLabelPrivate == 'JmpBashLocked' || JumpLabelPrivate == 'JmpBashUnLocked')
		{
			bInTransition = true;
			ePawn.AnimBlendToAlpha(EPawn.REFPOSECHANNEL, 0, 0.2);
			JumpLabelPrivate = '';
			GotoState('s_FirstPersonTargeting', 'FromBash');
		}
		else
		{
			JumpLabelPrivate = '';
			GotoState('s_FirstPersonTargeting');
		}
	}
	else
	{
		JumpLabelPrivate = '';
		if (ePawn.IsMirrorAnim())
		{
			ePawn.MirrorAnim(false);
			ePawn.ForceWaitingPose(PHYS_Walking, true, -1);
		}
		else
			ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
		GotoState('s_PlayerWalking');
	}
}

// ----------------------------------------------------------------------
// state s_OpenDoorStealth
// ----------------------------------------------------------------------
event bool FinishDoorOpening(INT o)
{
	return false;
}

state s_OpenDoorStealth extends s_OpenDoor
{
	function BeginState()
	{
		Super.BeginState();
		bInTransition = true;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH_NOARMS, epawn.BITOP_OREQUAL);
	}

	function EndState()
	{
		m_camera.m_extraOffsetZ = 0;
		Super.EndState();
		JumpLabel = '';
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH_NOARMS, epawn.BITOP_CLEAR);
	}
	function PlayerMove(float DeltaSeconds)
	{
		Super.PlayerMove(DeltaSeconds);
		if (!bInTransition)
			ComputeDoorAnim(DeltaSeconds);
	}
	function ProcessScope()
	{
		if (!bInTransition)
			OnGroundScope();
	}
	function HandleUp()
	{
		Interaction.KeyEvent("STEALTHRelease", IST_Press, 1);
	}
	function bool FinishDoorOpening(int o)
	{
		// Make sure to set bInTransition here.
		// We don't want the ComputerDoorAnim to mess with it.
		bInTransition = true;
		if (o == 0)
		{
			Interaction.KeyEvent("STEALTHClose", IST_Press, 1);
			GotoState(, 'Close');
		}
		else
		{
			Interaction.KeyEvent("STEALTHOpen", IST_Press, 1);
			GotoState(, 'Open');
		}
		return true;
	}

	function bool NotifyBump(Actor Other, optional int Pill)
	{
		if (Other.bIsPawn)
			EndEvent();

		return false;
	}

BeginStealth:
	if (AnimatedGun != None)
		FinishAnim(epawn.ACTIONCHANNEL); //Sam is sheathing his gun, let him finish first
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
	{
		m_camera.m_extraOffsetZ = 35.0;
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	}
	else
		MoveToDestination(300.0, true, ePawn.AWalk);

	PlayDoorAnim('PeekBegin', 0.1);
	FinishAnim();
	NotifyAction();
	PlayDoorAnim('PeekFreeze');
	ePawn.SetPhysics(PHYS_RootMotion);

	if (ePawn.bLeftSideDoor)
		m_camera.SetMode(ECM_DoorPeekLeft);
	else
		m_camera.SetMode(ECM_DoorPeekRight);

	bInTransition = false;
	if (JumpLabel == 'QuickOpen')
		Goto('Open');
	else
		Stop;

BashStealth:
	bInTransition = true;
	m_camera.SetMode(ECM_Walking);
	PlayDoorAnim('PeekEnd', 0.1, true, true);
	FinishAnim();
	PlayDoorAnim('QuickBash', 0.3);
	FinishAnim();
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, 0.1, -1);
	epawn.ResetHumanIKVars(1);
	Goto('End');

Open:
	bInTransition = true;
	PlayDoorAnim('PeekEnd', 0.1, , true);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();

	// Prevent root motion pop
	ePawn.PlayWait(0, 0.2);
	ePawn.SetPhysics(PHYS_Walking);
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);

	// Make door go to OpenedRotation
	Goto('End');

Close:
	bInTransition = true;
	PlayDoorAnim('PeekBegin', 0.1, true);
	// call post interact prematurely
	Interaction.PostInteract(self);
	m_camera.SetMode(ECM_Walking);
	FinishAnim();
	// make sure no interaction when EndState is called to prevent doing it twice
	Interaction = None;
	Goto('End');

End:
	bInTransition = false;
	// Check if coming from first person
	if (JumpLabel == 'BackToFirstPerson')
	{
		GotoState('s_FirstPersonTargeting');
	}
	else
		GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_OpenWindow
// ----------------------------------------------------------------------
state s_OpenWindow extends s_InteractWithObject
{
	function BeginState()
	{
		Level.AddTotals(GST_numOpenWindow, 1);
		Super.BeginState();

		DiscardPickup();
		Interaction.SetInteractLocation(ePawn);
		ePawn.SetPhysics(PHYS_Linear);
		ePawn.PlayMoveTo(Rotation);
	}

High:
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);
	ePawn.bWantsToCrouch = false; // will not be crouched after animation
	ePawn.UnCrouch(false); // will not be crouched after animation
	ePawn.PlayAnimOnly('windstalup0', , 0.2);
	Goto('EndState');

Low:
	ePawn.bWantsToCrouch = true; // will be crouched after animation
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);
	ePawn.PlayAnimOnly('windcralup0', , 0.2);
	Goto('EndState');

OpenTrap:
	if (ePawn.bIsCrouched)
		MoveToDestination(200.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(200.0, true, ePawn.AWalk);

	// force crouch
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;

	ePawn.PlayAnimOnly('trapcralup0', , 0.4);
	Goto('EndState');

OpenTrapAsWindow:
	if (ePawn.bIsCrouched)
		MoveToDestination(200.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(200.0, true, ePawn.AWalk);

	// force crouch
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;

	ePawn.PlayAnimOnly('windcralup0', 0.5, 0.4);
	Goto('EndState');

EndState:
	FinishAnim();
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_Valve
// ----------------------------------------------------------------------
state s_Valve extends s_InteractWithObject
{
	function PlayValve()
	{
		local float fTween;
		if (!ePawn.bIsCrouched)
			fTween = 0.3;
		else
			fTween = 0.6;

		// force uncrouch after pickup body from attack
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;

		ePawn.PlayAnimOnly('ValvStNmFd0', , fTween);
	}

Begin:
	bIntransition = true;
	DiscardPickup();
	Interaction.SetInteractLocation(EPawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);

	PlayValve();
	FinishAnim();

	bInTransition = false;
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_OpenWindow
// ----------------------------------------------------------------------
state s_BlowCandle extends s_InteractWithObject
{
Begin:
	bInTransition = true;
	//always do this crouched
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;

	Interaction.SetInteractLocation(EPawn);
	ePawn.ForceWaitingPose(PHYS_Linear, true, -1, , 0.2); //force Sam down
	epawn.ResetRelax();
	ePawn.PlayMoveTo(Rotation);

	MoveToDestination(100.0, true, ePawn.AWalkCrouch);

	ePawn.PlayAnimOnly('CndlCrNm0', , 0.2);
	FinishAnim();

	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	bInTransition = false;
	GotoState('s_PlayerWalking');
}

state s_MedKit extends s_InteractWithObject
{
	Ignores NotifyAction;

	function NotifyOpen()
	{
		Interaction.KeyEvent("Open", IST_Press, 1);
	}
	function NotifyClose()
	{
		Interaction.KeyEvent("Close", IST_Press, 1);
	}
	function NotifyPickup()
	{
		Interaction.KeyEvent("GrabMedic", IST_Press, 1);
	}
	function NotifyReplace()
	{
		Interaction.KeyEvent("ReplaceMedic", IST_Press, 1);
	}
	function NotifyHeal()
	{
		Interaction.KeyEvent("Heal", IST_Press, 1);
		if (!Level.bMultiplayerMap)
			ePawn.AddSoundRequest(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Medikit', SLOT_Barks, 0.5f);
		else
			ePawn.AddSoundRequest(Sound'SCX_Barks_SamOrganic.Play_CO_Org_Hlt_1', SLOT_Barks, 0.5f);
	}

Begin:

	bInTransition = true;
	DiscardPickup();
	epawn.BreathReset();	//clears the breathing to avoid the maingun pass through Sam's back
	Interaction.SetInteractLocation(EPawn);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayMoveTo(Rotation);
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);
	if (epawn.bIsCrouched)
	{
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
	}
	Interaction.KeyEvent("CheckDoor", IST_Press, 0, 0);
	Stop;

OpenDoor:
	ePawn.PlayAnimOnly('MedKStAlBg0', , 0.5);
	// Set tween to really low when coming from bg anim
	m_Elongation = 0.1;
	FinishAnim();
	Interaction.KeyEvent("ChooseAnimation", IST_Press, 0, 0);
	Stop;

PickMed:
	ePawn.PlayAnimOnly('MedKStAlNt0', , m_Elongation);
	Goto('CompleteAnim');
PickSyr:
	ePawn.PlayAnimOnly('MedKStAlNs0', , m_Elongation);
	Goto('CompleteAnim');
CompleteAnim:
	// Reset to longer tween when looping anims
	m_Elongation = 0.3;
	FinishAnim();
	Interaction.Interact(self);
	Stop;
CloseDoor:
	Level.AddTotals(GST_numMedKit, 1);
	ePawn.PlayAnimOnly('MedKStAlEd0', , 0.1);
	FinishAnim();
	bIntransition = false;
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_BreakObject
// ----------------------------------------------------------------------
state s_BreakObject
{
	Ignores Fire, ProcessSwitchCam;

	function BeginState()
	{
		bGenericAttack = false;
		m_SMInTrans = false;
		if (m_targetObject == None)
			GotoState('s_PlayerWalking');
		KillPawnSpeed();
		DiscardPickup();
		JumpLabel = 'AtakMdBrXX0';
	}

	function EndState()
	{
		m_SMInTrans = false;
		m_targetObject = None;
		JumpLabelPrivate = '';
	}

	function PlayerMove(float DeltaTime)
	{
		CheckForLookAtInterest();
		PawnLookAt();
	}

	event NotifyAction()
	{
		local vector HitNormal;
		HitNormal = Vector(ePawn.Rotation);
		m_targetObject.TakeDamage(5, ePawn, m_targetObject.Location, HitNormal, HitNormal * 500, DM_Crush, 69);
	}

Begin:
	ePawn.PlayAnimOnly(JumpLabel, , 0.1);
	FinishAnim();
	GotoState('s_PlayerWalking');
}

state s_ShortRangeAttack extends s_BreakObject
{
	function TestAttackCollision(float ZOffset, vector testOffset)
	{
		local vector testPos, testExtent;

		testExtent = ePawn.GetFullExtent();
		testExtent.Z -= ZOffset;
		testPos = m_AttackTarget.Location + (testOffset >> ePawn.m_orientationEnd);
		if (m_AttackTarget.bIsCrouched)
			testPos.Z += m_AttackTarget.StandHeight - m_AttackTarget.CrouchHeight;
		testPos.Z += ZOffset;
		if (m_AttackTarget.FastPointCheck(testPos, testExtent, ETT_AsPlayer, true) &&
			m_AttackTarget.FastPointCheck(testPos, testExtent, ETT_AsNPC, true))
			m_AttackTarget.InertSleep = 0.0; // no collision so dont stop death anim before end
	}

	function EndState()
	{
		bFlipKnife = false;
	}

	function BeginState()
	{
		local bool canTargetPlayAnim;
		local float angleDot, impulseSide;
		local EDamageType dmt;
		local vector dir1, dir2, perpDir;
		local bool isKilling;
		local float r;

		bFlipKnife = false;


		m_AttackTarget.DropDummyAttachItems(); //has been moved in the begin:
		m_targetObject = m_AttackTarget;
		Super.BeginState();

		canTargetPlayAnim = m_AttackTarget.Controller.ShouldChooseDeathAnim();

		// find anim based on attacking angle
		dir1 = Normal(m_AttackTarget.Location - ePawn.Location);
		dir2 = Vector(m_AttackTarget.Rotation);
		angleDot = (dir1 dot dir2);

		isKilling = (bFire != 0);

		if (EchelonLevelInfo(Level).SamsAttacksNeverKill) // special global falgs that prevents killing NPCs
			isKilling = false;

		if (m_AttackTarget.bKnockKills) // always kill NPCs flaged bKnockKills=True
			isKilling = true;

		if (bStripped)	// for Sam naked
			isKilling = false;

		if (isKilling)
		{
			bDrawKnife = true;
			dmt = DM_Knife;
		}
		else
		{
			bDrawKnife = false;
			dmt = DM_Knock;
		}

		m_AttackTarget.InertSleep = 0.0;
		bGenericAttack = false;

		// too much height difference so play simple anim
//		log("diff=" $ Abs((ePawn.Location.Z - ePawn.CollisionHeight) - (m_AttackTarget.Location.Z - m_AttackTarget.CollisionHeight)));
		if (!canTargetPlayAnim || (Abs((ePawn.Location.Z - ePawn.CollisionHeight) - (m_AttackTarget.Location.Z - m_AttackTarget.CollisionHeight)) > 17.0))
		{
			bGenericAttack = true;
			m_AttackTarget.InertSleep = 0.4;
			if (isKilling)
			{
				JumpLabel = 'AtakMdKnSd0';
				m_GenericFrame = 0.25;
			}
			else
			{
				if (m_AttackTarget.bIsNPCPawn && (EAIController(m_AttackTarget.Controller).bSleeping))
					JumpLabel = 'AtakCrKoFt0';
				else
					JumpLabel = 'AtakMdKoBk0';
				m_GenericFrame = 0.25;
			}
			ePawn.m_orientationEnd = Rotator(m_AttackTarget.Location - ePawn.Location);
			ePawn.m_orientationEnd.Pitch = 0;
			ePawn.m_orientationEnd.Roll = 0;
			m_AttackTarget.m_orientationEnd = m_AttackTarget.Rotation;
			m_AttackTarget.BodyFallType = BF_Medium;
			impulseSide = 0.0;
		}
		else if (angleDot > 0.7) // from back small cone
		{
			if (isKilling)
			{
				JumpLabel = 'AtakMdKnBk4';
				m_AttackTarget.AInertTrans = 'AtakStKnBk0';
				m_SMInTrans = true; // can go directly to carry
				bFlipKnife = true;
			}
			else
			{
				JumpLabel = 'AtakMdKoBk0';
				m_AttackTarget.AInertTrans = 'AtakStKoBk0';
				m_SMInTrans = true; // can go directly to carry
			}
			ePawn.m_orientationEnd = Rotator(m_AttackTarget.Location - ePawn.Location);
			m_AttackTarget.m_orientationEnd = ePawn.m_orientationEnd;
			m_AttackTarget.BodyFallType = BF_Medium;
			impulseSide = RandRange(1000.0, 2000.0);
		}
		else if (angleDot < -0.5) // from front large cone
		{
			if (isKilling)
			{
				if (ePawn.bIsCrouched)
				{
					JumpLabel = 'AtakCrKnFt4';
					m_AttackTarget.AInertTrans = 'AtakCrKnFt0';
					m_AttackTarget.InertSleep = 0.65;
					bFlipKnife = true;
				}
				else
				{
					r = Frand();
					if (r < 0.5)
						JumpLabel = 'AtakStKnFt4';
					else
						JumpLabel = 'AtakStKnStab4';
					m_AttackTarget.AInertTrans = 'AtakStKnFt0';
					m_AttackTarget.InertSleep = 0.9;
				}
			}
			else
			{
				if (ePawn.bIsCrouched)
				{
					JumpLabel = 'AtakCrKoFt0';
					m_AttackTarget.AInertTrans = 'AtakCrKoFt0';
					m_AttackTarget.InertSleep = 0.62;
				}
				else
				{
					JumpLabel = 'AtakStKoFt0';
					m_AttackTarget.AInertTrans = 'AtakStKoFt0';
					m_AttackTarget.InertSleep = 0.70;
				}
			}
			ePawn.m_orientationEnd = Rotator(m_AttackTarget.Location - ePawn.Location);
			m_AttackTarget.m_orientationEnd = ePawn.m_orientationEnd + rot(0, 32768, 0);
			m_AttackTarget.BodyFallType = BF_Loud;
			impulseSide = RandRange(-1000.0, 1000.0);

			// test collision
			TestAttackCollision(20.0, vect(70, 0, 0));
		}
		else // from side
		{
			perpDir = dir1 cross dir2;
			ePawn.m_orientationEnd = Rotator(m_AttackTarget.Location - ePawn.Location);
			m_AttackTarget.InertSleep = 0.8;

			if (perpDir.Z < 0) // from left
			{
				if (isKilling)
				{
					JumpLabel = 'AtakMdKnSd0';
					m_AttackTarget.AInertTrans = 'AtakStKnSd0';
					m_AttackTarget.BodyFallType = BF_Medium;
				}
				else
				{
					JumpLabel = 'AtakStKoFt0';
					m_AttackTarget.AInertTrans = 'AtakStKoLt0';
					m_AttackTarget.BodyFallType = BF_Loud;
				}
				m_AttackTarget.m_orientationEnd = ePawn.m_orientationEnd - rot(0, 16384, 0);
				impulseSide = 1000.0;
			}
			else // from right
			{
				if (isKilling)
				{
					JumpLabel = 'AtakMdKnSd0';
					m_AttackTarget.AInertTrans = 'AtakStKnSd0';
					m_AttackTarget.BodyFallType = BF_Medium;
				}
				else
				{
					JumpLabel = 'AtakStKoFt0';
					m_AttackTarget.AInertTrans = 'AtakStKoRt0';
					m_AttackTarget.BodyFallType = BF_Loud;
				}
				m_AttackTarget.m_orientationEnd = ePawn.m_orientationEnd + rot(0, 16384, 0);
				impulseSide = -1000.0;
			}
			// test collision
			TestAttackCollision(35.0, vect(35, 0, 0));
		}
		if (isKilling)
			DiscardPickup();

		if (bGenericAttack)
			impulseSide = impulseSide * 0.1;
		m_AttackTarget.ApplyDamageImpulse(DM_None, ePawn.P_LBody, m_AttackTarget.ToWorldDir(tmpVect(0, impulseSide, 0)), vect(0, 0, 0));
		if (dmt == DM_Knock)
			m_AttackTarget.TakeDamage(m_AttackTarget.Health / 2, ePawn, m_AttackTarget.Location, -Vector(ePawn.Rotation), Vector(ePawn.Rotation), dmt, ePawn.P_Head);
		else
			m_AttackTarget.TakeDamage(20000, ePawn, m_AttackTarget.Location, -Vector(ePawn.Rotation), Vector(ePawn.Rotation), dmt);
		m_AttackTarget.Velocity = vect(0, 0, 0);
		m_AttackTarget.Acceleration = vect(0, 0, 0);
	}

	function NotifyKnife()
	{
		local bool wasDraw;
		wasDraw = bDrawKnife;
		Global.NotifyKnife();

		if (wasDraw && bFlipKnife && Knife != None)
		{
			// flip knife and change position because knife not exported with pivot in center of handle :o(
			Knife.SetRelativeRotation(rot(32768, 0, 0));
			Knife.SetRelativeLocation(vect(6, 0, 0));
		}

		bDrawKnife = false;
	}

	function PlayerMove(float DeltaTime)
	{
		local vector offset, punchDir;
		local vector SamChest, NPCChest;
		local float targetDist;

		if (m_AttackTarget == None)
			return;

		if (bGenericAttack)
		{
			SamChest = ePawn.GetBoneLocation('B Neck');
			NPCChest = m_AttackTarget.GetBoneLocation('B Neck');
			punchDir = Normal(NPCChest - SamChest);
			punchDir.Z = FClamp(punchDir.Z, -0.5, 0.5);
			punchDir = Normal(punchDir);
			if (VSize(punchDir) > 0.0)
				ePawn.AimAt(AAVERT, punchDir, Vector(ePawn.Rotation), 0, 0, -90, 90);
		}

		if (m_AttackTarget.IsAnimating(0)) // only if NPC is still playing anim
		{
			ePawn.RotateTowardsRotator(ePawn.m_orientationEnd);
			if (!bGenericAttack)
				m_AttackTarget.RotateTowardsRotator(m_AttackTarget.m_orientationEnd);
			m_AttackTarget.Velocity = vect(0, 0, 0);
			ePawn.Velocity = vect(0, 0, 0);

			// move Sam closer to NPC

			targetDist = (m_AttackTarget.CollisionRadius + ePawn.CollisionRadius + 1.0);
			offset = m_AttackTarget.Location - ePawn.Location;
			offset.Z = 0;
			if (VSize(offset) > (targetDist + 1.0))
			{
				// what about slopes? lets just pretend they dont exist for now...
				ePawn.Move(Normal(offset) * 20 * DeltaTime);
				if (!bGenericAttack)
					m_AttackTarget.Move(Normal(offset) * -20 * DeltaTime);
			}
		}
	}

Begin:
	ePawn.AnimBlendParams(ePawn.EXTRABASEMOVEMENTCHANNEL); // force to 0
	epawn.ForceBackward(0, false);
	ePawn.ForceFrame(0, 0.0);
	ePawn.PlayAnimOnly(JumpLabel, , ePawn.INERTTWEEN, , true); // dont change this tween value, it is linked to the NPC's value

	m_AttackTarget.ResetAllAnimChannels();
	if (bGenericAttack)
	{
		ePawn.SetTweenTarget(0, m_GenericFrame);
		Sleep(0.5);
		if (m_AttackTarget != None && m_AttackTarget.Health <= 0) // dont finish if dead
			FinishAnim();
		bGenericAttack = false;
		m_GenericFrame = 0.0;
		GotoState('s_PlayerWalking');
	}

	Sleep(ePawn.GetAnimTime(JumpLabel) * 0.9); // dont let NPC anim play all the way so that he his not in ragdoll yet

	if (m_SMInTrans && (bFire != 0 || bAltFire != 0))
	{
		m_AttackTarget.DropAllItems();
		GoToState('s_Carry', 'FromAttack');
	}
	else
	{
		m_AttackTarget = None;
		FinishAnim();
		//m_AttackTarget.DropDummyAttachItems();
		GotoState('s_PlayerWalking');
	}
	Stop;
}

state s_CutSB
{
	Ignores Fire, ProcessSwitchCam;

	function BeginState()
	{
		DiscardPickup();
		Level.AddTotals(GST_numCutSB, 1);
		KillPawnSpeed();
		bDrawKnife = true;
	}

	function EndState()
	{
		if (Interaction != None)
			Interaction.PostInteract(self);
		Interaction = None;
		bDrawKnife = false;
		ForceGunAway(true);
	}

	event NotifyAction()
	{
		RumbleVibrate(1.0, 0.3, -0.5);
		if (Interaction != None)
			Interaction.Interact(self);
	}

	function NotifyKnife()
	{
		Global.NotifyKnife();
		bDrawKnife = false;
	}

	function NotifyWeapon1()
	{
		RumbleVibrate(1.0, 0.3, -0.5);
	}

Begin:
	if (Interaction == None)
		GotoState('s_PlayerWalking');

	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Linear);
	Interaction.SetInteractLocation(ePawn);
	ePawn.PlayAnimOnly('cutkStSkFd0', , 0.3);
	if (ePawn.bIsCrouched)
		MoveToDestination(100.0, true);
	else
		MoveToDestination(100.0, true);
	FinishAnim();
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;
	ePawn.ForceWaitingPose(PHYS_Walking, true);
	GotoState('s_PlayerWalking');
}

function bool HasRapelFloor()
{
	return !ePawn.FastPointCheck(ePawn.ToWorld(vect(0.0, 0.0, -15.0)), ePawn.GetExtent(), ETT_AsPlayer);
}
// ----------------------------------------------------------------------
// state s_Rappelling
// ----------------------------------------------------------------------
state s_Rappelling
{
	Ignores Fire, ProcessSwitchCam;

	function BeginState()
	{
		m_SMTemp = 0.0;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
		DiscardPickup();
		bInTransition = true;
		ePawn.bWantsToCrouch = false;
		m_camera.SetMode(ECM_Rapel);
	}

	function EndState()
	{
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		RapelRopeType = 0;
		if (m_camera.m_fixedTarget)
			m_camera.StopFixeTarget();
		m_LookatDesiredState = ELOOK_Normal;
	}

	function ReduceCameraSpeed(out float turnMul)
	{
		turnMul = m_turnMul;
	}

	function PlayerMove(float DeltaTime)
	{
		local vector localSpeed;
		local float targetSpeed, tweenTime;
		local bool playDown;

		CheckForLookAtInterest();
		PawnLookAt();

		if (bIntransition || bInGunTransition)
			return;

		ePawn.SetPhysics(PHYS_Linear);

		// Do pulsed jump
		if (bPressedJump && !HasRapelFloor())
		{
			GotoState('s_RappellingFall');
			return;
		}

		targetSpeed = 50.0;

		if (aForward > eGame.m_forwardGentle)
		{
			// Check to see if under ledge
			if (!IsUnderLedge())
			{
				// Play OverTheEdge anim
				ePawn.Acceleration = Vect(0, 0, 0);
				GotoState(, 'OverEdge');
				return;
			}
			ePawn.Acceleration.Z = DampFloat(ePawn.Acceleration.Z, targetSpeed, (STWDAMPING * targetSpeed), Level.m_dT);
		}
		else if (aForward < eGame.m_backwardGentle)
			ePawn.Acceleration.Z = DampFloat(ePawn.Acceleration.Z, -targetSpeed, (STWDAMPING * targetSpeed), Level.m_dT);
		else
			ePawn.Acceleration = vect(0, 0, 0);

		localSpeed = ePawn.ToLocalDir(ePawn.Velocity);

		if (Abs(localSpeed.Z) > 0.1 && (Abs(aForward) > eGame.m_forwardGentle))
			m_SMTemp = DampFloat(m_SMTemp, 1.0, STWDAMPING * 2.0, Level.m_dT);
		else
			m_SMTemp = DampFloat(m_SMTemp, 0.0, STWDAMPING * 2.0, Level.m_dT);

		if (m_SMTemp == 0.0)
			ePawn.PauseAnim(0, true);
		else
			ePawn.PauseAnim(0, false);

		playDown = !ePawn.IsAnimBackward();

		if (ePawn.GetAnimName() != 'raplstaldn0')
			tweenTime = 0.1;

		if ((localSpeed.Z < -0.01) && !playDown)
			ePawn.LoopAnimOnly('raplstaldn0', , tweenTime, false, tweenTime == 0.0);
		else if ((localSpeed.Z > -0.01) && playDown)
			ePawn.LoopAnimOnly('raplstaldn0', , tweenTime, true, tweenTime == 0.0);

		if (ePawn.Acceleration.Z < 0.0f)
		{
			m_LookatDesiredState = ELOOK_LookDir;
			m_LookAtSubState = LOOKAT_LookDown;
		}
		else if (ePawn.Acceleration.Z > 0.0f)
		{
			m_LookatDesiredState = ELOOK_LookDir;
			m_LookAtSubState = LOOKAT_LookUp;
		}
		else
			m_LookatDesiredState = ELOOK_Normal;


		ePawn.SetAnimRate(0, m_SMTemp);
	}

	function bool IsUnderLedge()
	{
		local vector CylinderHighPoint;
		CylinderHighPoint = ePawn.ToWorld(ePawn.CollisionHeight * Vect(0, 0, 1));
		return CylinderHighPoint.z < m_RapelEdgeZ;
	}

	function bool CanAccessQuick()
	{
		return !bInTransition && !bInGunTransition;
	}

	event NotifyAction()
	{
		if (Interaction != None)
			Interaction.Interact(self);
		if (bInGunTransition)
			RapelRopeType = 1;
	}

	function ProcessScope()
	{
		if (ePawn.HandItem != None || bInTransition || bInGunTransition || ActiveGun == None)
			return;
		bInGunTransition = true;
		GotoState('s_RappellingTargeting');
	}

	event bool NotifyLanded(vector HitNormal, actor Wall)
	{
		// We cannot reach destination without collision... give up
		GoToState(, 'OutBottom');
		return true;
	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		// We cannot reach destination without collision... give up
		GoToState('s_PlayerWalking');
		return true;
	}

	function UsePalm(bool bUse)
	{
		if (bUse)
		{
			bInTransition = true;
			// Begin gogle notification to change mode
			Goggle.SwitchMode(, eForce_In);
			// set animation
			ePawn.AnimBlendParams(EPawn.ACTIONCHANNEL, 1, , , ePawn.UpperBodyBoneName);
			ePawn.LoopAnim('palmstalnt0', , 0.8, EPawn.ACTIONCHANNEL);
		}
		else
		{
			Goggle.SynchGoggleStatus();
			ePawn.AnimBlendToAlpha(EPawn.ACTIONCHANNEL, 0, 0.2);
			bInTransition = false;
		}
	}

FromTop:
	bInTransition = true;

	// Move pawn in good spot to play anim
	ePawn.SetPhysics(PHYS_Linear);
	Interaction.SetInteractLocation(ePawn);
	ePawn.PlayMoveTo(Rotation);
	MoveToDestination(ArrivalSpeedApprox(1.0), true);
	bWalkingBehaviour = false;

	ePawn.m_locationEnd = ePawn.ToWorld(Vect(-72.0, 0.0, -176.0));
	m_camera.SetFixeTarget(ePawn.m_locationEnd, VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime('raplstalbg0'));

	ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelInstall', SLOT_SFX, 0.25f, 40.0f, false);
	ePawn.MakeNoise(200.0f, AI_HEAR_QUIET_FOOTSTEP, ePawn.Location, ePawn);
	ePawn.PlayAnimOnly('raplstalbg0', , 0.1);
	Sleep(0.5);
	RapelRopeType = 1;
	FinishAnim();

	ePawn.SetLocation(ePawn.m_locationEnd);
	m_camera.StopFixeTarget();
	ePawn.ResetRootBone();

	// Notify interaction and make object collideable again
	Interaction.PostInteract(self);

	ePawn.LoopAnimOnly(ePawn.ARappelWait);
	Level.AddTotals(GST_numRappel, 1);
	Goto('Begin');

OverEdge:
	bInTransition = true;

	ePawn.m_locationEnd = ePawn.ToWorld(Vect(72.0, 0.0, 176.0));
	m_camera.SetFixeTarget(ePawn.m_locationEnd, VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime('raplstalbg0'));
	ePawn.SetLocation(ePawn.m_locationEnd);
	ePawn.ResetRootBone();

	ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelInstall', SLOT_SFX, 2.5f, 40.0f, false);
	ePawn.MakeNoise(200.0f, AI_HEAR_QUIET_FOOTSTEP, ePawn.Location, ePawn);
	ePawn.PlayAnimOnly('raplstalbg0', , 0.1, true);
	FinishAnim();

	m_camera.StopFixeTarget();

	bInTransition = false;
	RapelRopeType = 0;
	RapelRewindUp = true;
	GotoState('s_PlayerWalking');

Begin:
	// will not happen from Sniper mode
	if (!bInTransition)
	{
		ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelSecure', SLOT_SFX, 0.25f);
		FinishAnim(EPawn.ACTIONCHANNEL);
	}

	//SwitchCameraMode();
	bIntransition = false;

	RapelRopeType = 1;
	bInTransition = false;
	Stop;

FromBottom:
	bIntransition = true;
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(100.0, true);
	KillPawnSpeed();
	ePawn.PlayAnimOnly('raplstbtbg0', , 0.1);
	Sleep(ePawn.GetAnimTime('raplstbtbg0') * 0.3);
	RapelRopeType = 1;
	FinishAnim();
	if (Interaction != None)
	{
		Interaction.Interact(self);
		Interaction.PostInteract(self);
	}

	bInTransition = false;
	Stop;

FromTargeting:
	RapelRopeType = 2;
	bInTransition = false;
	Stop;

OutBottom:
	RapelRewindUp = false;
	bIntransition = true;
	KillPawnSpeed();
	ePawn.PlayAnimOnly('raplstbtbg0', , 0.1, true);
	Sleep(ePawn.GetAnimTime('raplstbtbg0') * 0.8);
	RapelRopeType = 0;
	FinishAnim();
	bInTransition = false;
	GotoState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_RappellingTargeting
// ----------------------------------------------------------------------
state s_RappellingTargeting
{
	function BeginState()
	{
		m_useTarget = true;
		ePawn.MovementRatio = 0;
		ePawn.SoundWalkingRatio = 0;
		ePawn.Acceleration = Vect(0, 0, 0);

		if (!bInTransition)
			DrawWeapon();
	}

	function EndState()
	{
		RapelRopeType = 0;
		m_useTarget = false;

		RestoreView(ePlayerView_Targeting);

		if (!bInTransition)
			SheathWeapon();
		bInTransition = false;  //could happen when selecting a grenade in quick inventory while having the maingun in hand (or handgun)
	}

	function NotifySwitchItem(EInventoryItem newItem)
	{
		if (!newItem.IsA('EWeapon'))
			ProcessScope();
		else
		{
			if (bLeftHandness)
				ProcessSwitchHandness();
			bIgnoreSwitchAnims = true;
			m_useTarget	= false;
			bInTransition = true;
			SheathWeapon();
			GotoState(, 'SwitchWeapon');
		}
	}

	function CheckRepeatFire(float fDeltaSeconds)
	{
		MainGun.eROFMode = ROF_Auto;
		MainGun.PlayEmptySound = false;

		if (fRepeatFireTick >= 0.25)
			ProcessFire();
		else
			fRepeatFireTick += fDeltaSeconds;
	}

	function ProcessScope()
	{
		if (!bInTransition && !bInGunTransition && !ePawn.PressingFire())
			GoToState(, 'PutGunBack');
	}

	function ProcessHeadSet(float i)
	{
		if (bInTransition)
			return;
		Global.ProcessHeadSet(i);
	}

	function ProcessZoomToggle()
	{
		// Prevent going in sniping when in sticky camera view.
		if (bInTransition)
			return;
		if (ActiveGun == MainGun && !bInGunTransition)
		{
			bInTransition = true;
			mouseWheelFactorModifiable = false;
			GotoState(, 'BeginSniping');
		}
	}

	function NotifyReloading()
	{
		bInGunTransition = true;
		eTransition = PAWNTRANS_Reloading;

		if (ActiveGun == MainGun)
			ePawn.PlayReload(true, , 'RaplStSpFd2');
		else
			ePawn.PlayReload(true, , 'RaplStSpFd1');
	}

	function UsePalm(bool bUse)
	{
		if (bUse)
		{
			// TODO: Make sure NotifyAltFiring bInGunTransition sets back bInGunTransition to false
			if (!bInTransition /*&& !bInGunTransition*/)
				GotoState(, 'BeginUsingPalm');
		}
		else
		{
			Goggle.SynchGoggleStatus();
			bInTransition = false;
			DrawWeapon();
			GotoState(, 'Begin');
		}
	}

	event NotifyAction()
	{
//		log("notify action, RapelRopeType = 2");
		RapelRopeType = 2;
	}

	function SwitchCameraMode()
	{
		m_camera.SetMode(ECM_RapelFP);
	}

	function PlayerMove(float DeltaTime)
	{
		if (bIntransition)
			return;

		ePawn.LoopAnimOnly(StateWaitLoopingAnim(), , 0.2);

		// Make body follow targeting angle
		ePawn.AimAt(AAFULL, Vector(Rotation), Vector(ePawn.Rotation), -90, 90, -90, 90);
	}

	function name GetWeaponAnimation()
	{
		if (ActiveGun.IsA('EOneHandedWeapon'))
			return 'RaplStSpBg1';
		else
			return 'RaplStSpBg2';
	}

	function name StateWaitLoopingAnim()
	{
		return ePawn.ARappelWait;
	}

	function bool CanSwitchGoggleManually()
	{
		return true;
	}

	function bool CanSwitchToHandItem(EInventoryItem Item)
	{
		return Item.IsA('ESecondaryAmmo');
	}

	function bool CanAccessQuick()
	{
		return (ePawn.FullInventory.GetSelectedItem() == MainGun || ePawn.FullInventory.GetSelectedItem() == HandGun) && !bInTransition && !bInGunTransition;
	}

	function NotifyAltFiring()
	{
		if (ActiveGun != None)
		{
			RumbleVibrate(0.07, 0.75, 0.0);
			ePawn.Recoil(vector(Rotation), ActiveGun.RecoilStrength * 3.0, ActiveGun.RecoilAngle * 5.0,
				ActiveGun.RecoilStartAlpha, ActiveGun.RecoilFadeIn, ActiveGun.RecoilFadeOut);
		}
	}

	function NotifyFiring()
	{
		if (ePawn.WeaponStance == 1)
		{
			RumbleVibrate(0.07, 0.75, 0.0);
			ePawn.BlendAnimOverCurrent('raplstspfr1', 1, ePawn.UpperBodyBoneName);
		}
		else
			Global.NotifyFiring();
	}

	function ProcessOpsat()
	{
		if (!Goggle.IsInCamMode())
			Global.ProcessOpsat();
	}


BeginSniping:
	Level.AddTotals(GST_numRappelSniping, 1);
	GotoState('s_RappellingSniping');

PutGunBack:
//	log("PutGunBack, RapelRopeType = 2");
	RapelRopeType = 2;
	ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelSecure', SLOT_SFX, 1.0f);
	ePawn.LoopAnimOnly('raplstalnt0', , 0.2);
	GotoState('s_Rappelling', 'FromTargeting');

BeginUsingPalm:
	bInTransition = true;

	SheathWeapon();
	FinishAnim(EPawn.ACTIONCHANNEL);

	// Begin gogle notification to change mode
	Goggle.SwitchMode(, eForce_In);
	// set animation
	ePawn.AnimBlendParams(EPawn.ACTIONCHANNEL, 1, , , ePawn.UpperBodyBoneName);
	ePawn.LoopAnim('palmstalnt0', , 0.8, EPawn.ACTIONCHANNEL);
	Stop;

SwitchWeapon:
	// dont wait for end so hand dont go back on the rope
	Sleep(ePawn.GetAnimTime(ePawn.GetAnimName(EPawn.ACTIONCHANNEL)) * 0.75);

	// start the draw anim with tween, at 0.5 to prevent having the hands one the rope
	DrawWeapon(, , , 0.2);
	ePawn.AnimBlendParams(EPawn.ACTIONCHANNEL, 1.0);
	ePawn.SetTweenTarget(EPawn.ACTIONCHANNEL, 0.5);
	bIgnoreSwitchAnims = false;
	FinishAnim(EPawn.ACTIONCHANNEL);
	m_useTarget	= true;
	bInTransition = false;
	Stop;

Begin:
	// will not happen from Sniper mode
	if (!bInTransition)
	{
		Level.AddTotals(GST_numRappelTargeting, 1);
		RapelRopeType = 1;
		ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelSecure', SLOT_SFX, 0.25f);
		FinishAnim(EPawn.ACTIONCHANNEL);
	}
	else
	{
//		log("s_RappellingTargeting begin, RapelRopeType = 2");
		RapelRopeType = 2;
	}
	SwitchCameraMode();
	ChangeView(ePlayerView_Targeting);
	bIntransition = false;
}

// ----------------------------------------------------------------------
// state s_RappellingSniping
// ----------------------------------------------------------------------
state s_RappellingSniping extends s_PlayerSniping
{
	Ignores SwitchCameraMode;

	function BeginState()
	{
		Super.BeginState();
		// Overwrites switch to PHYS_Walking
		ePawn.SetPhysics(PHYS_Linear);
		JumpLabelPrivate = '';
		RapelRopeType = 2;
//		log("s_RappellingSniping begin, RapelRopeType = 2");
	}

	function EndState()
	{
		Super.EndState();
		RapelRopeType = 0;
	}

	function float GetSniperPosVar()
	{
		return 0.7;
	}

	function ProcessScope()
	{
		if (bInTransition || bInGunTransition || ePawn.PressingFire())
			return;
		JumpLabelPrivate = 'PutGunBack';
		GotoState(, 'BackToFirstPerson');
	}

	function ReturnFromSniping()
	{
		// Scope wasn't just pushed
		if (JumpLabelPrivate == '')
			GotoState(, 'BackToFirstPerson');
	}

	// Reload in Sniper mode stuff
	function NotifyReloading()
	{
		// call s_PlayerSniping::NotifyReloading()
		Super.NotifyReloading();
		m_camera.SetMode(ECM_RapelFP);
	}

	function NotifyAltFiring()
	{
		if (ActiveGun != None)
		{
			RumbleVibrate(0.07, 0.75, 0.0);
			ePawn.Recoil(vector(Rotation), ActiveGun.RecoilStrength * 3.0, ActiveGun.RecoilAngle * 5.0,
				ActiveGun.RecoilStartAlpha, ActiveGun.RecoilFadeIn, ActiveGun.RecoilFadeOut);
		}
		EMainGun(ActiveGun).SetSniperMode(false);
		bHideSam = false;
		bSniping = false;
		RestoreView(ePlayerView_Sniper);
		SwitchCameraMode();
		GotoState(, 'Sniped');
	}

	function PlayerMove(float DeltaTime)
	{
		// Prevents glitch when coming back in targeting mode
		// Make sure animation plays in case we see Sam
		ePawn.AimAt(AAFULL, Vector(Rotation), Vector(ePawn.Rotation), -90, 90, -90, 90);

		// PB: Move in ProcessPlayerSniping
		/*if (bPressedJump &&			// Go into sniper mode
		!bInGunTransition &&	// No drawing or sheating gun
		JumpLabelPrivate == '' )// Scope wasn't just pushed
		{
		bInTransition = true;
		GotoState(, 'BackToFirstPerson');
		}*/
	}

BackToFirstPerson:
	GotoState('s_RappellingTargeting', JumpLabelPrivate);
}

// ----------------------------------------------------------------------
// state s_RappellingFall
// ----------------------------------------------------------------------
state s_RappellingFall
{
	Ignores MayFall, ProcessSwitchCam;

	function BeginState()
	{
		RumbleVibrate(100.0, 0.1, 0.4); // shake long time
		RapelRopeType = 1;
		m_LPStartTime = -1;
	}

	function EndState()
	{
		RumbleVibrate(10.0, 0.0, -0.5); // fade out shake
		RapelRopeType = 0;
	}

	function PlayerMove(float DeltaTime)
	{
		if (bInTransition)
			return;

		if (m_LPStartTime != -1 && Level.TimeSeconds - m_LPStartTime > 0.2f)
		{
			GotoState(, 'End');
			return;
		}

		// Jump almost horizontal if not holding down
		if (AForward >= 0)
			epawn.velocity.Z = 0;

		// Kill speed while doing the jump cycle
		if ((ePawn.Location.z < m_Elongation) || HasRapelFloor())
			KillPawnSpeed();
	}

	function AnimEnd(int Channel)
	{
		// If the ending anim is the jump air one
		// If not pushing down to do a longer jump
		if (Channel == 0 && !bInTransition)
		{
			// When cycle finishes, abort if height is limited or player not pushing down
			if (AForward >= 0 || (ePawn.Location.z < m_Elongation) || HasRapelFloor())
			{
				GotoState(, 'End');
				return;
			}

			// Begin fall timer
			m_LPStartTime = Level.TimeSeconds;
		}

		Global.AnimEnd(Channel);
	}

begin:
	bInTransition = true;
	ePawn.SetPhysics(PHYS_None);
	ePawn.PlayAnimOnly('raplstaljb0', , 0.2);
	FinishAnim();

	ePawn.PlaySound(Sound'FisherFoley.Play_RappelSlide', SLOT_SFX);

	if (ePawn.Location.z > m_Elongation)
		ePawn.SetPhysics(PHYS_Falling);
	ePawn.PlayAnimOnly('raplstaljc0');
	bInTransition = false;
	Stop;

End:
	bInTransition = true;
	ePawn.SetPhysics(PHYS_None);
	ePawn.PlayAnimOnly('raplstalje0');
	RumbleVibrate(10.0, 0.0, -0.1); // fade out shake
	RumbleShake(10.0, 0.0, -0.1); // fade out shake
	FinishAnim();
	bInTransition = false;
	GotoState('s_Rappelling');
}

function PlaySplit(name largeAnim, name narrowAnim, bool bLoop, optional float tweenTime)
{
	if (bLoop)
		ePawn.LoopAnim(largeAnim, , tweenTime);
	else
		ePawn.PlayAnim(largeAnim, , tweenTime);
	ePawn.SynchAnim(narrowAnim, ePawn.BLENDMOVEMENTCHANNEL, bLoop, tweenTime, m_SplitBlend);
}

function bool GetOutOfSplit()
{
	local vector testExt, moveDir;

	if (bDuckHold > 0 && !bInGunTransition)
	{
		// test for problematic collision above
		testExt.X = ePawn.CollisionRadius;
		testExt.Y = ePawn.CollisionRadius;
		testExt.Z = ePawn.StandHeight;
		if (!ePawn.FastPointCheck(ePawn.Location, testExt, ETT_AsPlayer, true))
		{
			moveDir = vect(0, 0, -1);
			moveDir *= ePawn.CollisionHeight;
			ePawn.Move(moveDir);
		}
		m_camera.SetMode(ECM_Walking);
		GoToState('s_PlayerJumping');
		return true;
	}
	return false;
}

// ----------------------------------------------------------------------
// state s_Split
// ----------------------------------------------------------------------
state s_Split
{
	ignores Fire;

	function BeginState()
	{
		ePawn.bIsStealth = true;
		// Once we came back, remove flag
		if (eEEVFrom != eEEVFrom_None)
		{
			eEEVFrom = eEEVFrom_None;
			return;
		}

		DiscardPickup();
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
		m_didSpecialTrans = false;
		Level.AddTotals(GST_numSplit, 1);
		ElapsedActionTime = 0.0f;
		m_LookatDesiredState = ELOOK_Normal;
	}

	function EndState()
	{
		ePawn.bIsStealth = false;
		// Do nothing if from EEV
		if (eEEVFrom != eEEVFrom_None)
			return;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		if (!m_didSpecialTrans)
		{
			// not going into aiming
			ePawn.SetCollisionSize(ePawn.CollisionRadius, ePawn.StandHeight);
			ePawn.AnimBlendParams(EPawn.ACTIONCHANNEL, 0.0);
		}
		ElapsedActionTime = 0.0f;
	}

	function bool CanSwitchGoggleManually()
	{
		return true;
	}

	function bool CanAccessQuick()
	{
		return true;
	}

	function ProcessHeadSet(float i)
	{
		if (bInTransition)
			return;
		Global.ProcessHeadSet(i);
	}
	function ProcessSwitchCam()
	{
		// Wait for anim to be finish to go in camera.
		// When in camera, can come back at any moment.
		if (!Goggle.IsInCamMode() && bInTransition)
			return;
		Global.ProcessSwitchCam();
	}
	function ProcessOpsat()
	{
		if (!Goggle.IsInCamMode())
			Global.ProcessOpsat();
	}

	function ProcessScope()
	{
		if (ePawn.HandItem != None || bInTransition || bInGunTransition || ActiveGun == None)
			return;
		bInGunTransition = true;
		m_SMInTrans = true;
		m_didSpecialTrans = true;
		GotoState('s_SplitTargeting');
	}

	function ProcessEEV()
	{
		eEEVFrom = eEEVFrom_Split;
		GotoState('s_EEV');
	}

	function UsePalm(bool bUse)
	{
		if (bUse)
		{
			bInTransition = true;
			// Begin gogle notification to change mode
			Goggle.SwitchMode(, eForce_In);
			// set animation
			ePawn.AnimBlendParams(EPawn.ACTIONCHANNEL, 0, , , ePawn.UpperBodyBoneName);
			ePawn.LoopAnim('palmstalnt0', , 0.2, EPawn.ACTIONCHANNEL);
			ePawn.AnimBlendToAlpha(EPawn.ACTIONCHANNEL, 1, 0.3);
		}
		else
		{
			Goggle.SynchGoggleStatus();
			ePawn.AnimBlendToAlpha(EPawn.ACTIONCHANNEL, 0, 0.2);
			bInTransition = false;
		}
	}

	function PlayerMove(float deltaTime)
	{
		local vector testPos, moveDir, testExt;

		if (bInTransition)
			return;

		CheckForLookAtInterest();
		PawnLookAt();

		if (GetOutOfSplit())
			return;

		PlaySplit(ePawn.ASplitWait, ePawn.ASplitWaitSm, true, 0.1);
	}

InEEV:
	m_camera.SetMode(ECM_SplitJump);
	Stop;

Split:
	bInTransition = true;
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(100.0, true);
	ePawn.m_locationStart = ePawn.Location;
	ePawn.m_locationEnd = ePawn.ToWorld(vect(15.0, 0.0, 0.0));
	ePawn.m_orientationStart = ePawn.Rotation;
	ePawn.m_orientationEnd = ePawn.Rotation;
	MoveToDestination(100.0, true);
	ePawn.SetCollisionSize(ePawn.CollisionRadius, ePawn.StandHeight * 0.35);
	if (m_CrStart)
		m_SMTemp = 0.3;
	else
		m_SMTemp = 0.1;
	ePawn.PlayAnimOnly('SpltStAlFd0', , m_SMTemp); // use this to reset everything...
	if ((Vector(ePawn.Rotation + rot(0, 16384, 0)) dot Vector(tmpRot(0, Rotation.Yaw, 0))) > 0.0)
		PlaySplit('SpltStAlFd0', 'SpltSmAlFd0', false, m_SMTemp);
	else
		PlaySplit('SpltStAlBk0', 'SpltSmAlBk0', false, m_SMTemp);
	ePawn.SetPhysics(PHYS_RootMotion);
	Sleep(ePawn.GetAnimTime('SpltStAlFd0') * 0.8);
	m_camera.SetMode(ECM_SplitJump);
	FinishAnim();
	PlaySplit(ePawn.ASplitWait, ePawn.ASplitWaitSm, true);
	ePawn.SetPhysics(PHYS_Linear);
	bInTransition = false;
}

// ----------------------------------------------------------------------
// state s_SplitTargeting
// ----------------------------------------------------------------------
state s_SplitTargeting extends s_RappellingTargeting
{
	function BeginState()
	{
		ePawn.bIsStealth = true;
		m_LPStartTime = 0.0;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH_NOARMS, epawn.BITOP_OREQUAL);
		m_SMInTrans = false;
		m_didSpecialTrans = false;
		Super.BeginState();
	}

	function EndState()
	{
		ePawn.bIsStealth = false;
		m_LPStartTime = 0.0;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH_NOARMS, epawn.BITOP_CLEAR);
		m_SMInTrans = false;
		m_useTarget = false;

		RestoreView(ePlayerView_Targeting);

		if (!bInTransition)
		{
			ePawn.AnimBlendToAlpha(ePawn.REFPOSECHANNEL, 0, 0.2);
			m_camera.SetMode(ECM_SplitJump);
			SheathWeapon();
		}
		bInTransition = false;  //could happen when selecting a grenade in quick inventory while having the maingun in hand (or handgun)
	}

	function float GetSniperPosVar()
	{
		return 0.5;
	}

	function SwitchCameraMode()
	{
		m_camera.SetMode(ECM_SplitJumpFP);
	}

	function name GetWeaponAnimation()
	{
		if (ActiveGun.IsA('EOneHandedWeapon'))
			return 'SpltStSpBg1';
		else
			return 'SpltStSpBg2';
	}
	function ProcessOpsat()
	{
		if (!Goggle.IsInCamMode())
			Global.ProcessOpsat();
	}
	function PlayerMove(float DeltaTime)
	{
		local vector aimDir;
		if (!bIntransition || m_SMInTrans)
			PlaySplit(ePawn.ASplitWait, ePawn.ASplitWaitSm, true, 0.1);

		// Make body follow targeting angle
		// aim lower than normal to align "UpperBodyOnly" anims correctly.
		if (!bInGunTransition)
			m_LPStartTime = DampFloat(m_LPStartTime, 2000, 8000.0, Level.m_dT);
		else
			m_LPStartTime = DampFloat(m_LPStartTime, 0, 8000.0, Level.m_dT);

		if (bIntransition)
			return;

		if (GetOutOfSplit())
		{
			bInTransition = false;
			ePawn.SetCollisionSize(ePawn.CollisionRadius, ePawn.StandHeight);
			return;
		}

		if (!bInGunTransition)
		{
			if (ActiveGun == HandGun)
				ePawn.SynchAnim('SpltStSpNt1', ePawn.REFPOSECHANNEL, true, 0.0, 1.0, ePawn.UpperBodyBoneName, 0, false, false, false, false);
			else
				ePawn.SynchAnim('SpltStSpNt2', ePawn.REFPOSECHANNEL, true, 0.0, 1.0, ePawn.UpperBodyBoneName, 0, false, false, false, false);
		}

		aimDir = Vector(Rotation - tmpRot(m_LPStartTime, 0, 0));

		ePawn.AimAt(AAFULL, aimDir, Vector(ePawn.Rotation), -90, 90, -90, 90);
	}

	function NotifyFiring()
	{
		if (ePawn.WeaponStance == 1)
		{
			RumbleVibrate(0.07, 0.75, 0.0);
			ePawn.BlendAnimOverCurrent('SpltStSpFr1', 1, ePawn.UpperBodyBoneName);
		}
		else
			Global.NotifyFiring();
	}
	function name GetRecoilAnim()
	{
		return 'SpltStSpSn2';
	}

BeginSniping:
	Level.AddTotals(GST_numSplitSniping, 1);
	GotoState('s_SplitSniping');

PutGunBack:
	GotoState('s_Split');

SwitchWeapon:
	m_SMInTrans = true;
	FinishAnim(EPawn.ACTIONCHANNEL);
	DrawWeapon();
	epawn.AnimBlendParams(epawn.ACTIONCHANNEL, 1.f, 0.0f, 0.0f, ePawn.UpperBodyBoneName);
	bIgnoreSwitchAnims = false;
	FinishAnim(EPawn.ACTIONCHANNEL);
	m_useTarget	= true;
	bInTransition = false;
	Stop;
Begin:
	// will not happen from Sniper mode
	if (!bInTransition)
	{
		Level.AddTotals(GST_numSplitTargeting, 1);
		FinishAnim(EPawn.ACTIONCHANNEL);
	}

	SwitchCameraMode();
	ChangeView(ePlayerView_Targeting);
	bIntransition = false;
}

// ----------------------------------------------------------------------
// state s_SplitSniping
// ----------------------------------------------------------------------
state s_SplitSniping extends s_RappellingSniping
{
	function BeginState()
	{
		ePawn.bIsStealth = true;
		Super.BeginState();
		RapelRopeType = 0;
	}

	function EndState()
	{
		ePawn.bIsStealth = false;
		Super.EndState();
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_SPLIT_TARGETING, epawn.BITOP_CLEAR);
	}

	// Reload in Sniper mode stuff
	function NotifyReloading()
	{
		// call s_PlayerSniping::NotifyReloading()
		Super.NotifyReloading();
		m_camera.SetMode(ECM_SplitJumpFP);
	}

	function NotifyAltFiring()
	{
		Global.NotifyAltFiring();

		EMainGun(ActiveGun).SetSniperMode(false);
		bHideSam = false;
		bSniping = false;
		RestoreView(ePlayerView_Sniper);
		SwitchCameraMode();
		GotoState(, 'Sniped');
	}

	function PlayerMove(float deltaTime)
	{
		Super.PlayerMove(deltaTime);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_SPLIT_TARGETING, epawn.BITOP_OREQUAL);
	}

	function ProcessOpsat()
	{
		if (!Goggle.IsInCamMode())
			Global.ProcessOpsat();
	}

	function name GetRecoilAnim()
	{
		return 'SpltStSpSn2';
	}

BackToFirstPerson:
	GotoState('s_SplitTargeting', JumpLabelPrivate);
}

// ----------------------------------------------------------------------
// state s_Fence
// ----------------------------------------------------------------------
state s_Fence
{
	ignores Fire, ProcessSwitchCam;

	function BeginState()
	{
		Level.AddTotals(GST_numFence, 1);
		bCrouchInteruptible = false;
		m_didSpecialTrans = false;
		m_GECanGoForward = true;
		m_SMInTrans = false;
		DiscardPickup();
		ForceGunAway();
		ePawn.GroundSpeed = 0.0;
		m_camera.SetMode(ECM_FSphere);
		bInTransition = true;	//need to be true, because playfenceblend (player move) is called before the FromGround: is executed
		ePawn.SetPhysics(PHYS_Fence);
		ePawn.SetFenceZones();
		ePawn.m_currentHand = CHNONE;
	}

	function EndState()
	{
		if (bInTransition)
		{
			bInTransition = false;
			m_camera.StopFixeTarget();
		}
		ePawn.ResetZones();
		m_LastLedgeFenceTime = Level.TimeSeconds;
		m_LookatDesiredState = ELOOK_Normal;
	}

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		// We got a floor so get out of the fence
		if (!bInTransition)
			GoToState(, 'OutBottom');
		return true;
	}

	function bool CheckFenceTop()
	{
		local vector front, extent, testPos1, testPos2, HitLocation, HitNormal;

		if (!bInTransition && aForward > eGame.m_gentleForce)
		{
			if (m_didSpecialTrans)
			{
				m_GECanGoForward = false;
				return false;
			}

			front = Vector(ePawn.Rotation);
			testPos1 = ePawn.Location;
			testPos1 += front * ePawn.CollisionRadius;
			testPos1.Z += ePawn.m_FenceArmsZone.Z + 16.0;
			extent.X = 64.0;
			extent.Y = 64.0;
			extent.Z = 16.0;
			testPos2 = ePawn.Location + (front * (ePawn.CollisionRadius * 2 + 4.0));
			if (ePawn.FastPointCheck(testPos1, extent, ETT_AsPlayer, false) && // check top
				ePawn.FastPointCheck(testPos2, ePawn.GetExtent(), ETT_AsPlayer, false)) // check other side
			{
				ePawn.m_locationStart = ePawn.Location;
				ePawn.m_locationEnd = ePawn.Location;
				if (ePawn.Trace(HitLocation, HitNormal, testPos1 - vect(0, 0, 20), testPos1, extent, , ETT_AsPlayer, true) != None)
				{
					ePawn.m_locationEnd.Z -= (testPos1.Z - HitLocation.Z);
				}
				ePawn.m_orientationStart = ePawn.Rotation;
				ePawn.m_orientationEnd = ePawn.Rotation;
				return true;
			}
		}
		return false;
	}

	// returns:
	// 0 nothing
	// 1 inside turn
	// 2 outside turn
	// 3 180 degrees turn
	function int CheckFenceSide(out vector newFloor)
	{
		local vector front, side, extent, testPos1, testPos2, HitLocation, HitNormal;
		local rotator sideRot;
		local actor testWall;

		if (!bInTransition && Abs(aStrafe) > eGame.m_gentleForce)
		{
			front = Vector(ePawn.Rotation);
			sideRot = ePawn.Rotation;
			if (aStrafe > eGame.m_gentleForce)
			{
				sideRot += rot(0, 16384, 0);
				ePawn.m_currentHand = CHRIGHT;
			}
			else
			{
				sideRot += rot(0, -16384, 0);
				ePawn.m_currentHand = CHLEFT;
			}
			side = Vector(sideRot);
			testPos1 = ePawn.Location + (front * (ePawn.CollisionRadius + 2.0));
			testPos1 += (side * (ePawn.CollisionRadius + 32.0));
			extent.X = 32.0;
			extent.Y = 32.0;
			extent.Z = ePawn.CollisionHeight;
			testPos2 = ePawn.Location + (front * (ePawn.CollisionRadius * 2 + 4.0));
			if (ePawn.FastPointCheck(testPos1, extent, ETT_AsPlayer, false) && // check side
				ePawn.FastPointCheck(ePawn.Location + (side * 4.0), ePawn.GetExtent(), ETT_AsPlayer, false))
			{
				if (ePawn.FastPointCheck(testPos2, ePawn.GetExtent(), ETT_AsPlayer, false)) // check opposite side
				{
					ePawn.m_locationStart = ePawn.Location;
					ePawn.m_locationEnd = ePawn.Location;
					// adjust side with trace like in CheckFenceTop
					ePawn.m_orientationStart = ePawn.Rotation;
					ePawn.m_orientationEnd = ePawn.Rotation;
					newFloor = -ePawn.Floor;
					// too buggy, not supported anymore
					return 0; // return 3;
				}
				else
				{
					// check for TurnOut
					testPos2 = testPos1 + front * ePawn.CollisionRadius;
					if (ePawn.FastPointCheck(testPos2, ePawn.GetExtent(), ETT_AsPlayer, false) &&
						ePawn.CheckFence(HitNormal, testWall, testPos2, sideRot + rot(0, 32768, 0)))
					{
						ePawn.m_locationStart = ePawn.Location;
						ePawn.m_locationEnd = ePawn.Location;
						// adjust side with trace like in CheckFenceTop
						ePawn.m_orientationStart = ePawn.Rotation;
						ePawn.m_orientationEnd = ePawn.Rotation;
						newFloor = (-ePawn.Floor) << sideRot;
						return 2;
					}
				}
			}
			else if (ePawn.CheckFence(HitNormal, testWall, ePawn.Location, sideRot)) // check for TurnIn
			{
				ePawn.m_locationStart = ePawn.Location;
				ePawn.m_locationEnd = ePawn.Location;
				ePawn.m_orientationStart = ePawn.Rotation;
				ePawn.m_orientationEnd = sideRot;
				newFloor = ePawn.Floor << sideRot;
				return 1;
			}
		}
		return 0;
	}

	event bool Ledge(vector locationEnd, rotator orientationEnd, int LType)
	{
		local vector HitLocation, HitNormal;

		// We have a ledge in the arms zone.
		if (!bInTransition &&
			ePawn.Trace(HitLocation, HitNormal, locationEnd, ePawn.Location, ePawn.GetExtent(), , ETT_AsPlayer, true) == None)
		{
			GoToState('s_GrabbingLedge', 'Above');
			return true;
		}
		return false;
	}

	function LetGoFence(vector X)
	{
		ePawn.Velocity = X * -200.0;
		if (ePawn.Base != None)
		{
			ePawn.PlaySound(Sound'FisherFoley.Play_Random_FisherFenceVib', SLOT_SFX);
		}
		ePawn.MakeNoise(500.0, AI_HEAR_HEAVY_FOOTSTEP, Location, ePawn);
		DuckRelease();
		ePawn.ResetRootBone();
	}

	function PlayerMove(float deltaTime)
	{
		local vector X, Y, Z, NewAccel;
		local int sideCheckRes;
		local int l_dir;

		if (bInTransition)
		{
			if (m_SMInTrans && IsPushingFull() && ((m_EnterDir dot GetPushingDir()) < -0.7))
			{
				m_SMInTrans = false;
				GotoState(, 'OutFast');
			}
			else if (bCrouchInteruptible)
			{
				if (bDuckHold > 0)
					LetGoFence(Vector(ePawn.Rotation));
				else if (ePawn.GetAnimName() == 'FencStAlCiR')
				{
					// duriong TurnIn, move torward side
					ePawn.Move(Vector(ePawn.m_orientationEnd) * 0.5);
				}
			}
			return;
		}

		if (CheckFenceTop())
		{
			GoToState(, 'OverTop');
			return;
		}

		// 0 nothing
		// 1 inside turn
		// 2 outside turn
		// 3 180 degrees turn

		sideCheckRes = CheckFenceSide(m_NewFloor);
		switch (sideCheckRes)
		{
			case 1:
				m_HoistingAnim = 'FencStAlCiR';
				break;
			case 2:
				m_HoistingAnim = 'FencStAlCcR';
				break;
			case 3:
				m_HoistingAnim = 'FencStAlCsR';
				break;
		}
		if (sideCheckRes > 0)
		{
			GoToState(, 'Turn');
			return;
		}

		if (m_didSpecialTrans && aForward < eGame.m_gentleForce)
		{
			m_GECanGoForward = true;
			m_didSpecialTrans = false;
		}

		GetAxes(ePawn.Rotation, X, Y, Z);

		if (m_GECanGoForward)
			NewAccel = aForward * Z;

		if (aStrafe > eGame.m_forwardGentle)
			NewAccel += Y;
		else if (aStrafe < eGame.m_backwardGentle)
			NewAccel -= Y;

		ePawn.Acceleration   = NewAccel;
		ePawn.Acceleration *= eGame.m_onGroundAccel;

		if (bDuckHold > 0 || !ePawn.m_validFence)
		{
			LetGoFence(X);
			return;
		}
		else if (IsPushingGentle())
		{
			ePawn.GroundSpeed = DampFloat(ePawn.GroundSpeed, m_speedFence, 150.0, Level.m_dT);
		}
		else
			ePawn.GroundSpeed = 0.0;

		m_LookatDesiredState = ELOOK_Normal;
		if (VSize(ePawn.Velocity) > 0)
		{
			l_dir = ePawn.PlayFenceBlend(1.0, deltaTime);
			//returns
			// 1 if going up
			// 2 if going down
			// 4 if going left
			// 8 if going right
			m_LookatDesiredState = ELOOK_LookDir;
			if (l_dir == 8)
				m_LookAtSubState = LOOKAT_LookRight;
			else if (l_dir == 4)
				m_LookAtSubState = LOOKAT_LookLeft;
			else if (l_dir == 2)
				m_LookAtSubState = LOOKAT_LookDown;
			else if (l_dir == 1)
				m_LookAtSubState = LOOKAT_LookUp;
			else
				m_LookatDesiredState = ELOOK_Normal;
		}
		else
			ePawn.LoopAnimOnly('fencstalnt0', , 0.2);

		CheckForLookAtInterest();
		PawnLookAt();
	}

	function bool IsElectrocutingFence()
	{
		return false;
		//return EElectrifiedFence(ePawn.Base) != None && EElectrifiedFence(ePawn.Base).Electrified;
	}

OutFast:
	ePawn.PlayAnimOnly('FencStAlIO0', , , true, true);
	FinishAnim();
	bIntransition = false;
	GoToState('s_PlayerWalking');

OutBottom:
	bInTransition = true;
	KillPawnSpeed();
	ePawn.PlayAnimOnly('FencStAlIO0', , 0.1, true);
	FinishAnim();
	//	SetupOutHalfTurn();
	//	MoveToDestination(100.0, true);
	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	GoToState('s_PlayerWalking');
	//	GoToState('s_Turn180', 'ForceTurn180');

FromGround:
	bInTransition = true;
	KillPawnSpeed();
	ePawn.PlayAnimOnly('FencStAlIO0', , 0.1);
	m_SMInTrans = true;
	FinishAnim();
	m_SMInTrans = false;
	bInTransition = false;
	if (IsElectrocutingFence())
		Goto('Electrocuted');
	Stop;

FromAir:
	bInTransition = true;
	KillPawnSpeed();
	ePawn.PlayAnim('FencStAlBg0', , 0.1);
	RumbleShake(1.0, 0.25, -0.7);
	FinishAnim();
	bInTransition = false;
	if (IsElectrocutingFence())
		Goto('Electrocuted');
	Stop;

OverTop:
	bInTransition = true;
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(ArrivalSpeedApprox(1.0));
	ePawn.m_locationEnd.X = (ePawn.CollisionRadius * 2.0) + 4.0;
	ePawn.m_locationEnd.Y = 0.0;
	ePawn.m_locationEnd.Z = 0.0;
	ePawn.m_locationEnd = ePawn.ToWorld(ePawn.m_locationEnd);
	RumbleVibrate(10.0, 0.30, -0.15);
	if (ePawn.FastPointCheck(ePawn.m_locationEnd, ePawn.GetExtent(), ETT_AsPlayer, false))
	{
		m_camera.SetFixeTarget(ePawn.m_locationEnd, VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime('fencstalco0'));
		ePawn.PlayAnimOnly('fencstalco0');
		FinishAnim();
		m_camera.StopFixeTarget();
		ePawn.SetLocation(ePawn.m_locationEnd);
		ePawn.SetRotation(ePawn.Rotation + rot(0, 32768, 0));
		FlipCameraLocalTarget();
		ePawn.PlayAnimOnly('fencstalnt0');
		m_didSpecialTrans = true;
	}
	ePawn.SetPhysics(PHYS_Fence);
	bInTransition = false;
	Stop;

Turn:
	bInTransition = true;
	bCrouchInteruptible = true;
	ePawn.MirrorAnim(ePawn.m_currentHand != CHRIGHT);
	KillPawnSpeed();
	ePawn.PlayAnimOnly(m_HoistingAnim, , 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	RumbleVibrate(10.0, 0.30, -0.15);
	FinishAnim();
	ePawn.SetBase(ePawn.Base, m_NewFloor);
	ePawn.MirrorAnim(false);
	ePawn.PlayAnimOnly('fencstalnt0', , 0.2);
	ePawn.SetPhysics(PHYS_Fence);
	KillPawnSpeed();
	bCrouchInteruptible = false;
	bInTransition = false;
	Stop;

Electrocuted:
	bInTransition = true;

	// Push Pawn away from fence
	//ePawn.AddAmbientDamage(EElectrifiedFence(ePawn.Base).Damage);
	ePawn.PlayAnimOnly('FencStAlXx0', , 0.1);
	FinishAnim();
	//ePawn.AddAmbientDamage(-EElectrifiedFence(ePawn.Base).Damage);

	ePawn.Velocity += ePawn.ToWorldDir(Vect(-250, 0, 25));
	bInTransition = false;
	GoToState('s_PlayerJumping');
}

state s_GrabbingGE
{
	Ignores ProcessHeadSet, ProcessSwitchCam;

	function BeginState()
	{
		m_LPStartTime = 0.0;
		m_EnterDir = GetPushingDir();
		aForward = 0.0;
		aStrafe = 0.0;
		DiscardPickup();
		ForceGunAway();
	}

	event MoveToDestinationFailed()
	{
		GoToState('s_PlayerWalking');
	}
}

// ----------------------------------------------------------------------
// state s_NarrowGap
// ----------------------------------------------------------------------
state s_NarrowGap
{
	Ignores ProcessSwitchCam;

	function BeginState()
	{
		Level.AddTotals(GST_numNarrowGap, 1);
		bInTransition = true;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
		DiscardPickup();
		ForceGunAway();
	}

	function EndState()
	{
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		if (ePawn.bIsCrouched)
		{
			ePawn.SetCollisionSize(ePawn.CrouchRadius, ePawn.CrouchHeight);
		}
		else
			ePawn.SetCollisionSize(ePawn.StandRadius, ePawn.StandHeight);
		KillPawnSpeed();
	}

	function PawnLookAt()
	{
		ManagePawnLookAt(LOOKAT_NARROWGAP);
	}

	function SetCameraDead()
	{
		m_camera.SetMode(ECM_Dead);
		m_camera.SetFixeTarget(ePawn.Location, 1);
	}

	// Can only move forward/backward
	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, localSpeed;
		local bool pushFront, pushBack, playBackward;
		local float targetSpeed;

		CheckForLookAtInterest();
		PawnLookAt();

		if (bInTransition)
			return;

		pushFront = IsPushingTowardFront(m_towardAngle);
		pushBack = IsPushingTowardBack(m_towardAngle);
		GetAxes(ePawn.Rotation, X, Y, Z);

		if (pushFront || pushBack)
		{
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
			if (CheckNarrowGapExit())
			{
				KillPawnSpeed();
				GotoState(, 'Out');
				return;
			}
		}
		else
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);


		targetSpeed = 100.0;

		if (pushFront)
		{
			ePawn.GroundSpeed = DampFloat(ePawn.GroundSpeed, targetSpeed, (STWDAMPING * targetSpeed), Level.m_dT);
			ePawn.Acceleration = X * (STWDAMPING * targetSpeed);
		}
		else if (pushBack)
		{
			ePawn.GroundSpeed = DampFloat(ePawn.GroundSpeed, targetSpeed, (STWDAMPING * targetSpeed), Level.m_dT);
			ePawn.Acceleration = -X * (STWDAMPING * targetSpeed);
		}
		else
		{
			ePawn.GroundSpeed = DampFloat(ePawn.GroundSpeed, 0.0, (STWDAMPING * targetSpeed), Level.m_dT);
			ePawn.Acceleration = DampVec(ePawn.Acceleration, vect(0.0, 0.0, 0.0), (STWDAMPING * targetSpeed), Level.m_dT);
		}

		localSpeed = ePawn.ToLocalDir(ePawn.Velocity);

		if (Abs(localSpeed.X) > 0.1 && (pushFront || pushBack))
			m_SMTemp = DampFloat(m_SMTemp, 1.0, STWDAMPING, Level.m_dT);
		else
			m_SMTemp = DampFloat(m_SMTemp, 0.0, STWDAMPING, Level.m_dT);

		if (m_SMTemp == 0.0)
			ePawn.PauseAnim(0, true);
		else
			ePawn.PauseAnim(0, false);

		playBackward = ePawn.IsAnimBackward();
		if ((localSpeed.X < -0.01) && !playBackward)
		{
			if (ePawn.bIsCrouched)
				ePawn.LoopAnimOnly('NaroCrAlFd0', , , true, true);
			else
				ePawn.LoopAnimOnly('NaroStAlFd0', , , true, true);
		}
		else if ((localSpeed.X > -0.01) && playBackward)
		{
			if (ePawn.bIsCrouched)
				ePawn.LoopAnimOnly('NaroCrAlFd0', , , false, true);
			else
				ePawn.LoopAnimOnly('NaroStAlFd0', , , false, true);
		}

		ePawn.SetAnimRate(0, m_SMTemp);
	}

Out:
	bInTransition = true;
	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Linear, true);
	RumbleVibrate(10.0, 0.30, -0.8);
	ePawn.MirrorAnim(false);
	if (ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('WalkCrNmFd0', , 0.3, ePawn.IsAnimBackward(0), , , true);
	else
		ePawn.PlayAnimOnly('WalkStSlFd0', , 0.3, ePawn.IsAnimBackward(0), , , true);
	m_SMTemp = Level.TimeSeconds;
	MoveToDestination(100.0);
	if ((Level.TimeSeconds - m_SMTemp) < 0.3)
		Sleep((m_SMTemp + 0.3) - Level.TimeSeconds);
	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, 0.3);
	Sleep(0);
	if (CheckNGCrouchExit())
		ePawn.bWantsToCrouch = true;
	GoToState('s_PlayerWalking');

FromGround:
	bInTransition = true;
	KillPawnSpeed();
	RumbleVibrate(10.0, 0.30, -0.8);
	ePawn.SetPhysics(PHYS_Linear, true);
	if (ePawn.bIsCrouched)
	{
		ePawn.PlayAnimOnly('NaroCrAlFd0', 0.01, 0.3, , , , true);
		ePawn.SetCollisionSize(ePawn.StandRadius * 0.65, ePawn.CollisionHeight);
	}
	else
	{
		ePawn.PlayAnimOnly('NaroStAlFd0', 0.01, 0.3, , , , true);
		ePawn.SetCollisionSize(ePawn.StandRadius * 0.5, ePawn.CollisionHeight);
	}
	m_SMTemp = Level.TimeSeconds;
	MoveToDestination(100.0);
	if ((Level.TimeSeconds - m_SMTemp) < 0.3)
		Sleep((m_SMTemp + 0.3) - Level.TimeSeconds);
	m_SMTemp = 0.0;
	if (ePawn.bIsCrouched)
		ePawn.LoopAnimOnly('NaroCrAlFd0');
	else
		ePawn.LoopAnimOnly('NaroStAlFd0');
	ePawn.m_locationStart = ePawn.Location;
	ePawn.m_locationEnd = ePawn.ToWorld(tmpVect(ePawn.CollisionRadius, 0, 0));
	ePawn.m_orientationStart = ePawn.Rotation;
	ePawn.m_orientationEnd = ePawn.Rotation;
	MoveToDestination(100.0);
	ePawn.SetPhysics(PHYS_Walking);
	bInTransition = false;
}

function CheckTranJump()
{
	if (bCrouchInteruptible && bDuckHold > 0)
	{
		ePawn.PlayInAir();
		ePawn.SetPhysics(PHYS_Falling);
		GoToState('s_PlayerJumping');
		m_LastNLPipeTime = Level.TimeSeconds + 1.0f; // make sur far enough
		m_LastHOHTime = Level.TimeSeconds + 1.0; // make sur far enough
	}
}
// ----------------------------------------------------------------------
// state s_GrabbingLedge
// ----------------------------------------------------------------------

state s_GrabbingLedge extends s_GrabbingGE
{
	ignores Fire;

	function BeginState()
	{
		bCrouchInteruptible = false;
		Super.BeginState();
	}

	function EndState()
	{
		m_LastLedgeFenceTime = Level.TimeSeconds;
	}

	function PlayerMove(float DeltaTime)
	{
		CheckTranJump();
	}

Above:
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.PlayAnimOnly('LedgStAlBg0', 1.0, ((1.0 - (FClamp(Abs(ePawn.Velocity.Z), 150.0, 800.0) / 800.0)) * 0.1) + 0.05);
	MoveToDestination(ArrivalSpeedApprox(2.0));
	m_camera.SetMode(ECM_HSphere);
	RumbleShake(1.0, 0.25, -0.7);
	ePawn.AddSoundRequest(Sound'FisherFoley.Play_Switch_FisherGrab', SLOT_SFX, 0.05);
	FinishAnim();
	ePawn.LoopAnimOnly('ledgstalnt0', , 0.1);
	GoToState('s_Ledge');

FromPipe:
FromLadder:
	bCrouchInteruptible = true;
	ePawn.MirrorAnim(ePawn.m_currentHand == CHLEFT);
	ePawn.PlayAnimOnly(JumpLabel, , 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	m_camera.SetMode(ECM_HSphere);
	FinishAnim();
	ePawn.LoopAnimOnly('ledgstalnt0', , 0.2);
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.MirrorAnim(false);
	bCrouchInteruptible = false;
	GoToState('s_Ledge');
}

function bool TestOverRailingWall()
{
	local vector extent, startPosLeft, endPosLeft, startPosRight, endPosRight, HitLocation, HitNormal, frontDir;

	frontDir = ePawn.ToWorldDir(vect(1, 0, 0));
	extent = vect(5.0, 5.0, 5.0);

	startPosLeft = ePawn.ToWorld(vect(28, -16, 57));
	endPosLeft = startPosLeft + frontDir * 10;

	startPosRight = ePawn.ToWorld(vect(30, 32, 30));
	endPosRight = startPosRight + frontDir * 10;

	return (ePawn.Trace(HitLocation, HitNormal, endPosLeft, startPosLeft, extent, , ETT_AsPlayer, true) != None &&
		ePawn.Trace(HitLocation, HitNormal, endPosRight, startPosRight, extent, , ETT_AsPlayer, true) != None);
}

// ----------------------------------------------------------------------
// state s_Ledge
// ----------------------------------------------------------------------
function RelocateOnLedge(vector deltaMove, vector locationEnd, rotator orientationEnd)
{
	if (VSize(deltaMove) > 0.1)
	{
		ePawn.Move(deltaMove);
		if (VSize(ePawn.Location - locationEnd) > 1.0)
			GoToState('s_PlayerWalking');
		ePawn.SetRotation(orientationEnd);
	}
}

state s_Ledge
{
	ignores Fire, ProcessSwitchCam;

	function BeginState()
	{
		ePawn.bIsStealth = true;
		Level.AddTotals(GST_numLedge, 1);
		bCrouchInteruptible = false;
		m_LookInterestObject = None;
		bInProMove = false;
		m_camera.SetMode(ECM_HSphere);
		ePawn.SetLedgeGrabZones();

		mouseWheelFactorEnabled = false;
	}

	function EndState()
	{
		ePawn.bIsStealth = false;
		bInProMove = false;
		m_camera.m_extraOffsetZ = 0.0;
		m_camera.StopFixeTarget();
		ePawn.MirrorAnim(false);
		bInTransition = false;
		ePawn.ResetZones();
		KillPawnSpeed();
		m_LastLedgeFenceTime = Level.TimeSeconds;
		ElapsedActionTime = 0.0f;
		if (bIsPlaying)
		{
			if (!Level.bMultiplayerMap)
			{
				ePawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Tired', SLOT_Barks);
				ePawn.PlaySound(Sound'FisherVoice.Stop_Sq_FisherBreathLong', SLOT_SFX);
			}
			else
			{
				ePawn.PlaySound(Sound'FisherVoice.Stop_CO_LongBreath', SLOT_SFX);
			}
			bIsPlaying = false;
		}

		mouseWheelFactorEnabled = true;
	}

	event LedgeToLadder()
	{
		GoToState('s_GrabbingNarrowLadder', 'FromLedge');
	}

	function bool CanAccessQuick()
	{
		return !bInTransition;
	}

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		log("NotifyLanded, s_Ledge");
		GoToState('s_PlayerWalking');
		return true;
	}
	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		return true;
	}

	event NoGE()
	{
		// BAD!!! No more ledge...
		GoToState('s_PlayerJumping');
	}

	event bool Ledge(vector locationEnd, rotator orientationEnd, int LType)
	{
		local vector checkLocation, extent, deltaMove;
		local bool pushingSide;

		if (bInTransition)
			return false;

		m_LedgeTurnRight = (LType & 16) != 0;
		pushingSide = ((aStrafe > eGame.m_gentleForce && m_LedgeTurnRight) || (aStrafe < -eGame.m_gentleForce && !m_LedgeTurnRight));
		deltaMove = locationEnd - ePawn.Location;

		// Try to reposition on the ledge if the gap is big enough
		m_GECanGoLeft = (LType & 1) != 0;
		m_GECanGoRight = (LType & 2) != 0;

		//ScreenLog(m_GECanGoLeft @ m_GECanGoRight @ LType @ pushingSide);

		if (!m_GECanGoLeft  && !m_GECanGoRight)
			GoToState('s_PlayerJumping');
		else if ((LType & 4) != 0)
		{
			if (pushingSide)
			{
				m_HoistingAnim = 'LedgStAlTiR';
				GoToState(, 'TurnIn');
				return true;
			}
			else
				RelocateOnLedge(deltaMove, locationEnd, orientationEnd);
		}
		else if ((LType & 8) != 0)
		{
			if (pushingSide)
			{
				extent = ePawn.GetExtent();
				if (m_LedgeTurnRight)
					checkLocation = ePawn.ToWorldDir(vect(72.0,  72.0, 0.0));
				else
					checkLocation = ePawn.ToWorldDir(vect(72.0, -72.0, 0.0));
				checkLocation += locationEnd;
				if (ePawn.FastPointCheck(checkLocation, extent, ETT_AsPlayer, false))
				{
					m_HoistingAnim = 'LedgStAlToR';
					GoToState(, 'TurnOut');
					return true;
				}
			}
		}
		else if (VSize(deltaMove) > 0.1 && (LType & 8) == 0)
		{
			RelocateOnLedge(deltaMove, locationEnd, orientationEnd);
		}
		return false;
	}

	function PlayerTick(float deltaTime)
	{
		Super.PlayerTick(DeltaTime);

		HandleBreathSounds(deltaTime);
	}

	// Can only move sideway
	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, localSpeed, moveDir;
		local vector extent, checkLocationUp, checkLocationDown;
		local vector HitLocation, HitNormal;

		CheckTranJump();

		if (bInTransition)
		{
			if (bInProMove && m_AttackTarget != None)
			{
				if (m_AttackTarget.AInertTrans == 'GrabStAlRail')
					m_AttackTarget.RotateTowardsRotator(ePawn.Rotation + rot(0, 32768, 0), 40000.0, 0.5);
				else
					m_AttackTarget.RotateTowardsRotator(ePawn.Rotation, 40000.0, 0.5);
				moveDir = ePawn.ToWorld(tmpVect(ePawn.CollisionRadius * 2.0 + 12.0, 0, ePawn.CollisionHeight + 2.0 + m_AttackTarget.CollisionHeight)) - m_AttackTarget.Location;
				moveDir.Z = 0; // flat move
				if ((VSize(moveDir) > 1.0) && (VSize(moveDir) > VSize(Normal(moveDir) * 30.0 * DeltaTime)))
				{
					m_AttackTarget.Move(Normal(moveDir) * 60.0 * DeltaTime);
				}
			}
			return;
		}

		// check for PipeV near
		if (m_PipeInFeet)
		{
			GotoState('s_GrabbingPipe', 'FromLedge');
			return;
		}

		CheckForLookAtInterest();
		PawnLookAt();

		GetAxes(ePawn.Rotation, X, Y, Z);

		if (bDuckHold > 0 || aForward < eGame.m_backwardFull) //PC modif dgenest
		{
			ePawn.SetPhysics(PHYS_Falling);
			GoToState('s_PlayerJumping');
			return;
		}

		if (((aForward > eGame.m_forwardFull) || bPressedJump || (bJumpHold > 0)) && m_GECanHoist)
		{
			extent = ePawn.GetExtent();
			// try normal hoist
			// No more Standing hoist... so always use crouch
			if (TryHoisting(ePawn.Location, ePawn.Rotation, ePawn.m_HoistCrOffset, 'ledgcralup0'))
			{
				hoistTargetRot = ePawn.Rotation;
				if (CheckPreHoist()) // check for Poutre GEO
				{
					GoToState('s_Poutre', 'FromLedge');
					bInTransition = true;
					m_didSpecialTrans = true;
				}
				else
				{
					GoToState('s_HoistingAboveLedge');
					return;
				}
			}
			else if (ePawn.FastPointCheck(ePawn.Location + vect(0.0, 0.0, 150.0), extent, ETT_AsPlayer, true) && // enough space up
					!ePawn.FastPointCheck(ePawn.ToWorld(ePawn.m_LedgeGrabArmsZone + vect(2.0, 0.0, 50.0)), vect(10.0, 10.0, 10.0), ETT_AsPlayer, true) && // wall in front
					ePawn.FastPointCheck(ePawn.ToWorld(ePawn.m_LedgeGrabArmsZone + vect(2.0, 0.0, 120.0)), vect(10.0, 10.0, 10.0), ETT_AsPlayer, true)) // space on top front
			{
				// try over the rail

				ePawn.m_locationEnd = ePawn.ToWorld(vect(84.0, 0.0, 207.0));
				ePawn.m_locationStart = ePawn.ToWorld(vect(0.0, 0.0, 207.0));
				checkLocationUp = ePawn.m_locationEnd;
				checkLocationDown = checkLocationUp - vect(0.0, 0.0, 20.0);
				if (ePawn.FastPointCheck(checkLocationUp, extent, ETT_AsPlayer, false)) // enough space...
				{
					if (ePawn.Trace(HitLocation, HitNormal, checkLocationDown, checkLocationUp, extent, , ETT_AsPlayer, false) != None) // with a floor under...
					{
						GotoState(, 'OverRailing');
						return;
					}
				}
			}
		}

		if (aStrafe < eGame.m_leftGentle && m_GECanGoLeft)
			ePawn.Acceleration = Y * (-eGame.m_LGShimmySpeed);
		else if (aStrafe > eGame.m_rightGentle && m_GECanGoRight)
			ePawn.Acceleration = Y * eGame.m_LGShimmySpeed;
		else
			ePawn.Acceleration = vect(0, 0, 0);

		localSpeed = ePawn.ToLocalDir(ePawn.Velocity);

		if (localSpeed.Y < -eGame.m_LGSpeedThreshold)
		{
			if ((ePawn.GetAnimName() == 'ledgstalrt0') || ((ePawn.GetAnimName() == 'ledgstalnt0') && ePawn.IsTweening(0)))
				ePawn.LoopAnimOnly('ledgstallt0', , 0.1);
			else
				ePawn.LoopAnimOnly('ledgstallt0');
		}
		else if (localSpeed.Y > eGame.m_LGSpeedThreshold)
		{
			if ((ePawn.GetAnimName() == 'ledgstallt0') || ((ePawn.GetAnimName() == 'ledgstalnt0') && ePawn.IsTweening(0)))
				ePawn.LoopAnimOnly('ledgstalrt0', , 0.1);
			else
				ePawn.LoopAnimOnly('ledgstalrt0');
		}
		else
		{
			ePawn.LoopAnimOnly('ledgstalnt0', , 0.2);

			// anti-bug for 04_penthouse, dont remove
			ePawn.Move(vect(0, 0, 1));
			ePawn.Move(vect(0, 0, -1));
		}
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		return (IntObj.class.name == 'EWindowGrabInteraction');
	}

	function bool CanInteract()
	{
		return ((bInProMove == false) && (bInTransition == false));
	}

TurnOut:
TurnIn:
	bInTransition = true;
	MoveToDestination(40);
	bCrouchInteruptible = true;
	KillPawnSpeed();
	ePawn.MirrorAnim(!m_LedgeTurnRight);
	ePawn.PlayAnimOnly(m_HoistingAnim, 1.0, 0.1);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim(0);
	ePawn.MirrorAnim(false);
	ePawn.LoopAnimOnly('ledgstalnt0', 1.0, 0.08);
	Sleep(0.08);
	ePawn.SetPhysics(PHYS_Linear);
	bInTransition = false;
	bCrouchInteruptible = false;
	Stop;

HollyWow01:
	Level.AddTotals(GST_numLedgeAttack, 1);
	bInTransition = true;
	bInProMove = true;
	m_AttackTarget.Velocity = vect(0, 0, 0);
	m_AttackTarget.Acceleration = vect(0, 0, 0);
	m_camera.m_extraOffsetZ = 100.0;
	ePawn.PlayAnimOnly('LedgStGbRail', 1.0, 0.05);
	Interaction.SetInteractLocation(ePawn);
	MoveToDestination(50);
	RumbleVibrate(10.0, 0.30, -0.15);
	Sleep(ePawn.GetAnimTime('LedgStGbRail') * 0.75);
	m_camera.m_extraOffsetZ = 0.0;
	RumbleShake(10.0, 0.4, -1.0);
	FinishAnim(0);
	bInProMove = false;
	bInTransition = false;
	Stop;

OverRailing:
	bInTransition = true;
	KillPawnSpeed();
	m_camera.SetMode(ECM_Walking);

	ePawn.MirrorAnim(!ePawn.FastPointCheck(ePawn.ToWorld(vect(0, 60, 52.5)), vect(35, 35, 35), ETT_AsPlayer, true));
	if (TestOverRailingWall())
		JumpLabel = 'LedgCrWaUp0';
	else
		JumpLabel = 'LedgCrNwUp0';

	m_camera.SetFixeTarget(ePawn.m_locationStart, (VSize(ePawn.m_locationStart - ePawn.Location) + VSize(ePawn.m_locationStart - ePawn.m_locationEnd)) / ePawn.GetAnimTime(JumpLabel), ePawn.m_locationEnd);
	ePawn.PlayAnimOnly(JumpLabel, 1.0, 0.1);
	FinishAnim();
	ePawn.MirrorAnim(false);
	ePawn.SetLocation(ePawn.m_locationEnd, true);
	ePawn.bWantsToCrouch = true;
	ePawn.Crouch(false);
	m_camera.StopFixeTarget();
	bInTransition = false;
	epawn.ResetRootBone();
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, 0.15, -1);
	GoToState('s_PlayerWalking');

Begin:
}

// ----------------------------------------------------------------------
// state s_HoistingAboveLedge
// ----------------------------------------------------------------------
state s_HoistingAboveLedge
{
	Ignores Fire, ProcessHeadSet, ProcessSwitchCam;

	function BeginState()
	{
		local vector camTarget, camTarget2;
		Level.AddTotals(GST_numHoisting, 1);
		m_HoistDeltaTime = ePawn.GetAnimTime(m_HoistingAnim);
		m_HoistingDelta = (ePawn.m_locationEnd.Z - ePawn.Location.Z) - m_HoistAnimOffset.Z;
		camTarget = ePawn.m_locationEnd;
		if (ePawn.bWantsToCrouch)
			camTarget.Z -= (ePawn.CollisionHeight - ePawn.CrouchHeight);
		camTarget2 = ePawn.Location;
		camTarget2.Z += 30.0;
		m_camera.SetFixeTarget(camTarget2, (VSize(camTarget2 - ePawn.Location) + VSize(camTarget - camTarget2)) / m_HoistDeltaTime, camTarget);
		bInTransition = true;
		KillPawnSpeed();
		ePawn.bCanCrouch = false;
		m_camera.SetMode(ECM_Walking);
	}

	function EndState()
	{
		m_camera.StopFixeTarget();
		bInTransition = false;
		ePawn.bCanCrouch = true;
	}

	function PlayerMove(float DeltaTime)
	{
		local vector delta;
		delta.Z = (DeltaTime / m_HoistDeltaTime) * m_HoistingDelta;
		ePawn.Move(delta);
		ePawn.RotateTowardsRotator(hoistTargetRot, 80000);
	}

begin:
	ePawn.PlayAnimOnly(m_HoistingAnim, , 0.15);
NoPlay:
	FinishAnim();
	ePawn.SetRotation(hoistTargetRot);
	if (ePawn.bWantsToCrouch)
		ePawn.Crouch(false);
	if (ePawn.FastPointCheck(ePawn.m_locationEnd, ePawn.GetExtent(), ETT_AsPlayer, true))
		ePawn.SetLocation(ePawn.m_locationEnd);
	else
	{
		ePawn.SetLocation(ePawn.m_locationEnd + vect(0, 0, 15));
		ePawn.Move(vect(0, 0, -15));
	}

	//	ePawn.Move(ePawn.ToworldDir(vect(3.0, 0, 0)));

	epawn.ResetRootBone();
	ePawn.ForceWaitingPose(PHYS_Linear, true, -1, , -1);
	GoToState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_GrabbingHandOverHand
// ----------------------------------------------------------------------

state s_GrabbingHandOverHand extends s_GrabbingGE
{
	ignores Fire;

	function BeginState()
	{
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
		bCrouchInteruptible = false;
		m_SMInTrans = false;
		bInTransition = false;
		ePawn.SetPhysics(PHYS_Linear);
		ePawn.Acceleration = vect(0.0, 0.0, 0.0);
		m_camera.SetMode(ECM_HOH);
		Super.BeginState();
	}

	function EndState()
	{
		m_LastHOHTime = Level.TimeSeconds;
		if (bInTransition)
		{
			m_camera.StopFixeTarget();
			bInTransition = false;
		}
	}

	function PlayerMove(float DeltaTime)
	{
		local float prevDelta;
		local vector localSpeed;

		if (m_SMInTrans && m_SMTemp != 0.0)
		{
			prevDelta = m_SMTemp;
			m_SMTemp = DampFloat(m_SMTemp, 0, 30.0, Level.m_dT);
			ePawn.Move(vect(0, 0, 1) * (prevDelta - m_SMTemp));
		}

		CheckTranJump();
	}

FromPipe:
	bInTransition = true;
	m_camera.SetFixeTarget(ePawn.ToWorld(vect(0.0, 0.0, -22.0)), 22.0 / ePawn.GetAnimTime('Pipvstalbhr'));
	if (ePawn.m_currentHand == CHRIGHT)
	{
		ePawn.MirrorAnim(false);
		ePawn.PlayAnimOnly('Pipvstalbhr');
	}
	else
	{
		ePawn.MirrorAnim(true);
		ePawn.PlayAnimOnly('Pipvstalbhr');
	}
	FinishAnim();
	ePawn.SetRotation(ePawn.Rotation + rot(0, 32768, 0));
	FlipCameraLocalTarget();
	ePawn.Move(vect(0.0, 0.0, -22.0));
	epawn.ResetRootBone();
	m_camera.StopFixeTarget();
	ePawn.PlayAnimOnly('piphstalnt0', , 0.15);
	bInTransition = false;
	GoToState('s_HandOverHand');

FromAir:
	ePawn.PlayAnimOnly('PipHStAlbg0', 1.0, 0.1);
	MoveToDestination(ArrivalSpeedApprox(1.0));
	RumbleShake(1.0, 0.25, -0.7);
	FinishAnim();
	GoToState('s_HandOverHand');

FromPipeTop:
	m_SMInTrans = true;
	bCrouchInteruptible = true;
	ePawn.PlayAnimOnly('PipVStAlBdR', 1.0, 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	KillPawnSpeed();
	FinishAnim();
	ePawn.PlayAnimOnly('piphstalnt0', , 0.2);
	ePawn.SetPhysics(PHYS_Linear);
	bCrouchInteruptible = false;
	m_SMInTrans = false;
	ePawn.MirrorAnim(false);
	GoToState('s_HandOverHand');
}

// ----------------------------------------------------------------------
// state s_HandOverHand
// ----------------------------------------------------------------------

state s_HandOverHand
{
	Ignores ProcessSwitchCam;

	function BeginState()
	{
		Level.AddTotals(GST_numHOH, 1);
		KillPawnSpeed();
		m_camera.SetMode(ECM_HOH);
		ePawn.SetHandOverHandZones();
		ePawn.MirrorAnim(false);
	}

	function EndState()
	{
		ePawn.ResetZones();
		KillPawnSpeed();
		m_camera.SetMode(ECM_Walking);
		m_LastHOHTime = Level.TimeSeconds;
		ElapsedActionTime = 0.0f;
		if (bIsPlaying)
		{
			if (!Level.bMultiplayerMap)
			{
				ePawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Tired', SLOT_Barks);
				ePawn.PlaySound(Sound'FisherVoice.Stop_Sq_FisherBreathLong', SLOT_SFX);
			}
			else
			{
				ePawn.PlaySound(Sound'FisherVoice.Stop_CO_LongBreath', SLOT_SFX);
			}
			bIsPlaying = false;
		}
		bDuck = 0;
	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		if (m_PipeInFeet)
		{
			GoToState('s_GrabbingPipe', 'FromHOH');
		}
		// else if (aForward > eGame.m_forwardGentle) // for absolute controls
		else if (IsPushingTowardFront(0.2)) // for camera relative controls
		{
			if (!ePawn.FastPointCheck(ePawn.Location + (Vector(ePawn.Rotation) * 2.0), ePawn.GetExtent(), ETT_AsPlayer, true))
				bPressedJump = true;
		}
		return true;
	}

	event NoGE()
	{
		GoToState('s_PlayerJumping');
	}

	event bool ZipLine(vector locationEnd, rotator orientationEnd, int ZLType)
	{
		GoToState('s_GrabbingZipLine', 'FromAir');
		return true;
	}

	event bool HandOverHand(vector locationEnd, rotator orientationEnd)
	{
		if (!bInTransition)
		{
			if (VSize(locationEnd - ePawn.Location) > 0.01)
				ePawn.SetLocation(locationEnd);
			ePawn.RotateTowardsRotator(orientationEnd, 60000.0, 0.5);
		}
		return false;
	}

	event PipeHToPipeV()
	{
		GoToState('s_GrabbingPipe', 'FromHOHUnder');
	}

	function PawnLookAt()
	{
		ManagePawnLookAt(LOOKAT_HandOverHand);
	}

	function ProcessScope()
	{
		local vector checkPos, extent;

		if (bInTransition || HandGun == None)
			return;

		checkPos = ePawn.ToWorld(vect(60.0, 10.0, 40.0));
		extent = vect(8.0, 8.0, 8.0);
		if (ePawn.FastPointCheck(checkPos, extent, ETT_AsPlayer, false))
		{
			m_HOHAimUpsideDown = false;
			GotoState('s_HOHTargeting', 'TakeGunOut');
		}
	}

	function bool CanAccessQuick()
	{
		return false;
	}

	function PlayerTick(float deltaTime)
	{
		Super.PlayerTick(DeltaTime);

		HandleBreathSounds(deltaTime);
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z;
		local vector localSpeed, hohDir, gap, testOffset;

		if (bInTransition)
			return;

		CheckForLookAtInterest();
		PawnLookAt();

		GetAxes(ePawn.Rotation, X, Y, Z);

		if (bDuck > 0 || (bDuckHold > 0)) // if pressed or is holding
		{
			bDuck = 0;
			bInTransition = true;
			GoToState(, 'FallDown');
		}
		else if (bPressedJump || (bJumpHold > 0)) // if pressed or is holding
		{
			bPressedJump = false;
			hohDir = Normal(ePawn.m_geoTopPoint - ePawn.m_geoBottomPoint);
			if ((hohDir dot X)  > 0.0)
			{
				// looking torward m_geoTopPoint
				gap = ePawn.m_geoTopPoint - ePawn.Location;
			}
			else
			{
				// looking torward m_geoBottomPoint
				gap = ePawn.m_geoBottomPoint - ePawn.Location;
			}
			gap.Z = 0.0;
			testOffset.X = eGame.m_HOHFeetUpColHoriOffset;
			if ((VSize(gap) > eGame.m_HOHFeetUpGap))
			{
				GoToState('s_HandOverHandFeetUp', 'FeetUp');
			}
		}
		else
		{
			if (
				// (aForward > eGame.m_forwardGentle)  // for absolute controls
				IsPushingTowardFront(0.2) // for camera relative controls
				&& m_GECanGoForward)
				ePawn.Acceleration = DampVec(ePawn.Acceleration, X * (eGame.m_HOHForwardSpeed), 100.0, Level.m_dT);
			else
			{
				ePawn.Acceleration = vect(0, 0, 0);
				if (
					// (aForward < eGame.m_backwardGentle) // for absolute controls
					IsPushingTowardBack(0.2) // for camera relative controls
					)
				{
					GoToState(, 'TurnAround');
				}
			}

			localSpeed = ePawn.ToLocalDir(ePawn.Velocity);

			if (localSpeed.X > 0)
			{
				if (m_LedgeElongated)
					ePawn.LoopAnimOnly('PipHStAlSl0', 1.0, 0.2, , true); // continue at frame
				else
					ePawn.LoopAnimOnly('piphstalfd0', 1.0, 0.2, , true); // continue at frame
			}
			else
				ePawn.LoopAnimOnly('piphstalnt0', 1.0, 0.2);
		}
	}

FallDown:
	// Let go by jumping
	ePawn.bWantsToCrouch = true;
	ePawn.SetPhysics(PHYS_Falling);
	GoToState('s_PlayerJumping');

TurnAround:
	bInTransition = true;
	KillPawnSpeed();
	ePawn.PlayAnimOnly('piphstalnt0', 1.0, 0.1);
	Sleep(0.1);
	ePawn.SetRotation(ePawn.Rotation + rot(0, 32768, 0));
	FlipCameraLocalTarget();
	ePawn.PlayAnimOnly('PipHStAltr0');
	FinishAnim(0);
	bInTransition = false;
	Stop;
}

state s_HandOverHandFeetUp
{
	Ignores ProcessSwitchCam;

	function BeginState()
	{
		Level.AddTotals(GST_numHOHFeetUp, 1);
		m_camera.SetMode(ECM_HOHFU);
		ePawn.SetHandOverHandZones();

		if (ePawn.CollisionHeight == eGame.m_HOHFeetUpColHeight) // already small, so need to adjust hands height
			ePawn.m_CurrentArmsZone.Z -= eGame.m_HOHFeetUpColVertOffset;

		m_AttackTarget = None;
		m_SMInTrans = false;
		bInProMove = false;
		ePawn.bIsStealth = true;
		NormalIKFade();
	}

	function EndState()
	{
		if (bInProMove && (ePawn.Health <= 0) || ePawn.bWantsElec)
		{
			if (bProKill)
				m_AttackTarget.TakeDamage(2000, ePawn, vect(0, 0, 0), vect(0, 0, 0), vect(0, 0, -100), DM_Crush);
			else
				m_AttackTarget.TakeDamage(m_AttackTarget.Health / 2, ePawn, vect(0, 0, 0), vect(0, 0, 0), vect(0, 0, -100), DM_Knock, m_AttackTarget.P_Head);
		}

		m_camera.m_extraOffsetZ = 0.0;
		m_camera.m_extraOffsetX = 0.0;
		bInProMove = false;
		ePawn.bIsStealth = false;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		m_SMInTrans = false;
		m_LastHOHTime = Level.TimeSeconds;
		if (m_AttackTarget != None && ProInteract != None)
			ProInteract.UnTouch(ePawn);
		m_AttackTarget = None;
		if (!m_HOHAimUpsideDown)
		{
			ePawn.SetCollisionSize(ePawn.StandRadius, ePawn.StandHeight);
			ePawn.ResetZones();
		}
		bInTransition = false;
		ElapsedActionTime = 0.0f;
		if (bIsPlaying)
		{
			if (!Level.bMultiplayerMap)
			{
				ePawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Tired', SLOT_Barks);
				ePawn.PlaySound(Sound'FisherVoice.Stop_Sq_FisherBreathLong', SLOT_SFX);
			}
			else
			{
				ePawn.PlaySound(Sound'FisherVoice.Stop_CO_LongBreath', SLOT_SFX);
			}
			bIsPlaying = false;
		}
//		AttachObject(MainGun, MainGun.AttachAwayTag, -1, 0);
		epawn.ClearTagAnim(MainGun.AttachAwayTag);
	}

	function bool CanAccessQuick()
	{
		return false;
	}

	function TagAnimHandOverHandFeetUp(bool in_set)
	{
		local vector l_pos;
		local rotator l_rot;
		local float l_alpha;

		if (in_set)
		{
			l_rot.Pitch = -14000;
			l_rot.Yaw = 0;
			l_rot.Roll = 4000;
			l_pos.X = -5;
			l_pos.Y = 0;
			l_pos.Z = -5;
			l_alpha = 1;
		}
		else
		{
			l_rot.Pitch = 0;
			l_rot.Yaw = 0;
			l_rot.Roll = 0;
			l_pos.X = 0;
			l_pos.Y = 0;
			l_pos.Z = 0;
			l_alpha = 0;
		}

		epawn.TagAnim(MainGun.AttachAwayTag, l_rot, l_pos, 0.5f, l_alpha, false);
	}

	//since we look to the ceiling, rules change here
	function CheckForLookAtInterest()
	{
		local float l_distanceToNPC;
		local int flags;
		local Actor l_actor;

		flags = INTEREST_FLAGS_INCLUDEDEADBODIES;				//may look at dead bodies
		flags = flags | INTEREST_FLAGS_INCLUDEUNCONSCIOUSBODIES;//may look at unconscious bodies
		flags = flags | INTEREST_FLAGS_USEMAXRADIUS;			//will not detect for npc outside this radius
		flags = flags | INTEREST_FLAGS_DETECTWALLS;				//will not return npc if there is a wall between Sam and NPC
		//		flags = flags | INTEREST_FLAGS_INFRONT;					//will not return npc if he's behind sam
		l_actor = CheckNearestNPCDist(l_distanceToNPC, flags, m_CTE_MaxDistToLookAt, 90);
		//TODO should check for nearest thing to look at ! instead of only pawns
		if (l_actor != None)
			m_LookInterestObject = l_actor;
		else
		{
			if (m_LookInterestObject != None)
				if (m_LookInterestObject.bIsPawn)
					m_LookInterestObject = None;

		}
	}

	function ProcessScope()
	{
		local vector checkPos, extent;

		if (bInTransition || HandGun == None)
			return;

		checkPos.X = ePawn.CollisionRadius * 1.5;
		checkPos.Z = -eGame.m_HOHFeetUpColVertOffset;
		checkPos = ePawn.ToWorld(checkPos);
		extent = ePawn.GetFullExtent();
		extent.Z = 30.0;
		if (ePawn.FastPointCheck(checkPos, extent, ETT_AsPlayer, false))
		{
			m_HOHAimUpsideDown = true;
			KillPawnSpeed();
			GotoState('s_HOHTargeting', 'TakeGunOut');
		}
	}

	event bool HandOverHand(vector locationEnd, rotator orientationEnd)
	{
		if (!bInTransition && VSize(locationEnd - ePawn.Location) > 0.01)
		{
			ePawn.SetLocation(locationEnd);
			ePawn.SetRotation(orientationEnd);
		}
		return false;
	}

	function PlayerTick(float deltaTime)
	{
		Super.PlayerTick(DeltaTime);

		HandleBreathSounds(deltaTime);
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		return (IntObj.class.name == 'EProMoveInteraction');
	}

	function bool CanInteract()
	{
		return true;
	}

	function bool CheckUnder()
	{
		local vector Start, End, HitLocation, HitNormal;
		local EPawn NearEPawn;

		Start = ePawn.ToWorld(vect(35, 5, 0));
		End = Start - vect(0, 0, 100);
		NearEPawn = EPawn(ePawn.Trace(HitLocation, HitNormal, End, Start, vect(2.0, 2.0, 1.0), , ETT_AsPlayer));
		if (NearEPawn != None &&
			NearEPawn.bIsNPCPawn)
		{
			m_AttackTarget = NearEPawn;
			if (ProInteract != None)
				ProInteract.Touch(ePawn);
			return true;
		}
		else
		{
			if (ProInteract != None)
				ProInteract.UnTouch(ePawn);
			m_AttackTarget = None;
			return false;
		}
	}

	function ProcessFire()
	{
		if (!bNoProMove && !bInTransition && (m_AttackTarget != None))
		{
			bProKill = true;

			// global level override
			if (EchelonLevelInfo(Level).SamsAttacksNeverKill)
				bProKill = false;

			// Per NPC override
			if (m_AttackTarget.bKnockKills)
				bProKill = true;

			bInTransition = true;


			GotoState(, 'Kill_Knock');
		}
	}

	function ProcessAltFire()
	{
		if (!bNoProMove && !bInTransition && (m_AttackTarget != None))
		{
			bProKill = false;

			// Per NPC override
			if (m_AttackTarget.bKnockKills)
				bProKill = true;

			bInTransition = true;


			GotoState(, 'Kill_Knock');

		}
	}

	function PawnLookAt()
	{
		ManagePawnLookAt(LOOKAT_HandOverHandFeetUp);
	}

	function PlayerMove(float DeltaTime)
	{
		local vector localSpeed, X, Y, Z, testPos, testExtent, HitLocation, HitNormal, Start, End;
		local vector deltaMove, l_pos;
		local Actor NearActor;
		local EPawn NearEPawn;
		local vector checkPos, extent;
		local float deltaDist;

		if (m_SMInTrans &&
			(m_AttackTarget != None))
		{
			testPos = ePawn.ToWorld(vect(40, 5, -162));
			deltaMove = testPos - m_AttackTarget.Location;
			if (VSize(deltaMove) > 0.1)
			{
				if ((75.0 * DeltaTime) < VSize(deltaMove))
					deltaDist = (75.0 * DeltaTime);
				else
					deltaDist = VSize(deltaMove);

				m_AttackTarget.Move(Normal(deltaMove) * deltaDist);
			}
			m_AttackTarget.RotateTowardsRotator(ePawn.Rotation, 40000.0, 0.5);

		}

		if (bInTransition)
			return;

		GetAxes(ePawn.Rotation, X, Y, Z);

		CheckForLookAtInterest();
		PawnLookAt();

		CheckUnder();

		if (bDuck > 0 || (bDuckHold > 0)) // if pressed or is holding
		{
			// try going feet down
			bDuck = 0;
			testPos = ePawn.Location;
			testPos.Z -= eGame.m_HOHFeetUpColVertOffset;
			testExtent.X = ePawn.CollisionRadius;
			testExtent.Y = ePawn.CollisionRadius;
			testExtent.Z = ePawn.StandHeight;
			if (ePawn.FastPointCheck(testPos, testExtent, ETT_AsPlayer, false))
				GoToState(, 'FeetDown');
		}
		else
		{
			if (IsPushingTowardBack(0.2) /*(aForward < eGame.m_backwardGentle)*/ &&
				m_GECanGoBackward &&
				ePawn.FastPointCheck(ePawn.Location + (X * -3.0), ePawn.GetExtent(), ETT_AsPlayer, false))
			{
				ePawn.Acceleration = DampVec(ePawn.Acceleration, X * (-eGame.m_HOHFeetUpMoveSpeed), 100.0, Level.m_dT);
			}
			else if (IsPushingTowardFront(0.2) /*(aForward > eGame.m_forwardGentle)*/ &&
				m_GECanGoForward &&
				ePawn.FastPointCheck(ePawn.Location + (X * eGame.m_HOHFeetUpColHoriOffset), ePawn.GetExtent(), ETT_AsPlayer, false))
			{
				ePawn.Acceleration = DampVec(ePawn.Acceleration, X * (eGame.m_HOHFeetUpMoveSpeed), 100.0, Level.m_dT);
			}
			else
			{
				ePawn.Acceleration = vect(0, 0, 0);
			}

			localSpeed = ePawn.ToLocalDir(ePawn.Velocity);

			if (localSpeed.X > 0)
			{
				ePawn.LoopAnimOnly('piphpralfd0', 1.0, 0.2, true);
				m_LookatDesiredState = ELOOK_HOHFULookAtPipe;  //look to where we're going for a while
			}
			else if (localSpeed.X < 0)
			{
				ePawn.LoopAnimOnly('piphpralfd0', 1.0, 0.2);
				m_LookatDesiredState = ELOOK_HOHFULookAtPipe; //look to where we're going for a while
			}
			else
			{
				if (m_AttackTarget != None)
				{
					m_LookatDesiredState = ELOOK_Anim; //disable the look at
					ePawn.LoopAnimOnly('piphprcent0', , 0.2);
				}
				else
					ePawn.LoopAnimOnly('piphpralnt0', , 0.2);
			}
		}
	}

Kill_Knock:
	// get close
	bInTransition = true;
	bInProMove = true;
	if (ProInteract != None)
		ProInteract.UnTouch(ePawn);
	ProInteract.Interact(self);
	ProInteract.PostInteract(self);
	KillPawnSpeed();
	ePawn.PlayAnimOnly('ProMStAlBg0', 2.5, 0.1);
	TagAnimHandOverHandFeetUp(true);
	m_camera.m_extraOffsetZ = -100.0;
	m_camera.m_extraOffsetX = 50.0;

	// stop NPC
	m_AttackTarget.ResetAllAnimChannels();
	Level.AddTotals(GST_numProMove, 1);
	m_AttackTarget.Controller.GoTostate('s_Grabbed');
	m_AttackTarget.SetTimer(1.5, false); // set timer longer than normal grab
	m_AttackTarget.Velocity = vect(0, 0, 0);
	m_AttackTarget.Acceleration = vect(0, 0, 0);
	m_AttackTarget.ResetAllAnimChannels();
	m_AttackTarget.PlayAnimOnly('ProMNpBkKl0', 0.1, 0.5);

	FinishAnim();

	// pickup
	m_GEgoingUp = ((Vector(m_AttackTarget.Rotation) dot Vector(ePawn.Rotation)) < 0.0); // facing?
	if (m_GEgoingUp)
	{
		m_AttackTarget.SetRotation(m_AttackTarget.Rotation + rot(0, 32768, 0));
		m_AttackTarget.ResetRootBone();
	}

	if (bProKill)
	{
		RumbleVibrate(0.7, 0.3, 0.0);
		TagAnimHandOverHandFeetUp(true);
		if (m_GEgoingUp)
		{
			ePawn.PlayAnimOnly('ProMStFdKl0');
			m_AttackTarget.PlayAnimOnly('ProMNpFdKl0', , ePawn.INERTTWEEN); // yes! need to playanimonly AND set AInertTrans
			m_AttackTarget.AInertTrans = 'ProMNpFdKl0'; //
		}
		else
		{
			ePawn.PlayAnimOnly('ProMStBkKl0');
			m_AttackTarget.PlayAnimOnly('ProMNpBkKl0'); // yes! need to playanimonly AND set AInertTrans
			m_AttackTarget.AInertTrans = 'ProMNpBkKl0'; //
		}
		m_AttackTarget.TakeDamage(2000, ePawn, vect(0, 0, 0), vect(0, 0, 0), vect(0, 0, -100), DM_Crush);

		m_SMInTrans = true;
		Sleep(0.25);
		m_AttackTarget.DropAllItems();
		Sleep(0.2);
		RumbleShake(0.2, 0.8, 0.0);
		FinishAnim();
		m_SMInTrans = false;
	}
	else
	{
		RumbleVibrate(3.5, 0.3, 0.0);
		TagAnimHandOverHandFeetUp(true);
//		AttachObject(MainGun, '', 0, 0);
		if (m_GEgoingUp)
		{
			ePawn.PlayAnimOnly('ProMStGrFr0', 1.2);
			m_AttackTarget.PlayAnimOnly('ProMNpGrFr0', 1.2);
		}
		else
		{
			ePawn.PlayAnimOnly('ProMStGrBk0', 1.2);
			m_AttackTarget.PlayAnimOnly('ProMNpGrBk0', 1.2);
		}
		m_SMInTrans = true;
		Sleep(ePawn.GetAnimTime(ePawn.GetAnimName()) * 0.333);
		m_AttackTarget.DropAllItems(); // at mid anim
		FinishAnim();
		m_AttackTarget.SetRotation(ePawn.Rotation);
		m_SMInTrans = false;
		m_AttackTarget.Velocity = vect(0, 0, 0);
		m_AttackTarget.Acceleration = vect(0, 0, 0);
		ePawn.PlayAnimOnly('ProMStAlKo0');
		m_AttackTarget.PlayAnimOnly('ProMNpAlKo0');
		Sleep(ePawn.GetAnimTime(ePawn.GetAnimName()) * 0.7);
		RumbleShake(0.2, 0.8, 0.0);
		FinishAnim();
		m_AttackTarget.BodyFallType = BF_Speed;
		m_AttackTarget.TakeDamage(m_AttackTarget.Health / 2, ePawn, vect(0, 0, 0), vect(0, 0, 0), vect(0, 0, -100), DM_Knock, m_AttackTarget.P_Head);
	}

	// go back up
	KillPawnSpeed();
	ePawn.PlayAnimOnly('ProMStAlBg0', 1.0, 0.2, true);
	Sleep(ePawn.GetAnimTime(ePawn.GetAnimName()) * 0.5);
	TagAnimHandOverHandFeetUp(false);
	m_camera.m_extraOffsetZ = 0.0;
	m_camera.m_extraOffsetX = 0.0;
	FinishAnim();
	bInProMove = false;
	bInTransition = false;
	Stop;

FeetUp:
	bInTransition = true;
	TagAnimHandOverHandFeetUp(false);
//	AttachObject(MainGun, MainGun.AttachAwayTag, -1, 0);
	KillPawnSpeed();
	ePawn.SetCollisionSize(ePawn.CollisionRadius, eGame.m_HOHFeetUpColHeight);
	ePawn.Move(vect(0.0, 0.0, 1.0) * eGame.m_HOHFeetUpColVertOffset);
	ePawn.m_CurrentArmsZone.Z -= eGame.m_HOHFeetUpColVertOffset;
	ePawn.PlaySound(Sound'SCX_FisherFoleyFinal.Play_Fol_CaryStAlBg0', SLOT_SFX);
	ePawn.PlayAnimOnly('piphpralbg0', 1.0);
	FinishAnim();
	bInTransition = false;
	Stop;

FeetDown:
	bInTransition = true;
	TagAnimHandOverHandFeetUp(false);
//	AttachObject(MainGun, MainGun.AttachAwayTag, -1, 0);
	KillPawnSpeed();
	m_camera.SetMode(ECM_HOH);
	ePawn.Move(vect(0.0, 0.0, -1.0) * eGame.m_HOHFeetUpColVertOffset);
	ePawn.SetCollisionSize(ePawn.CollisionRadius, ePawn.StandHeight);
	ePawn.m_CurrentArmsZone.Z += eGame.m_HOHFeetUpColVertOffset;
	ePawn.PlaySound(Sound'SCX_FisherFoleyFinal.Play_Fol_CaryStAlBg0_Rev', SLOT_SFX);
	ePawn.PlayAnimOnly('piphpraled0', 1.0);
	FinishAnim();
	bInTransition = false;
	GoToState('s_HandOverHand');

MktPromove: //marketing promove one shot deal
	bInTransition = true;
	bInProMove = true;
	KillPawnSpeed();
	AttachObject(Knife, '', 0, 0);
	ePawn.PlayAnimOnly('Promove_market', , 0.1);
	FinishAnim();
	//stay there for 10 secs.
	Sleep(10.0);
	// go back up
	KillPawnSpeed();
	ePawn.PlayAnimOnly('Promove_market', , , true);
	Sleep(ePawn.GetAnimTime(ePawn.GetAnimName()) * 0.5);
	TagAnimHandOverHandFeetUp(false);
	m_camera.m_extraOffsetZ = 0.0;
	m_camera.m_extraOffsetX = 0.0;
	FinishAnim();
	bInProMove = false;
	bInTransition = false;
	Stop;


FallDown:
	bInTransition = true;
	TagAnimHandOverHandFeetUp(false);
//	AttachObject(MainGun, MainGun.AttachAwayTag, -1, 0);
	ePawn.bWantsToCrouch = true;
	KillPawnSpeed();
	m_camera.SetMode(ECM_HOH);
	ePawn.PlaySound(Sound'SCX_FisherFoleyFinal.Play_Fol_CaryStAlBg0_Rev', SLOT_SFX);
	ePawn.PlayAnimOnly('piphpralfl0', 1.0);
	Sleep(ePawn.GetAnimTime('piphpralfl0') * 0.27);
	ePawn.Move(vect(0.0, 0.0, -1.0) * eGame.m_HOHFeetUpColVertOffset);
	ePawn.SetCollisionSize(ePawn.CollisionRadius, ePawn.StandHeight);
	epawn.ResetRootBone();
	ePawn.SetPhysics(PHYS_Falling);
	ePawn.PlayInAir();
	bInTransition = false;
	GoToState('s_PlayerJumping');
}

state s_HOHTargeting extends s_FirstPersonTargeting
{
	Ignores CanSwitchGoggleManually, NotifySwitchItem, ProcessSwitchCam;

	function bool MayReload()
	{
		return (m_HOHAimUpsideDown && Global.MayReload());
	}

	function ProcessSwitchHandness(optional bool forceIt)
	{
	}

	function ReduceCameraSpeed(out float turnMul)
	{
		turnMul = m_turnMul;
	}

	function BeginState()
	{
		Level.AddTotals(GST_numHOHTargeting, 1);
		bInTransition = true;
		ePawn.MovementRatio = 0;
		ePawn.SoundWalkingRatio = 0;
		m_useTarget = true;
	}

	function bool CanAccessQuick()
	{
		return false;
	}

	function EndState()
	{
		m_useTarget = false;
		// If gun is still in hands, remove view
		/*if (EMainHUD(myHud).hud_master == ActiveGun)
		{
		RestoreView(ePlayerView_Targeting);
		}*/

	}

	function ProcessScope()
	{
		if (!bInTransition && !bInGunTransition)
		{
			if (m_HOHAimUpsideDown)
				GoToState(, 'PutGunBackUpsideDown');
			else
				GoToState(, 'PutGunBack');
		}
	}

	function SwitchCameraMode()
	{
		if (m_HOHAimUpsideDown)
			m_camera.SetMode(ECM_HOHFUFP);
		else
			m_camera.SetMode(ECM_HOHFP);
	}

	function PlayerMove(float DeltaTime)
	{
		local vector testPos;

		if (m_HOHAimUpsideDown)
			ePawn.LoopAnim('PipHpRSpNt1', , 0.2);
		else
			ePawn.LoopAnim('PipHStSpNt1', , 0.2);

		if (bInTransition)
			return;

		if (m_HOHAimUpsideDown)
		{
			if (!bInGunTransition)
				ePawn.AimAt(AAHOH, -Vector(Rotation), Vector(ePawn.Rotation), -90, 90, -90, 90);
		}
		else
			ePawn.AimAt(AAHOH, Vector(Rotation), Vector(ePawn.Rotation), -90, 90, -90, 90);

		if ((bDuckHold > 0) && !bInGunTransition)
		{
			if (m_HOHAimUpsideDown)
			{
				testPos = ePawn.Location;
				testPos.Z -= eGame.m_HOHFeetUpColVertOffset;
				if (ePawn.FastPointCheck(testPos, ePawn.GetFullExtent(), ETT_AsPlayer, false))
				{
					JumpLabelPrivate = 'FallDown';
					bInTransition = true;
					GoToState(, 'PutGunBackUpsideDown');
				}
			}
			else
			{
				JumpLabelPrivate = 'FallDown';
				bInTransition = true;
				GoToState(, 'PutGunBack');
			}
		}
	}

	function NotifyFiring()
	{
		RumbleVibrate(0.07, 0.75, 0.0);
		if (m_HOHAimUpsideDown)
			ePawn.BlendAnimOverCurrent('piphprspfr1', 1, ePawn.RClavicleBoneName);
		else
			ePawn.BlendAnimOverCurrent('piphstspfr1', 1, ePawn.RClavicleBoneName);
	}

PutGunBack:
	bInTransition = true;
	m_camera.SetMode(ECM_HOH);
	RestoreView(ePlayerView_Targeting);
	SheathWeapon('PipHStSpBg1', , true);
	FinishAnim(EPawn.ACTIONCHANNEL);
	ePawn.LoopAnimOnly('piphstalnt0');
	bInTransition = false;
	GoToState('s_HandOverHand', JumpLabelPrivate);

PutGunBackUpsideDown:
	bInTransition = true;
	m_camera.SetMode(ECM_HOHFU);
	RestoreView(ePlayerView_Targeting);
	SheathWeapon('PipHPrSpBg1', , true);
	FinishAnim(EPawn.ACTIONCHANNEL);
	ePawn.LoopAnimOnly('piphpralnt0');
	bInTransition = false;
	GoToState('s_HandOverHandFeetUp', JumpLabelPrivate);

TakeGunOut:
	JumpLabelPrivate = '';
	if (m_HOHAimUpsideDown)
	{
		DrawWeapon('PipHPrSpBg1', true, true);
	}
	else
		DrawWeapon('PipHStSpBg1', true, true);
	FinishAnim(EPawn.ACTIONCHANNEL);
	ChangeView(ePlayerView_Targeting);
	bInTransition = false;
}

state s_SBRopeClimb
{
	ignores Fire, ProcessSwitchCam;

	function BeginState()
	{
		DiscardPickup();
		Level.AddTotals(GST_numSBRopeClimb, 1);
		bInTransition = true;
		m_SMInTrans = false;
		m_GECanGetOut = true;
		m_didSpecialTrans = false;
		m_camera.SetMode(ECM_FSphere);
	}

	function EndState()
	{
		ePawn.bCollides = true; // anti-bug
		if (touchedSB != None)
		{
			touchedSB.UnStiffen();
			touchedSB.AttachPawn(ePawn, false);
			touchedSB = None;
		}
		bInTransition = false;
		m_SMInTrans = false;
		m_GECanGetOut = false;
		m_didSpecialTrans = false;
		ePawn.bCollideSB = true;
	}

	function PlayerMove(float DeltaTime)
	{
		local float ratioMove;

		CheckForLookAtInterest();
		PawnLookAt();

		if (ePawn.CollisionHeight != ePawn.StandHeight)
		{
			ePawn.bWantsToCrouch = false;
			ePawn.UnCrouch(false);
		}

		if (m_didSpecialTrans)
		{
			ePawn.Move(vect(0, 0, -60) * DeltaTime);
		}

		if (m_SMInTrans)
		{
			EPawn.wasRolled = true;
			m_SMTemp += DeltaTime;
			m_SMTemp = FClamp(m_SMTemp, 0.0, 0.3); // will sleep 0.3 seconds
			ratioMove = m_SMTemp / 0.3;
			ePawn.SetLocation(ratioMove * ePawn.m_locationEnd + (1.0 - ratioMove) * ePawn.m_locationStart);
			ePawn.SetRotation(InterpolateRotator(ratioMove, ePawn.m_orientationEnd, ePawn.m_orientationStart));
			return;
		}

		if (bDuckHold > 0 && m_GECanGetOut)
		{
			GoToState('s_PlayerJumping');
			return;
		}

		if (bInTransition)
			return;

		if (aForward > eGame.m_forwardGentle)
		{
			m_GEgoingUp = true;
			JumpLabel = 'RopeStNrUp0';
			GoToState(, 'Move');
		}
		else if (aForward < eGame.m_backwardGentle)
		{
			m_GEgoingUp = false;
			JumpLabel = 'RopeStNrDn0';
			GoToState(, 'Move');
		}
		else
		{
			ePawn.LoopAnimOnly('RopeStNrFd0', , 0.1);
		}
	}

Move:
	bInTransition = true;
	RumbleVibrate(10.0, 0.3, -0.2);
	if (!touchedSB.StepClimb(m_GEgoingUp))
		GotoState(, 'Out');
	ePawn.PlayAnimOnly(JumpLabel);
	FinishAnim();
	bInTransition = false;
	Stop;

Out:
	bInTransition = true;
	m_GECanGetOut = false;
	touchedSB.AttachPawn(ePawn, false);
	ePawn.bCollideSB = false;
	if (m_GEgoingUp)
	{
		ePawn.bCollides = false;
		EPawn.wasRolled = true;
		ePawn.SetPhysics(PHYS_Linear);
		ePawn.m_locationStart = ePawn.Location;
		ePawn.m_locationEnd = touchedSB.ToWorld(tmpVect(-24.0, 0, -193.0));
		ePawn.m_orientationStart = ePawn.Rotation;
		ePawn.m_orientationEnd = touchedSB.Rotation;
		m_SMInTrans = true;
		m_SMTemp = 0.0;
		Sleep(0.3);
		m_SMInTrans = false;
		ePawn.SetLocation(ePawn.m_locationEnd);
		ePawn.SetRotation(ePawn.m_orientationEnd);
		ePawn.PlayAnimOnly('RopeStNrOt0');
		ePawn.bCollides = true;
		RumbleVibrate(10.0, 0.3, -0.1);
	}
	else
	{
		m_didSpecialTrans = true;
		ePawn.PlayAnimOnly('RopeStNrOn0', , , true);
		RumbleVibrate(10.0, 0.3, -0.15);
	}
	touchedSB = None;
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	m_didSpecialTrans = false;
	ePawn.bCollideSB = true;
	ePawn.ForceWaitingPose(PHYS_Walking);
	m_GECanGetOut = true;
	bInTransition = false;
	GotoState('s_PlayerWalking');

In:
	bInTransition = true;
	m_GECanGetOut = false;
	touchedSB.Stiffen(m_GECanGoBackward);
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(600.0);
	RumbleVibrate(10.0, 0.3, -0.15);
	ePawn.PlayAnimOnly(JumpLabel, , 0.1);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	if (m_GECanGoBackward)
		RumbleVibrate(10.0, 0.3, -0.15);
	touchedSB.UnStiffen();
	touchedSB.AttachPawn(ePawn, true, m_GECanGoBackward);
	ePawn.PlayAnimOnly('RopeStNrFd0');
	ePawn.SetPhysics(PHYS_None);
	m_GECanGetOut = true;
	bInTransition = false;
	Stop;
}

// ----------------------------------------------------------------------
// state s_GrabbingNarrowLadder
// ----------------------------------------------------------------------
state s_GrabbingNarrowLadder extends s_GrabbingGE
{
	ignores Fire;

	function BeginState()
	{
		m_SMInTrans = false;
		ePawn.SetPhysics(PHYS_Linear);
//		ePawn.bWantsToCrouch = false;
		KillPawnSpeed();
		Super.BeginState();
	}

	function EndState()
	{
		if (bInTransition)
		{
			m_camera.StopFixeTarget();
			bInTransition = false;
		}
		m_LastNLPipeTime = Level.TimeSeconds;
	}

	function PlayerMove(float deltaTime)
	{
		if (m_SMInTrans && IsPushingFull() && ((m_EnterDir dot GetPushingDir()) < -0.7))
		{
			bIntransition = false;
			m_SMInTrans = false;
			GotoState(, 'OutFast');
		}
		CheckTranJump();
	}

OutFast:
	ePawn.PlayAnimOnly('LaddStAlIOR', , , true, true);
	FinishAnim();
	ePawn.ForceWaitingPose(PHYS_NONE, true, -1, -1, -1);
	bIntransition = false;
	GoToState('s_PlayerWalking');

FromUnder:
	bInTransition = true;
	ePawn.bWantsToCrouch = false;
	ePawn.m_currentHand = CHLEFT;
	MoveToDestination(ArrivalSpeedApprox(1.0));
	RumbleShake(1.0, 0.25, -0.7);
	m_camera.SetFixeTarget(ePawn.Location + vect(0.0, 0.0, 193.0), 193.0 / ePawn.GetAnimTime('LaddStAlUp0'));
	ePawn.PlayAnimOnly('LaddStAlUp0', , 0.2);
	FinishAnim();
	m_camera.StopFixeTarget();
	ePawn.PlayNarrowLadderWait(0.0);
	ePawn.Move(ePawn.ToWorldDir(vect(0.0, 0.0, 193.0)));
	if (CalculateLadderDestination())
		ePawn.m_topClimbing = true;
	MoveToDestination(ArrivalSpeedApprox(1.0));
	bInTransition = false;
	GoToState('s_NarrowLadder');

FromTop:
	bInTransition = true;
	if (ePawn.bIsCrouched)
		MoveToDestination(ArrivalSpeedApprox(1.0), true, ePawn.AWalkCrouch);
	else
		MoveToDestination(ArrivalSpeedApprox(1.0), true, ePawn.AWalk);
	ePawn.m_locationEnd = ePawn.m_geoTopPoint;
	ePawn.m_locationEnd += (ePawn.m_geoNormal * (ePawn.CollisionRadius + 2.0));
	ePawn.m_locationEnd.Z -= (2.0 + ePawn.m_NarrowLadderArmsZone.Z);
	m_camera.SetFixeTarget(ePawn.m_locationEnd, VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime(ePawn.ANLInTop), , ePawn.StandHeight);
	ePawn.PlayNarrowLadderInTop();
	FinishAnim();
	if (ePawn.bIsCrouched)
		ePawn.m_locationEnd.Z -= (ePawn.StandHeight - ePawn.CrouchHeight);
	ePawn.SetLocation(ePawn.m_locationEnd);
	ePawn.SetRotation(ePawn.Rotation + rot(0, 32768, 0));
	ePawn.UnCrouch(false);
	FlipCameraLocalTarget();
	ePawn.m_currentHand = CHNONE;
	ePawn.m_topHanging = true;
	ePawn.m_topClimbing = true;
	ePawn.PlayNarrowLadderWait(0.0);
	m_camera.StopFixeTarget();
	CalculateLadderDestination();
	MoveToDestination(ArrivalSpeedApprox(1.0));
	bInTransition = false;
	GoToState('s_NarrowLadder');

FromAir:
	bInTransition = true;
	ePawn.bWantsToCrouch = false;
	ePawn.m_currentHand = CHNONE;
	ePawn.PlayAnimOnly('LaddStAlbg0', 1.35, 0.1);
	MoveToDestination(ArrivalSpeedApprox(1.35));
	RumbleShake(1.0, 0.25, -0.7);
	FinishAnim();
	if (CalculateLadderDestination())
	{
		ePawn.m_topClimbing = true;
		ePawn.m_topHanging = true;
	}
	MoveToDestination(ArrivalSpeedApprox(1.0));
	bInTransition = false;
	GoToState('s_NarrowLadder');

FromGround:
	bInTransition = true;
	ePawn.bWantsToCrouch = false;
	ePawn.m_currentHand = CHLEFT;
	MoveToDestination(ArrivalSpeedApprox(1.0));
	ePawn.PlayAnimOnly('LaddStAlIOR', , 0.1, /*bwd*/, /*cont*/, /*noreset*/, true);
	m_SMInTrans = true;
	FinishAnim();
	m_SMInTrans = false;
	ePawn.PlayNarrowLadderWait(0.0);
	if (CalculateLadderDestination())
		ePawn.m_topClimbing = true;
	MoveToDestination(ArrivalSpeedApprox(1.0));
	bInTransition = false;
	GoToState('s_NarrowLadder');

FromLedge:
	bCrouchInteruptible = true;
	ePawn.bWantsToCrouch = false;
	ePawn.MirrorAnim(ePawn.m_currentHand == CHLEFT);
	ePawn.PlayAnimOnly('LaddStLgBuR', , 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	ePawn.SetNarrowLadderZones();
	FinishAnim();
	ePawn.MirrorAnim(false);
	ePawn.m_currentHand = CHNONE;
	ePawn.PlayNarrowLadderWait(0.0);
	ePawn.SetPhysics(PHYS_Linear);
	CalculateLadderDestination();
	ePawn.m_topClimbing = true;
	ePawn.m_topHanging = true;
	bInTransition = false;
	bCrouchInteruptible = false;
	GoToState('s_NarrowLadder');
}


// ----------------------------------------------------------------------
// state s_NarrowLadder
// ----------------------------------------------------------------------
state s_NarrowLadder
{
	ignores Fire, ProcessSwitchCam, GotoStateSafe;

	function BeginState()
	{
		Level.AddTotals(GST_numLadder, 1);
		ePawn.SetNarrowLadderZones();
		m_SMInTrans = false;
		m_camera.SetMode(ECM_HSphere);

		//mouseWheelFactorEnabled = false;
	}

	function EndState()
	{
		if (m_camera.m_fixedTarget)
			m_camera.StopFixeTarget();
		m_SMInTrans = false;
		bInTransition = false;
		ePawn.ResetZones();
		KillPawnSpeed();
		m_LastNLPipeTime = Level.TimeSeconds;
		ePawn.MirrorAnim(false);
		m_camera.StopFixeRotation();
		m_LookatDesiredState = ELOOK_Normal;

		//mouseWheelFactorEnabled = true;
	}

	event NoGE()
	{
		if (m_SMInTrans)
			return;
		GoToState('s_PlayerJumping');
		ResetClimbFlags();
	}

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		if (!m_SMInTrans)
		{
			GoToState(, 'OutBottom');
			ResetClimbFlags();
		}
		return true;
	}

	function MakeGoDown()
	{
		if (ePawn.FastPointCheck(ePawn.Location + vect(0, 0, -10.0), ePawn.GetExtent(), ETT_AsPlayer, false))
		{
			if (aForward < eGame.m_backwardFull && // wants to slide
				!ePawn.m_topHanging &&
				!ePawn.m_topClimbing &&
				m_GECanSlide)
			{
				// use a timer for delay
				// We are not at the top and pulling hard, let's slide...
				ePawn.Acceleration.Z = eGame.m_NLDownwardSpeed;

				//LPS: First key down should let Sam go down one step.
				//     Afterwards if key is still pressed we start sliding
				if (bInTransition)
				{
					GoToState('s_NarrowLadderSlideDown');
				}
				else
				{
					// Play a little anim for one loop
					GoToState(, 'GoDown');
				}
			}
			else
			{
				ePawn.Acceleration.Z = eGame.m_NLDownwardSpeed;
				// Play a little anim for one loop
				GoToState(, 'GoDown');
			}
		}
		else
			GoToState(, 'OutBottom');
	}

	function MakeGoUp()
	{
		ePawn.Acceleration.Z = eGame.m_NLUpwardSpeed;
		// Play a little anim for one loop
		GoToState(, 'GoUp');
	}

	function PlayerMove(float DeltaTime)
	{
		local vector localSpeed, locationEnd;
		local vector HitLocation, HitNormal;

		// Possible that Interaction is a pick lock in ladder
		// So process input to Interaction
		if (Interaction != None)
			Interaction.ProcessAxis(self, aForward, aStrafe, aTurn, aLookUp);

		if (m_SMInTrans)
			return;

		if (!bInTransition && m_PType > 0 && ePawn.m_topHanging && ePawn.m_topClimbing)
		{
			if (m_PType == 1)
			{
				if ((aStrafe > eGame.m_rightGentle) && CheckLedgeTrans(true))
				{
					ePawn.m_currentHand = CHRIGHT;
					JumpLabel = 'LaddStLgEuR';
					ResetClimbFlags();
					GoToState('s_GrabbingLedge', 'FromLadder');
				}
				else if ((aStrafe < eGame.m_leftGentle) && CheckLedgeTrans(false))
				{
					ePawn.m_currentHand = CHLEFT;
					JumpLabel = 'LaddStLgEuR';
					ResetClimbFlags();
					GoToState('s_GrabbingLedge', 'FromLadder');
				}
			}
			else if (m_PType == 2)
			{
				if (aForward > eGame.m_forwardFull)
				{
					ePawn.MirrorAnim(false);
					ResetClimbFlags();
					JumpLabel = 'LaddStZpEuR';
					GoToState('s_GrabbingZipLine', 'FromLadder');
				}
			}
		}

		CheckForLookAtInterest();
		PawnLookAt();

		// Prevent anything in transition - pick lock
		if (bInTransition)
			return;

		if ((bDuckHold > 0) && ((OpticCable == None) || (OpticCable.GetStateName() != 's_Sneaking')))
		{
			DuckRelease();
		}
		else if (aForward > eGame.m_forwardGentle)
		{
			if (Level.bMultiplayerMap)
			{
				// make sure your teammate is not there
				if (EPawn(ePawn.Trace(HitLocation, HitNormal, EPawn.ToWorld(vect(0, 0, 148)),
								EPawn.ToWorld(Vect(0, 0, 88)), , , ETT_AsPlayer, false)) == None)
				{
					MakeGoUp();
				}
				else
				{
					ePawn.PlayNarrowLadderWait(0.2);
					ePawn.Acceleration = vect(0, 0, 0);
				}
			}
			else
				MakeGoUp();
		}
		else if (aForward < eGame.m_backwardGentle && m_GECanGoBackward)
		{
			if (Level.bMultiplayerMap)
			{
				// make sure your teammate is not there
				if (EPawn(ePawn.Trace(HitLocation, HitNormal, EPawn.ToWorld(tmpVect(0, 0, -148)),
								EPawn.ToWorld(tmpVect(0, 0, -88)), , , ETT_AsPlayer, false)) == None)
				{
					MakeGoDown();
				}
				else
				{
					ePawn.PlayNarrowLadderWait(0.2);
					ePawn.Acceleration = vect(0, 0, 0);
				}
			}
			else
				MakeGoDown();
		}
		else
		{
			// anti-bug for 04_penthouse, dont remove
			ePawn.Move(vect(0, 0, 1));
			ePawn.Move(vect(0, 0, -1));
			ePawn.PlayNarrowLadderWait(0.2);
			ePawn.Acceleration = vect(0, 0, 0);
		}
	}

	// Trap pick lock interaction stuff
	function ProcessOpsat()
	{
		// No opsat in trap interaction
		if (Interaction == None)
			Global.ProcessOpsat();
	}
	function bool CanInteract()
	{
		return true;
	}
	function bool CanAddInteract(EInteractObject IntObj)
	{
		return (IntObj.class.name == 'ETrapInteraction' && ePawn.m_topHanging && ePawn.m_topClimbing && !bInTransition);
	}
	function ReturnFromInteraction()
	{
		bInTransition = false;
	}
	event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		returnValue = Super.KeyEvent(Key, Action, Delta, iKey);

		// Prevent
		if (Interaction != None && Level.Pauser == None)
			returnValue = Interaction.KeyEvent(Key, Action, Delta, iKey);

		return returnValue;
	}

OpenTrap:
	bInTransition = true;
	m_LookatDesiredState = ELOOK_Normal;
	m_camera.SetFixeRotation(ePawn.Rotation + rot(0, 8192, 0));
	ePawn.PlayAnimOnly('LaddStAlOp0');
	Sleep(0.5);
	Interaction.Interact(self);
	Sleep(0.5);
	Interaction.PostInteract(self);
	FinishAnim();
	m_camera.StopFixeRotation();
	bInTransition = false;
	Stop;

PickTrap:
	bInTransition = true;
	m_LookatDesiredState = ELOOK_Normal;
	Stop;

OpticTrap:
	bInTransition = true;
	m_LookatDesiredState = ELOOK_Normal;
	if (OpticCable == None)
		OpticCable = EPawn.FullInventory.GetItemByClass('EOpticCable');
	OpticCable.GotoState('s_Sneaking');
	Stop;

GoUp:
	bInTransition = true;
	m_LookatDesiredState = ELOOK_Normal;
	if (ePawn.m_topHanging)
	{
		ePawn.m_locationEnd = ePawn.ToWorld(ePawn.m_NLOutTopAnimOffset);
		if (CanGetOutTopLadder())
		{
			// Already at most top, get out
			ResetClimbFlags();
			GoToState(, 'OutTop');
		}
		else
		{
			KillPawnSpeed();
		}
	}
	else
	{
		if (ePawn.m_topClimbing)
		{
			// At the top with one hand, get both hands at top
			KillPawnSpeed();
			ePawn.PlayNarrowLadderTopUp(1.0);
			FinishAnim();

			// Find justified position and move there
			CalculateLadderDestination();
			if (ePawn.FastPointCheck(ePawn.m_locationEnd, ePawn.GetExtent(), ETT_AsPlayer, false))
				MoveToDestination(ArrivalSpeedApprox(1.0));
			ePawn.m_topHanging = true;
		}
		else
		{
			// just go up 2 bars
			m_LookatDesiredState = ELOOK_LookDir;
			m_LookAtSubState = LOOKAT_Lookup;
			ePawn.PlayNarrowLadderUp(Abs(ePawn.Acceleration.Z / eGame.m_NLUpwardSpeed));
			FinishAnim();

			// Find justified position and move there
			if (CalculateLadderDestination())
				ePawn.m_topClimbing = true;
			if (ePawn.FastPointCheck(ePawn.m_locationEnd, ePawn.GetExtent(), ETT_AsPlayer, false))
			{
				ePawn.SetLocation(ePawn.m_locationEnd);
				if (aForward > eGame.m_forwardGentle)
					MakeGoUp();
				else
					KillPawnSpeed();
			}
		}
	}
	bInTransition = false;
	Stop;

GoDown:
	bInTransition = true;
	m_LookatDesiredState = ELOOK_Normal;
	if (!ePawn.FastPointCheck(ePawn.Location + vect(0, 0, -10.0), ePawn.GetExtent(), ETT_AsPlayer, false))
	{
		bInTransition = false;
		GoToState(, 'OutBottom');
	}
	if (ePawn.m_topHanging)
	{
		ePawn.m_topHanging = false;
		KillPawnSpeed();
		ePawn.PlayAnimOnly('laddstaleur', , , true);
		ePawn.m_currentHand = CHLEFT;
		ePawn.m_topClimbing = true;
	}
	else
	{
		m_LookatDesiredState = ELOOK_LookDir;
		m_LookAtSubState = LOOKAT_LookDown;
		if (ePawn.PlayNarrowLadderDown(Abs(ePawn.Acceleration.Z / eGame.m_NLDownwardSpeed)))
			KillPawnSpeed();
		ePawn.m_topClimbing = false;
	}
	FinishAnim();

	// Find justified position and move there
	CalculateLadderDestination();
	if (ePawn.FastPointCheck(ePawn.m_locationEnd, ePawn.GetExtent(), ETT_AsPlayer, false))
	{
		ePawn.SetLocation(ePawn.m_locationEnd);
		if (aForward < eGame.m_backwardGentle && m_GECanGoBackward)
			MakeGoDown();
		else
			KillPawnSpeed();
	}
	bInTransition = false;
	Stop;

OutBottom:
	m_SMInTrans = true;
	m_LookatDesiredState = ELOOK_Normal;
	m_camera.SetMode(ECM_Walking);
	ePawn.PlayNarrowLadderOutBottom();
	FinishAnim(0);
	ePawn.MirrorAnim(false);
	//	SetupOutHalfTurn();
	//	MoveToDestination(100.0, true);
	m_SMInTrans = false;
	//	GoToState('s_Turn180', 'ForceTurn180');
	ePawn.ForceWaitingPose(PHYS_None, true, -1, -1, -1);
	ResetClimbFlags();
	GoToState('s_PlayerWalking');

Adjust:
	bInTransition = true;
	m_LookatDesiredState = ELOOK_Normal;
	CalculateLadderDestination();
	KillPawnSpeed();
	if (ePawn.m_locationEnd.Z > ePawn.Location.Z && m_GECanGoBackward)
		ePawn.m_locationEnd.Z -= eGame.m_NLStepSize * 2.0;
	if (ePawn.FastPointCheck(ePawn.m_locationEnd, ePawn.GetExtent(), ETT_AsPlayer, false))
	{
		if (m_GECanGoBackward)
			MoveToDestination(ArrivalSpeedApprox(1.0));
		else
			MoveToDestination(100.0);
	}
	ePawn.m_currentHand = CHNONE;
	bInTransition = false;
	Stop;

OutTop:
	m_SMInTrans = true;
	m_LookatDesiredState = ELOOK_Normal;
	KillPawnSpeed();
	RumbleVibrate(10.0, 0.3, -0.15);
	m_camera.SetMode(ECM_Walking);
	ePawn.m_locationEnd = ePawn.ToWorld(ePawn.m_NLOutTopAnimOffset);
	m_EnterDir = ePAwn.Location;
	m_EnterDir.Z = ePawn.m_locationEnd.Z;
	m_camera.SetFixeTarget(m_EnterDir, (VSize(ePawn.m_locationEnd - ePawn.Location) + VSize(m_EnterDir - ePawn.m_locationEnd)) / ePawn.GetAnimTime('laddstaleu0'), ePawn.m_locationEnd, ePawn.CrouchHeight);
	ePawn.PlayAnimOnly('laddstaleu0');
	FinishAnim();
	ePawn.Crouch(false);
	ePawn.bWantsToCrouch = true;
	if (ePawn.FastPointCheck(ePawn.m_locationEnd, ePawn.GetCrouchExtent(), ETT_AsPlayer, false))
		ePawn.SetLocation(ePawn.m_locationEnd);
	else
	{
		ePawn.SetLocation(ePawn.m_locationEnd + vect(0, 0, 15));
		ePawn.Move(vect(0, 0, -15));
	}
	epawn.ResetRootBone();
	ePawn.ForceWaitingPose(PHYS_Linear, true, -1, -1, -1);
	m_camera.StopFixeTarget();
	m_SMInTrans = false;
	GoToState('s_PlayerWalking');
}

state s_SlideDownBase
{
	Ignores ProcessSwitchCam, GotoStateSafe;

	function BeginState()
	{
		RumbleShake(100.0, 0.15, 0.0); // shake long time
		bInTransition = false;
		m_camera.SetMode(ECM_HSphere);
	}

	function EndState()
	{
		RumbleShake(10.0, 0.0, -0.5); // fade out shake
		bInTransition = false;
		ePawn.ResetZones();
		m_LastNLPipeTime = Level.TimeSeconds;
	}

	event NoGE()
	{
		if (bInTransition)
			return;
		GoToState('s_PlayerJumping');
	}

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		GoToState(, 'landed');
		return true;
	}

landed:
	bInTransition = true;
	if (ePawn.PlayNLPLand(bDuck > 0, m_SMTemp))
		FinishAnim();
	else
		Sleep(0.15);
	bInTransition = false;
	GoToState('s_PlayerWalking');
}

state s_NarrowLadderSlideDown extends s_SlideDownBase
{
	ignores Fire;
	function BeginState()
	{
		Super.BeginState();
		ePawn.SetNarrowLadderZones();
		ePawn.PlaySound(Sound'FisherFoley.Play_FisherSlideLadder', SLOT_SFX, 0.0f, FADE_LINEAR, 30.0f, false);
		ePawn.MakeNoise(GetSoundRad(30.0f), AI_HEAR_QUIET_FOOTSTEP, ePawn.Location, ePawn);

		//mouseWheelFactorEnabled = false;
	}

	function EndState()
	{
		Super.EndState();
		ePawn.StopSound(Sound'FisherFoley.Play_FisherSlideLadder');
		m_LookatDesiredState = ELOOK_Normal;

		//mouseWheelFactorEnabled = true;
	}

	event bool NarrowLadder(vector locationEnd, rotator orientationEnd, int NLType)
	{
		ePawn.SetLocation(locationEnd);
		ePawn.SetRotation(orientationEnd);
		if (!bInTransition && !m_GECanGoBackward)
		{
			KillPawnSpeed();
			bInTransition = true;
			GotoState(, 'GoBack');
		}
		return false;
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, localSpeed;
		local vector HitLocation, HitNormal;

		GetAxes(ePawn.Rotation, X, Y, Z);
		CheckForLookAtInterest();
		PawnLookAt();

		m_SMTemp = ePawn.Acceleration.Z;

		if (bInTransition)
		{
			return;
		}
		else if (bDuckHold > 0)
		{
			DuckRelease();
		}
		else if (aForward < eGame.m_backwardFull)
		{
			// Acceleration
			ePawn.Velocity.Z = FMax(ePawn.Velocity.Z - (eGame.m_NLSlideDownInertia * DeltaTime),
				-eGame.m_NLSlideDownMaxSpeed);
			ePawn.Acceleration = Z * ePawn.Velocity.Z;
		}
		else
		{
			// Deceleration
			ePawn.Velocity.Z += (eGame.m_NLSlideDownInertia * DeltaTime);
			ePawn.Acceleration = Z * ePawn.Velocity.Z;

			if (ePawn.Velocity.Z > -eGame.m_NLSlideDownMinSpeed)
				GoToState(, 'GoBack');
		}

		if (Level.bMultiplayerMap)
		{
			// make sure your teammate is not there
			if (EPawn(ePawn.Trace(HitLocation, HitNormal, EPawn.ToWorld(vect(0, 0, -148)),
							EPawn.ToWorld(Vect(0, 0, -88)), , , ETT_AsPlayer, false)) != None)
			{
				GoToState(, 'GoBack');
			}
		}
	}

begin:
	ePawn.PlayNarrowLadderSlideDown(0.2);
	m_LookatDesiredState = ELOOK_LookDir;
	m_LookAtSubState = LOOKAT_LookDown;
	Stop;

GoBack:
	bInTransition = true;
	ePawn.PlayNarrowLadderWait(0.2);
	Sleep(0.2);
	bInTransition = false;
	GoToState('s_NarrowLadder', 'Adjust');
}

// ----------------------------------------------------------------------
// state s_GrabbingPipe
// ----------------------------------------------------------------------
state s_GrabbingPipe extends s_GrabbingGE
{
	ignores Fire;

	function BeginState()
	{
		bCrouchInteruptible = false;
		m_SMInTrans = false;
		bInTransition = true;
		ePawn.SetPhysics(PHYS_Linear);
		ePawn.bWantsToCrouch = false;
		ePawn.Acceleration = vect(0.0, 0.0, 0.0);
		Super.BeginState();
	}

	function EndState()
	{
		if (m_camera.m_fixedTarget)
			m_camera.StopFixeTarget();
		bInTransition = false;
		m_didSpecialTrans = false;
		m_LastNLPipeTime = Level.TimeSeconds;
	}

	function PlayerMove(float deltaTime)
	{
		if (m_SMInTrans && IsPushingFull() && ((m_EnterDir dot GetPushingDir()) < -0.7))
		{
			bIntransition = false;
			m_SMInTrans = false;
			GotoState(, 'OutFast');
		}
		CheckTranJump();
	}

OutFast:
	ePawn.PlayAnimOnly('pipvstalior', , , true, true);
	FinishAnim();
	bIntransition = false;
	GoToState('s_PlayerWalking');

FromTop:
	// We detected the pipe from above
	MoveToDestination(ArrivalSpeedApprox(1.0));
	ePawn.m_locationEnd = ePawn.m_geoTopPoint;
	ePawn.m_locationEnd += (ePawn.m_geoNormal * (ePawn.CollisionRadius + 2.0));
	ePawn.m_locationEnd.Z -= (-1.0 + ePawn.m_PipeArmsZone.Z);
	m_camera.SetFixeTarget(ePawn.m_locationEnd, VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime('pipvstalbur'));
	ePawn.PlayPipe('pipvstalbur', 1.0);
	FinishAnim();
	ePawn.SetLocation(ePawn.m_locationEnd);
	ePawn.SetRotation(ePawn.Rotation + rot(0, 32768, 0));
	FlipCameraLocalTarget();
	ePawn.PlayPipe('pipvstalntr', 1.0, , , true);
	// We are at the top
	CalculatePipeDestination();
	MoveToDestination(ArrivalSpeedApprox(1.0));
	m_camera.StopFixeTarget();
	GoToState('s_Pipe');

FromAir:
	ePawn.m_currentHand = CHRIGHT;
	ePawn.PlayAnimOnly('PipVStAlbg0', 1.0, 0.15);
	MoveToDestination(ArrivalSpeedApprox(1.3));
	RumbleShake(1.0, 0.25, -0.7);
	FinishAnim(0);
	GoToState('s_Pipe');

FromGround:
	ePawn.m_currentHand = CHLEFT;
	MoveToDestination(ArrivalSpeedApprox(1.0));
	ePawn.PlayPipe('pipvstalior', 1.0, 0.1, , true);
	m_SMInTrans = true;
	FinishAnim();
	m_SMInTrans = false;
	GoToState('s_Pipe');

FromHOH:
	ePawn.m_currentHand = CHRIGHT;
	m_camera.SetFixeTarget(ePawn.ToWorld(vect(0.0, 0.0, 22.0)), 22.0 / ePawn.GetAnimTime('PipHStAlBV0'));
	ePawn.PlayAnimOnly('PipHStAlBV0', , 0.1);
	FinishAnim(0);
	m_camera.StopFixeTarget();
	ePawn.Move(vect(0, 0, 22.0));
	ePawn.PlayPipe('pipvstalntr', 1.0, , , true);
	GoToState('s_Pipe');

FromLedge:
	bCrouchInteruptible = true;
	ePawn.MirrorAnim(ePawn.m_currentHand == CHRIGHT);
	ePawn.PlayAnimOnly('PipVStLgBur', , 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	ePawn.MirrorAnim(false);
	FlipUpperHand();
	ePawn.PlayPipe('pipvstalntr', 1.0, , , true);
	ePawn.SetPhysics(PHYS_Linear);
	bCrouchInteruptible = false;
	GoToState('s_Pipe');

FromHOHUnder:
	bCrouchInteruptible = true;
	ePawn.MirrorAnim(false);
	ePawn.PlayAnimOnly('PipHStAlBu0', , 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	ePawn.m_currentHand = CHRIGHT;
	ePawn.PlayPipe('pipvstalntr', 1.0, , , true);
	ePawn.SetPhysics(PHYS_Linear);
	bCrouchInteruptible = false;
	GoToState('s_Pipe');
}

// ----------------------------------------------------------------------
// state s_Pipe
// ----------------------------------------------------------------------
state s_Pipe
{
	Ignores Fire, ProcessSwitchCam, GotoStateSafe;

	function BeginState()
	{
		Level.AddTotals(GST_numPipe, 1);
		m_SMInTrans = false;
		ePawn.SetPipeZones();
		m_camera.SetMode(ECM_HSphere);

		//mouseWheelFactorEnabled = false;
	}

	function EndState()
	{
		if (m_camera.m_fixedTarget)
			m_camera.StopFixeTarget();
		bInTransition = false;
		m_SMInTrans = false;
		ePawn.ResetZones();
		KillPawnSpeed();
		m_LastNLPipeTime = Level.TimeSeconds;
		ElapsedActionTime = 0.0f;
		ePawn.MirrorAnim(false);
		if (bIsPlaying)
		{
			if (!Level.bMultiplayerMap)
			{
				ePawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Tired', SLOT_Barks);
				ePawn.PlaySound(Sound'FisherVoice.Stop_Sq_FisherBreathLong', SLOT_SFX);
			}
			else
			{
				ePawn.PlaySound(Sound'FisherVoice.Stop_CO_LongBreath', SLOT_SFX);
			}
			bIsPlaying = false;
		}

		//mouseWheelFactorEnabled = true;
	}

	event PipeVToPipeH(float locationEndZ)
	{
		m_SMTemp = locationEndZ;
		GoToState('s_GrabbingHandOverHand', 'FromPipeTop');
	}

	event NoGE()
	{
		if (bInTransition)
			return;

		GoToState('s_PlayerJumping');
	}

	event bool Pipe(vector locationEnd, rotator orientationEnd)
	{
		if (!m_SMInTrans && VSize(locationEnd - ePawn.Location) > 0.01)
		{
			ePawn.SetLocation(locationEnd);
			ePawn.SetRotation(orientationEnd);
		}
		return false;
	}

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		if (!m_SMInTrans)
		{
			GoToState(, 'OutBottom');
			ResetClimbFlags();
		}
		return true;
	}

	function PlayerTick(float deltaTime)
	{
		Super.PlayerTick(DeltaTime);

		HandleBreathSounds(deltaTime);
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, localSpeed, preferedCheckLocation, otherCheckLocation, revOffset, HitLocation, HitNormal;
		local bool canGoUp;
		local int outTopResult;

		if (m_SMInTrans)
			return;

		if (m_PType == 3 && VSize(ePawn.m_geoTopPoint - ePawn.ToWorld(ePawn.m_CurrentArmsZone)) < 1.0)
		{
			if ((aStrafe > eGame.m_rightGentle) && CheckLedgeTrans(true))
			{
				ePawn.m_currentHand = CHRIGHT;
				JumpLabel = 'PipVStLgEur';
				GoToState('s_GrabbingLedge', 'FromPipe');
			}
			else if ((aStrafe < eGame.m_leftGentle) && CheckLedgeTrans(false))
			{
				ePawn.m_currentHand = CHLEFT;
				JumpLabel = 'PipVStLgEur';
				GoToState('s_GrabbingLedge', 'FromPipe');
			}
		}

		canGoUp = true;

		GetAxes(ePawn.Rotation, X, Y, Z);
		CheckForLookAtInterest();
		PawnLookAt();

		if (CalculatePipeDestination() && aForward > eGame.m_forwardGentle)
		{
			revOffset = ePawn.m_POutTopAnimOffset;
			revOffset.Y = -revOffset.Y;
			if (ePawn.m_currentHand == CHRIGHT)
			{
				preferedCheckLocation = ePawn.ToWorld(ePawn.m_POutTopAnimOffset);
				otherCheckLocation = ePawn.ToWorld(revOffset);
			}
			else
			{
				preferedCheckLocation = ePawn.ToWorld(revOffset);
				otherCheckLocation = ePawn.ToWorld(ePawn.m_POutTopAnimOffset);
			}

			outTopResult = CanGetOutTopPipe(preferedCheckLocation, otherCheckLocation);
			if (outTopResult == 1)
			{
				GoToState(, 'OutTopNormal');
				return;
			}
			else if (outTopResult == 2)
			{
				GoToState(, 'OutTopReverse');
				return;
			}
			else
			{
				if (m_PType > 0)
				{
					if (m_PType == 1)
						GoToState('s_GrabbingHandOverHand', 'FromPipe');
					else if (m_PType == 2)
					{
						JumpLabel = 'PipVStZpEuR';
						GoToState('s_GrabbingZipLine', 'FromPipe');
					}
					return;
				}
				canGoUp = false;
			}
			ePawn.Acceleration = vect(0, 0, 0);
		}

		if (bDuckHold > 0)
		{
			DuckRelease();
		}
		else if (bInTransition)
		{
			if (!m_GECanGoBackward && ePawn.Acceleration.Z < 0.0)
				KillPawnSpeed();
			return;
		}
		else if (aForward > eGame.m_forwardGentle && canGoUp)
		{
			// make sure the other player is not in the way
			if (Level.bMultiplayerMap)
			{
				if (EPawn(ePawn.Trace(HitLocation, HitNormal, EPawn.ToWorld(vect(0, 0, 148)),
								EPawn.ToWorld(Vect(0, 0, 88)), , , ETT_AsPlayer, false)) != None)
				{
					ePawn.PlayPipe('pipvstalntr', 1.0, , , true);
					ePawn.Acceleration = vect(0, 0, 0);
					return;
				}

			}

			ePawn.Acceleration = Z * eGame.m_PUpwardSpeed;
			ePawn.PlayPipe('pipvstalupr', VSize(ePawn.Acceleration) / eGame.m_PUpwardSpeed, 0.03, , , true);
			GoToState('s_Pipe', 'Move');
			bInTransition = true;
		}

		else if ((aForward < eGame.m_backwardFull) &&
			m_GECanSlide &&
			m_GECanGoBackward &&
			ePawn.FastPointCheck(ePawn.Location - vect(0, 0, 20.0), ePawn.GetExtent(), ETT_AsPlayer, false))
		{
			// We are not at the top and pulling hard, let's slide...
			ePawn.Acceleration = Z * eGame.m_PDownwardSpeed;
			GoToState('s_PipeSlideDown');
		}
		else if (aForward < eGame.m_backwardGentle &&
			m_GECanGoBackward)
		{
			if (ePawn.FastPointCheck(ePawn.Location + vect(0, 0, -10.0), ePawn.GetExtent(), ETT_AsPlayer, false))
			{
				// make sure the other player is not in the way
				if (Level.bMultiplayerMap)
				{
					if (EPawn(ePawn.Trace(HitLocation, HitNormal, EPawn.ToWorld(vect(0, 0, -148)),
									EPawn.ToWorld(Vect(0, 0, -88)), , , ETT_AsPlayer, false)) != None)
					{
						ePawn.PlayPipe('pipvstalntr', 1.0, , , true);
						ePawn.Acceleration = vect(0, 0, 0);
						return;
					}

				}

				ePawn.Acceleration = Z * eGame.m_PDownwardSpeed;
				ePawn.PlayPipe('pipvstalupr', 1.0, 0.03, true, , , true);
				GoToState(, 'Move');
				bInTransition = true;
			}
			else
			{
				GoToState(, 'OutBottom');
			}
		}
		else
		{
			ePawn.PlayPipe('pipvstalntr', 1.0, , , true);
			ePawn.Acceleration = vect(0, 0, 0);
		}
	}

Begin:
	Stop;

OutBottom:
	m_camera.SetMode(ECM_Walking);
	bInTransition = true;
	m_SMInTrans = true;
	ePawn.PlayPipeOutBottom();
	FinishAnim(0);
	//	SetupOutHalfTurn();
	//	MoveToDestination(100.0, true);
	bInTransition = false;
	m_SMInTrans = false;
	//	GoToState('s_Turn180', 'ForceTurn180');
	ePawn.ForceWaitingPose(PHYS_Walking, false, -1, 0.15, -1);
//	epawn.ResetToIdlePose(/*0.41f*/, 0.15f);
	GoToState('s_PlayerWalking');

Move:
	FinishAnim();
	if (CalculatePipeDestination() && ePawn.FastPointCheck(ePawn.m_locationEnd, ePawn.GetExtent(), ETT_AsPlayer, false))
		MoveToDestination(ArrivalSpeedApprox(1.0));
	KillPawnSpeed();
	bInTransition = false;
	Stop;

Adjust:
	bInTransition = true;
	CalculatePipeDestination();
	if (ePawn.FastPointCheck(ePawn.m_locationEnd, ePawn.GetExtent(), ETT_AsPlayer, true))
		MoveToDestination(ArrivalSpeedApprox(1.0));
	bInTransition = false;
	Stop;

OutTopReverse:
	bInTransition = true;
	m_SMInTrans = true;
	FlipUpperHand();

OutTopNormal:
	m_camera.SetMode(ECM_Walking);
	bInTransition = true;
	m_SMInTrans = true;
	ePawn.m_locationEnd = ePawn.m_geoTopPoint + (ePawn.m_geoNormal * ePawn.m_PipeArmsZone.X);
	ePawn.m_locationEnd.Z -= ePawn.m_PipeArmsZone.Z;
	ePawn.m_locationStart = ePawn.Location;
	ePawn.m_orientationStart = ePawn.Rotation;
	ePawn.m_orientationEnd = ePawn.Rotation;
	if (ePawn.FastPointCheck(ePawn.m_locationEnd, ePawn.GetExtent(), ETT_AsPlayer, false))
		MoveToDestination(ArrivalSpeedApprox(1.0));
	if (ePawn.m_currentHand == CHRIGHT)
		ePawn.m_locationEnd = ePawn.ToWorld(ePawn.m_POutTopAnimOffset);
	else
	{
		ePawn.m_locationEnd = ePawn.m_POutTopAnimOffset;
		ePawn.m_locationEnd.Y = -ePawn.m_locationEnd.Y;
		ePawn.m_locationEnd = ePawn.ToWorld(ePawn.m_locationEnd);
	}
	m_camera.SetFixeTarget(ePawn.m_locationEnd, VSize(ePawn.m_POutTopAnimOffset) / ePawn.GetAnimTime('pipvstaleur'));
	ePawn.PlayPipe('pipvstaleur', 1.0);
	FinishAnim();
	ePawn.SetLocation(ePawn.m_locationEnd);
	ePawn.MirrorAnim(false);
	epawn.ResetRootBone();
	ePawn.ForceWaitingPose(PHYS_Linear);
	m_camera.StopFixeTarget();
	m_SMInTrans = false;
	bInTransition = false;
	GoToState('s_PlayerWalking');
}

state s_PipeSlideDown extends s_SlideDownBase
{
	ignores Fire;

	function BeginState()
	{
		Super.BeginState();
		ePawn.SetPipeZones();
		ePawn.PlaySound(Sound'FisherFoley.Play_FisherSlideTube', SLOT_SFX, 0.0f, FADE_LINEAR, 30.0f, false);
		ePawn.MakeNoise(GetSoundRad(30.0f), AI_HEAR_QUIET_FOOTSTEP, ePawn.Location, ePawn);

		//mouseWheelFactorEnabled = false;
	}

	event PipeVToPipeH(float locationEndZ)
	{
		m_SMTemp = locationEndZ;
		KillPawnSpeed();
		GoToState('s_GrabbingHandOverHand', 'FromPipeTop');
	}

	function EndState()
	{
		Super.EndState();
		ePawn.StopSound(Sound'FisherFoley.Play_FisherSlideTube');
		//mouseWheelFactorEnabled = true;
	}

	event bool Pipe(vector locationEnd, rotator orientationEnd)
	{
		if (VSize(locationEnd - ePawn.Location) > 0.01)
		{
			ePawn.SetLocation(locationEnd);
			ePawn.SetRotation(orientationEnd);
		}
		return false;
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, localSpeed;

		GetAxes(ePawn.Rotation, X, Y, Z);
		CheckForLookAtInterest();
		PawnLookAt();

		m_SMTemp = ePawn.Acceleration.Z;

		if (bInTransition)
		{
			return;
		}
		else if (bDuckHold > 0)
		{
			DuckRelease();
		}
		else if (!m_GECanGoBackward)
		{
			KillPawnSpeed();
			GoToState(, 'GoBack');
		}
		else if (aForward < eGame.m_backwardFull)
		{
			// Acceleration
			ePawn.Velocity.Z = FMax(ePawn.Velocity.Z - (eGame.m_PSlideDownInertia * DeltaTime),
				-eGame.m_PSlideDownMaxSpeed);
			ePawn.Acceleration = Z * ePawn.Velocity.Z;
		}
		else
		{
			// Deceleration
			ePawn.Velocity.Z = FMin(ePawn.Velocity.Z + (eGame.m_PSlideDownInertia * DeltaTime), 0.0);
			ePawn.Acceleration = Z * ePawn.Velocity.Z;

			if (ePawn.Velocity.Z > -eGame.m_PSlideDownMinSpeed)
				GoToState(, 'GoBack');
		}
	}

begin:
	ePawn.PlayPipe('pipvstaldn0', 1.0, 0.2, , true);
	Stop;

GoBack:
	bInTransition = true;
	ePawn.PlayPipe('pipvstalntr', 1.0, 0.2, , true);
	Sleep(0.2);
	bInTransition = false;
	GoToState('s_Pipe', 'Adjust');
}

// ----------------------------------------------------------------------
// state s_GrabbingZipLine
// ----------------------------------------------------------------------
state s_GrabbingZipLine extends s_GrabbingGE
{
	ignores Fire;

	function BeginState()
	{
		bInTransition = false;
		m_SMInTrans = false;
		m_camera.SetMode(ECM_FSphere);
		Super.BeginState();
	}

	function EndState()
	{
		m_LastZipLineTime = Level.TimeSeconds;
		if (bInTransition)
		{
			m_camera.StopFixeTarget();
			bInTransition = false;
		}
		m_SMInTrans = false;
	}

	function PlayerMove(float DeltaTime)
	{
		local vector flatDir;

		if (m_SMInTrans)
		{
			flatDir = ePawn.m_geoNormal;
			flatDir.Z = 0;
			ePawn.RotateTowardsRotator(Rotator(flatDir));
		}
	}

FromPipe:
FromLadder:
	bInTransition = true;
	ePawn.SetZipLineZones();
	ePawn.MirrorAnim(false);
	ePawn.PlayAnimOnly(JumpLabel);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	ePawn.LoopAnimOnly('ZippStAlDn0', , 0.5);
	ePawn.SetPhysics(PHYS_Linear);
	m_SMInTrans = false;
	bInTransition = false;
	GoToState('s_ZipLine');

FromAir:
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.Acceleration = ePawn.m_geoNormal * eGame.m_ZLSlideDownMinSpeed;
	ePawn.PlayAnimOnly('ZippStAlBg0', , 0.1);
	MoveToDestination(ArrivalSpeedApprox(1.0));
	RumbleShake(1.0, 0.25, -0.7);
	GoToState('s_ZipLine');
}

state s_ZipLine
{
	Ignores Fire, ProcessSwitchCam;

	function BeginState()
	{
		RumbleVibrate(40.0, 0.30, 0.0); // shake long time
		Level.AddTotals(GST_numZipLine, 1);
		ePawn.SetZipLineZones();
		ePawn.PlaySound(Sound'FisherFoley.Play_MLayer_FisherZipLine', SLOT_SFX);
		m_camera.SetMode(ECM_FSphere);
	}

	function PlayerTick(float deltaTime)
	{
		local float Speed;
		Super.PlayerTick(DeltaTime);

		Speed = VSize(ePawn.Velocity);
		Speed = ((Speed - ePawn.eGame.m_ZLSlideDownMinSpeed) / (ePawn.eGame.m_ZLSlideDownMaxSpeed - ePawn.eGame.m_ZLSlideDownMinSpeed)) * 100;

		if (Speed > 66.0) //If over 2/3 of Max Speed, produce some AI Noise
		{
			ePawn.Add_dBInfo_ToSound(30.0f, Sound'FisherFoley.Play_MLayer_FisherZipLine', false);
			ePawn.MakeNoise(GetSoundRad(30.0f), AI_HEAR_QUIET_FOOTSTEP, ePawn.Location, ePawn);
		}
		else
		{
			ePawn.Add_dBInfo_ToSound(10.0f, Sound'FisherFoley.Play_MLayer_FisherZipLine', false);
			ePawn.MakeNoise(GetSoundRad(10.0f), AI_HEAR_QUIET_FOOTSTEP, ePawn.Location, ePawn);
		}
	}

	function EndState()
	{
		RumbleVibrate(1.0, 0.3, -1.0); // fade out shake
		ePawn.ResetZones();
		ePawn.StopSound(Sound'FisherFoley.Play_MLayer_FisherZipLine');
		m_LastZipLineTime = Level.TimeSeconds;
		ePawn.bWantsToCrouch = false;
	}

	event NoGE()
	{
		GoToState('s_PlayerJumping');
	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		if (!Wall.IsA('EBreakableGlass'))
		{
			GoToState('s_PlayerJumping');
		}

		return true;
	}

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		GoToState('s_PlayerWalking');

		KillPawnSpeed();
		return true;
	}

	event bool ZipLine(vector locationEnd, rotator orientationEnd, int ZLType)
	{
		if (ZLType == 1)
		{
			GoToState('s_PlayerJumping');
		}
		else
		{
			if (VSize(locationEnd - ePawn.Location) > 0.01)
			{
				ePawn.SetLocation(locationEnd);
				ePawn.SetRotation(orientationEnd);
			}
			ePawn.Velocity = ePawn.m_geoNormal * VSize(ePawn.Velocity);
		}
		return false;
	}

	function PlayerMove(float DeltaTime)
	{
		local vector localSpeed;
		local float speed, minSpeed, maxSpeed;
		local bool wasAction;

		CheckForLookAtInterest();
		PawnLookAt();
		if (!ePawn.bWantsToCrouch && (bDuckHold > 0) && m_GECanGetOut && !ePawn.ZipInTrans())
		{
			ePawn.SetPhysics(PHYS_Falling);
			GoToState('s_PlayerJumping');
			return;
		}
		else if (ePawn.bWantsToCrouch && (bDuckHold > 0) && !ePawn.ZipInTrans())
		{
			ePawn.bWantsToCrouch = false;
			ePawn.PlayZipLineTransition(ePawn.bWantsToCrouch);
			return;
		}
		else if (!ePawn.bWantsToCrouch && (bJumpHold > 0) && !ePawn.ZipInTrans())
		{
			ePawn.bWantsToCrouch = true;
			ePawn.PlayZipLineTransition(ePawn.bWantsToCrouch);
			return;
		}

		speed = VSize(ePawn.Velocity);
		maxSpeed = eGame.m_ZLSlideDownMaxSpeed;
		minSpeed = eGame.m_ZLSlideDownMinSpeed;

		if (ePawn.bWantsToCrouch)
			speed = DampFloat(speed, maxSpeed, eGame.m_ZLSlideDownInertia, Level.m_dT);
		else
			speed = DampFloat(speed, minSpeed, eGame.m_ZLSlideDownInertia, Level.m_dT);

		ePawn.Velocity = ePawn.m_geoNormal * speed;
		ePawn.Acceleration = ePawn.Velocity;

		ePawn.PlayZipLineWait(ePawn.bWantsToCrouch);
	}
}

state s_Poutre
{
	Ignores Fire, ProcessSwitchCam;

	function BeginState()
	{
		Level.AddTotals(GST_numPoutre, 1);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
		m_didSpecialTrans = false;
		m_SMInTrans = false;
		bInTransition = false;
		m_camera.SetMode(ECM_Walking);
	}

	function EndState()
	{
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		ePawn.MirrorAnim(false);
	}

	function PoutreCornerTurn(int PType)
	{
		local name CurrentAnimSeq;
		local float CurrentFrame, CurrentRate, NumFrames;
		local bool animStart;

		m_SMInTrans = false;
		bInTransition = true;
		m_didSpecialTrans = true;
		KillPawnSpeed();
		if (PType == 4)
			ePawn.MirrorAnim(true);

		ePawn.GetAnimParams(0, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrames);

		animStart = (((CurrentAnimSeq == 'BeamStWsFr0') && (CurrentFrame > 0.5)) ||
			((CurrentAnimSeq == 'BeamStWsFl0') && (CurrentFrame < 0.5)));

		if ((m_GECanGoForward && (PType == 3)) ||
			(!m_GECanGoForward && (PType == 4)))
		{
			if (animStart)
				JumpLabel = 'BeamStAlTL0';
			else
				JumpLabel = 'BeamStAlTR0';
		}
		else
		{
			if (!animStart)
				JumpLabel = 'BeamStAlTL0';
			else
				JumpLabel = 'BeamStAlTR0';
		}

		ePawn.PlayAnimOnly(JumpLabel, 0.001, 0.2);
		GotoState(, 'TurnCorner');
	}

	event bool Poutre(vector locationEnd, rotator orientationEnd, int PType)
	{
		if (!m_didSpecialTrans)
		{
			if (PType >= 3) // turn corner
			{
				if (!m_GECanGoForward)
				{
					m_SMInTrans = false;
					KillPawnSpeed();
					GotoState(, 'TurnAround');
					return false;
				}

				PoutreCornerTurn(PType);
				return true;
			}
			else if (PType == 2)
			{
				// past the end of the Poutre GEO
				GotoState('s_PlayerWalking');
				return false;
			}

			if (VSize(locationEnd - ePawn.Location) > 0.01)
				ePawn.SetLocation((locationEnd + ePawn.Location) * 0.5);

			if ((Vector(orientationEnd) dot Vector(ePawn.Rotation)) > 0.0)
				ePawn.SetRotation(orientationEnd);
			else
				ePawn.SetRotation(orientationEnd + rot(0, 32768, 0));
		}
		return false;
	}

	function CheckPoutre90Flip()
	{
		local name CurrentAnimSeq;
		local float CurrentFrame, CurrentRate, NumFrames;

		ePawn.GetAnimParams(0, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrames);

		if (ePawn.IsMirrorAnim())
		{
			if (CurrentAnimSeq == 'BeamStAlTL0')
				ePawn.m_currentHand = CHRIGHT;
			else
				ePawn.m_currentHand = CHLEFT;
		}
		else
		{
			if (CurrentAnimSeq == 'BeamStAlTL0')
				ePawn.m_currentHand = CHLEFT;
			else
				ePawn.m_currentHand = CHRIGHT;
		}
	}

	function bool CheckPoutreJumpOut()
	{
		local vector leftDir, rightDir;
		rightDir = ePawn.ToWorldDir(vect(0, 1, 0));
		leftDir = -rightDir;

		if (IsPushingToward(rightDir, 0.8))
		{
			if (ePawn.FastPointCheck(ePawn.ToWorld(tmpVect(0.0, 12.0 + ePawn.CollisionRadius, -50.0)), ePawn.GetExtent(), ETT_AsPlayer, true))
			{
				bInTransition = true;
				m_didSpecialTrans = true;
				m_SMInTrans = false;
				if (ePawn.m_currentHand == CHRIGHT)
					ePawn.PlayAnimOnly('BeamStDpR0', , 0.1);
				else
					ePawn.PlayAnimOnly('BeamStDpl0', , 0.1);
				ePawn.SetPhysics(PHYS_RootMotion);
				GotoState(, 'JumpOut');
				return true;
			}
		}
		else if (IsPushingToward(leftDir, 0.8))
		{
			if (ePawn.FastPointCheck(ePawn.ToWorld(tmpVect(0.0, -12.0 - ePawn.CollisionRadius, -50.0)), ePawn.GetExtent(), ETT_AsPlayer, true))
			{
				bInTransition = true;
				m_didSpecialTrans = true;
				m_SMInTrans = false;
				ePawn.MirrorAnim(true);
				if (ePawn.m_currentHand == CHLEFT)
					ePawn.PlayAnimOnly('BeamStDpR0', , 0.1);
				else
					ePawn.PlayAnimOnly('BeamStDpl0', , 0.1);
				ePawn.SetPhysics(PHYS_RootMotion);
				GotoState(, 'JumpOut');
				return true;
			}
		}
		return false;
	}

	function bool CheckPoutreInput()
	{
		local vector localSpeed;
		localSpeed = ePawn.ToLocalDir(ePawn.Velocity);
		if (CheckPoutreJumpOut())
			return false;

		if (IsPushingTowardFront(m_towardAngle))
		{
			m_GECanGoForward = true;
			GotoState(, 'OneStep');
			return true;
		}
		else if (IsPushingTowardBack(m_towardAngle) && (localSpeed.X < POUTREMAXMIDSPEED))
		{
			m_GECanGoForward = false;
			GotoState(, 'OneStep');
			return true;
		}
		return false;
	}

	function float GetPoutreRatio(vector localSpeed)
	{
		return (FMax(Abs(localSpeed.X), POUTREMINSPEED) - POUTREMINSPEED) / (POUTREMAXSPEED - POUTREMINSPEED);
	}

	function PlayerMove(float DeltaTime)
	{
		local vector localSpeed;
		if (bInTransition)
		{
			if (m_SMInTrans) // during OneStep
			{
				if (CheckPoutreJumpOut())
					return;

				localSpeed = ePawn.ToLocalDir(ePawn.Velocity);
				localSpeed.Y = 0;
				localSpeed.Z = 0;

				if (IsPushingTowardBack(m_towardAngle) &&
					IsPushingFull() &&
					(localSpeed.X < POUTREMAXMIDSPEED))
				{
					GotoState(, 'TurnAround');
					m_SMInTrans = false;
				}
				else
				{
					// adjust speed and blend
					if (m_GECanGoForward)
					{
						if (IsPushingTowardFront(m_towardAngle))
							localSpeed.X = DampFloat(localSpeed.X, POUTREMINSPEED + ((POUTREMAXSPEED - POUTREMINSPEED) * GetPushingForce()), 100.0, Level.m_dT);
						else
							localSpeed.X = FMax(DampFloat(localSpeed.X, 0.0, 150.0, Level.m_dT), POUTREMINSPEED);
					}
					else
					{
						if (IsPushingTowardBack(m_towardAngle))
							localSpeed.X = DampFloat(localSpeed.X, -POUTREMINSPEED + ((POUTREMAXSPEED - POUTREMINSPEED) * -GetPushingForce()), 100.0, Level.m_dT);
						else
							localSpeed.X = FMin(DampFloat(localSpeed.X, 0.0, 150.0, Level.m_dT), -POUTREMINSPEED);
					}
					ePawn.Acceleration = ePawn.ToWorldDir(localSpeed);
					PlayPoutreBlend(GetPoutreRatio(localSpeed), false);
				}
			}
			return;
		}

		//	CheckForLookAtInterest();
		//	PawnLookAt();

		CheckPoutreInput();
	}

	function PlayPoutreBlend(float runRatio, bool startPlaying)
	{
		local float blendRate, tweenTime;

		blendRate = (1.0 - runRatio) + ((ePawn.GetAnimTime('BeamStWsFr0') / ePawn.GetAnimTime('BeamStWfFr0')) * runRatio);

		if ((m_GECanGoForward && ePawn.m_currentHand == CHRIGHT) ||
			(!m_GECanGoForward && ePawn.m_currentHand == CHLEFT))
		{
			ePawn.PlayAnim('BeamStWsFr0', blendRate, tweenTime, , !m_GECanGoForward, !startPlaying);
			ePawn.SynchAnim('BeamStWfFr0', ePawn.BLENDMOVEMENTCHANNEL, false, tweenTime, runRatio, , , !m_GECanGoForward, !startPlaying, true);
		}
		else
		{
			ePawn.PlayAnim('BeamStWsFl0', blendRate,  tweenTime, , !m_GECanGoForward, !startPlaying);
			ePawn.SynchAnim('BeamStWfFl0', ePawn.BLENDMOVEMENTCHANNEL, false, tweenTime, runRatio, , , !m_GECanGoForward, !startPlaying, true);
		}
	}

	function SetupOneStep()
	{
		local vector localSpeed;

		localSpeed = ePawn.ToLocalDir(ePawn.Velocity);
		bInTransition = true;
		m_SMInTrans = true;
		if (m_GECanGoForward)
			localSpeed.X = FMax(localSpeed.X, POUTREMINSPEED);
		else
			localSpeed.X = FMin(localSpeed.X, -POUTREMINSPEED);
		ePawn.Acceleration = ePawn.ToWorldDir(localSpeed);
		ePawn.SetPhysics(PHYS_Linear);
		PlayPoutreBlend(GetPoutreRatio(localSpeed), true);
	}

	function PlayPoutreWait(float tweenTime)
	{
		if (ePawn.m_currentHand == CHRIGHT)
			ePawn.PlayAnimOnly('BeamStWaitR0', , tweenTime);
		else
			ePawn.PlayAnimOnly('BeamStWaitL0', , tweenTime);
	}

	function PostSetupOneStep()
	{
		FlipUpperHand();
		m_SMInTrans = false;
		bInTransition = false;

		if (CheckPoutreInput())
			return; // continue to walk

		// returning to wait
		PlayPoutreWait(0.1);
		KillPawnSpeed();
	}

	function bool PoutreSideTurn()
	{
		local name CurrentAnimSeq;
		local float CurrentFrame, CurrentRate, NumFrames;

		ePawn.GetAnimParams(0, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrames);

		if (m_GECanGoForward)
		{
			if (((CurrentAnimSeq == 'BeamStWsFr0') && (CurrentFrame < 0.5)) ||
				((CurrentAnimSeq == 'BeamStWsFl0') && (CurrentFrame > 0.5)))
				return true;
		}
		else
		{
			if (((CurrentAnimSeq == 'BeamStWsFr0') && (CurrentFrame > 0.5)) ||
				((CurrentAnimSeq == 'BeamStWsFl0') && (CurrentFrame < 0.5)))
				return true;
		}

		return false;
	}

OneStep:
	SetupOneStep();
	FinishAnim();
	PostSetupOneStep();
	Stop;

TurnAround:
	bInTransition = true;
	m_didSpecialTrans = true;
	KillPawnSpeed();
	if (PoutreSideTurn())
	{
		ePawn.MirrorAnim(true);
		ePawn.m_currentHand = CHRIGHT;
	}
	else
		ePawn.m_currentHand = CHLEFT;
	ePawn.PlayAnimOnly('BeamStAlTu0', , 0.1);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	FlipUpperHand();
	ePawn.MirrorAnim(false);
	PlayPoutreWait(0.1);
	ePawn.SetPhysics(PHYS_Linear);
	Sleep(0.1); // let tweening go
	m_didSpecialTrans = false;
	bInTransition = false;
	Stop;

TurnCorner:
	m_SMTemp = Level.TimeSeconds;
	if (ePawn.bIsCrouched)
		MoveToDestination(50.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(50.0, true, ePawn.AWalk);
	if ((Level.TimeSeconds - m_SMTemp) < 0.2)
		Sleep((m_SMTemp + 0.2) - Level.TimeSeconds);
	ePawn.PlayAnimOnly(JumpLabel, 1.75);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	CheckPoutre90Flip();
	ePawn.MirrorAnim(false);
	PlayPoutreWait(0.1);
	ePawn.SetPhysics(PHYS_Linear);
	Sleep(0.1); // let tweening go
	m_didSpecialTrans = false;
	bInTransition = false;
	Stop;

FromWalking:
	KillPawnSpeed();
	ePawn.UnCrouch(false);
	ePawn.bWantsToCrouch = false;
	ePawn.SetPhysics(PHYS_Linear);
	ePawn.m_currentHand = CHLEFT;
	ePawn.PlayAnimOnly('BeamStWaitL0', , 0.3);
	m_SMTemp = Level.TimeSeconds;
	ePawn.m_locationEnd += Vector(ePawn.m_orientationEnd);
	if (ePawn.bIsCrouched)
		MoveToDestination(50.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(50.0, true, ePawn.AWalk);
	if ((Level.TimeSeconds - m_SMTemp) < 0.3)
		Sleep((m_SMTemp + 0.3) - Level.TimeSeconds);
	ePawn.SetPhysics(PHYS_Linear, true);
	m_didSpecialTrans = false;
	bInTransition = false;
	Stop;

FromLanding:
	Stop;

JumpOut:
	FinishAnim();
	m_LastLedgeFenceTime = Level.TimeSeconds;
	ePawn.PlayInAir();
	ePawn.SetPhysics(PHYS_Falling);
	ePawn.Velocity.Z = -250.0;
	GotoState('s_PlayerJumping');
	Stop;

FromLedge:
	KillPawnSpeed();
	ePawn.Move(ePawn.ToWorldDir(vect(-2.0, 0, 0.5)));

	if ((Vector(ePawn.Rotation) cross Vector(Rotation)).Z > 0.0)
		ePawn.m_currentHand = CHLEFT;
	else
		ePawn.m_currentHand = CHRIGHT;

	if (ePawn.m_currentHand == CHLEFT)
		ePawn.MirrorAnim(true);

	ePawn.PlayAnimOnly('BeamStLeUP0', , 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	Sleep(ePawn.GetAnimTime('BeamStLeUP0') * 0.5);
	ePawn.Move(ePawn.ToWorldDir(vect(0, 0, 0.5)));
	FinishAnim();
	ePawn.MirrorAnim(false);
	PlayPoutreWait(0.2);
	ePawn.SetPhysics(PHYS_Linear, true);
	Sleep(0.2); // let tweening go
	m_didSpecialTrans = false;
	bInTransition = false;
	Stop;
}

state s_SideToWall
{
	Ignores ProcessSwitchCam;

	function BeginState()
	{
		ePawn.bIsSTW = true;
		ePawn.bIsStealth = true;
		m_SMTemp = 0.0;
		Level.AddTotals(GST_numSideToWall, 1);
		bInTransition = true;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
		//		DiscardPickup();
		ePawn.SetPhysics(PHYS_Walking);
		ForceGunAway();
		SetFeetIK(true);
	}

	function EndState()
	{
		bPeeking = false;
		ePawn.bIsSTW = false;
		ePawn.bIsStealth = false;
		ePawn.MirrorAnim(false);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		KillPawnSpeed();
		SetFeetIK(false);
	}

	function ProcessSideToWall()
	{
		GotoState(, 'Out');
		bInTransition = true;
	}

	function ProcessScope()
	{
		local bool wasMirror;

		if (epawn.HandItem != None || bInTransition)
			return;

		if (bPeeking)
		{
			//keep same side if peeking
			wasMirror = ePawn.IsMirrorAnim();
			OnGroundScope();
			bPeeking = true;
			if (wasMirror)
			{
				ePawn.MirrorAnim(true);
				bLeftHandness = true;
			}
		}
		else
		{
			//else, flush the mirror anim not to cause a jerk in draw weapon
			OnGroundScope();
		}
	}

	function CheckForLookAtInterest()
	{
		local float l_distanceToNPC;
		local int flags;
		local Actor l_actor;

		flags = INTEREST_FLAGS_ONLY_PAWNS;
		flags = flags | INTEREST_FLAGS_USEMAXRADIUS;			//will not detect for npc outside this radius
		flags = flags | INTEREST_FLAGS_DETECTWALLS;				//will not return npc if there is a wall between Sam and NPC
		flags = flags | INTEREST_FLAGS_INFRONT;					//will not return npc if he's behind sam

		l_actor = CheckNearestNPCDist(l_distanceToNPC, flags, m_CTE_MaxDistToLookAt, 90);
		//TODO should check for nearest thing to look at ! instead of only pawns
		if (l_actor != None)
			m_LookInterestObject = l_actor;
		else
		{
			if (m_LookInterestObject != None)
				if (m_LookInterestObject.bIsPawn)
					m_LookInterestObject = None;

		}
	}

	function PawnLookAt()
	{
		ManagePawnLookAt(LOOKAT_SIDETOWALL);
	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		local Rotator targetRot;
		local vector position;

		position = ePawn.Location;
		position.Z = ePawn.OldZ;

		if (!Wall.bNoSideToWall &&
			!bInTransition &&
			IsPushingTowardFront(0.1) &&
			!ePawn.FastPointCheck(ePawn.ToWorld(tmpVect(ePawn.CollisionRadius + 1.0, 0, (ePawn.OldZ - ePawn.Location.Z))), vect(1.5, 1.5, 1.5), ETT_AsPlayer))
		{
			HitNormal.Z = 0.0;
			targetRot = Rotator(HitNormal);
			if (ePawn.m_currentHand == CHRIGHT)
				targetRot.Yaw += 16384;
			else
				targetRot.Yaw -= 16384;

			if (ValidateSTW(position, targetRot, ePawn.m_currentHand))
			{
				ePawn.m_orientationStart = ePawn.Rotation;
				ePawn.m_orientationEnd = targetRot;
				ePawn.m_locationStart = position;
				ePawn.m_locationEnd = position;
				GotoState(, 'TurnIn');
				bInTransition = true;
			}
		}
		return true;
	}

	function ProcessAltFire()
	{
		CheckAttack();
	}

	function ProcessFire()
	{
		if (!CheckAttack())
			Global.ProcessFire();
	}

	function bool CanAccessQuick()
	{
		return !bInTransition && !bInGunTransition;
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		return true;
	}

	function bool CanInteract()
	{
		return !bInGunTransition && !bInTransition;
	}

	event bool NarrowLadder(vector locationEnd, rotator orientationEnd, int NLType)
	{
		return CheckLadderFromWalk(locationEnd, orientationEnd, NLType);
	}

	event bool Pipe(vector locationEnd, rotator orientationEnd)
	{
		return CheckPipeFromWalk(locationEnd, orientationEnd);
	}

	event bool NarrowGap(vector locationEnd, rotator orientationEnd)
	{
		return CheckNarrowGapFromWalk(locationEnd, orientationEnd);
	}

	// Can only move forward or turn around
	function PlayerMove(float DeltaTime)
	{
		local vector X, Y, Z, localSpeed, moveDir;
		local name currentAnim;
		local float targetSpeed;

		if (bPressedJump)
		{
			TryJump();
			bPressedJump = false;
			return;
		}

		if (bInTransition)
			return;

		if (!ValidateSTW(ePawn.Location, ePawn.Rotation, ePawn.m_currentHand))
		{
			GotoState(, 'Out');
			bInTransition = true;
			return;
		}
		if (bPeeking)
		{
			if (!IsPushingTowardFront(0.1) ||
				IsPushingTowardBack(0.707) ||
				!ValidateSTWPeek(ePawn.Location, ePawn.Rotation, ePawn.m_currentHand))
			{
				// get out
				bPeeking = false;
				m_camera.SetMode(ECM_Walking);
				ePawn.PlaySTWAnim('BkWlStNrFd0', 'BkWlCrNrFd0', 0.001, 0.3, false, false);
			}
			else
			{
				// normal PlayerMove while peeking
				CheckForCrouch();
				currentAnim = ePawn.GetAnimName();
				if (((currentAnim == 'BkWlStStPl0') && ePawn.bIsCrouched) ||
					((currentAnim == 'BkWlCrStPl0') && !ePawn.bIsCrouched))
				{
					// change stance
					ePawn.PlaySTWAnim('BkWlStStPl0', 'BkWlCrStPl0', 0.001, 0.2, true, true);
				}
			}
			return;
		}
		else if (IsPushingTowardFront(0.1) &&
			ValidateSTWPeek(ePawn.Location, ePawn.Rotation, ePawn.m_currentHand))
		{
			bPeeking = true;
			m_camera.SetMode(ECM_STWPeek);
			ePawn.PlaySTWAnim('BkWlStStPl0', 'BkWlCrStPl0', 0.001, 0.3, false, false);
			ePawn.GroundSpeed = 0.0;
			KillPawnSpeed();
			return;
		}

		// suck on wall...
		if (ePawn.m_currentHand == CHRIGHT)
			moveDir.Y = 1.0;
		else
			moveDir.Y = -1.0;
		// 2 step sucking to prevent floating point precision problems in collisions.
		ePawn.Move(ePawn.ToWorldDir(moveDir) * -2.0); // away from wall
		ePawn.Move(ePawn.ToWorldDir(moveDir) * 4.0); // suck to wall

		if (VSize(ePawn.Velocity) > 0.1)
			ePawn.RotateTowardsRotator(ePawn.m_orientationEnd, 20000 / 0.5, 0.5);

		CheckForCrouch();

		if (bPeeking == false)
		{
			CheckForLookAtInterest();
			PawnLookAt();
		}

		if (ePawn.bIsCrouched)
			targetSpeed = STWSPEEDCR;
		else
			targetSpeed = STWSPEEDST;

		GetAxes(ePawn.Rotation, X, Y, Z);

		if (IsPushingTowardFront(0.1)) // vaguely toward front
		{
			ePawn.GroundSpeed = DampFloat(ePawn.GroundSpeed, targetSpeed, (STWDAMPING * targetSpeed), Level.m_dT);
			ePawn.Acceleration = X * (STWDAMPING * targetSpeed);
		}
		else if (IsPushingTowardBack(m_towardAngle)) // really toward back
		{
			GotoState(, 'TurnAround');
			bInTransition = true;
			return;
		}
		else
		{
			ePawn.GroundSpeed = DampFloat(ePawn.GroundSpeed, 0.0, (STWDAMPING * targetSpeed), Level.m_dT);
			ePawn.Acceleration = DampVec(ePawn.Acceleration, vect(0.0, 0.0, 0.0), (STWDAMPING * targetSpeed), Level.m_dT);
		}

		localSpeed = ePawn.ToLocalDir(ePawn.Velocity);

		if (localSpeed.X > 0.1 && IsPushingTowardFront(0.1))
			m_SMTemp = DampFloat(m_SMTemp, 1.0, STWDAMPING, Level.m_dT);
		else
			m_SMTemp = DampFloat(m_SMTemp, 0.0, STWDAMPING, Level.m_dT);

		if (m_SMTemp == 0.0)
		{
			ePawn.PauseAnim(0, true);
			epawn.ValidateFeetIK(false);
		}
		else
		{
			ePawn.PauseAnim(0, false);
			epawn.ValidateFeetIK(true);
		}

		currentAnim = ePawn.GetAnimName();
		if (((currentAnim == 'BkWlStNrFd0') && ePawn.bIsCrouched) ||
			((currentAnim == 'BkWlCrNrFd0') && !ePawn.bIsCrouched))
		{
			// change stance
			ePawn.PlaySTWAnim('BkWlStNrFd0', 'BkWlCrNrFd0', m_SMTemp, 0.2, true, (localSpeed.X == 0.0));
		}
		ePawn.SetAnimRate(0, m_SMTemp);
	}

Out:
	ePawn.MirrorAnim(false);
	ePawn.ForceWaitingPose(PHYS_Walking);
	bInTransition = false;
	GoToState('s_PlayerWalking');

FromGround:
	bInTransition = true;
	KillPawnSpeed();
	ePawn.PlaySTWAnim('BkWlStNrFd0', 'BkWlCrNrFd0', 0.001, 0.3, !ePawn.IsAnimBackward(), false);
	ePawn.SetPhysics(PHYS_Linear);
	m_SMTemp = Level.TimeSeconds;
	MoveToDestination(200.0, true);
	if ((Level.TimeSeconds - m_SMTemp) < 0.3)
		Sleep((m_SMTemp + 0.3) - Level.TimeSeconds);
	m_SMTemp = 0.001;
	ePawn.SetPhysics(PHYS_Walking);
	bInTransition = false;
	Stop;

TurnAround:
	ePawn.GroundSpeed = 0.0;
	KillPawnSpeed();
	ePawn.PauseAnim(0, false);
	if (ePawn.bIsCrouched)
		ePawn.PlayAnimOnly('BkWlCrStTr0', 1.0, 0.2);
	else
		ePawn.PlayAnimOnly('BkWlStStTr0', 1.0, 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	FlipUpperHand();
	m_SMTemp = 0.001;
	ePawn.PlaySTWAnim('BkWlStNrFd0', 'BkWlCrNrFd0', m_SMTemp, 0.0, false);
	ePawn.SetPhysics(PHYS_Walking);
	bInTransition = false;
	Stop;

TurnIn:
	KillPawnSpeed();
	ePawn.PlaySTWAnim('BkWlStNrFd0', 'BkWlCrNrFd0', 0.5, 0.0, true);
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(100.0, true, , 50000);
	m_SMTemp = 0.001;
	ePawn.PlaySTWAnim('BkWlStNrFd0', 'BkWlCrNrFd0', m_SMTemp, 0.0, false);
	ePawn.SetPhysics(PHYS_Walking);
	bInTransition = false;
	Stop;
}

state s_Inert
{
	Ignores Fire, AltFire, ProcessHeadSet, ProcessSwitchCam, ReturnFromInteraction, OnGroundScope, UsePalm, Whistle; // OnGroundScope from air camera

	function BeginState()
	{
		NotifyMenu(eMenuEvent_Opsat, 0, 1); //reset

		// Remove Sam's vision
		Goggle.ForceGoggleUp();

		// View restore
		RestoreView(m_eActiveView);
		ChangeView(ePlayerView_Normal);

		//Make sure gun sound is stopped
		if (ActiveGun != None)
			if (Pawn.IsPlaying(ActiveGun.FireAutomaticSound))
				Pawn.PlaySound(ActiveGun.FireAutomaticEndSound, SLOT_SFXNoOcc);

		//DiscardPickup(); //put this in the begin state, we don't want to discard in some derived states
	}
begin:
//	log("inert");
	DiscardPickup();
	Stop;

}

state s_Unconscious extends s_Inert
{
	function BeginState()
	{
		Super.BeginState();
		// Dont block input when player already a end mission
		if (MISSION.m_eMissionStatus == eMissionStatus_none)
			bBlockInput = true;
	}
}

state s_Dead extends s_Inert
{
	Ignores ProcessPauseMenu, ProcessOpsat, ProcessHeadset, ProcessQuickInventory, ReturnFromInteraction;

	function BeginState()
	{
		Super.BeginState();

		Level.AddTotals(GST_numDead, 1);
		// Prevents having another EndMission overwrite this one, set failure type
		iGameOverMsg = 0;



		if (MISSION.m_eMissionStatus != eMissionStatus_none)
			EndMission(false, 0);
		else
			SetTimer(4, false);

		ePawn.ColflagNPC = ECF_None;
	}

	function EndState()
	{
		ePawn.ColflagNPC = ECF_Block;
		SetTimer(0.f, false);    // reset timer for this state
	}

	function Timer()
	{
		// End this
		EndMission(false, 0);
	}
begin:
//	log("begin s_Dead");
	//drop hand items if any !  doesn't work with the guns....they stay hanged in the air !
	//So re-attach them to their places if they were used
	epawn.DropDummyAttachItems();
	epawn.DropAttachedItems(true);

	//only reattach knife
	if (bStripped == false)
	{
	//	if (MainGun != None)
	//		AttachObject(MainGun, MainGun.AttachAwayTag, -1, 0);
	//	if (HandGun != None)
	//		AttachObject(HandGun, HandGun.AttachAwayTag, -1, 0);
		if (Knife != None)
			AttachObject(Knife, 'tagKnifeAway', -1, 0);
	}
	Stop;
}

defaultproperties
{
    bDebugNavPoints=True
    BeepComm=Sound'Interface.Play_SatelitteCom'
    m_Start180_AnimRate=2.0000000
    m_Start180_PawnRotationSpeed=163840.0000000
    m_Start180_PawnRotationEndDegree=32768.0000000
    m_Start180_TweenFromBrake=0.1000000
    m_End180_AnimRate=1.0000000
    m_End180_AnimTween=0.0250000
    m_End180_AnimTweenPushing=0.0250000
    m_End180_NoReturnFramePct=0.3000000
    m_End180_AlphaToWalk=0.4000000
    m_BrakeTurn_AnimRate=1.0000000
    m_BrakeTurn_AnimTween=0.2000000
    m_BrakeTurn_AnimAlphaRate=0.1000000
    m_BrakeTurn_Timer=0.2000000
    m_BrakeTurn_AlphaToTurn=0.1000000
    m_CTE_MaxDistToLookAt=1000.0000000
    m_CTE_DistToGCTE=400.0000000
    m_CTE_DistToICTE=250.0000000
    m_CTE_DistToTCTE=110.0000000
    lookatcounter=255
    VentHeights(0)=28.0000000
    VentHeights(1)=146.0000000
    VentHeights(2)=250.0000000
    BarkTriggerAlarm=Sound'SCX_Barks_Sam.Play_random_Sam_Man_AlarmSetOff'
    BarkMissShot=Sound'SCX_Barks_Sam.Play_random_Sam_Man_ShootMiss'
    Texture=none
}