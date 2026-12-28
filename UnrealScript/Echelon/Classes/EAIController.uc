//=============================================================================
// EAIController
//
// Base Echelon AIController.
// Defines common base behaviour for scripted Echelon NPCs:
//      Goal Execution
//      Player Visibility Response
//		Recognition of Changed Actors within the environment
//      Noise Detection
//		Damage Response
//		Generalized Movement & Pathfinding
//
//=============================================================================


class EAIController extends AIController
	config(SplinterCell3Settings)
	native;

////SPLINTER CELL 2//////////////////////////////////////////////////////////////////////////////////////////////////////

////////////////////////Performance Timer/////////////////////////
var float CheckEnemyBones_PerfTimer;
var float ExecGoal_Anim_PerfTimer;
var float ExecGoal_Wait_PerfTimer;
var float ExecGoal_Patrol_PerfTimer;
var float ExecGoal_MoveTo_PerfTimer;
var float ExecGoal_Shoot_PerfTimer;
var float CheckIntersectionsFRED_PerfTimer;
var float CheckIntersectionsNAM_PerfTimer;
var float IntersectRayWithActorBox_PerfTimer;
var float CheckCollisions_PerfTimer;
var float AvoidIndirectMovingObjects_PerfTimer;
var float AvoidMovingObjects_PerfTimer;
var float SubGoal_NavigateTo_PerfTimer;
var float SetNewDestIfCurDestOccupied_PerfTimer;
var float ABaseSoldierDetectSplit_PerfTimer;
var float ABaseSoldierSetCorners_PerfTimer;
var float Controller_PerfTimer;
/////////////////////////////////////////////////////////////////


//Peeking
enum CoverAttackDir
{
	CA_Off,
	CA_Left,
	CA_Right,
	CA_Up,
	CA_Waiting
};


enum eFurnitureSide
{
	FS_Front,
	FS_Right,
	FS_Left
};

enum eFurnitureStep
{
	FST_None,
	FST_TransIn,
	FST_TransOut,
	FST_On
};

enum ePatternState
{
	PS_Door,
	PS_Ladder
};

/*
// Cant work with savegame. Because we cant save a int that represents a pointer.

//Memory
Struct native MemorySlice
{
	var AIEventType	EventType;
	var float		EventTime;
	var int			StressLevel;
	var int			NextMS;
};

var		int						Memory;							//Memory Slice list
*/

struct native SMirror
{
	var EGameplayObject	MirRef;
	var	vector			Source;
	var int				EnemyIdx;
	var vector			Viewer;
	var vector			ProjPoint;
	var vector			SeePoint;
};

//Mirror gameplay
var		SMirror					CurrentMirror;
var		bool					bCheckMirrorInProgress;
var		int						CurrMirrorIdx;

//Shadow detection
var		int						iCurrentShadowLight;

//General
var		EPawn					ePawn;							// EPAWN REFERENCE
var		EchelonGameInfo			eGame;							// reference to our GameInfo - use to store the gloabl variables and constantes
var		EAIManager				AIManager;
var		EPattern				ExclusivePattern;				// The NPC is fully handle by a scripted pattern?
var		EPattern				Pattern;						// Default Pattern
var     EAIEvent				AIEvent;
var		vector					StrictFocus;					// if this vector is set, we override state specific ViewRotation modification
var		EGoalList				GoalList;						// Goal stack
var		float					EnvironmentCheckTimer;			// used for timesliced check of LevelInfo.ChangedActorsList
var	    Array<EAIController>    aoCloseControllers;             // List of controllers around us
var		bool					bPerifericViewEnable;			// If true, the NPC will have a 180 periferic view in a two meter radius

var		float					TempFloat;
var		bool					TempBool;
var		bool					m_bGoalUsesDummyActor;

Struct native EnemyInformation
{
	var		EPawn					ePawn;
	//Status
	var		vector					LastKnownEnemyLocation;			// last known location of player
	var		float					LastKnownEnemyTime;				// time at which we last definitively knew the location of the player
	var		vector					LastKnownEnemyDirection;
	var		vector					LastLocationEnemySeen;
	var		int						VisionLocation;
	var		int						iChokeZone;

	var     AIEventType				LastEnemyVisualEvent;
	var		float					LastTimeVisualEvent;
	var		float					LastTimeChokeZoneChanged;

	var		bool					bEnemySeen;					    // is the Enenmy currently visible?
	var		bool					bSureSeen;						// Set to true when bEnemy represent real situation
	var		bool					bEnemyBonesSeen;				// Bone(s) are traceable
	var		bool					bLineTrace;						// Line trace between 2 NPC & Enemy is possible
	var		float					LastDamageTime[2];
	var		float					LastShotMissedTime[2];
	var		float					LastFootStepsTime;
	var		vector					LastHitLocTrace;
};

var		Array<EnemyInformation>	EnemyInfo;
var		int						iEnemy;
var		int						iEnemyUpdateIndex;
var		int						iOtherEnemy;
var		float					TimePlayerFirstSeen;			// needed so pattern can evaluate if this is the first time detecting the player

var		float					LastTimeAvoid;					//time since I'm stopped
var		float					LastFinalATime;

//GEN BOOL
var		bool					bInTransition;					// flag used to stop normal ticking
var		bool					bNotResponsive;					// incapacitated (s_inert / s_groggy / s_grabbed)

var		bool					bInFlashLightVolume;			// are we presently inside a volume that wants us to turn on our flashlight?
var	    bool					bIsAboutToLostThePlayer;		// Use in pitch black (spray fire)
var		bool					bDecreaseSpeed;
var		bool					bAimAt;
var		bool					bNotifyAction;
var		bool					bNoSlowDown;

//Navigation
var ENavMesh					CurrentNavMesh;
var name						CurrentSubNavMesh;
var int							CurrentNavIndex;
var int							GoalNavIndex;
var int							BckpGoalNavIndex;
var bool						bNeedNewPath;
var float						StopMovementTimer;
var array<int>					TrianglesToDisable;
var vector						AdjustedDestination;
var vector						BckpAdjustedDestination;
var	vector						PrevDestination;
var vector						PrevAverage;
var vector						NavMeshIntersect;
var Actor						LastAvoidObject;
var bool						bLastIsLeft;
var float						ObstacleTimer;
var float						BlendingRatio;
var float						NPCFinalDist;
var array<int>					ForcedPath;
var MoveFlags					LastMoveFlag;
var Actor						FollowTargetVelocity;
var vector						LastAlternateDestination; //use in function SetNewDestIfCurDestOccupied
var vector						LastAvoidedDestination; //use in function SetNewDestIfCurDestOccupied
var int							HintTriangle; //use when we found a commun vertex in subgoal_nav
var	bool						bSecondTry;
var float						LastEnemyChangedTime;
var vector						MovingDest;
var int							LastDeltaRot; //Delta is the YAW of the pawn rotation
var bool						m_bAuthorizeInstantPathFinding;

var array<actor>				IgnoredActors;
var EPlayerController			LinkedPlayer;	// used in grabbed state; may extend to general purpose

Struct native TangeantInfo
{
	var int	Result;
	var actor AvoidActor;
	var vector tangeant;
};

//DEBUG obstacle avoidance
Struct native bbox
{
	var vector	aVect[8];
	var vector  start;
	var vector  dir;
	var	vector	tangeant1;
	var	vector	tangeant2;
	var	vector	bestTangeant;
};
var array<bbox>					BoxList;
var vector						aVect[20];
var	int							dir[30];
var vector						prevDir;
var int							iPrevDir;
var	rotator						prevRotator;
var	bool						bUseModif;
var array<vector>				debugVectors;

//Special info triangle
var int							CurrentSpecialInfo;

//Flashlight
var bool						bFlashlight;

//Ladder
var bool						bLadderMode;
var int							LockedTriangle[2];
var bool						bSlidingDown;
var bool						bGoFast;
var bool						bShouldGoDown;
var bool						bDirectionDown;
var vector						vLadderOutPoint;
var vector						vLadderOutDir;
var bool						bOnLadder;

//Bed
var bool						bBedMode; //In Bed State
var bool						bSleeping;	//Sleep wait mode. When going to bed over->true, when starting to go out of bed->false.
var bool						bGoingToBed;
var bool						bBedUseRight;  //Which way to go into/out bed

//Chair
var eFurnitureStep				FurnitureStep;
var bool						bChairMode;
var bool						bSitting;
var eFurnitureSide				FurnitureSide;
var vector						FurnitureGoToPoint;
var bool						bRightFootStop;
var bool						bStopRightFoot;
var int							iRotationSpeed;
var float						fStartTweenTime;

//bed and chair
var EFurniture					CurrentFurniture;
var EFurniture					GoToFurniture;

//Door
var bool						bDoorMode;
var int							DoorTriangle[2];
var int							DoorCloseTriangle[2];
var bool						bWillUseDoor;
var	bool						bUseDoorOpener;
var bool						bProcessDoor;
var bool						bShouldCloseDoor;
var float						CloseDoorTimer;
var vector						vDoorOpener;
var EInteractObject				DoorInteract;
var EBaseDoor					baseDoor;
var EBaseDoor					CurrentZoneDoor;
var vector						CurrentDoorMiddle;
var vector						vDoorMiddle;
var vector						vCloseDoorMiddle;
var EBaseDoor					DoorToBeClosed;
var bool						bNeedCheckForDoor;
var array<int>					BackupPath;
var int							BackupGoalNavIndex;
var vector						vDoorSideLocation;
var int							iDestTriangleNeedingDoor;
var eOpenDoorType				OpenDoorType;

var bool						bDoorRelease;
var bool						bDoorReverse;
var bool						bDoorBlocked;
var bool						bDoorFollowerReady;
var bool						bDoorLeaderReady;

//Door Behavior
var bool						bDoorOpen;
var bool						bBlockedDoor;
var int							iDoorEntryZone;
var int							iDoorOutroZone;

var EBaseDoor					BlockedDoor;
var float						BlockedDoorTime;

var bool						bIsPathToDoor;

// Jump
const                           JUMP_TURN_TIME = 0.1f;
const                           JUMP_BEGIN_BLEND_TIME = 0.2f;
var bool						bJumpMode;
var bool						bWasJumpingLastFrame;
var int                         iJumpYawTarget;
var float                       fJumpHeight;
var Rotator                     RotJumpInit;
var Rotator                     RotTemp;
var float                       fJumpTurnEnd;

//Throwing
var bool						bThrowingDone;
var EGameplayObject				prevHandItem;
var name						ThrowAnim;
var vector						vThrowVelocity;
var vector						Gravity;

//Obstacle avoidance dodging
var int							DodgingCounter;
var vector						PrevDodgingDir;
var bool						bIsDodging;
var int							StopCounter;

//Goal Status
var int							LastGoalStatus;
var GoalType					LastGoalType;
var Name						LastGoalID;
var Name						LastTransKey;

//Patrols
var BSpline						PatrolSpline;
var bool						bPatrolPlayAnim;
var bool						bPatrolTurnToFocus;
var bool						bPatrolSleep;
var int							iCurrentPatrolAnim;
var int							iCurrentPatrolCycle;


// Side Routine Actions (SRAs)
const							SRA_TIMEOUT_PERSONAL	= 1.0f;
var	ESRA						currentSRA;
var	float						fLastSRATimer;

//Follower & Leader stuff
var bool						bNeededByOtherNPC;

//DEBUG modifiers
Struct native Modifiers
{
	var float                       LightingMod;
	var float                       ExposureMod;
	var float                       MouvMod;
	var float                       FovMod;
	var float                       Luminosity;
	var float                       VisibilityFactor;
	var AIEventType	                EventType;
	var int                         iActorPointer;
};

var	    Array<Modifiers>            ModifierList;

//Firing
var bool						bFiring;
var bool						bCoverFire;
var		bool					bShootTarget;
var vector						TargetPosition;
var int							FireLocation;
var		float					NextFireTime;					// time (in level seconds) at which we are next allowed to fire our weapon
var float						MinTimeBeforeStop;
var int                         iCurrentBone;
var bool						bAboutToShotBlock;
var bool                        bTraceBoneCached;
var bool						bFired;
var int                         abHitHistory[10];
var int                         iCurrentHistoryIndex;
var int                         iNbHitHistory;
var int							iNbROFHistory;
var float                       NextPauseTime;
var eRateOfFireMode				eCurrentROF;
var bool						bFirstHit;

var actor                       CachedHitActor;
var int                         CachedPillTag;
var vector                      CachedHitLocation;
var vector                      CachedHitNormal;
var vector                      CachedStartTrace;
var vector                      CachedEndTrace;
var Material                    CachedHitMaterial;
var bool						CachedIntimidationFire;
var	float						CachedBulletDamage;
var bool						CachedProjHit;

//Patrol Focus
Struct native FocusPoint
{
	var	EInfoPoint	infopoint;
	var bool		bStillValidForPatrol;
	var bool		bValidForNextFocus;
	var	float		fDistance;
	var float		fDot;
};

Struct native PatrolPoint
{
	var EPatrolInfo		pPatrolInfo;
	var	vector			vPointLocation;
	var bool			bReverse;

	var EPatrolInfo		pPathPatrolInfo;
	var int				iSubPathIndex;

	var	MoveFlags		MoveFlag;
	var MoveFlags		WaitFlag;
	var	float			fTargetRatio;
};


var		PatrolPoint				CurrentPatrolPoint;

var		bool					bSwitchFocus;

var		vector					PrevStrictFocus;
var		vector					AimOriginalDir;
var		bool					bFocusWithGun;
var		bool					bListFilled;
var		Array<FocusPoint>		FocusPointList;
var		int						FocusFrameCount;
var		bool					bFocusNoisy;
var		bool					bFirstTime;
var		bool					bAtLeastOneValid;
var		float					FocusTimer;
var		int						invalidCounter;

//2 by 2 search
var     EAIPawn					AISPartner;
var		int						SearchMemberID;
var     int						iLastSide;			//0:None, 1:Right, 2:Left
var		float					AccelerateTimer;
var		bool					bInside;			//If pawns inside each other "bubble"
var		float					SearchStopTimer;
var		bool					bSearch2by2;
var		float					WalkRatio;

var		bool					bPatternControlSpeed;

//SearchManager
var		ESearchManager			SearchManager;					// Search Manager object -- query for search locations

//TEMP
var     Actor					TargetActorToFire;

//Debugging
var		bool					bTestFlashlight;
var		float					AICycles;						// for timing the current viewtarget
var     Array<vector>			DrawZones;

var		ETransitionController	m_pTransitionController;		// Transition Controller.
var		bool					m_bLookAtActive;				// Currently looking at something.
var		bool					m_bLookingRight;
var		int						m_iNumFrameResetSpeed;
var		float					m_fLastFramePatrolMoveRatioMult;
var		float					m_fNoAimTime;
var		float					m_fMovementNoiseSeed;
var		bool					m_bFreezeMovementRatio;
var		float					m_fTorsoRotation;
var		bool					m_bTurningAnticipationFocusPointActive;
var		vector					m_vTurningAnticipationFocusPoint;
var		float					m_fStressGunUpTimer;
var		float					m_fStressSwitchFocusTimer;
var		vector					m_vStressLookAtDir;
var		float					m_fStressTargetRatio;
var		float					m_fStressRatioSpeed;
var		int						m_iCachedPathStart;
var		int						m_iCachedPathEnd;
var		float					m_fCachedPathDist;
var		Array<vector>			m_vCachedPath;
var		bool					m_b180DegreeTurnRequested;
var		bool					m_bPerforming180DegreeTurn;
var		bool					m_bCurrentlyMovingBackward;

var		bool					m_bFollowWall;
var		Array<int>				m_iWallPresent;
var		Array<vector>			m_vFollowWallPath;
var		int						m_iFollowingRightWall;
var		bool					m_bResetRootBone;

var		bool					m_bTeleportedThisFrame;
var		bool					m_bNeedToSwitchBrain;
var		EAIController			m_pSwitchTarget;


var	vector TmpVector0;
var	vector TmpVector1;
var	vector TmpVector2;

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
native(1801) final function			AddGoal(EGoal  G, bool bReplaceDefault);
native(1802) final function			InitialSetup();
native(1803) final function			AddMemoryEvent(AIEventType	EventType);
native(1804) final function			UpdateCurrentNavIndex();
native(1805) final function bool	CalculateLadderDestination();
native(1806) final function			LockTriangle();
native(1807) final function			UnLockTriangle();
native(1808) final function			UpdateEnemyLocation(Actor EnemyPawn, bool bIsSeen, bool ForcedUpdate, optional bool bUseLastKnown);
native(2233) final function bool	CanIBeStand();
native(2253) final function			RestorePath();
native(2312) final function			GetOutState(ePatternState eState);
native(2313) final function bool	SetSpecialOpenDoorLocation(Pawn InteractPawn, eOpenDoorType openDoorType);
native(2314) final function bool	ShouldCloseDoor(EBaseDoor door);
native(2315) final function bool	AlarmPanelTouched(Actor Panel);
native(2321) final function			SetEnemy(Actor Enemy, optional bool bSendMessage);
native(2340) final function bool	AmIOnMyNavMesh(optional bool bDoNotConsiderSubNavMesh, optional bool bAcceptSlightlyOff, optional vector CheckLocation);
native(2344) final function			NotifyFlareLightOut();
native(2349) final function			AddEnemyInfo(EPawn aEnemyPawn);


native(2400) final function bool IsMovingBackward();
native(2401) final function Request180DegreeTurn();
native(2402) final function bool CanPerform180DegreeTurn();
native(2403) final function float GoalDistanceOnPath();
native(2404) final function int  GetEnemyIdx(Actor Enemy);
native(2405) final function bool IsWaitingForDoor();
native(2406) final function bool TestLadderOutLocation();

function bool CanPlayGasAnim()
{
	return !ePawn.bIsOtomo;
}

function SetSleeping(bool bSleep)
{
	bSleeping = bSleep;
	ePawn.bCloseEyes = bSleep;
	ePawn.bNoSeeing = bSleep;
}

function NotifyAction()
{
	bNotifyAction = true;
	if (Pattern != None)
		Pattern.NotifyAction();
}

function NotifyFlashlight()
{
	if (Pattern != None)
		Pattern.NotifyFlashlight();
}

function NotifyWeapon1()
{
	if (Pattern != None)
		Pattern.NotifyWeapon1();
}

function NotifyWeapon()
{
	//log(ePawn.Tag $ "(" $ ePawn $ ") EAIController NotifyWeapon ePawn.HandItem=" @ ePawn.HandItem @ " ePawn.CurrentWeapon=" @ ePawn.CurrentWeapon);
	//In case gun is not in hand
	if (ePawn.HandItem != ePawn.CurrentWeapon)
		ePawn.AttachWeaponToHand(false);
}

function NotifyLight()
{
	if (Pattern != None)
		Pattern.NotifyLight();
}
function SRA_AttachOn()
{
	if (currentSRA != None)
	{
		currentSRA.AttachOn();
	}
}

function NotifyHandOnGun()
{
	SetHandIK(true);
}

function NotifyHandOffGun()
{
	SetHandIK(false);
}

function SRA_AttachOff()
{
	if (currentSRA != None)
	{
		currentSRA.AttachOff();
	}
}

function SRA_ApplyImpulse()
{
	if (currentSRA != None)
	{
		currentSRA.ApplyImpulse(self);
	}
}

function SRA_AnimNotify()
{
	if (currentSRA != None)
	{
		currentSRA.AnimNotify(self);
	}
}

function OpenDoor();
function DoorStop();
function GetOutDoorState();

event SetFeetIK(bool in_activate)
{
	if (epawn.mUse2DIK)
	{
//will be set automatically when false (by the alpha)
		if (in_activate)
			epawn.mbFeetIKActive = true;
		epawn.ActivateBoneChain(epawn.LeftLegChainIKID, in_activate, 0.1f);
		epawn.ActivateBoneChain(epawn.RightLegChainIKID, in_activate, 0.1f);
		epawn.ValidateFeetIK(true);	//always blend the difference on NPC, not on Sam since he can pause and his feet must go down
	}
	else
	{
		epawn.mbFeetIKActive = false;
		epawn.ActivateBoneChain(epawn.LeftLegChainIKID, false, 0.1f);
		epawn.ActivateBoneChain(epawn.RightLegChainIKID, false, 0.1f);
		epawn.ValidateFeetIK(false); //always blend the difference on NPC, not on Sam since he can pause and his feet must go down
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
//		log("sethandik" $ in_activate $ " " $ epawn.LeftArmChainIKID $ " " $ epawn.RightArmChainIKID);
		//will be set automatically when false (by the alpha)
		if (in_activate)
			epawn.mbHandIKActive = true;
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

//----------------------------------------[Frederic Blais - 7 Mar 2001]-----
// Possess (Init)
//
//------------------------------------------------------------------------
function Possess(Pawn aPawn)
{
	Super.Possess(aPawn);

	EPawn			= EPawn(aPawn);
	//AIEvent			= Spawn(class'EAIEvent', Level);
	AIManager		= EchelonLevelInfo(Level).LevelAIManager;
	eGame			= EchelonGameInfo(Level.Game);

	AIManager.SubscribeActorToHWManager(self);

	Pattern	= Spawn(EPawn.BasicPatternClass, self);
	if (Pattern != None)
		Pattern.InitPattern();

	CurrentNavIndex = -1;
	GoalNavIndex = -1;
	bNeedNewPath = true;
	EnvironmentCheckTimer = 0.25 * FRand();

	InitialSetup();

	EPawn.InitAnims();

	if (ePawn.WeaponHandedness == 1)
		EPawn.AttachWeaponToHand(true);//Attach it to AwayBone
	else
		EPawn.AttachWeaponToHand(false);
	ePawn.ResetZones();
}

function  NotifyReloading()
{
	AIEvent.EventType	= AI_NEED_RELOAD;
	AIManager.AIEventCallBack(self, AIEvent);
}

event NotifyShotJustMissed(Pawn Instigator)
{
	local int i;

	if (Instigator != None)
	{
		UpdateEnemyLocation(Instigator, false, true);

		for (i = 0; i < EnemyInfo.Length; i++)
		{
			if (EnemyInfo[i].EPawn == Instigator)
			{
				EnemyInfo[i].LastShotMissedTime[1] = EnemyInfo[i].LastShotMissedTime[0];
				EnemyInfo[i].LastShotMissedTime[0] = Level.TimeSeconds;
				break;
			}
		}

		AIEvent.EventType	= AI_SHOT_JUST_MISSED;
		AIEvent.EventTarget = Instigator;
		AIManager.AIEventCallBack(self, AIEvent);
	}
}



function MoveFlags GetNPCCurrentMoveFlag()
{
	return LastMoveFlag;
}
function Name	   GetNPCCurrentGoalID()
{
	return GoalList.pHead.GoalID;
}


//CleanUP/////////////////////////////////////////////////////////////////

//Notify
function NotifyKilledPlayer(EPawn Player)
{
}
//event AnimEnd(int Channel){}
function NotifyOutOfAmmo()
{
}



//Events
event InitPatrolNetwork(Name PatrolPointTag)
{
}
function Trigger(Actor other, Pawn EventInstigator, optional Name EventID)
{
}
event GotoStateSafe(name State)
{
	GotoState(State);
}

event int GetTurnSpeed()
{
	return ePawn.TurnSpeed_Default;
}
event AttackFromCover(CoverAttackDir dir)
{
}
event bool SelectItem(class<EInventoryItem> ItemClass)
{
	return false;
}
event DropSelectedItem(vector DropVelocity)
{
}
event SeePlayer(Pawn SeenPlayer)
{
}
event SetGrenadeTime(float Time)
{
}
event StartedMoving()
{
	if (EPawn.Velocity == Vect(0, 0, 0))
	{
		UpdateFocusSwitching(ePawn.BaseMoveFlags);
	}
}
event StoppedMoving()
{
	if (EPawn.Velocity != Vect(0, 0, 0))
	{
		UpdateFocusSwitching(ePawn.BaseMoveFlags);
	}
}
event float GetPersonalityUpdateTime()
{
	return 0.0f;
}
event bool TargetIsFiring()
{
	return false;
}
event CheckHidePoints()
{
}


//Functions

function plog(coerce string S)
{
}
function touch(actor other)
{
}
function UnTouch(actor Other)
{
}
function NavigationPoint GetNavigationPoint(Name NavPointTag)
{
	return none;
}
function GetReactionAnim(out name Anim, out name AnimB, out float BlendAlpha, optional eReactionAnimGroup ReactionGroup)
{
	ePawn.GetReactionAnim(Anim, AnimB, BlendAlpha, ReactionGroup);
}
function MonitorAlertState(float deltaTime)
{
}
function vector GetTargetPosition()
{
	return TargetPosition;
}
function Vector AdjustTarget(Vector ShotDirection)
{
	return ShotDirection;
}
function UpdateFocusSwitching(MoveFlags CurMoveFlags)
{
}
function TimedForceFire()
{
}
function Timer()
{
}
event EnemyNotVisible()
{
}
event bool InitInteraction(Actor InteractObject)
{
	return false;
}
event bool BeginInteraction()
{
	return false;
}
event UnlockLadder()
{
}
Event SetCurrentLadder(int LadderID)
{
}
event ClimbLadder(bool bClimbingUp)
{
}

event ThrowObject()
{
	GoToState('s_Throwing');
}

event float GetMaximumAimAngle()
{
	return ePawn.MaxAimAngle_Default;
}
event float GetMaximumLookAtAngle()
{
	return ePawn.MaxLookAtAngle_Default;
}


state s_Throwing
{
	function BeginState()
	{
		bThrowingDone = false;
	}

	function EndState()
	{
		bThrowingDone = true;
	}

begin:
	ePawn.AttachToBone(ePawn.HandItem, 'CellBone');
	ePawn.PlayAnimOnly(ThrowAnim);
	FinishAnim();
	GoToState('s_Default');

}


event GoOnChair(bool bGoIntoChair)
{
	if (bGoIntoChair)
	{
		GoToState('s_Chair', 'GoIntoChair');
	}
	else
	{
		ePawn.AElectrocution = ePawn.AElectrocutionStand;
		if (FurnitureSide == FS_Front)
			GoToState('s_Chair', 'GoOutofChair');
		else
			GoToState('s_Chair', 'GoOutofChairSide');
	}
}

event GoOnBed(bool bGoIntoBed)
{
	if (bGoIntoBed)
		GoToState('s_Bed', 'GoIntoBed');
	else
		GoToState('s_Bed', 'GoOutofBed');
}

event GoOnLadder(bool bGoUp)
{
	if (bGoUp)
		GoToState('s_NarrowLadder', 'GrabFromGround');
	else
		GoToState('s_NarrowLadder', 'GrabFromTop');
}

event SetDoorInteractionLocation(eOpenDoorType openType)
{
	if (openType == ODT_Normal || openType == ODT_Cautious)
		(baseDoor.GetInteraction(ePawn)).SetInteractLocation(ePawn);
	else
	{
		if (!SetSpecialOpenDoorLocation(ePawn, openType))
		{
			(baseDoor.GetInteraction(ePawn)).SetInteractLocation(ePawn);
			OpenDoorType = ODT_Normal;
		}
	}
}

event GoConveyor()
{
	GoToState('s_Conveyor');
}

state s_Chair
{
	function BeginState()
	{
		bChairMode = true;
		ePawn.bWantsToCrouch = false;
		ePawn.bCollides = false;
		EPawn.BasicPhysics = PHYS_None;
	}

	function EndState()
	{
		bSitting = false;//Can get here without passing by goOutOfChair ex. NPC grabbed
		SetSleeping(false);
		FurnitureStep = FST_None;
		CurrentFurniture = None;
		UpdateCurrentNavIndex();
		bChairMode = false;
		ePawn.bCollides = true;
		EPawn.BasicPhysics = PHYS_Walking;

		if (Pattern != None)
			Pattern.CheckForDrawGun();

		ePawn.m_pDummy.ClearLocation();
		ePawn.StopAllVoicesActor();
	}

	function EndEvent()
	{
		GoToState(, 'Interrupted');
	}

	function MoveToDestinationFailed()
	{
		log(ePawn @ EPawn @ GetStateName() @ "### MoveToDestinationFailed ###");
	}

	function bool ShouldChooseDeathAnim(optional bool bElectrocution)
	{
		if (bElectrocution && FurnitureStep == FST_On)
			return true;
		else
			return false;
	}

	function bool CanPlayGasAnim()
	{
		return false;
	}

GoIntoChair:
	ePawn.PauseAnim(epawn.MOVEMENT_OVERLAY_CHANNEL, true);
	ePawn.PauseAnim(epawn.BASEMOVEMENTCHANNEL, true);

	//quand c'est termine:
	epawn.AnimBlendToAlpha(EPawn.MOVEMENT_OVERLAY_CHANNEL, 0.0, 0.1f);

	//******** PART 1 ****************
	//Playanim + root motion + smooth with end of walk transition
	log(ePawn @ "### Sit PART 1 ### EPawn Location" @ EPawn.Location @ "GoToFurniture" @ GoToFurniture @ "Tag" @ GoToFurniture.Tag @ "FurnitureGoToPoint" @ FurnitureGoToPoint);
	log(ePawn @ "### Current Goal" @ GoalList.pHead.GoalID @ "Goal Priority" @ GoalList.pHead.Priority);
	if (FurnitureSide == FS_Front)
	{
		if (bStopRightFoot)
			ePawn.PlayAnim(ePawn.ASitFront1R, 1.0f, fStartTweenTime, ePawn.REFPOSECHANNEL);
		else
			ePawn.PlayAnim(ePawn.ASitFront1L, 1.0f, fStartTweenTime, ePawn.REFPOSECHANNEL);
	}
	else if (FurnitureSide == FS_Right)
	{
		if (bStopRightFoot)
			ePawn.PlayAnim(ePawn.ASitRight1R, 1.0f, fStartTweenTime, ePawn.REFPOSECHANNEL);
		else
			ePawn.PlayAnim(ePawn.ASitRight1L, 1.0f, fStartTweenTime, ePawn.REFPOSECHANNEL);
	}
	else
	{
		if (bStopRightFoot)
			ePawn.PlayAnim(ePawn.ASitLeft1R, 1.0f, fStartTweenTime, ePawn.REFPOSECHANNEL);
		else
			ePawn.PlayAnim(ePawn.ASitLeft1L, 1.0f, fStartTweenTime, ePawn.REFPOSECHANNEL);
	}
	epawn.AnimBlendToAlpha(EPawn.REFPOSECHANNEL, 1.0, 0.0f);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim(EPawn.REFPOSECHANNEL);

	//quand c'est termine:
	epawn.AnimBlendParams(ePawn.MOVEMENT_OVERLAY_CHANNEL, 0.0f, 0.0f, 0.0f);
	epawn.AnimBlendParams(ePawn.REFPOSECHANNEL, 0.0f, 0.0f, 0.0f);

	//******** PART 2 ****************
	log(ePawn @ "### Sit PART 2 ###");

	if (ePawn.CurrentWeapon != None)
	{
		if (ePawn.WeaponHandedness == 2)
			ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, epawn.TRANSITIONCHANNEL); // dummy attach
		else
			ePawn.AttachToBone(ePawn.CurrentWeapon, 'OneHandAwayBone', -1, 0);

		ePawn.HandItem = None;
	}

	if (FurnitureSide == FS_Front)
		ePawn.PlayAnim(ePawn.ASitFront2, 1.0f, 0.0f, ePawn.BASEMOVEMENTCHANNEL);
	else if (FurnitureSide == FS_Right)
		ePawn.PlayAnim(ePawn.ASitRight2, 1.0f, 0.0f, ePawn.BASEMOVEMENTCHANNEL);
	else
		ePawn.PlayAnim(ePawn.ASitLeft2, 1.0f, 0.0f, ePawn.BASEMOVEMENTCHANNEL);

	ePawn.PauseAnim(epawn.BASEMOVEMENTCHANNEL, true);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL, 0.0, 0.1f);

	ePawn.SetPhysics(PHYS_Linear);

	if (FurnitureSide == FS_Front)
		ePawn.m_locationEnd = GoToFurniture.ToWorld(ePawn.m_ChairAnimOffsetFront);
	else if (FurnitureSide == FS_Right)
		ePawn.m_locationEnd = GoToFurniture.ToWorld(ePawn.m_ChairAnimOffsetRight);
	else
		ePawn.m_locationEnd = GoToFurniture.ToWorld(ePawn.m_ChairAnimOffsetLeft);

	ePawn.m_locationEnd.Z = ePawn.location.Z;

	if (FurnitureSide == FS_Front)
	{
		TempFloat = VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime(ePawn.ASitFront2);
		MoveToDestination(TempFloat, false, ePawn.ASitFront2, iRotationSpeed, 0.0f);
	}
	else if (FurnitureSide == FS_Right)
	{
		TempFloat = VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime(ePawn.ASitRight2);
		MoveToDestination(TempFloat, false, ePawn.ASitRight2, iRotationSpeed, 0.0f);
	}
	else
	{
		TempFloat = VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime(ePawn.ASitLeft2);
		MoveToDestination(TempFloat, false, ePawn.ASitLeft2, iRotationSpeed, 0.0f);
	}

	//Reset channel used by MoveToDestination
	epawn.AnimBlendParams(epawn.TRANSITIONCHANNEL, 0.0f, 0.0f, 0.0f);

	//******** PART 3 ****************
	log(ePawn @ "### Sit PART 3 ###");

	if (ePawn.CurrentWeapon != None)
	{
		if (ePawn.WeaponHandedness == 2)
			ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, 0); // dummy attach
		else
			ePawn.AttachToBone(ePawn.CurrentWeapon, 'OneHandAwayBone', -1, 0);

		ePawn.HandItem = None;
	}

	if (FurnitureSide == FS_Front)
		ePawn.PlayAnimOnly(ePawn.ASitFront3);
	else if (FurnitureSide == FS_Right)
		ePawn.PlayAnimOnly(ePawn.ASitRight3);
	else
		ePawn.PlayAnimOnly(ePawn.ASitLeft3);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();

	if (FurnitureSide == FS_Front)
		ePawn.PlayAnimOnly(EPawn.AWaitSitS);
	else
		ePawn.PlayAnimOnly(EPawn.ASitWaitDesk);
	ePawn.SetPhysics(PHYS_None);

	if (FurnitureSide == FS_Front)
		EPawn.AWait = EPawn.AWaitSitS;
	else
		EPawn.AWait = EPawn.ASitWaitDesk;
	ePawn.AWaitTweenTime = 0.000000;
	bSitting = true;
	FurnitureStep = FST_On;
	ePawn.AElectrocution = ePawn.AElectrocutionSit;
	//Handle interruption WHILE sitting down and goal changed to one that comes from brain
	//If that's the case, we don't want to trigger the pattern.
	if (Pattern != None && (Pattern.IsCurrentGoalFromScriptedPattern() || Pattern.IsCurrentGoalDefault()))
		CurrentFurniture.TriggerPattern();

	//Reserve Location for exiting the chair
	GetAxes(CurrentFurniture.Rotation, TmpVector0, TmpVector1, TmpVector2);
	if (FurnitureSide == FS_Front)
	{
		TmpVector2 = CurrentFurniture.Location + TmpVector0 * 60.0f;
		TmpVector2.Z += ePawn.CollisionHeight;
		ePawn.m_pDummy.ReserveLocation(TmpVector2);
	}
	else
	{
		TmpVector2 = CurrentFurniture.Location + TmpVector1 * -65.0f;
		TmpVector2.Z += ePawn.CollisionHeight;
		ePawn.m_pDummy.ReserveLocation(TmpVector2);
	}

	Stop;

GoOutofChair:
	bSitting = false;
	SetSleeping(false);

	if (Pattern != None && Pattern.IsStressed())
		GoToState(, 'GoOutofChairFast');
	else
		ePawn.PlayAnimOnly(EPawn.AStandUpF, , 0.3f);

	ePawn.SetPhysics(PHYS_RootMotion);

	if (ePawn.CurrentWeapon != None && ePawn.WeaponHandedness == 2)
		ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, 0); // dummy attach

	FinishAnim();

	if (ePawn.CurrentWeapon != None && ePawn.WeaponHandedness == 2)
	{
		ePawn.HandItem = ePawn.CurrentWeapon;
		ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);
	}

	ePawn.PlayAnimOnly(EPawn.AWalk, , 0.2f);
	ePawn.SetPhysics(EPawn.BasicPhysics);

	GoToState('s_Default');

GoOutofChairFast:
	ePawn.PlayAnim(ePawn.ASittStFsBg, 1.0f, 0.0f, ePawn.REFPOSECHANNEL);
	ePawn.SetPhysics(PHYS_Linear);
	epawn.AnimBlendParams(ePawn.REFPOSECHANNEL, 0.0f, 0.0f, 0.0f);
	ePawn.AnimBlendToAlpha(ePawn.REFPOSECHANNEL, 1.0f, ePawn.GetAnimTime(ePawn.ASittStFsBg) * 0.8f);

	if (ePawn.CurrentWeapon != None && ePawn.WeaponHandedness == 2)
		ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, ePawn.REFPOSECHANNEL); // dummy attach

	TempFloat = VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime(ePawn.ASittStFsBg);
	MoveToDestination(TempFloat, false, , iRotationSpeed);

	//Reset channel used by MoveToDestination
	epawn.AnimBlendParams(epawn.TRANSITIONCHANNEL, 0.0f, 0.0f, 0.0f);

	FinishAnim(ePawn.REFPOSECHANNEL);
	epawn.AnimBlendParams(ePawn.REFPOSECHANNEL, 0.0f, 0.0f, 0.0f);

	ePawn.PlayAnimOnly(EPawn.ASittStFsMd);
	ePawn.SetPhysics(PHYS_RootMotion);

	if (ePawn.CurrentWeapon != None && ePawn.WeaponHandedness == 2)
		ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, 0); // dummy attach

	FinishAnim();

	if (ePawn.CurrentWeapon != None && ePawn.WeaponHandedness == 2)
	{
		ePawn.HandItem = ePawn.CurrentWeapon;
		ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);
	}

	ePawn.PlayAnimOnly(EPawn.AWaitGD, , 0.2f);
	ePawn.SetPhysics(EPawn.BasicPhysics);

	if (ePawn.bIsStunned)
	{
		log("GoToState s_Stunned");
		ePawn.GoToState('s_Stunned', 'Stunned');
	}
	else
	{
		GoToState('s_Default');
	}

GoOutofChairSide:
	bSitting = false;
	SetSleeping(false);

	if (Pattern != None && Pattern.IsStressed())
		GoToState(, 'GoOutofChairSideFast');

	if (FurnitureSide == FS_Right)
		ePawn.PlayAnimOnly(EPawn.AStandUpRightSide, 1.0f, 0.3f);
	else
		ePawn.PlayAnimOnly(EPawn.AStandUpLeftSide, 1.0f, 0.3f);

	ePawn.SetPhysics(PHYS_RootMotion);

	if (ePawn.CurrentWeapon != None && ePawn.WeaponHandedness == 2)
		ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, 0); // dummy attach

	FinishAnim();

	if (ePawn.CurrentWeapon != None && ePawn.WeaponHandedness == 2)
	{
		ePawn.HandItem = ePawn.CurrentWeapon;
		ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);
	}

	ePawn.PlayAnimOnly(EPawn.AWalk, , 0.2f);
	ePawn.SetPhysics(PHYS_Walking);

	GoToState('s_Default');

GoOutofChairSideFast:
	ePawn.PlayAnim(ePawn.ASittStFsBg, 0.5f, 0.0f, ePawn.REFPOSECHANNEL);
	ePawn.SetPhysics(PHYS_Linear);
	epawn.AnimBlendParams(ePawn.REFPOSECHANNEL, 0.0f, 0.0f, 0.0f);
	ePawn.AnimBlendToAlpha(ePawn.REFPOSECHANNEL, 1.0f, 2 * ePawn.GetAnimTime(ePawn.ASittStFsBg) * 0.8f);

	if (ePawn.CurrentWeapon != None && ePawn.WeaponHandedness == 2)
		ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, ePawn.REFPOSECHANNEL); // dummy attach

	//TempFloat = VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime(ePawn.ASitLeft2);
	MoveToDestination(250f, false, , iRotationSpeed);

	//Reset channel used by MoveToDestination
	epawn.AnimBlendParams(epawn.TRANSITIONCHANNEL, 0.0f, 0.0f, 0.0f);

	FinishAnim(ePawn.REFPOSECHANNEL);
	epawn.AnimBlendParams(ePawn.REFPOSECHANNEL, 0.0f, 0.0f, 0.0f);

	ePawn.PlayAnimOnly(EPawn.ASittStFsMd);
	ePawn.SetPhysics(PHYS_RootMotion);

	if (ePawn.CurrentWeapon != None && ePawn.WeaponHandedness == 2)
		ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, 0); // dummy attach

	FinishAnim();

	if (ePawn.CurrentWeapon != None && ePawn.WeaponHandedness == 2)
	{
		ePawn.HandItem = ePawn.CurrentWeapon;
		ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);
	}

	ePawn.PlayAnimOnly(EPawn.AWaitGD, , 0.2f);
	ePawn.SetPhysics(EPawn.BasicPhysics);

	if (ePawn.bIsStunned)
	{
		log("GoToState s_Stunned");
		ePawn.GoToState('s_Stunned', 'Stunned');
	}
	else
	{
		GoToState('s_Default');
	}
	Stop;


Interrupted:
	epawn.AnimBlendToAlpha(EPawn.MOVEMENT_OVERLAY_CHANNEL, 0.0, 0.1f);
	epawn.AnimBlendToAlpha(EPawn.REFPOSECHANNEL, 0.0, 0.1f);
	epawn.AnimBlendToAlpha(EPawn.TRANSITIONCHANNEL, 0.0, 0.1f);

	if (FurnitureSide == FS_Front)
		GoToState('s_Chair', 'GoOutofChair');
	else
		GoToState('s_Chair', 'GoOutofChairSide');
}

state s_Bed
{
	function BeginState()
	{
		bBedMode = true;
		ePawn.bWantsToCrouch = false;
	}

	function EndState()
	{
		SetSleeping(false);
		FurnitureStep = FST_None;
		CurrentFurniture = None;
		UpdateCurrentNavIndex();
		bBedMode = false;

		if (Pattern != None)
			Pattern.CheckForDrawGun();

		//log(ePawn @ "########### s_Bed EndState FurnitureStep" @ FurnitureStep);
	}

	function MoveToDestinationFailed()
	{
		log(self @ EPawn @ GetStateName() @ "################# MoveToDestinationFailed ################");
	}

	function NotifyWeapon()
	{
		//In case gun is not in hand
		if (ePawn.HandItem != ePawn.CurrentWeapon)
			ePawn.AttachWeaponToHand(false);
	}

	function bool ShouldChooseDeathAnim(optional bool bElectrocution)
	{
		if (bElectrocution && FurnitureStep == FST_On)
			return true;
		else
			return false;
	}

	function bool CanPlayGasAnim()
	{
		return false;
	}

GoIntoBed:
	bGoingToBed = true;
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(eGame.m_minInterpolSpeed);

	if (FurnitureSide == FS_Left)
		ePawn.PlayAnimOnly(EPawn.ABedLayDownL, , 0.5f);
	else
		ePawn.PlayAnimOnly(EPawn.ABedLayDownR, , 0.5f);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();

	ePawn.PlayAnimOnly(EPawn.ABedWait);
	ePawn.SetPhysics(PHYS_None);
	//Use correct Anim with correct Tweentime when on bed
	EPawn.AWait = EPawn.ABedWait;
	ePawn.AWaitTweenTime = 0.000000;
	FurnitureStep = FST_On;
	ePawn.AElectrocution = ePawn.AElectrocutionLaid;
	SetSleeping(true);
	//Handle interruption WHILE sitting down and goal changed to one that comes from brain
	//If that's the case, we don't want to trigger the pattern.
	if (Pattern != None && (Pattern.IsCurrentGoalFromScriptedPattern() || Pattern.IsCurrentGoalDefault()))
		CurrentFurniture.TriggerPattern();
	GoToState(, 'Finish');

GoOutofBed:
	//log(ePawn @ "########### 111 FurnitureStep" @ FurnitureStep);
	SetSleeping(false);
	ePawn.AElectrocution = ePawn.AElectrocutionStand;
	if (FurnitureSide == FS_Right)
	{
		if (Pattern != None && Pattern.IsStressed())
			ePawn.PlayAnimOnly(EPawn.ABedGetUpQuickR);
		else
			ePawn.PlayAnimOnly(EPawn.ABedGetUpR);
	}
	else
	{
		if (Pattern != None && Pattern.IsStressed())
			ePawn.PlayAnimOnly(EPawn.ABedGetUpQuickL);
		else
			ePawn.PlayAnimOnly(EPawn.ABedGetUpL);
	}
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	//log(ePawn @ "########### 222 FurnitureStep" @ FurnitureStep);
	GoToState('s_Default');

Finish:
}

state s_NarrowLadder
{
	function BeginState()
	{
		ePawn.bIgnorePawnsCollision = false;
		bLadderMode = true;
		ePawn.bWantsToCrouch = false;
		bSlidingDown = false;
		bGoFast = false;
		EPawn.m_pDummy.ReserveLocation(vLadderOutPoint, true);
		bOnLadder = false;
	}

	function EndState()
	{
		ePawn.bIgnorePawnsCollision = true;
		UpdateCurrentNavIndex();
		bLadderMode = false;
		UnLockTriangle();
		ePawn.MirrorAnim(false);
		EPawn.m_pDummy.ClearLocation();
		GetOutState(PS_Ladder);
		bOnLadder = false;
	}

	function MoveToDestinationFailed()
	{
		log(self @ EPawn @ GetStateName() @ "### MoveToDestinationFailed ###");
	}

	function Tick(float DeltaTime)
	{
		if (bSlidingDown == true)
		{
			ePawn.Acceleration.Z = DampFloat(ePawn.Acceleration.Z, eGame.m_NLDownwardSpeed * 4.0, 400.0f, Level.m_dT);
			if (!ePawn.FastPointCheck(ePawn.Location + vect(0, 0, -10.0), ePawn.GetExtent(), ETT_AsPlayer, true))
			{
				GoToState(, 'OutBottomSlide');
			}
		}

		if (ePawn.bIsStunned)
		{
			ePawn.TakeDamage(ePawn.Health / 2, None, ePawn.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Knock, ePawn.P_Head);
		}
	}

	function NotifyAction()
	{
		if (ePawn.WeaponHandedness == 1)
		{
			ePawn.HandItem = ePawn.CurrentWeapon;
			ePawn.AttachToBone(ePawn.CurrentWeapon, ePawn.WeaponBone);
		}
	}

	function bool HitSomething(vector HitNormal, Actor HitActor)
	{
		local EPlayerController epc;

		if (HitActor.bIsPawn)
		{
			//We are above Pawn
			if (HitNormal.Z > 0)
			{
				if (HitActor.bIsPlayerPawn)
				{
					epc = EPlayerController(EPawn(HitActor).Controller);
					if ((epc.GetStateName() == 's_NarrowLadder' ||
						epc.GetStateName() == 's_NarrowLadderSlideDown') && !epc.m_SMInTrans)
					{
						EPlayerController(EPawn(HitActor).Controller).DuckRelease();
					}
					else if (epc.GetStateName() != 's_PlayerJumping')
					{
						HitActor.TakeDamage(10000, None, HitActor.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Crush);
					}
				}
				else
				{
					HitActor.TakeDamage(EPawn(HitActor).Health / 2, None, HitActor.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Knock, EPawn(HitActor).P_Head);
				}
			}
			else //We are below other pawn
			{
				if (HitActor.bIsPlayerPawn)
				{
					//Knock ourself out
					ePawn.TakeDamage(ePawn.Health / 2, None, ePawn.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Knock, ePawn.P_Head);
				}
			}
		}

		return true;
	}

	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		return HitSomething(HitNormal, HitActor);
	}

	event bool NotifyHitWall(vector HitNormal, Actor HitActor)
	{
		return HitSomething(HitNormal, HitActor);
	}

GrabFromGround:
	bDirectionDown = false;
	bShouldGoDown = false;
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(eGame.m_minInterpolSpeed);

	//For One-handed, keep gun in hand for now
	if (ePawn.WeaponHandedness == 2 && ePawn.CurrentWeapon != None)
	{
		ePawn.HandItem = None;
		ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, 0);
		ePawn.PlayAnimOnly(ePawn.AHolsterGun, , 0.4);
		FinishAnim();
		ePawn.AttachToBone(ePawn.CurrentWeapon, ePawn.TwoHandAwayBone);
	}

	bOnLadder = true;
	ePawn.m_currentHand = CHLEFT;
	ePawn.PlayAnimOnly(EPawn.ANLInBottom, , 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	if (bShouldGoDown)
		GoToState(, 'CheckDown');
	else
		GoToState(, 'CheckUp');

CheckUp:
	TestLadderOutLocation();
	TempBool = CalculateLadderDestination();
	ePawn.SetLocation(ePawn.m_LocationEnd);

	if (TempBool)
		GoToState(, 'OutTop');
	else
		GoToState(, 'GoUp');

GrabFromTop:
	//log(ePawn @ "###### GrabFromTop");
	bDirectionDown = true;
	bShouldGoDown = true;
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(eGame.m_minInterpolSpeed);

	//For One-handed, keep gun in hand for now
	if (ePawn.WeaponHandedness == 2 && ePawn.CurrentWeapon != None)
	{
		ePawn.HandItem = None;
		ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, 0);
		if (Pattern != None && Pattern.IsStressed())
			ePawn.PlayAnimOnly(ePawn.AHolsterGun, 1.5f, 0.2f);
		else
			ePawn.PlayAnimOnly(ePawn.AHolsterGun, 1.0f, 0.2f);
		FinishAnim();
		ePawn.AttachToBone(ePawn.CurrentWeapon, ePawn.TwoHandAwayBone);
	}

	bOnLadder = true;
	ePawn.m_currentHand = CHRIGHT;
	ePawn.PlayAnimOnly(EPawn.ANLInTop);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	if (bShouldGoDown)
		GoToState(, 'CheckDown');
	else
		GoToState(, 'CheckUp');

CheckDown:
	//log(ePawn @ "###### CheckDown");
	TestLadderOutLocation();
	if (!ePawn.FastPointCheck(ePawn.Location + vect(0, 0, -10.0), ePawn.GetExtent(), ETT_AsPlayer, true))
	{
		GoToState(, 'OutBottom');
	}
	else
	{
		if (bGoFast || (Pattern != None && Pattern.IsStressed()))
			GoToState(, 'GoDownSlide');
		else
			GoToState(, 'GoDown');
	}

GoUp:
	//log(ePawn @ "###### GoUp");
	TestLadderOutLocation();
	bDirectionDown = false;
	if (bGoFast)
		TempFloat = 1.5f;
	else
		TempFloat = 1.0f;

	ePawn.Acceleration.Z = TempFloat * eGame.m_NLUpwardSpeed;
	ePawn.PlayNarrowLadderUp(TempFloat);
	ePawn.SetPhysics(PHYS_Linear);
	FinishAnim();
	ePawn.MirrorAnim(false);
	TempBool = CalculateLadderDestination();
	ePawn.SetLocation(ePawn.m_LocationEnd);

	if (bShouldGoDown)
		GoToState(, 'GoDown');
	else if (TempBool)
		GoToState(, 'OutTop');
	else
		GoToState(, 'GoUp');

GoDown:
	//log(ePawn @ "###### GoDown");
	bDirectionDown = true;
	ePawn.Acceleration.Z = eGame.m_NLDownwardSpeed;
	ePawn.PlayNarrowLadderDown(1.0);
	ePawn.SetPhysics(PHYS_Linear);
	FinishAnim();
	ePawn.MirrorAnim(false);
	// Find justified position and move there
	CalculateLadderDestination();
	ePawn.SetLocation(ePawn.m_LocationEnd);

	if (bShouldGoDown)
		GoToState(, 'CheckDown');
	else
		GoToState(, 'GoUp');

GoDownSlide:
	//log(ePawn @ "###### GoDownSlide");
	TestLadderOutLocation();
	bDirectionDown = true;
	if (ePawn.m_currentHand == CHRIGHT)
		ePawn.MirrorAnim(true);
	else
		ePawn.MirrorAnim(false);
	ePawn.PlayAnimOnly(ePawn.ANLSlideDownBegin);
	ePawn.SetPhysics(PHYS_None);
	FinishAnim();
	ePawn.MirrorAnim(false);
	ePawn.Acceleration.Z = DampFloat(ePawn.Acceleration.Z, eGame.m_NLDownwardSpeed * 4.0, 400.0f, Level.m_dT);
	ePawn.PlayAnimOnly(ePawn.ANLSlideDown);
	ePawn.SetPhysics(PHYS_Linear);
	bSlidingDown = true;
	Stop;

OutBottomSlide:
	//log(ePawn @ "###### OutBottomSlide");
	bSlidingDown = false;
	bOnLadder = false;
	if (ePawn.CurrentWeapon != None)
	{
		if (ePawn.WeaponHandedness == 2)
			ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, 0);
		else if (ePawn.WeaponHandedness == 1)
		{
			if (ePawn.HandItem != ePawn.CurrentWeapon)
				ePawn.AttachWeaponToHand();
		}
	}
	ePawn.PlayAnimOnly(ePawn.ANLSlideDownEnd);
	if (ePawn.WeaponHandedness != 0)
		ePawn.SetPhysics(PHYS_RootMotion);
	else
		ePawn.SetPhysics(PHYS_None);
	FinishAnim();
	if (ePawn.WeaponHandedness == 2)
		ePawn.AttachWeaponToHand();

	GoToState('s_Default');

OutTop:
	TestLadderOutLocation();
	ePawn.PlayNarrowLadderTopUp(1.0);
	ePawn.SetPhysics(PHYS_None);
	FinishAnim();
	ePawn.mirrorAnim(false);

	ePawn.PlayAnimOnly(ePawn.ANLTopGetOutStart, 1.0f);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	bOnLadder = false;

	TempBool = ePawn.WeaponHandedness != 0 && (bGoFast || (Pattern != None && Pattern.IsStressed()));

	if (TempBool)
	{
		ePawn.PlayAnimOnly(ePawn.ANLTopGetOutEndGunOut, 1.0f);
		if (ePawn.WeaponHandedness == 2)
			ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, 0); // dummy attach
	}
	else
	{
		ePawn.PlayAnimOnly(ePawn.ANLTopGetOutEndNm, 1.0f);
	}

	ePawn.SetPhysics(PHYS_None);
	FinishAnim();

	if (TempBool)
	{
		if (ePawn.WeaponHandedness == 2)
		{
			ePawn.HandItem = ePawn.CurrentWeapon;
			ePawn.AttachToBone(ePawn.CurrentWeapon, ePawn.WeaponBone);
		}
		GoToState('s_Default');
	}
	else
	{
		GoToState(, 'OutEnd');
	}

OutBottom:
	//log(ePawn @ "###### OutBottom");
	bOnLadder = false;
	ePawn.PlayNarrowLadderOutBottom();
	ePawn.SetPhysics(PHYS_None);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	GoToState(, 'OutEnd');

OutEnd:
	//log(ePawn @ "###### OutEnd");
	if (ePawn.WeaponHandedness == 2 && ePawn.CurrentWeapon != None)
	{
		ePawn.AttachToBone(ePawn.CurrentWeapon, '', 0, 0);
		if (bGoFast || (Pattern != None && Pattern.IsStressed()))
			ePawn.PlayAnimOnly(ePawn.AHolsterGun, 1.5f, 0.2f, true);
		else
			ePawn.PlayAnimOnly(ePawn.AHolsterGun, , 0.2f, true);
		ePawn.SetPhysics(PHYS_None);
		FinishAnim();
		ePawn.HandItem = ePawn.CurrentWeapon;
		ePawn.AttachToBone(ePawn.CurrentWeapon, ePawn.WeaponBone);
	}

	GoToState('s_Default');
}

state s_OpenDoor
{
	function BeginState()
	{
		//log("############################## state s_OpenDoor BeginState() ##############################");
		ResetVariables();
	}

	function ResetVariables()
	{
		//log("############################## state s_OpenDoor ResetVariables() ##############################");
		bDoorMode = true;
		bDoorOpen = false;
		bBlockedDoor = false;
		bDoorRelease = false;
		bDoorReverse = false;
		bDoorBlocked = false;
	}

	function EndState()
	{
		//log("############################## state s_OpenDoor EndState() ##############################");
		//GetTriangles before unlocking them
		DoorCloseTriangle[0] = LockedTriangle[0];
		DoorCloseTriangle[1] = LockedTriangle[1];

		bDoorMode = false;
		DoorInteract = Interaction;
		if (ShouldCloseDoor(CurrentZoneDoor))
		{
			DoorToBeClosed = CurrentZoneDoor;
			vCloseDoorMiddle = tmpVect(0.0f, 0.0f, 0.0f);
		}
		else
		{
			bShouldCloseDoor = false;
			DoorToBeClosed = None;
		}

		bNeedCheckForDoor = true;

		if (Interaction != None)
			Interaction.PostInteract(self);

		log(self $ " s_OpenDoor EndState");

		if (Pattern != None)
			Pattern.CheckForDrawGun();

		if (ePawn.CurrentWeapon != None)
			ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);
	}

	//function called when door is blocked by something while opening
	function EndEvent()
	{
		bDoorBlocked = true;
		iDestTriangleNeedingDoor = -1;

		//Reset vars before replacing BlockedDoor
		if (BlockedDoor != None)
		{
			BlockedDoor.bLockedToNPC = false;
			(BlockedDoor.GetInteraction(ePawn)).bLock = false;
		}

		BlockedDoor = CurrentZoneDoor;
		BlockedDoorTime = Level.TimeSeconds;
		BlockedDoor.bLockedToNPC = true;
		(BlockedDoor.GetInteraction(ePawn)).bLock = true;

		if (Pattern != None)
		{
			Pattern.GoToState('s_Door', 'DoorIsBlocked');
		}

		//if (AIManager != None && AIManager.BarkManager != None && Pattern != None)
		//{
		//	Pattern.SetStress();
		//	AIManager.BarkManager.SendBarkRequest(EPawn, AI_DOOR_BLOCKED);
		//}

		if (!bDoorRelease)
		{
			log(self $ " s_OpenDoor EndEvent() called : Door not released, go to Blocked");
			GotoState(, 'Blocked');
		}
		else
		{
			log(self $ " s_OpenDoor function EndEvent called : Door released, continue");
		}
	}

	function NotifyAction()
	{
		log(self $ " function NotifyAction() called");
		//if bDoorOpen, then we are playing the anim backward because the door is blocked.
		log("############################## state s_OpenDoor NotifyAction() bDoorOpen" @ bDoorOpen @ "##########");
		if (!bDoorOpen)
		{
			if (BlockedDoor != None)
			{
				BlockedDoor.bLockedToNPC = false;
				(BlockedDoor.GetInteraction(ePawn)).bLock = false;
				BlockedDoor = None;
			}
			bDoorOpen = true;
			if (baseDoor.eStatus == DST_Closed)
			{
				//log("### baseDoor.Instigator ###" @ Instigator);
				Interaction.Interact(self);
			}
			else
			{
				//log("#### baseDoor.eStatus != DST_Closed ###");
				GetOutState(PS_Door);
				bUseDoorOpener = true;
				GoToState('s_Default');
			}
		}
	}

	function HandleDown()
	{
		//log("HandleDown() called");
		Interaction.KeyEvent("Handle", IST_Press, 1);
	}

	function HandleUp()
	{
		//log("HandleUp() called");
		Interaction.KeyEvent("Handle", IST_Release, 1);
		bDoorRelease = true;
	}

	function Tick(float DeltaTime)
	{
		if (bDoorFollowerReady && bDoorLeaderReady && OpenDoorType == ODT_Side)
		{
			bDoorFollowerReady = false;
			bDoorLeaderReady = false;
			GotoState(, 'DoorSideOpen');
		}
	}

	function DoorStop()
	{
		//log(self $ " function DoorStop() called");
		//ResetVariables();
		bDoorMode = false;

		//Magically open the door. Luke, use the force..
		if (Pattern != None && Pattern.bInAttack && baseDoor.eStatus == DST_Closed)
		{
			Interaction.Interact(self);
		}

		GotoState(, 'Nothing');
	}

	function OpenDoor()
	{
		//log(self $ " function OpenDoor() called");
		GotoState(, 'UnLocked');
	}

	function GetOutDoorState()
	{
		RestorePath();
		if (ePawn.Physics == PHYS_RootMotion)
		{
			ePawn.LoopAnimOnly(EPawn.AWait, , 0.2f);
			ePawn.SetPhysics(EPawn.BasicPhysics);
		}
		GoToState('s_Default');
	}

	function MoveToDestinationFailed()
	{
		log(self @ EPawn @ GetStateName() @ "### MoveToDestinationFailed ###");
	}


UnLocked:
	if (OpenDoorType == ODT_Side)
		GoToState(, 'DoorSide');
	else if (OpenDoorType == ODT_Cautious)
		GoToState(, 'Cautious');

	log(self $ "### Start of UnLocked ###");
	ResetVariables();
	Interaction.SetInteractLocation(EPawn);
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(eGame.m_minInterpolSpeed);

	ePawn.PlayAnimOnly(ePawn.ARelax, , 0.3f);
	ePawn.SetPhysics(EPawn.BasicPhysics);
	FinishAnim();

	if (!ePawn.bLeftSideDoor && ePawn.CurrentWeapon != None)
		ePawn.AttachToBone(ePawn.HandItem, '', 0, 0);

	//Begins with relax pose. Ends with walk pose
	if (ePawn.bLeftSideDoor)
		ePawn.PlayAnimOnly(ePawn.ADoorOpenLt);
	else
		ePawn.PlayAnimOnly(ePawn.ADoorOpenRt);

	ePawn.SetPhysics(PHYS_RootMotion);
	//log(self $ " s_OpenDoor UnLocked FinishAnim---");
	FinishAnim();
	//log(self $ " s_OpenDoor UnLocked FinishAnim+++");

	if (ePawn.CurrentWeapon != None)
		ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);

//	ePawn.LoopAnimOnly(EPawn.AWalk);
	ePawn.SetPhysics(EPawn.BasicPhysics);

	GoToState(, 'GetOut');

Cautious:
	log(self $ " Start of Cautious");
	ResetVariables();
	Interaction.SetInteractLocation(EPawn);
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(eGame.m_minInterpolSpeed);

	if (!ePawn.bLeftSideDoor && ePawn.CurrentWeapon != None)
		ePawn.AttachToBone(ePawn.HandItem, '', 0, 0);

	if (ePawn.bLeftSideDoor)
		ePawn.PlayAnimOnly(ePawn.ADoorOpenCautiousL);
	else
		ePawn.PlayAnimOnly(ePawn.ADoorOpenCautiousR);

	ePawn.SetPhysics(PHYS_RootMotion);
	//log(self $ " FinishAnim---");
	FinishAnim();
	//log(self $ " FinishAnim+++");

	if (ePawn.CurrentWeapon != None)
		ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);

	ePawn.PlayAnimOnly(ePawn.AWaitGU);
	ePawn.SetPhysics(EPawn.BasicPhysics);

	bFocusWithGun = true;
	bSwitchFocus = true;
	if (!bDoorBlocked)
	{
		Sleep(1.0);
		bFocusWithGun = false;
		bSwitchFocus = false;
	}
	else
		GoToState(, 'BlockedEnd');

	GoToState(, 'GetOut');

SlideOpen:
	ResetVariables();
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(eGame.m_minInterpolSpeed);

	//Order is critical
	if (ePawn.bLeftSideDoor)
	{
		if (LastMoveFlag == MOVE_CombatFastJog || LastMoveFlag == MOVE_StandJog)
			ePawn.PlayAnimOnly(ePawn.ADoorOpenSlideFastL);
		else
			ePawn.PlayAnimOnly(ePawn.ADoorOpenSlideL, , 0.3f);
	}
	else
	{
		if (LastMoveFlag == MOVE_CombatFastJog || LastMoveFlag == MOVE_StandJog)
			ePawn.PlayAnimOnly(ePawn.ADoorOpenSlideFastR);
		else
			ePawn.PlayAnimOnly(ePawn.ADoorOpenSlideR, , 0.3f);

	}

	if (LastMoveFlag == MOVE_CombatFastJog || LastMoveFlag == MOVE_StandJog)
	{
		baseDoor.MoveTime /= 3.0f;
	}

	ePawn.SetPhysics(EPawn.BasicPhysics);
	//log(self $ " FinishAnim---");
	FinishAnim();
	//log(self $ " FinishAnim+++");

	if (LastMoveFlag == MOVE_CombatFastJog || LastMoveFlag == MOVE_StandJog)
	{
		ePawn.MovementRatio = 1.0f;
		GetAxes(ePawn.Rotation, TmpVector0, TmpVector1, TmpVector2);
		ePawn.Velocity = TmpVector0 * 20.0f; //Set this so that we dont do any transition.
	}

	GoToState(, 'GetOut');


DoorSide:
	log("DoorSide");
	ResetVariables();
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(eGame.m_minInterpolSpeed);

	ePawn.PlayAnimOnly(ePawn.ABackWait, , 0.3f);
	ePawn.SetPhysics(EPawn.BasicPhysics);
	bDoorLeaderReady = true;
	if (Pattern != None && Pattern.Follower != None && !bDoorFollowerReady)
	{
		Stop;
	}
	else
	{
		GoToState(, 'DoorSideOpen');
	}

DoorSideOpen:
	//If one handed and Right
	if (!ePawn.bLeftSideDoor && EPawn.WeaponHandedness == 1)
		ePawn.AttachToBone(ePawn.HandItem, '', 0, 0);

	//Open anim
	if (ePawn.bLeftSideDoor)
		ePawn.PlayAnimOnly(ePawn.ADoorOpenPeekL);
	else
		ePawn.PlayAnimOnly(ePawn.ADoorOpenPeekR);
	FinishAnim();

	if (ePawn.CurrentWeapon != None)
		ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);

	Sleep(0.5);

	if (bDoorBlocked)
		GoToState(, 'BlockedEnd');

	//Peek anim
	if (ePawn.bLeftSideDoor)
		ePawn.PlayAnimOnly(ePawn.ABackPeekR);
	else
		ePawn.PlayAnimOnly(ePawn.ABackPeekL);
	FinishAnim();
	Sleep(0.3);

	//Peek anim reverse
	if (ePawn.bLeftSideDoor)
		ePawn.PlayAnimOnly(ePawn.ABackPeekR, , , true, true);
	else
		ePawn.PlayAnimOnly(ePawn.ABackPeekL, , , true, true);
	FinishAnim();
	Sleep(0.2);

	GoToState(, 'GetOut');

BashUnLocked:
	//log(ePawn $ " BashUnLocked");
	ResetVariables();
	ePawn.Velocity = vect(0, 0, 0);
	ePawn.Acceleration = vect(0, 0, 0);
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(eGame.m_minInterpolSpeed);
	ePawn.PlayAnimOnly(ePawn.AWait);
	//Pattern.GoToState('s_Door', 'BashWarning');
	Stop;

BashUnLockedContinue:
	//MoveToDestination(eGame.m_minInterpolSpeed);
	ePawn.PlayAnimOnly(ePawn.ADoorOpenKick);
	ePawn.SetPhysics(PHYS_RootMotion);
	//log(self $ " FinishAnim---");
	FinishAnim();
	//log(self $ " FinishAnim+++");


	ePawn.PlayAnimOnly(ePawn.AWaitGU);
	ePawn.SetPhysics(EPawn.BasicPhysics);

	bFocusWithGun = true;
	bSwitchFocus = true;

	if (!(Pattern != None && Pattern.bInAttack))
		Sleep(1.0f);

	bFocusWithGun = false;
	bSwitchFocus = false;

	GoToState(, 'GetOut');

GetOut:
	//Tell pattern to get out of state Door
	RestorePath();
	GetOutState(PS_Door);
	GoToState('s_Default');

Blocked:
	if (OpenDoorType == ODT_Normal)
		GoToState(, 'UnLocked_Block');
	else if (OpenDoorType == ODT_Side)
		GoToState(, 'DoorSide_Block');
	else if (OpenDoorType == ODT_Cautious)
		GoToState(, 'Cautious_Block');
	Stop;

UnLocked_Block:
	//log(self $ " UnLocked_Block");
	//Make sure handle goes back up
	HandleUp();
	//Play anim in reverse mode
	bDoorReverse = true;
	if (ePawn.bLeftSideDoor)
		ePawn.PlayAnimOnly(ePawn.ADoorOpenLt, , , true, true);
	else
		ePawn.PlayAnimOnly(ePawn.ADoorOpenRt, , , true, true);
	FinishAnim();

	if (ePawn.CurrentWeapon != None)
		ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);

	//Needs tween if from relax door open pose
	ePawn.PlayAnimOnly(EPawn.AWait, , 0.3f);
	ePawn.SetPhysics(EPawn.BasicPhysics);

	Sleep(0.25);
	GoToState(, 'BlockedEnd');

Cautious_Block:
	//log(self $ " Cautious_Block");
	//Make sure handle goes back up
	HandleUp();
	//Play anim in reverse mode
	bDoorReverse = true;
	if (ePawn.bLeftSideDoor)
		ePawn.PlayAnimOnly(ePawn.ADoorOpenCautiousL, , , true, true);
	else
		ePawn.PlayAnimOnly(ePawn.ADoorOpenCautiousR, , , true, true);
	FinishAnim();

	if (ePawn.CurrentWeapon != None)
		ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);

	ePawn.PlayAnimOnly(EPawn.AWait);
	ePawn.SetPhysics(EPawn.BasicPhysics);

	Sleep(1.0);
	GoToState(, 'BlockedEnd');

DoorSide_Block:
	//log(self $ " DoorSide_Block");
	//Make sure handle goes back up
	HandleUp();
	//Play anim in reverse mode
	bDoorReverse = true;
	if (ePawn.bLeftSideDoor)
		ePawn.PlayAnimOnly(ePawn.ADoorOpenPeekL, , , true, true);
	else
		ePawn.PlayAnimOnly(ePawn.ADoorOpenPeekR, , , true, true);
	FinishAnim();

	if (ePawn.CurrentWeapon != None)
		ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);

	ePawn.PlayAnimOnly(ePawn.ABackWait, , 0.3f);

	Sleep(1.0);
	GoToState(, 'BlockedEnd');

BlockedEnd:
	//log(self $ " BlockedEnd");
	bFocusWithGun = false;
	bSwitchFocus = false;
	ePawn.PlayAnimOnly(EPawn.AWait, , 0.3f);
	ePawn.SetPhysics(EPawn.BasicPhysics);
	FinishAnim();
	bBlockedDoor = true;
	Stop;

Nothing:
	Stop;
}

//For KeyPad and RetinalScanner
state s_DoorOpener
{
	function BeginState()
	{
		bDoorMode = true;
		bDoorOpen = false;
		DoorInteract = Interaction;
	}

	function EndState()
	{
		UpdateCurrentNavIndex();

		//If interaction is not the same, it means we now have to go through door Knob of swinwing door
		if (DoorInteract != baseDoor.GetInteraction(ePawn))
		{
			iDestTriangleNeedingDoor = -1;

			// Just make sure we know we have the door on our path.
			bNeedCheckForDoor = true;
		}
		else
		{
			if (ShouldCloseDoor(CurrentZoneDoor))
			{
				DoorToBeClosed = CurrentZoneDoor;
				vCloseDoorMiddle = tmpVect(0.0f, 0.0f, 0.0f);
			}
			else
			{
				bShouldCloseDoor = false;
				DoorToBeClosed = None;
			}
			//baseDoor = None;
		}

		if (Pattern != None)
			Pattern.CheckForDrawGun();

		bDoorMode = false;
		//RestorePath();
		//GetOutState(PS_Door);
		//GoToState('s_Default');
	}

	function DoorStop()
	{
		//log(self $ " function DoorStop() called");
		//ResetVariables();
		bDoorMode = false;

		//Magically open the door. Luke, use the force..
		if (Pattern != None && Pattern.bInAttack && baseDoor.eStatus == DST_Closed)
		{
			Interaction.Interact(self);
		}

		GotoState(, 'Nothing');
	}


	function GetOutDoorState()
	{
		RestorePath();
		if (ePawn.Physics == PHYS_RootMotion)
		{
			ePawn.LoopAnimOnly(EPawn.AWait, , 0.2f);
			ePawn.SetPhysics(EPawn.BasicPhysics);
		}
		GoToState('s_Default');
	}

	function MoveToDestinationFailed()
	{
		log(self @ EPawn @ GetStateName() @ "### MoveToDestinationFailed ###");
	}

GetOut:
	//Tell pattern to get out of state Door
	RestorePath();
	GetOutState(PS_Door);
	GoToState('s_Default');

begin:
	Interaction.SetInteractLocation(ePawn);

	//(otherwise, might have problem with the DoorOpener (retinal scanner or keypad) object)
//	ePawn.SetCollision(false);
	bNotResponsive = true;
	ePawn.bCollides = false;

	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(eGame.m_minInterpolSpeed);
	ePawn.SetPhysics(EPawn.BasicPhysics);

	//Renable collision once done
//	ePawn.SetCollision(true);
	bNotResponsive = false;
	ePawn.bCollides = true;
	GoToState(, 'AtDoorOpener');

}

state s_RetinalScanner extends s_DoorOpener
{
AtDoorOpener:
	// play interact animation
	ePawn.PlayAnimNoMovement(ePawn.ARetinalScanBegin, , 0.2);
	FinishAnim();
	Interaction.Interact(self);
	ePawn.LoopAnimOnly(ePawn.ARetinalScan, , 0.2);
	Stop;

RetinalEnd:
	ePawn.PlayAnimNoMovement(ePawn.ARetinalScanEnd, , 0.2);
	FinishAnim();
	//GoToState('s_Default');
	GoToState(, 'GetOut');
}

state s_KeyPadInteract extends s_DoorOpener
{
	function EndState()
	{
		Super.EndState();
		if (Interaction != None)
			Interaction.LockOwner(false);
	}

	function NotifyAction()
	{
		if (Interaction == None)
			return;

		Interaction.KeyEvent("Interaction", IST_Press, 1, 0, true);
		// If after interacting, the interaction is None, this means the code is completed for the Npc.
		if (Interaction == None)
		{
			//GoToState('s_Default');
			GoToState(, 'GetOut');
		}
	}

AtDoorOpener:
	Interaction.LockOwner(true);
	ePawn.LoopAnimOnly(ePawn.AKeyPadPress, , 0.2);
}

//
//	LADDERS, DOORS,RETINAL SCANNER,KEYPAD,ELEVATOR,SIT,THROW OBJECT,REVIVE ANOTHER NPC,PLACE WALLMINE
//  DISABLE WALL MINE, SWITCH ALARM,SWITCH OBJECT
//

event Revive(Pawn reviver)
{
}
event EchelonEnums.GoalStatus PlaceWallMine(vector Location)
{
	return GS_Executing;
}
event EchelonEnums.GoalStatus ThrowGrenade(vector Direction)
{
	return GS_Failure;
}
//event EnteringDoorRadius(EDoorMover Door){}
function LeavingDoorRadius()
{
}


// ----------------------------------------------------------------------
// damageAttitudeTo
// ----------------------------------------------------------------------
function damageAttitudeTo(pawn Other, float Damage, EDamageType DamageType, optional int PillTag)
{
	local int i;

	//log("***************************************** damageAttitudeTo: " $ Other $ " Enemy: " $ Enemy);

	if (DamageType == DM_None && Other != None)
	{
		AIEvent.EventType		= AI_TAKE_DAMAGE;
		AIEvent.EventTarget		= Other;
		AIEvent.EventLocation	= Other.Location;

		if (Other.bIsPawn)
		{
			//if no enemy assigned yet
			if (Enemy == None)
				SetEnemy(Other);

			for (i = 0; i < EnemyInfo.Length; i++)
			{
				if (EnemyInfo[i].EPawn == Other)
				{
					log("-" $ i);

					//change message type if necessary
					if (Other != Enemy)
						AIEvent.EventType = AI_TAKE_DAMAGE_OTHER_ENEMY;

					EnemyInfo[i].LastDamageTime[1] = EnemyInfo[i].LastDamageTime[0];
					EnemyInfo[i].LastDamageTime[0] = Level.TimeSeconds;
					break;
				}
			}

			UpdateEnemyLocation(Other, false, true);
		}

		AIManager.AIEventCallBack(self, AIEvent);

		//notify NPCs around...
		EPawn.Instigator = Other;
		MakeNoise(500.0f, AI_TAKE_DAMAGE, EPawn.Location, EPawn);
	}
}



// ----------------------------------------------------------------------
// state s_Grabbed
// ----------------------------------------------------------------------

state s_Grabbed
{
	function BeginState()
	{
		ePawn.m_pDummy.ClearLocation();
		ePawn.StopAllSoundsActor(true);
		ePawn.GotoState('s_Grabbed');
		AIEvent.EventType = AI_GRABBED;
		AIManager.AIEventCallBack(self, AIEvent);
		bNotResponsive = true;
		GrabReset();

		//Flashlight
		ePawn.DropFlashlight();
		bFlashlight = false;

		if (BlockedDoor != None)
		{
			BlockedDoor.bLockedToNPC = false;
			(BlockedDoor.GetInteraction(ePawn)).bLock = false;
			BlockedDoor = None;
		}

		//Reset All Emotions
		//Set Grabbed Emotion
		if (EPawn != None && EPawn.Emotions != None)
		{
			EPawn.Emotions.ClearAllEmotions();
			EPawn.Emotions.SetMood(EPawn.Emotions.EMT_Grabbed, 255, 0.5, 0.0, -1, true);
		}
	}

	function EndState()
	{
		local EGoal goal;

		if (ePawn != None) // anti-bug
		{
			ePawn.GotoState('s_Waiting');
			ePawn.bCollides = true;
			ePawn.SetCollision(true);

			ePawn.SelectWeapon();
			ePawn.InitAnims();
			//Attaching to bone away bone
			ePawn.AttachWeaponToHand(true);
		}

		AIEvent.EventType = AI_RELEASED;
		AIManager.AIEventCallBack(self, AIEvent);
		bNotResponsive = false;

		if (Pattern != None && !EPawn.bCannotStress)
		{
			//The NPC just got revived, so he is god dawn stressed
			Pattern.Stress_ReactionStep = S_HighStressA;
			//This call must be after bNotResponsive=false;
			Pattern.CheckForDrawGun();
		}

		goal = GoalList.GetCurrent();
		goal.bInitialized = false;
		PrevDestination = vect(0, 0, 0);

		if (LinkedPlayer.pawn.Physics == PHYS_Falling)
		{
			//trigger an attack against the player
			AIEvent.EventType		= AI_TAKE_DAMAGE;
			AIEvent.EventTarget		= LinkedPlayer.pawn;
			AIEvent.EventLocation	= LinkedPlayer.pawn.Location;
			AIManager.AIEventCallBack(self, AIEvent);
		}

		LinkedPlayer = None;
	}

	function GrabReset()
	{
		ePawn.CurrentYawDiff = 0; //reset turning
		GoalList.Reset();
		Interaction = none;
		bInTransition			= false;
		if (Pattern != None)
		{
			Pattern.bDisableMessages = false;
			Pattern.NPCInert();
			Pattern.GotoState('s_Default');
		}
	}

Fall:
	if (ePawn.Interaction != None)
		ENpcZoneInteraction(ePawn.Interaction).Release();
	ePawn.GotoState('s_Falling');
	ePawn.bCollides = true;
	ePawn.FindFallSpot();
	GotoState('s_Falling');

FinishAlone:
	EPawn.PlayAnimOnly(EPawn.AWait, , 0.2);
	Goto('EndConscious');

EndConscious:
	ePawn.SetPhysics(EPawn.BasicPhysics);

	if (ePawn.Interaction != None)
		ENpcZoneInteraction(ePawn.Interaction).Release();
	GotoState('s_default');
}

// ----------------------------------------------------------------------
// state s_Carried
// ----------------------------------------------------------------------

state s_Carried
{
	function BeginState()
	{
		bNotResponsive = true;
	}

	function EndState()
	{
		bNotResponsive = false;
	}
}


// ----------------------------------------------------------------------
// state s_Stunned -- we can't move for x seconds
//		waiting for Pawn to reset our state
// ----------------------------------------------------------------------

state s_Stunned
{
	function BeginState()
	{
		ePawn.CurrentYawDiff = 0;
		bNotResponsive = true;
		EnemyInfo[iEnemy].bEnemySeen = false;
		//UpdateEnemyLocation(EPawn.KillerActor, false, true); //Moved to EPawn ResolveDamageType function to not update enemy location when gassed by a stickycam
		GoalList.Reset();

		//Flashlight
		ePawn.DropFlashlight();
		bFlashlight = false;

		if (Pattern != None)
			Pattern.Stunned();
	}

	event GotoStateSafe(name State)
	{
	}

	function EndState()
	{
		bNotResponsive = false;
		EnemyInfo[iEnemy].bEnemySeen = false;
		if (Pattern != None)
		{
			Pattern.SetStress();
			AIEvent.EventType = AI_RECOVER_FROM_STUNNED;
			AIEvent.EventTarget = EPawn.KillerActor;
			AIManager.AIEventCallBack(self, AIEvent);
		}
	}
	function bool ShouldChooseDeathAnim(optional bool bElectrocution)
	{
		return true;
	}
}


// ----------------------------------------------------------------------
// state s_Groggy -- go here after being revived
// ----------------------------------------------------------------------
state s_Groggy
{
	function BeginState()
	{
		bNotResponsive = false;
		ePawn.TimeOfDeath = -1;
	}

	function EndState()
	{
		//bNotResponsive = false;

		if (Pattern != None && !EPawn.bCannotStress)
		{
			//The NPC just got revived, so he is god dawn stressed
			Pattern.Stress_ReactionStep = S_HighStressA;
			//This call must be after bNotResponsive=false;
			Pattern.CheckForDrawGun();
		}

		if (ePawn.Interaction != None)
			ePawn.Interaction.SetCollision(true);

		//Reset All Emotions
		//Set Stress Emotion
		if (EPawn != None && EPawn.Emotions != None)
		{
			EPawn.Emotions.ClearAllEmotions();
			EPawn.Emotions.SetMood(EPawn.Emotions.EMT_Stress, 255, 0.5, 0.0, -1, true);
		}
	}

begin:
	ePawn.CurrentYawDiff = 0;
	ePawn.HavokReturnSkeletalActorToAnimationSystem(ePawn.m_locationEnd, true);

	ePawn.SelectWeapon();
	ePawn.InitAnims();
	//Attaching to bone away bone
	ePawn.AttachWeaponToHand(true);

	AIManager.SubscribeToChangedActorManager(ePawn);
	Level.NavObstacles[Level.NavObstacles.Length] = ePawn;
	AIManager.RemoveFromAllUsersAcknowledgeList(ePawn);

	if (ePawn.Interaction != None)
		ePawn.Interaction.SetCollision(false);
	ePawn.SetCollision(true);

	ePawn.bCloseEyes = false;
	bInTransition = false;

	ePawn.GotoState('DefaultState');
	GotoState('s_Default');
}


// ----------------------------------------------------------------------
// state s_Inert
// ----------------------------------------------------------------------
state s_Inert
{
	event AnimEnd(int Channel)
	{
		ePawn.AnimEnd(Channel);
	}

	function BeginState()
	{
		if (EnemyInfo.Length != 0 && iEnemy < EnemyInfo.Length)
			EnemyInfo[iEnemy].bEnemySeen = false;

		bNotResponsive = true;
		ePawn.TimeOfDeath = Level.TimeSeconds;


		Interaction = none;				// drop any existing interactions - if not, and we are destroyed, the Interaction will be destroyed!!
		AIManager.UnSubscribeToChangedActorManager(ePawn);
		Level.RemoveFromObstacleList(EPawn);

		SetFeetIK(false);

		if (BlockedDoor != None)
		{
			BlockedDoor.bLockedToNPC = false;
			(BlockedDoor.GetInteraction(ePawn)).bLock = false;
			BlockedDoor = None;
		}

		if (Pattern != None)
		{
			if (Pattern.Follower != None)
			{
				if (Pattern.Follower.AI.Pattern != None)
				{
					plog(Pattern.Follower @ "is my Follower and I'm going in state s_Inert, so I give him my stack behavior.");
					Pattern.Follower.AI.Pattern.RetrieveStack(EAIPawn(EPawn), true);
				}

			}
			Pattern.NPCInert();
		}

		//Flashlight
		ePawn.DropFlashlight();
		bFlashlight = false;

		//Set Dead Emotion
		if (EPawn != None && EPawn.Emotions != None)
			EPawn.Emotions.SetMood(EPawn.Emotions.EMT_Dead, 255, 0.5, 0.0, -1, true);
	}
}


// ----------------------------------------------------------------------
// state s_Dead
// ----------------------------------------------------------------------
state s_Dead extends s_Inert
{
	function BeginState()
	{
		AIEvent.EventType = AI_DEAD;
		AIManager.AIEventCallBack(self, AIEvent);

		Super.BeginState();

		if (Pattern != None)
			Pattern.Destroy();

		if (SearchManager != None)
			SearchManager.AI = None;


	}
}

// ----------------------------------------------------------------------
// state s_Unconscious
// ----------------------------------------------------------------------
state s_Unconscious extends s_Inert
{
	function BeginState()
	{
		AIEvent.EventType = AI_UNCONSCIOUS;
		AIManager.AIEventCallBack(self, AIEvent);
		//log("EAIController.uc state s_Unconscious function BeginState()");
		Super.BeginState();

		if (Pattern != None)
		{
			Pattern.bDisableMessages = false;
			Pattern.GotoState('s_Default');
		}
	}

	function EndState()
	{
	}

	event Revive(Pawn reviver)
	{
		//Reset goal list and reset default goal
		GoalList.Reset(true);
		if (GoalList.pHead != None)
		{
			GoalList.pHead.bInitialized = false;
		}

		Pawn.m_locationEnd				= reviver.Location;
		EPawn(Pawn).PendingNavMesh		= None;
		EPawn(Pawn).PendingSubNavMesh	= CurrentSubNavMesh;
		CurrentSubNavMesh				= '';
		GotoState('s_Groggy');
	}
}

// -----------------------------------------------------------------------
// state s_Conveyor
// -----------------------------------------------------------------------
state s_Conveyor
{

}

// -----------------------------------------------------------------------
// state s_Jump
// -----------------------------------------------------------------------
state s_Jump
{
	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	function BeginState()
	{
		bJumpMode = true;
		ePawn.bIgnorePawnsCollision = false;
	}

	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	function EndState()
	{
		bJumpMode = false;
		bWasJumpingLastFrame = true;
	}

	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	function bool NeedsToUseDummyAttach()
	{
		return ((fJumpHeight > 200.0f)
				&& (ePawn.CurrentWeapon != None)
				&& (ePawn.WeaponHandedness == 2));
	}

	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	function PseudoStopMovement()
	{
		EPawn.GroundSpeed = 0.0f;
		EPawn.Acceleration = vect(0.0f, 0.0f, 0.0f);
		EPawn.Velocity = vect(0.0f, 0.0f, 0.0f);
	}

	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	function SetupJump()
	{
		RotJumpInit = ePawn.Rotation;
		fJumpTurnEnd = Level.TimeSeconds + JUMP_TURN_TIME;
		ePawn.PlayAnimOnly(ePawn.AWaitGD, , 0.15f);
	}

	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	function UpdateJumpTurn()
	{
		RotTemp = ePawn.Rotation;
		RotTemp.Yaw = iJumpYawTarget;
		RotTemp =  InterpolateRotator(1.0f -
										((fJumpTurnEnd - Level.TimeSeconds)
											/ JUMP_TURN_TIME),
									  RotTemp,
									  RotJumpInit);
		ePawn.SetRotation(RotTemp);
	}

	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	function EndJumpTurn()
	{
		RotTemp.Yaw = iJumpYawTarget;
		ePawn.SetRotation(RotTemp);
	}

	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	function PlayJumpLaunchAnim()
	{
		local name JumpLaunchAnim;

		if (fJumpHeight > 200.0f)
		{
			JumpLaunchAnim = ePawn.AJumpStDnBgH;
			if (Pattern != None && Pattern.HasFlare())
				ePawn.AnimBlendToAlpha(ePawn.OBJECT_OVERRIDE_CHANNEL, 0.0, 0.2f);
		}
		else
		{
			JumpLaunchAnim = ePawn.AJumpStDnBg;
		}

		ePawn.CopyAnimation(ePawn.BASEMOVEMENTCHANNEL,
							ePawn.FADEBASEMOVEMENTCHANNEL);
		ePawn.PlayAnim(JumpLaunchAnim);
		ePawn.AnimBlendParams(ePawn.FADEBASEMOVEMENTCHANNEL, 1.0f);
		ePawn.AnimBlendToAlpha(ePawn.FADEBASEMOVEMENTCHANNEL, 0.0,
							   JUMP_BEGIN_BLEND_TIME);
		ePawn.SetPhysics(PHYS_RootMotion);
		ePawn.AnimBlendToAlpha(ePawn.BLENDMOVEMENTCHANNEL, 0.0, 0.1f);
		ePawn.m_bOverlayAnimActive = false;
		ePawn.AnimBlendToAlpha(ePawn.MOVEMENT_OVERLAY_CHANNEL, 0.0, 0.1f);
	}

	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	function PlayJumpFallingAnim()
	{
		local vector Velocity;
		Velocity = EPawn.Velocity;
		// Two-handed put gun back in right hand
		if (NeedsToUseDummyAttach())
		{
			ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);
		}

		ePawn.SetPhysics(PHYS_Falling);
		ePawn.PlayAnimOnly(ePawn.AJumpStDnNt);
		EPawn.Velocity = Velocity;
		GoToState(, 'falling');
	}

	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	function PlayJumpLandingAnim()
	{
		// Make sure the weapon is back in the NPC's hand.
		if (NeedsToUseDummyAttach())
			ePawn.AttachToBone(ePawn.HandItem, ePawn.WeaponBone);

		ePawn.CopyAnimation(ePawn.BASEMOVEMENTCHANNEL,
							ePawn.FADEBASEMOVEMENTCHANNEL);
		ePawn.PlayAnim(ePawn.AJumpStDnEd);
		ePawn.AnimBlendParams(ePawn.FADEBASEMOVEMENTCHANNEL, 1.0f);
		ePawn.AnimBlendToAlpha(ePawn.FADEBASEMOVEMENTCHANNEL, 0.0, 0.10f);
	}

	// -------------------------------------------------------------------
	//
	// -------------------------------------------------------------------
	event bool NotifyLanded(vector HitNormal, Actor HitActor)
	{
		local EGameplayObject HitGO;

		if (HitActor.bIsPawn)
		{
			// We fell on somebody. Knock him out.
			HitActor.TakeDamage(10000, None, HitActor.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Crush);

			// Falling animation
			PlayJumpFallingAnim();

			return true;
		}
		else
		{
			HitGO = EGameplayObject(HitActor);

			if ((HitGO != None)
				&& (HitGO.bDamageable)
				&& (HitGO.IsA('EGlass')))
			{
				HitActor.TakeDamage(1000, EPawn, ePawn.Location, HitNormal,
									ePawn.Velocity + vect(500.0, 0, 0),
									DM_None);

				// Falling animation
				PlayJumpFallingAnim();

				return true;
			}

			PseudoStopMovement();

			GoToState(, 'landed');
		}

		return true;
	}


begin:

	PseudoStopMovement();

	// Setup the rotation of the cylinder and start the jump start animation.
	SetupJump();

	// Rotate the cylinder.
	while (Level.TimeSeconds < fJumpTurnEnd)
	{
		UpdateJumpTurn();
		sleep(0.01f);
	}
	EndJumpTurn();

	PlayJumpLaunchAnim();

	if (NeedsToUseDummyAttach())
	{
		Sleep(0.15f);
		ePawn.AttachToBone(ePawn.HandItem, '', 0, 0);
	}

	// Wait until the jump start animation is played.
	FinishAnim();

	// Falling animation
	PlayJumpFallingAnim();

falling:

	FinishAnim();
	Stop;

landed:

	// Landing animation
	ePawn.bIgnorePawnsCollision = true;
	PlayJumpLandingAnim();
	FinishAnim();

	if (Pattern != None && Pattern.HasFlare())
		ePawn.AnimBlendToAlpha(ePawn.OBJECT_OVERRIDE_CHANNEL, 1.0, 0.5f);

	if (Pattern != None && !Pattern.IsStressed())
	{
		ePawn.SetPhysics(PHYS_RootMotion);
		ePawn.PlayAnimOnly(ePawn.AReacStNmCU, 2.0f);
		FinishAnim();
		m_pTransitionController.m_vOldDestination = vect(0, 0, 0);
	}

	// Play a dummy anim with a very long tween time to reset the physics correctly.
	ePawn.PlayAnimOnly(ePawn.AWait, , 100.0f);
	ePawn.SetPhysics(EPawn.BasicPhysics);

	// Go back to normal
	GoToState('s_Default');
}

function Pause()
{
	Level.Game.PlayerC.Pause();
}

auto state s_Default
{
	function bool ShouldChooseDeathAnim(optional bool bElectrocution)
	{
		if (Pattern != None)
		{
			if (Pattern.bProne)
			{
				return false;
			}
		}

		return !ePawn.bIsOtomo;
	}
}

function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	Canvas.SetDrawColor(255, 255, 255);
	Super.DisplayDebug(Canvas, YL, YPos);

	m_pTransitionController.DisplayDebug(Canvas, YL, YPos);

	Canvas.SetPos(4, YPos);
	if (GoalList != None)
	{
		Canvas.DrawText(GoalList.ToString(), false);
	}
}

event Destroyed()
{
	Pattern = None;
	Super.Destroyed();
}

defaultproperties
{
    StopMovementTimer=-1.0000000
    HintTriangle=-1
    LastEnemyChangedTime=-2.0000000
    Gravity=(X=0.0000000,Y=0.0000000,Z=-750.0000000)
    bIgnoreStasis=True
}