///////////////////////////////////////////////////////////////////////////////////////
//BaseCivilian.uc
class BaseCivilian extends BasePattern
	native;

const MALFUNCTION_MEMORY_SIZE = 5;
const STEP_WaitFollowerMsg	= 111;
const STEP_WaitPause	= 222;
const DISTANCE_ToBody	= 100.0f;
const CIVILIAN_HIDE_TIME = 30.0f;
const SEARCH_ENEMY	= 666;
const SEARCH_RANDOM = 777;
const SEARCH_LOCATION = 888;

//Polling Structures//////////////////////////////////////
struct native SPollFindPath
{
	var int				SrcIdx;
	var int				DestIdx;
	var array<int>		CoverIdx;
	var array<int>		PathIdx;
	var array<int>		Edges;
	//var int				OutVect;
	//var int				OutDir;
	var int				CurrentStep;
};

struct native SCoverLimit
{
	var int		StartIdx;
	var int		SideIdx;
	var int		NormIdx;
	var int		DestIdx;
	var vector	CoverStart;
	var vector	CoverDir;
	var	vector	CoverNorm;
	var vector	EndDest;
	var float	fDist;
	var	float	xt;
	var float	CWDist;
	var bool	bCrouched;
	var bool	bPeekUp;
};

struct native SPollFindCover
{
	var actor				Target;
	var vector				TargetLoc;
	var array<SCoverLimit>	Limits;
	//var int					OutVect;
	var int					CurrentIndex;
	var int					CurrentStep;
	var float				LimitBestDist;
	var vector				EndDest;
	var	float				Bestxt;
	var SCoverLimit			BestLimit;
	var bool				bAvoidCurrent;				// Avoid current hiding spot
	var bool				bAvoidBehindEnemy;			// Avoid chosing spot behind enemy
	var bool				bAvoidCrossingPlayerLoc;	// Avoid walking close to player when hiding
	var bool                bFarthestFromEnemy;         // Find cover that's farthest from player (not for fast cover)
	var float				fMinNearestHidingFriend;		// Avoid chosing a spot near a friend
	var float				fMaxWalkDist;				// Maximum dist to go and hide
	var float				fMaxDistRatio;				// Maximum ratio ((walk dist) / (enemy dist))
};

struct native SPollGetSearchPoint
{
	var vector			SearchLocation;
	var vector			Normal;
	var actor			Instigator;
	//var int				OutVect;
};

struct native SPollLyingBody
{
	var array<vector>	TestLocs;
	var int				CurrentCheck;
	var EPawn			Body;
	//var int				OutVect;
	var int				CurrentStep;
};

// Return structure
struct native SPollWorkData
{
	var vector  vect;
	var vector  dir;
	var EInfoPoint infopoint;
};

struct native SSegment
{
	var int		iIdx[2];
	var float	fDist;
};

enum eMalfunctionAction
{
	MA_DONOTHING,
	MA_FIXONLY,
	MA_SEARCHONLY,
	MA_FIXANDSEARCH,
	MA_NONE,
};

////////////////////////////////////////////////////////////////////

//General State Variables
var int			BackupStep;
var int			CurrentIdx;
var int			SearchPointZone;
var int			iCurrentMember;
var int			BestLimit;

var float		WaitModeBeginTime;
var float		LastSearchWait;
var float		fTimeBeginState;
var float		LockTimeFocus;
var float       fSearchTeam_TooCloseDist;
var float		fSearchTeam_SlowDownDist;
var float       fSearchTeam_FollowLeaderSpeed;
var float       fGenericPerStateTimer;
var float       fCivilianHideStartTime;
var float		m_f180DegreeTurnTimer;
var float		LastBackShoot;
var float		EndSearchTime;
var float		FollowTime;
var float		LastTimeMoving;
var float		TmpFloat;

var bool		bLookAtEnemy;
var	bool		bStateNotify;
var bool		bFastCover;
var bool		bFollowSearch;
var bool		bJogSearch;
var bool		bTookDamage;
var bool		bCrouchSearch;
var bool		bShouldHandleOtherEnemy; //coop
var bool		bPointSeen;
var bool		bNeedReload;
var bool		bInfiniteSearch;
var bool		bCheckedForLightVolume;
var bool		bWasAlreadyInAttack;
var bool		bTmpBool;
var bool		bAllowNotifyAction;
var bool		bWallMineShoot;
var bool		bONMEndSearch;

var vector		EnemyUsedForLimit;
var actor		FollowTarget;
var vector		m_vLeaderSearchDest;
var actor		TmpActor;
var EAIVolume	SpecialSearchVolume;

// ***********************************************************************************************
// * BEGIN UBI MODIF adesjardins (17 octobre 2003)
// ***********************************************************************************************
var bool		bSpecialSearch;
var name		SpecialSearchAnimation;
// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************

//Multiplayer
var actor		CurrentEnemy;
var int			SearchSwitchCount;
var	int			SearchEventCount;
var float		LastReactEventTime;
var bool		bSearchLockEnemy;

var rotator		TmpRotator;
var vector		TmpVectDest;
var vector		TempEventLocation;
var vector		LightSwitchLocation;
var rotator     LightSwitchRotation;
var EGameplayObject LightSwitch;
var int			CurrentOwnerID;
var EGameplayObject TriggerObject;

var bool		bFollowBackward;
var float		NextSwitchDirection;
var float		MinBackwardStop;
var bool		bWaitFocus;


//Flare
var bool		bShouldLitFlare;
var vector		FlareLocation;
var bool		bPendingFindValidFlarePoint;
var bool		bThrowFailed;
var float		FlareFlyingTime;
var bool		bUseFlareOnce;

//Flashlight
var vector		vSUFPawnLocation;
var vector		vSUFDestination;
var array<int>  aPathIndex;
var array<vector> aPathVect;
var array<int>  Path;
var array<vector> PathVect;
var float		 fDistanceToDest;
var int			iDarkSpot;
var int			iLitSpot;
var float		fLastCheckDistance;
var float		fLastTurnOnFlashlightTime;
var float		bFlashlightTimer;

var int			PatrolIndex;
var int			PatrolNode;
var bool		PatrolReverse;
var int			PatrolSplinePointIndex;
var int			PatrolSubpath;
var int			SearchRicochetNb;

var bool		bJumping;

var EInfoPoint SecondBranchSearchPoint;
var EInfoPoint SecondBranchFocusPoint;

var array<actor>	SeenActors;

//DEBUG VARIABLES
var Array<Vector> DebugExitDoor;


//Poll structures
var SPollFindCover			PollFindCover;
var	SPollFindPath			PollFindPath;
var SPollGetSearchPoint		PollGetSearchPoint;
var SPollLyingBody			PollLyingBody;
var SPollWorkData           PollWorkData;

var float                   afMalfunctionMemory[MALFUNCTION_MEMORY_SIZE];

var bool					bSSFPostSearchSent;



//BasePattern Latent functions
native(1463) final latent function FindCover(Actor Source, vector initialPos, optional bool bAvoidCurrentCover); //fast cover
native(1470) final latent function GetPrimarySearchPoint(vector SearchLocation, vector Normal, actor Instigator, vector initialPos);
native(1486) final latent function GetSecondarySearchPoint(vector initialPos, optional vector Direction);
native(1473) final latent function UpdateSearch(vector SearchLocation, vector Normal, actor Instigator, vector initialPos);
native(1483) final latent function FindLocationForLyingBody(Actor Source, vector initialPos);
native(1411) final latent function WaitStateNotify();

//General
native(1672) final function bool AmIAloneInTeam();
native(1460) final function bool FindArmedNPCToHelpAtLocation(out Actor NPC, vector vTargetLocation);
native(1461) final function bool CheckAlarmSwitch(out Actor Panel, out Vector PanelLoc, optional float MaxDist, optional bool bInSameZone);
native(1462) final function bool TooMuchDamaged();
native(1464) final function bool CheckThreat(optional actor Source);
native(1465) final function ReviveNPC(actor NPC);
native(1466) final function bool FindLocation(out Vector Result);
native(1468) final function bool CheckCoverInfos();
native(1469) final function bool CheckEnemySeeMe();
native(1402) final function bool CheckNPCIsInTarget(optional Pawn _Enemy);
native(1472) final function SetTimedFocus(vector Focus, float time, optional bool bLock);
native(1474) final function InitSearchState();
native(1487) final function InitSecondarySearchState();
native(1480) final function bool CheckCircularPatterns();
native(1481) final function bool IsActorGoingInMyDirection(Actor Target);
native(1482) final function SetCoverLocation(bool bSet, optional vector CoverLoc);
native(1556) final function bool CheckForDive(vector FinalLoc, out Float Dist);
native(1557) final function bool CheckEnemyGunOut();
native(1558) final function bool CheckEnemyGunReloading();
native(1560) final function bool IsActorInMyFOV(optional Actor Target, optional Vector Point);
native(1565) final function bool NPCSeeEnemy();
native(1569) final function bool CheckIfWayIsFree(vector Dest, vector ObstacleLoc);
native(1573) final function bool NPCFaceBackEnemy();
native(2378) final function bool EnemyFaceBackNPC();
native(1574) final function bool IsPointBetweenNPCAndEnemy(vector Point);
native(1576) final function float GetEnemyAccuracy();
native(1581) final function bool CheckForStayDive(out vector DiveLoc);
native(2230) final function bool CheckForSpecialSearch(out vector InSearchLocationOutFocus, out vector MoveToLocation, out name PlayAnimation);//adesjardins 17 octobre 2003
native(2231) final function UpdateSearchPoints(vector CurrentPosition);
native(1679) final function bool NPCIsCrouched();
native(1683) final function Help(actor NPC);
native(1494) final function float MinEnemiesDist(vector Loc, out int EnemyIdx, optional bool bUseLastKnown);
native(2242) final function vector FrontVectorFromOrientation(rotator orientation);
native(2243) final function bool BothPointInFront(vector point1, vector point2);
native(2244) final function bool ShouldSwitchLight(vector searchPoint, out EGameplayObject lightswitch);
native(2245) final function bool PointInLightSwitchVolume(vector searchPoint, EGameplayObject lightswitch);
native(2325) final function bool ShouldSwitchChromatic(vector searchPoint, out EGameplayObject ChromaticObj);
native(2255) final function bool IsInPawnZone(vector point);
native(2276) final function bool PointIsBehindNPC(vector PointToTest, optional int degree);
native(2277) final function AddToChangedActors(actor changedActor, AIEventType changeType);
native(2279) final function bool IsBodyPokable(actor body);
native(2280) final function bool FindFollowerFocusPoint(actor Leader, out vector FocusPoint);
native(2281) final function bool NPCSeePoint(vector Point, optional actor Target, optional bool bTestStand, optional bool bOkIfPlayer);
native(2282) final function bool CheckIfTeamIsResponsive(EPawn TargetNPC);
native(2283) final function bool CheckIfInSameTeamChokeZone(optional EPawn Target, optional vector Point);
native(2284) final function bool NPCLocationIsSafe();
native(2285) final function BroadcastEventToGroup(EAIEvent aiEvent);
native(3455) final function bool CheckForGrenadeDive(Actor Grenade, out vector LocToDive, out int jogging, optional bool bNoDive);
native(1520) final function DoEnemyLocationDeduction(optional EPawn SearchPawn);
native(1682) final function StopTeamAttack();
native(1594) final function bool ShouldIlluminateSelf();
native(3475) final function SetSearchAwareness();
native(1593) final function	bool FindBackDest(out vector BackLoc, optional bool bIsBackStep, optional bool bInBackShoot, optional actor Target, optional bool bInSearch);
native(3483) final function bool ShouldIKick(int iOutroZone);
native(2286) final function bool IsPointInZone(INT iZone, vector point);
native(2287) final function bool ContinueAfterSpecialSearch(vector InitialLocation, out vector MoveToLocation);
native(3449) final function bool SameNPCPortalZone(vector Loc);

native(2288) final function vector GetTOLocation(EGameplayObject TO);
native(2289) final function vector GetTORotationFocus(EGameplayObject TO);
native(2290) final function name GetTOAnim(EGameplayObject TO);
native(2291) final function bool FindFlarePoint(vector searchLocation, out vector FlarePoint);
native(1570) final function bool NeedToReload();
native(3476) final function bool TeamAlreadySearchingLoc(vector Loc);
native(3480) final function bool CanAimLocation(vector Loc);

native(1587) final function bool InDoorRadius(vector TestLoc);
native(1585) final function bool ExitDoorRadius(out vector Dest, out int GoBack);
native(2292) final function bool  FindExitDoorPoint(actor pDoor, vector vDoorMiddle, out vector OutVector, out int GoBack);
native(2294) final function vector GetLeaderOffsetLocation(actor leader);

native(2295) final function bool  IsUsingDoor(out actor pDoor, out vector vDoorMiddle);
native(2296) final function bool  FindExitDoorLocation(actor pDoor, vector vDoorMiddle, vector vLocationSide, out vector OutVector);
native(2297) final function bool  ShouldUseTeamDoorOpening(EPawn partner);
native(2298) final function bool  IsInChangedActorList(actor pActor);
native(2299) final function bool  AddToMoveLocations(vector Location);
native(2322) final function int	  GetFocusInfo(EInfoPoint SecondBranchSearchPoint, out EInfoPoint SecondBranchFocusPoint, out int iShouldCrouch);

native(2323) final function int ShouldUseFlashLight(bool bAttackUse);
native(2324) final function eMalfunctionAction QueryMalfunctionMemory();
native(2326) final function AddEventToMalfunctionMemory();
native(3477) final function bool GetPlayerVisiblePoint(Actor target, vector Src, out vector Dest, optional float fDistFromSrc);
native(3457) final function bool CanHolsterFlashlight();
native(3458) final function ReachedSearchLook();
native(3051) final function ReachedSearchSpotStressed();
native(3460) final function HandSignal(EAIEvent aiEvent);
native(3461) final function FindExitLadderPoint(EAIEvent aiEvent);
native(3462) final function UpdateGoalLocation(vector NewLocation);
native(3467) final function bool FlashlightNotifyAction();
native(3468) final function FindPointOnPath(out vector Point, float DistanceFromEnd);
native(3473) final function bool SeenTarget(actor pActor);
native(3474) final function bool IsAnyNPCFiring();
native(3485) final function ComputeSearchFocus(vector MoveLoc, vector SearchLoc, out vector Focus);
native(3488) final function bool AreOrganicEventsNear();
native(3489) final function bool NearGoToFurniture();
native(3490) final function bool CanLitFlare(optional vector TargetLoc);
native(3491) final function bool ShouldSwitchWithLeader();
native(3492) final function bool LocationIsOccupied(vector Loc);
native(3493) final function bool AmICloserToLeaderDestination();
native(3496) final function bool IsRelatedSpecialSearch(vector Loc);
native(3497) final function bool IsPatternWaitingForGoal();
native(3499) final function bool IsBarkInList(AIEventType EventId);
native(3504) final function bool IsNPCReachable(EPawn npc);
native(3506) final function bool CheckEnemyForAlarm();


function ResetStateVariables()
{
}
function bool HasFlare()
{
	return bHasFlareInHand;
}
function TestLitFlare(bool _bONMEndSearch, optional vector Dest)
{
}

function NotifyFlareLightOut()
{
	bUseFlareOnce = false;
}

//////////////////////////////////////////////////////////////////////////////////////////
//Temp forced reload
//////////////////////////////////////////////////////////////////////////////////////////
function HackReload(optional bool bNoReset)
{
	plog("HackReload " $ AI.EPawn.HandItem $ " bNoReset:" $ bNoReset);

	if (!bNoReset)
		bNeedReload = false;

	EWeapon(AI.EPawn.HandItem).ForceReload();
}


//////////////////////////////////////////////////////////////////////////////////////////
//SetOrganicFollow
//////////////////////////////////////////////////////////////////////////////////////////
function SetOrganicFollow(Actor NewTarget)
{
	FollowTime = Level.TimeSeconds;
	FollowTarget = NewTarget;
}

//////////////////////////////////////////////////////////////////////////////////////////
//DoOrganicFollow
//////////////////////////////////////////////////////////////////////////////////////////
function bool DoOrganicFollow(out vector NewLoc)
{
	if ((Level.TimeSeconds - FollowTime) < 3.0f)
	{
		if (FollowTarget != None)
		{
			if (VSize(FollowTarget.Velocity) > 200.0f)
			{
				NewLoc = FollowTarget.Location;
				return true;
			}
			else
			{
				FollowTime = 0.0f;
			}
		}
	}

	return false;
}

function EInventoryItem GetFlare()
{
	local EInventoryItem l_Flare;

	l_Flare = AI.EPawn.FullInventory.GetItemByClass('EFlare');

	if (l_Flare == None)
	{
		l_Flare = AI.EPawn.FullInventory.GetItemByClass('EChemicalFlare');
	}

	return l_Flare;
}

//////////////////////////////////////////////////////////////////////////////////////////
//TickFlashlight
//////////////////////////////////////////////////////////////////////////////////////////
function TickFlashlight(float DeltaTime, optional bool bAttackUse, optional bool bMoving)
{
	local int iRes;
	local bool bCurrentGoalFromScriptedPattern, bCanHolsterFlashlight, bNearGoToFurniture, bTriggerObject, bWaitForGoal, bCloseFlashlight;

	//First bool is to disable it if we want to
	if (Level.bMultiplayerMap || AI == None || AI.EPawn == None ||
		(!AI.EPawn.bCanUseFlashlight && !AI.eGame.m_bEnableFlashlightToAll) ||
		bHasFlareInHand || AI.bNotResponsive || bShouldHandSignal ||
		(AI.GetNPCCurrentGoalID() == 'ReacWait' && Stress_ReactionStep == S_Casual))
		return;

	if (AI.EPawn.Flashlight != None)
	{
		if (!AI.EPawn.Flashlight.IsLightOn() && AI.bFlashlight)
		{
			bFlashlightTimer -= DeltaTime;
			if (bFlashlightTimer < 0)
				AI.EPawn.ToggleLight(true);
		}
	}

	if ((AI.EPawn.WeaponHandedness == 1 || AI.EPawn.WeaponHandedness == 2) && (!bInAttack || bAttackUse) &&
		AI.GetNPCCurrentGoalID() != 'IDTransition')
	{
		bCurrentGoalFromScriptedPattern = IsCurrentGoalFromScriptedPattern();
		bCanHolsterFlashlight = CanHolsterFlashlight();
		bNearGoToFurniture = NearGoToFurniture();
		//No need to compute bWaitForGoal if bCurrentGoalFromScriptedPattern
		if (!bCurrentGoalFromScriptedPattern)
			bWaitForGoal = IsPatternWaitingForGoal();
		else
			bWaitForGoal = false;

		bTriggerObject = false;
		if ((GetStateName() == StateAction && CurrentStep == 3) ||
			(GetStateName() == Search && CurrentStep == 16) ||
			(GetStateName() == Revive && CurrentStep == 3))
			bTriggerObject = true;

		//log("## AI.bFlashlight" @ AI.bFlashlight @ fLastTurnOnFlashlightTime @ Level.TimeSeconds);
		bCloseFlashlight = false;

		if ((GetStateName() == PeekFire && (CurrentStep == 0 || CurrentStep == 2)) ||
			(GetStateName() == Fire && (CurrentStep == 1 || AI.GetNPCCurrentGoalID() == 'IDLookForCover')))

		{
			bCloseFlashlight = true;
		}


		//If no flashlight
		if (!AI.bFlashlight)
		{
			if (Leader != None)
				iRes = 2; //Follower shouldn't use flashlight
			else if (bCurrentGoalFromScriptedPattern || bCanHolsterFlashlight || bNearGoToFurniture || bWaitForGoal)
				iRes = 0;
			else
				iRes = ShouldUseFlashlight(bAttackUse && !bMoving);

			if (iRes == 1)
			{
				AI.bFlashlight = true;
				fLastTurnOnFlashlightTime = Level.TimeSeconds;
				if (AI.GoalList.pHead.eType == GOAL_Patrol)
				{
					AI.GoalList.pHead.bDontReinitializeGoal = true;
					AI.GoalList.pHead.Direction = AI.EPawn.Location;
				}

				if (AI.EPawn.Flashlight == None || AI.EPawn.Flashlight.bHidden)
				{
					if (AI.EPawn.WeaponHandedness == 1)
					{
						if (IsStressed())
							Goal_Anim('IDTransition', , 20, AI.EPawn.ADrawFlashlightGD);
						else
							Goal_Anim('IDTransition', , 20, AI.EPawn.ADrawFlashlightRelax);
						bFlashlightTimer = 3.0f; //NotifyLight should be called before this.
					}
					else
					{
						AI.EPawn.SelectWeapon(true);
						AI.EPawn.InitAnims();
						AI.EPawn.AttachWeaponToHand(true);
						AI.EPawn.HandItem.bHidden = false;
						Goal_Anim('IDTransition', , 22, AI.EPawn.AHolsterGun, , AI.EPawn.HandItem, , , , , , , , , , true, , , , AI.EPawn.TwoHandAwayBone, , , true);

						if (IsStressed())
						{
							Goal_Anim('IDTransition', , 21, AI.EPawn.AReacStGDFd, , , , , , , , , , , , , , , , , , , true);
							Goal_Anim('IDTransition', , 20, AI.EPawn.ADrawFlashlightGD, , , , , , , , , , , , , , , , , , , true, true);
						}
						else
							Goal_Anim('IDTransition', , 20, AI.EPawn.ADrawFlashlightRelax, , , , , , , , , , , , , , , , , , , true);

						bFlashlightTimer = 3.0f; //NotifyLight should be called before this.
					}

					UpdateGoal('IDSearch', , , , , , , , , 'ResetHandsignalbecauseflashlight'); //Reset hand signal if there was one by putting dummy name
				}
				else
				{
					//AI.EPawn.ToggleLight(true);
					bFlashlightTimer = 0.3f;
				}
			}
			else if (iRes == 0 && AI.EPawn.Flashlight != None && !AI.EPawn.Flashlight.bHidden &&
						(bCanHolsterFlashlight || bCurrentGoalFromScriptedPattern || bNearGoToFurniture))
			{
				if (IsStressed())
					Goal_Anim('IDTransition', , 20, AI.EPawn.ADrawFlashlightGDDown, , , , true);
				else
					Goal_Anim('IDTransition', , 20, AI.EPawn.ADrawFlashlightDown, , , , true);
			}
		}
		else if (bCloseFlashlight || bTriggerObject || bNearGoToFurniture || fLastTurnOnFlashlightTime + 3.0f < Level.TimeSeconds && Leader == None) //if it's a follower, it's handle in state follower
		{

			//log("######### bCurrentGoalFromScriptedPattern" @ bCurrentGoalFromScriptedPattern @ "bNearGoToFurniture" @ bNearGoToFurniture);
			if (bCloseFlashlight || bTriggerObject || bCurrentGoalFromScriptedPattern || bNearGoToFurniture || ShouldUseFlashlight(bAttackUse && !bMoving) == 0)
			{
				AI.bFlashlight = false;

				if (!bCloseFlashlight &&
					(bTriggerObject || bCurrentGoalFromScriptedPattern || bNearGoToFurniture || bCanHolsterFlashlight))
				{
					//log("########################### Adding goal draw flashlight reverse");
					Goal_Anim('IDTransition', , 20, AI.EPawn.ADrawFlashlightRelax, , , , true, , , , false);
				}
				else
					AI.EPawn.ToggleLight(AI.bFlashlight);
			}
		}
	}
}

function NotifyFlashlight()
{
	FlashlightNotifyAction();
}

function NotifyLight()
{
	AI.EPawn.ToggleLight(AI.bFlashlight);
}

function GoFaster()
{
	//go faster
	TargetMovementRatio = AI.EPawn.MovementRatio + 0.2f;
}


function TestFor180DegreeTurn(float fDeltaTime, name GoalID)
{
	local float fGoalDistance;
	local float fPathDistance;
	local float fDoorDistance;

	// Civilians cant walk backward.
	if (bIsCivilian)
		return;

	if (IsStressed())
	{
		// If there is a door on the path, we dont walk to walk backward.
		fDoorDistance = EAIPawn(AI.EPawn).FindDistanceToFirstDoorOnPath();
		if (fDoorDistance < 800.0f)
		{
			if (AI.IsMovingBackward())
				AI.Request180DegreeTurn();
		}
		else
		{
			fPathDistance = AI.GoalDistanceOnPath();
			fGoalDistance = VSize(StateEvent.EventLocationB - AI.EPawn.Location);

			if ((fGoalDistance < 700.0f) && (fPathDistance < 700.0f))
			{
				if (AI.IsMovingBackward())
				{
					AI.Request180DegreeTurn();
				}
				else if ((fGoalDistance < 400.0f) && (fPathDistance < 400.0f))
				{
					if (GoalID != '')
						UpdateGoal(GoalID, MOVE_SearchApproachStressed);
				}
			}
			else
			{
				if (!bJogSearch && !AI.bFocusWithGun)
				{
					if (VSize(AI.EPawn.Velocity) > 10)
						m_f180DegreeTurnTimer -= fDeltaTime;

					if (m_f180DegreeTurnTimer < 0.0f)
					{
						if (AI.CanPerform180DegreeTurn())
						{
							if (AI.IsMovingBackward())
							{
								m_f180DegreeTurnTimer = 4.0f;
							}
							else
							{
								m_f180DegreeTurnTimer = 4.0f;
							}
							AI.Request180DegreeTurn();
						}
					}
				}
			}
		}
	}
}

event EAIController.eOpenDoorType GetOpenDoorType(INT iOutroZone)
{
	if (IsStressed() && !bIsCivilian)
	{
		if (ShouldIKick(iOutroZone))
			return ODT_Cautious;
	}

	return ODT_Normal;
}

//Init
function PostBeginPlay()
{
	Super.PostBeginPlay();
	CoverIdx = -1;
	//NewEvent    = Spawn(class'EAIEvent', Level);
	//StateEvent  = Spawn(class'EAIEvent', Level);
	//SaveEvent	= Spawn(class'EAIEvent', Level);
}

function DoorOpenTypeIs(eOpenDoorType openType, actor door, vector vDoorMiddle)
{
	local vector OutPosition;
	local int	GoBack;
	plog("BasePattern DoorOpenTypeIs" @ openType);
	if (openType == ODT_Side && Follower != None)
	{
		if (ShouldUseTeamDoorOpening(Follower) && FindExitDoorPoint(door, vDoorMiddle, OutPosition, GoBack))
		{
			//Notify Follower
			NewEvent = ResettedEvent;
			NewEvent.EventType = AI_LEADER_DOOR_START;
			NewEvent.EventLocation = OutPosition;
			NewEvent.EventLocationB = vDoorMiddle;
			NewEvent.EventLocationB.Z += AI.EPawn.CollisionHeight * 2.0f;
			NewEvent.EventTarget = door;
			SendAIMessage(Follower, NewEvent);
		}
		else
		{
			plog(self @ "DoorOpenTypeIs() did not find space for peek opening. Using ODT_Normal");
			AI.OpenDoorType = ODT_Normal;
			AI.SetDoorInteractionLocation(AI.OpenDoorType);
		}
	}

}

function CheckFollowerStatus()
{
	if ((FollowerGrabbedTimeStamp != 0.0f) && (FollowerGrabbedTimeStamp + 3.0f < Level.TimeSeconds))
	{
		FollowerMissing();
	}
}

function FollowerMissing()
{
	SendBarkRequest(AI_GRABBED);
	FollowerGrabbedTimeStamp = 0.0f;
	NewEvent = ResettedEvent;
	NewEvent.EventLocation = FollowerGrabbedLocation;
	NewEvent.EventType = AI_GRABBED;
	AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
	Follower = None;
}

function ResetLeader()
{
	if (Leader != None)
	{
		plog("########################### Resetting Leader variables ###########################");
		if (Leader.AI != None && Leader.AI.Pattern != None)
		{
			Leader.AI.Pattern.Follower = None;
			Leader.AI.Pattern.bTeamFromPattern = false;
		}
		Leader = None;
	}
}


function bool CheckForNPCTalking()
{
	if (AI.EPawn.Interaction.GetStateName() == 's_NpcTalking')
	{
		StateEvent.bFinished = true;
		CleanUpAndGoToNextBehavior('s_Talk', 'Begin', ResettedEvent);
		return true;
	}
	return false;
}

function bool IsEnemyInMyFaceWhileThinking()
{
//	if (!bIsCivilian && AI.GetNPCCurrentGoalID() == 'IDWaitForStrategy')
//	{
//		if (AI.EnemyInfo[AI.iEnemy].bLineTrace &&
//			VSize(AI.EnemyInfo[AI.iEnemy].EPawn.Location-AI.EPawn.Location) < 300.0f)
//			return true;
//	}

	return false;
}

//////////////////////////////////////////////////////////////////////////////////////////
//Basic behavior
//////////////////////////////////////////////////////////////////////////////////////////
auto state s_Default
{
	function PollingTick(float DeltaSeconds)
	{
	}

	function Tick(float DeltaSeconds)
	{
		if (CheckForNPCTalking())
			return;
	}

	function BeginState()
	{
		local bool bWasInSearch;

		//Clear StateEvent.
		StateEvent = ResettedEvent;

		bWasInSearch = bInSearch;

		bInAttack = false;
		bInSearch = false;
		bPreSearchDone = false;
		bPreAttackDone = false;
		if (AI != None)
			AI.bFocusWithGun = false;
		SearchRicochetNb = 0;

		//Check if NPC was in attack
		if (bWasAlreadyInAttack)
			SendPostAttackPatternEvent();

		//Check if NPC was in search
		else if (bWasInSearch)
		{
			SendPostSearchPatternEvent();
		}

		if (AI != None && AI.EPawn != None)
			AI.EPawn.GroupID = AI.EPawn.InitialGroupID;

		//Reset goals with priority above 9, which means that we keep goals set by Patterns
		if (AI != None && AI.GetNPCCurrentGoalID() != 'IDLookSearchFriend')
			ResetGoals(1, , , true, 10);

		if (AI != None && AI.EPawn != None && AI.EPawn.Emotions != None)
		{
			//Reset All Emotions
			AI.EPawn.Emotions.ClearAllEmotions();
			if (IsStressed())
			{
				//Set Stress Emotion
				AI.EPawn.Emotions.SetMood(AI.EPawn.Emotions.EMT_Stress, 255, 0.5, 0.0, -1, true);
			}
			else
			{
				//Set Waiting Emotion
				AI.EPawn.Emotions.SetMood(AI.EPawn.Emotions.EMT_Waiting, 255, 0.5, 0.0, -1, true);
			}
		}
	}

SEE_SEARCHING_FRIEND:
	if (AI.GetNPCCurrentGoalID() != 'IDLookSearchFriend')
	{
		StateEvent.EventLocationB = AI.EPawn.Location;
		Goal_Wait('IDLookSearchFriend', 10, , NewEvent.EventLocation, 3.0f);
		if (!bSSFPostSearchSent)
		{
			bSSFPostSearchSent = true;
			SendPostSearchPatternEvent(); //set post search behavior
		}
	}
	else
	{
		//try to get a better point of view
		if (AI.EPawn.Velocity == vect(0, 0, 0) &&
			VSize2D(StateEvent.EventLocationB - AI.EPawn.Location) < 1.0f)
		{
			if (VSize2D(AI.EPawn.Location - NewEvent.EventLocation) > 700.0f &&
				(Level.TimeSeconds - LastTimeMoving) > 3.0f)
			{
				if (GetPlayerVisiblePoint(NewEvent.EventTarget, NewEvent.EventLocation, StateEvent.EventLocationB, 600.0f))
					UpdateGoal('IDLookSearchFriend', , StateEvent.EventLocationB, NewEvent.EventLocation, , , , , 3.0f);
			}
		}
		else
		{
			LastTimeMoving = Level.TimeSeconds;
		}

		UpdateGoal('IDLookSearchFriend', , , NewEvent.EventLocation, , , , , 3.0f);

	}
	Jump('SwitchWait');

HEAR_ALARM:
	if (!bInAttack)
	{
		SendBarkRequest(NewEvent.EventType);
	}
	Jump('SwitchWait');

CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
changed_dead_def:
	AddAndGoToNextBehavior(Revive, 'Begin', NewEvent);

CHANGED_LIGHT_SWITCHED:
changed_light_switched_def:
	//If light off: go turn on the light
	//remove changed object from list when mission completed
	AddAndGoToNextBehavior(LightSwitched, 'Begin', NewEvent);

CANDLE_OUT:
candle_out_def:
	if (!bInAttack)
	{
		AddAndGoToNextBehavior(StateAction, 'Begin', NewEvent);
	}
	Jump('SwitchWait');

CHANGED_DEVICE_ON:
	if (!bInAttack)
	{
		AddAndGoToNextBehavior(StateAction, 'Begin', NewEvent);
	}
	Jump('SwitchWait');


CHANGED_DOOR_BROKEN:
CHANGED_DOOR_OPENING:
CHANGED_LIGHT_OUT:
CHANGED_BROKEN_OBJECT:
CHANGED_BROKEN_CAMERA:
SPRINKLER_ON:
SPRINKLER_WET:
CHANGED_FLYING_OBJECT:
CHANGED_WALLMINE:
CHANGED_OBJECT:
CHANGED_DOOR_OPENED:
CHANGED_STICKY_CAMERA:
CHANGED_MATERIAL_CUT:
CHANGED_DEVICE_OFF:
CHANGED_DEVICE_HACKED:
CHANGED_TURRET:
JAMMED_CAMERA:
CHANGED_ENEMY_DEAD:
	Jump('ChangedSearchRequest');


HEAR_WHISTLE:

	if (NewEvent.EventTarget != None && !NewEvent.EventTarget.bIsPlayerPawn)
	{
		if (SeenTarget(NewEvent.EventTarget))
		{
			//Jump('SwitchWait');
			SetStress();
		}
	}
HEAR_DOOR:
HEAR_OBJECT:
INTERRUPTED_CONV:
CHANGED_FOG:
HEAR_LITTLE_VOICE:
HEAR_VOICE:
HEAR_SHOUT:
HEAR_QUIET_FOOTSTEP:
HEAR_HEAVY_FOOTSTEP:
SEE_ENEMY_BARELY:
SEE_ENEMY_SHADOW:
SEE_ENEMY_MIRROR:
SEE_ENEMY_PARTIALLY:
SEE_ENEMY_MOSTLY:
HIT_BY_OBJECT:
HEAR_GAZ:
	Jump('SearchRequest');


HEAR_WHISPER:
hear_whisper_def:
HEAR_SCREAM:
HEAR_BIG_SHATTER:
HEAR_SMALL_SHATTER:
	NewEvent.bJogSearch = true;
	Jump('SearchRequest');

HEAR_GUNFIRE:
HEAR_EXPLOSION:
	if (TooMuchDamaged())
		Jump('TooMuchDamaged');
	else
	{
		plog("FindCover.1");
		FindCover(NewEvent.EventTarget, StateEvent.EventLocation);
		StateEvent.EventLocation = PollWorkData.vect;
		if (PollResult)
		{
			StateEvent.EventTarget = None;
			StateEvent.EventLocationB = NewEvent.EventLocation;
			CleanUpAndGoToNextBehavior(TakeCover, 'Begin', StateEvent);
		}
		else
			CleanUpAndGoToNextBehavior(Stay, 'Panic', NewEvent);
	}
	Stop;

HEAR_RICOCHET:
	// Ricochet drown-on-distance test (Search behavior outside 3 m)
	if (VSize(NewEvent.EventLocation - AI.EPawn.Location) > 300.0f)
		Jump('HEAR_OBJECT');

SHOT_JUST_MISSED:
shot_just_missed_def:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
CHANGED_GRENADE:
HEAR_GRENADE:
hear_grenade_def:
	AI.Pawn.StopAllVoicesActor(true);

	//Drop all attached items like a mop
	AI.EPawn.DropAttachedItems();

	Reaction(NewEvent);
TAKE_DAMAGE:
	if (bIsCivilian)
	{
		TmpFloat = AI.EPawn.GetHealthPCT();
		if (TmpFloat < 0.5f)
		{
			SendBarkRequest(AI_BARK_CIV_HITHEALTHLOW);
		}
		else
		{
			SendBarkRequest(AI_BARK_CIV_HITHEALTHHIGH);
		}
	}

	if (TooMuchDamaged())
		Jump('TooMuchDamaged');
	else
	{
		plog("FindCover.2");
		FindCover(NewEvent.EventTarget, StateEvent.EventLocation);
		StateEvent.EventLocation = PollWorkData.vect;
		if (PollResult)
		{
			StateEvent.EventTarget = NewEvent.EventTarget;
			StateEvent.EventLocationB = NewEvent.EventTarget.Location;
			CleanUpAndGoToNextBehavior(TakeCover, 'FastCover', StateEvent);
		}
		else
			CleanUpAndGoToNextBehavior(Stay, 'Panic', NewEvent);
	}
	Stop;

HEAR_FRIENDLY_GUNFIRE:
SEE_ENEMY_ALERT:
SEE_ENEMY_SURPRISED:
BACKUP_ATTACK:
backup_attack_def:
NPC_GRABBED://Should eventually implement s_NPCGrabbed in baseCivilian
	//Drop all attached items like a mop
	AI.EPawn.DropAttachedItems();

	SendBarkRequest(NewEvent.EventType);
	Reaction(NewEvent);
	Jump('SeeAlert');

STRESSLEVEL_CHANGED:
	//show to the Enemy that your stress level change
	Jump('SearchRequest');


RECOVER_FROM_STUNNED:
	if (bInAttack)
	{
		CleanUpAndGoToNextBehavior(Fire, 'begin', NewEvent);
	}

	StateEvent = ResettedEvent;
	if (CheckAlarmSwitch(StateEvent.EventTarget, StateEvent.EventLocation, 1000.0f, true))
	{
		plog("Try to reach alarm panel before looking for intruder.");
		StateEvent.iValue = SEARCH_ENEMY;
		CleanUpAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', StateEvent);
	}

	NewEvent = ResettedEvent;
	NewEvent.EventType = AI_NONE;
	CleanUpAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);


HELP_REQUEST:
	if (!bInAttack)
		AddAndGoToNextBehavior('s_InitLeading', 'Begin', NewEvent);
	Jump('Switchwait');

INCOMING_PAWN:
	if (!bInAttack)
		SetTimedFocus(NewEvent.Follower.Location, 4.0f);
	Jump('Switchwait');

GO_STATE_DOOR:
	AddAndGoToNextBehavior(StateDoor, 'Begin', NewEvent);

GO_STATE_LADDER:
	AddAndGoToNextBehavior(StateLadder, 'Begin', NewEvent);

Go_State_Follower_def:
GO_STATE_FOLLOWER:
GO_STATE_FOLLOWER_FROMSCRIPTEDPATTERN:
	if (!bInAttack)
		CleanUpAndGoToNextBehavior(StateFollower, 'Start', NewEvent);
	Jump('Switchwait');

TEST_SEARCH_POINT:
	CleanUpAndGoToNextBehavior(Search, 'TestSearchPoint', NewEvent);

CHANGED_MALFUNCTIONING:
HEAR_DISFUNCTION:
	//plog("Stress_ReactionStep=" @ Stress_ReactionStep);
	if (Stress_ReactionStep >= S_NormalA)
	{
		Jump('ChangedSearchRequest');
	}
	else
	{
		RemoveChangedActorPLUS(NewEvent);
		Reaction(NewEvent);
		//AddAndGoToNextBehavior(StateAction, 'SearchAfter', NewEvent);
	}

	Stop;

ChangedSearchRequest:
	//Acknowledge change actor but don't remove it.
	RemoveChangedActorPLUS(NewEvent, false);
	Jump('SearchRequest');

SearchRequest_def:
SearchRequest:
	AddAndGoToNextBehavior(Search, 'Begin', NewEvent);

SeeAlert:
	//StateEvent = NewEvent;
	if (TooMuchDamaged())
		Jump('TooMuchDamaged');
	else
	{
		//Should we run away from the enemy?
		if (VSize(AI.EPawn.Location - AI.Enemy.Location) > 300.0f)
		{
			plog("FindCover.3");
			FindCover(AI.Enemy, StateEvent.EventLocation);
			StateEvent.EventLocation = PollWorkData.vect;
			StateEvent.EventNormal = PollWorkData.dir;

			if (PollResult)
				CleanUpAndGoToNextBehavior(TakeCover, 'FollowPath', StateEvent);
		}

		CleanUpAndGoToNextBehavior(Stay, 'BegForLife', NewEvent);
	}

TooMuchDamaged:
	//The NPC is really dammaged, he has difficulty to move and he is bleeding a lot.
	CleanUpAndGoToNextBehavior(Stay, 'BegForLife', NewEvent);
	Stop;

CASUAL_EVENT:
	Reaction(NewEvent);

	// Reset from casual
	NewEvent.EventType = NewEvent.eValue;
	SendBarkRequest(NewEvent.EventType);

	if (NewEvent.EventType == AI_CHANGED_MALFUNCTIONING || NewEvent.EventType == AI_HEAR_DISFUNCTION || NewEvent.EventType == AI_CHANGED_DOOR_OPENED)
	{
		if (NewEvent.EventTarget != None)
		{
			log(AI.EPawn $ " CASUAL_EVENT, RemoveChangedActor " $ NewEvent.EventType);
			NewEvent.EventTarget.RemoveChangedActor();//RemoveChangedActorPLUS(NewEvent);
		}
		//AddAndGoToNextBehavior(StateAction, 'Begin', NewEvent);
	}

	Stop;

GO_STATE_PROVIDE_HELP:
	AddAndGoToNextBehavior(StateProvideHelp, 'Begin', NewEvent);

GRABBED:
	Jump('SwitchWait');

GET_OUT_LADDER_RADIUS:
	if (AI.GetNPCCurrentGoalID() != 'IDTransition')
	{
		FindExitLadderPoint(NewEvent);
		UpdateGoalLocation(NewEvent.EventGenericUsage);
		if (bInAttack)
			Goal_MoveTo('IDTransition', 10, NewEvent.EventGenericUsage, MOVE_StandWalk);
		else
			Goal_MoveTo('IDTransition', 10, NewEvent.EventGenericUsage, MOVE_StandJog);
	}
	Jump('SwitchWait');

Begin:
	//Is Follower Missing ?
	if (FollowerGrabbedTimeStamp != 0.0f)
		FollowerMissing();
	Stop;


NAVMESH_CHANGED:
	if (bIsCivilian)
	{
		CleanUpAndGoToNextBehavior('s_RetreatCivil', 'Begin', NewEvent);
	}
	Jump('SwitchWait');

STEP_BACK:
	if (!NewEvent.bValue)
	{
		if (AI.GetNPCCurrentGoalID() != 'IDMoveBackFromDoor')
		{
			if (NewEvent.EventLocation != vect(0, 0, 0))
				Goal_MoveTo('IDMoveBackFromDoor', 32, NewEvent.EventLocation, MOVE_StandWalk, , , true);
			else if (FindBackDest(TmpVectDest, , , , true))
			{
				if (NewEvent.EventTarget != None && NewEvent.EventTarget.bIsDoor && BothPointInFront(TmpVectDest, EBaseDoor(NewEvent.EventTarget).MiddleFramePosition))
					Goal_MoveTo('IDMoveBackFromDoor', 32, TmpVectDest, MOVE_StandWalk, , , false);
				else
					Goal_MoveTo('IDMoveBackFromDoor', 32, TmpVectDest, MOVE_StandWalk, , , true);//backwards
			}
			else
			{
				plog("#### NO WHERE TO STEP_BACK FROM DOOR ###");
			}
		}
	}
	else
	{
		if (AI.GetNPCCurrentGoalID() != 'IDMoveAwayFromLadder')
		{
			if (bInAttack)
				Goal_MoveTo('IDMoveAwayFromLadder', 32, NewEvent.EventLocation, MOVE_StandJog);
			else
				Goal_MoveTo('IDMoveAwayFromLadder', 32, NewEvent.EventLocation, MOVE_StandWalk);

			if (bHasFlareInHand)
			{
				UpdateGoal('IDMoveAwayFromLadder', , , , , , , , , AI.EPawn.AFlareArmUp, , true, , , AI.EPawn.FlareBlendBone);
				//Must re updated IDSearch
				UpdateGoal('IDSearch', , , , , , , , , AI.EPawn.AFlareArmUp, , true, , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
			}
		}
	}

	Jump('SwitchWait');

WAIT_FOLLOWER:
	if (AI.GetNPCCurrentGoalID() != 'WaitFollowerLadder')
	{
		Goal_Wait('WaitFollowerLadder', 15, , , NewEvent.fValue);
		if (bHasFlareInHand)
		{
			UpdateGoal('WaitFollowerLadder', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
			//Must re updated IDSearch
			UpdateGoal('IDSearch', , , , , , , , , AI.EPawn.AFlareArmUp, , true, , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
		}
	}
	else
		UpdateGoal('WaitFollowerLadder', , , , , , , , NewEvent.fValue);

	Jump('SwitchWait');

SwitchWait:
	plog("### switchwait of s_default ### CurrentState is" $ GetStateName());
	Stop;

ENEMY_DEAD:
	//BehaviorList.Remove(0, BehaviorList.Length);
	AI.Pawn.StopAllVoicesActor(true);

	//Send Enemy Dead bark only if we killed a player
	if (NewEvent.EventTarget != None && NewEvent.EventTarget.bIsPlayerPawn)
	{
		SendBarkRequest(NewEvent.EventType);
	}

	Stop;
}


//////////////////////////////////////////////////////////////////////////////////////////
//Civilian retreat behavior
//////////////////////////////////////////////////////////////////////////////////////////
state s_RetreatCivil
{
	function BeginState()
	{
		bInAttack = true;
	}

GO_STATE_DOOR:
GO_STATE_LADDER:
GO_OUT_STATE_DOOR:
GO_OUT_STATE_LADDER:
SwitchWait:
	switch (CurrentStep)
	{
		case 0: Jump('waitRetreat'); break;
		default:break;
	}

waitRetreat:
	CurrentStep = 0;
	WaitForGoal(GOAL_MoveTo, , 'begin', 'IDMoveRetreat');
	CleanUpAndGoToNextBehavior(Stay, 'Panic', NewEvent);

ContinueBehavior:
begin:
	CurrentStep = 0;
	ResetGoals(1);
	Goal_MoveTo('IDMoveRetreat', 10, StateEvent.EventActor.Location, MOVE_StandJog);
	Jump('waitRetreat');
}


//////////////////////////////////////////////////////////////////////////////////////////
//Door behavior
//////////////////////////////////////////////////////////////////////////////////////////
state s_Door extends s_Default
{
	function PollingTick(float DeltaSeconds)
	{
	}

	function BeginState()
	{
		//implemented so that BeginState of s_Default is not called
	}

	function EndState()
	{
		plog("+++++++++++++++++++++++++++s_Door End+++++++++++++++++++++++++++");

		//Get out door state
		AI.DoorStop();
		AI.GetOutDoorState();

		if (Follower != None)
		{
			NewEvent = ResettedEvent;
			NewEvent.EventType = AI_LEADER_DOOR_END;
			SendAIMessage(Follower, NewEvent);
		}
	}

	function Tick(float DeltaTime)
	{
		local float Dist;

		if (AI.bBlockedDoor)
		{
			AI.bBlockedDoor = false;
			EventJump('DoorEnd');
			return;
		}

		Dist = VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location);

		//do we have a direct link with the enemy
		if (bInAttack)
		{
			if (!bIsCivilian && Dist < 100.0f && AI.EnemyInfo[AI.iEnemy].bLineTrace)
			{
				plog("Have a line trace to my enemy so shot him instead of opening the door.");
				EventJump('GoAttack');
				return;

			}
		}
	}

FOLLOWER_REACT:
	if (Leader != None)
	{
		NewEvent.EventType = NewEvent.EventTypeB;
		SendBarkRequest(NewEvent.EventType);
		NewEvent = ResettedEvent;
		NewEvent.EventType = AI_FOLLOWER_READY;
		SendAIMessage(Leader, NewEvent);
	}
	Stop;

STOP_FOLLOW:
	ResetLeader();
	Stop;

GO_STATE_FOLLOWER:
	JumpLabelPrivate = 'Go_State_Follower_def';
	Jump('IncomingEvent');

GO_STATE_DOOR:
	Jump('SwitchWait');

//Message to get out of door behavior
GO_OUT_STATE_DOOR:
	plog("Receiving msg GO_OUT_STATE_DOOR");
	GoToNextBehavior();

IncomingEvent:
	if (!bInAttack)
	{
		AI.DoorStop();
		AI.GetOutDoorState();
		Jump(JumpLabelPrivate);
	}
	Jump('SwitchWait');

BACKUP_ATTACK:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	JumpLabelPrivate = 'backup_attack_def';
	Jump('IncomingEvent');

CANDLE_OUT:
	// TriggerObject has not yet been triggered, stack behaviour
	AddBehavior(StateAction, 'Begin', NewEvent, , true);
	SetTimedFocus(NewEvent.EventLocation, 3.0f);
	SendBarkRequest(NewEvent.EventType);
	Jump('SwitchWait');

CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
	JumpLabelPrivate = 'changed_dead_def';
	Jump('IncomingEvent');

SEE_ENEMY_ALERT:
SEE_ENEMY_SURPRISED:
	JumpLabelPrivate = 'SeeAlert';
	Jump('IncomingEvent');

SHOT_JUST_MISSED:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	JumpLabelPrivate = 'shot_just_missed_def';
	Jump('IncomingEvent');

CHANGED_LIGHT_SWITCHED:
	JumpLabelPrivate = 'changed_light_switched_def';
	Jump('IncomingEvent');

HEAR_WHISTLE:
	if (!bInAttack && bWasAlreadyInAttack && NewEvent.EventTarget.bIsPlayerPawn)
	{
		Jump('BeginAttack');
	}

HEAR_QUIET_FOOTSTEP:
HEAR_HEAVY_FOOTSTEP:
	if (bInAttack)
	{
		AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
		Stop;
	}
	Jump('SearchRequest');

SearchRequest:
	if (!bInAttack)
	{
		if (NewEvent.EventType != AI_CHANGED_MALFUNCTIONING && !AI.bDoorOpen && !IsPointInZone(AI.iDoorEntryZone, NewEvent.EventLocation))
		{
			StateEvent.bFinished = false;
			AddBehavior(Search, 'Begin', NewEvent, , true);
			StateEvent.bFinished = true;
		}
		else
		{
			JumpLabelPrivate = 'SearchRequest_def';
			Jump('IncomingEvent');
		}
	}
	Jump('SwitchWait');

BeginAttack:
HEAR_GRENADE:
HEAR_EXPLOSION:
HEAR_RICOCHET:
HEAR_GUNFIRE:
	if (bInAttack)
		Stop;

TAKE_DAMAGE:
	//Is target in same zone ?
	if (bIsSoldier)
	{
		AI.DoorStop();
		AI.GetOutDoorState();
		if (!AI.bDoorOpen)
		{
			AI.bUseDoorOpener = false;
			if (IsPointInZone(AI.iDoorEntryZone, NewEvent.EventLocation))
			{
				//Door closed and enemy on same side as us
				plog("Door closed and enemy on same side as us");
				CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', NewEvent);
			}
			else
			{
				//Enemy on other side of closed door
				plog("Enemy on other side of closed door");
				Jump('take_damage_def');
			}
		}
		else
		{
			//Door is open.
			plog("Door is open");
			Jump('take_damage_def');
		}
	}

	Stop;

DoorIsBlocked:
	if (!bInAttack)
	{
		plog("The Door is Blocked by something!");
		SetStress();
		SendBarkRequest(AI_DOOR_BLOCKED);
	}
	Stop;

BashWarning:
	if (!bInAttack)
	{
		plog("I'm going to bash the door, so I give the player a warning!");
		SetStress();
		if (AI.BlockedDoor != None && AI.baseDoor != None && AI.BlockedDoor == AI.baseDoor)
		{
			//SendBarkRequest(AI_DOOR_BLOCKED);
			//wait for AI_DOOR_BLOCKED bark to finish before sending door bash warning.
			Jump('WaitBarkBlocked1');
		}

		Jump('BarkBashWarning');
	}

	Jump('EndBarkBashed');

BarkBashWarning:
	SendBarkRequest(AI_BARK_DOOR_BASH_WARNING);
	Jump('WaitBarkBlocked2');

WaitBarkBlocked1:
	CurrentStep = 1;
	WaitForBark(AI_DOOR_BLOCKED);
	Jump('BarkBashWarning');

WaitBarkBlocked2:
	CurrentStep = 2;
	WaitForBark(AI_BARK_DOOR_BASH_WARNING);
	Jump('EndBarkBashed');

EndBarkBashed:
	AI.GoToState('s_OpenDoor', 'BashUnLockedContinue');
	Stop;

GoAttack:
	AI.DoorStop();
	AI.GetOutDoorState();
	if (!AI.bDoorOpen)
		AI.bUseDoorOpener = false;
	StateEvent.EventTarget = AI.Enemy;
	CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);

SwitchWait:
	switch (CurrentStep)
	{
		case 0: stop; break;
		case 1: Jump('WaitBarkBlocked1'); break;
		case 2: Jump('WaitBarkBlocked2'); break;
		default:break;
	}

DoorEnd:
	AI.DoorStop();
	AI.GetOutDoorState();
	GoToNextBehavior();
	Stop;

Begin:
	plog("----------------------------s_Door Begin----------------------------");
	//Goal_Wait('WaitDoor', 21);
	CurrentStep = 0;
	StateEvent.bFinished = true;
	if (AI.OpenDoorType == ODT_Kick)
		Jump('BashWarning');
}



//////////////////////////////////////////////////////////////////////////////////////////
//Ladder behavior
//////////////////////////////////////////////////////////////////////////////////////////
state s_Ladder extends s_Default
{
	function PollingTick(float DeltaSeconds)
	{
	}

	function BeginState()
	{
		//implemented so that BeginState of s_Default is not called
		plog("----------------------------s_Ladder Begin----------------------------");
		SaveEvent = ResettedEvent;
		JumpLabelPrivate = '';
		fGenericPerStateTimer = Level.TimeSeconds;
	}

	function EndState()
	{
		plog("+++++++++++++++++++++++++++s_Ladder End+++++++++++++++++++++++++++");
	}

	function Tick(float DeltaTime)
	{
		if (Leader != None && fGenericPerStateTimer + 1.5f < Level.TimeSeconds)
		{
			fGenericPerStateTimer = Level.TimeSeconds;
			NewEvent = ResettedEvent;
			NewEvent.EventType = AI_WAIT_FOLLOWER;
			NewEvent.fValue = 2.0f;
			NewEvent.Follower = AI.EPawn;
			SendAIMessage(Leader, NewEvent);
		}
	}

	function NewEventInLadder(name label)
	{
		if (Leader != None)
		{
			JumpLabelPrivate = '';
			NewEvent.Follower = AI.EPawn;
			SendAIMessage(Leader, NewEvent);
		}
		else if (NewEvent.EventType >= SaveEvent.EventType)
		{
			if (NewEvent.EventType != SaveEvent.EventType)
			{
				SendBarkRequest(NewEvent.EventType);
			}
			SaveEvent = NewEvent;
			JumpLabelPrivate = label;
		}
	}

STOP_FOLLOW:
	ResetLeader();
	Stop;

FOLLOWER_REACT:
	if (Leader != None)
	{
		NewEvent.EventType = NewEvent.EventTypeB;
		SendBarkRequest(NewEvent.EventType);
		NewEvent = ResettedEvent;
		NewEvent.EventType = AI_FOLLOWER_READY;
		SendAIMessage(Leader, NewEvent);
	}
	Stop;

GO_STATE_LADDER:
	Jump('SwitchWait');

	//Message to get out of door behavior
GO_OUT_STATE_LADDER:
	plog("Receiving msg GO_OUT_STATE_LADDER");
	StateEvent.bValue = true;
	StateEvent.bFinished = true; //Must set it here
	if (JumpLabelPrivate != '')
	{
		NewEvent = SaveEvent;
		Jump(JumpLabelPrivate);
	}
	GoToNextBehavior();

IncomingEvent:
	//AI.bDirectionDown -> CurrentDirection
	//AI.bShouldGoDown -> WantedDirection
	AI.bGoFast = true;
	stop;

HEAR_FRIENDLY_GUNFIRE:
BACKUP_ATTACK:
	ResetLeader(); //So that s_Follower is not valid anymore
	NewEventInLadder('backup_attack_def');
	Jump('IncomingEvent');

HEAR_SCREAM:
HEAR_WHISPER:
	if (Leader == NewEvent.EventTarget)
		ResetLeader(); //So that s_Follower is not valid anymore

	NewEventInLadder('hear_whisper_def');
	Jump('IncomingEvent');

CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
	if (Leader == NewEvent.EventTarget)
		ResetLeader(); //So that s_Follower is not valid anymore
	NewEventInLadder('changed_dead_def');
	Jump('IncomingEvent');

SEE_ENEMY_ALERT:
SEE_ENEMY_SURPRISED:
	NewEventInLadder('SeeAlert');
	Jump('IncomingEvent');

SHOT_JUST_MISSED:
	NewEventInLadder('shot_just_missed_def');
	Jump('IncomingEvent');

CHANGED_LIGHT_SWITCHED:
	NewEventInLadder('changed_light_switched_def');
	Jump('IncomingEvent');

SearchRequest:
	if (StateEvent.bValue)
		Jump('SearchRequest_def');

	NewEventInLadder('SearchRequest_def');
	Jump('IncomingEvent');

HEAR_GRENADE:
CHANGED_GRENADE:
	NewEventInLadder('hear_grenade_def');
	Jump('IncomingEvent');

HEAR_GUNFIRE:
HEAR_EXPLOSION:
HEAR_RICOCHET:
TAKE_DAMAGE:
	NewEventInLadder('take_damage_def');
	Jump('IncomingEvent');

SwitchWait:
	switch (CurrentStep)
	{
		case 0: stop; break;
		default:stop; break;
	}

Begin:
	CurrentStep = 0;
	StateEvent.bFinished = true;
}

//////////////////////////////////////////////////////////////////////////////////////////
//Revive behavior (or try to revive)
//////////////////////////////////////////////////////////////////////////////////////////
state s_Revive extends s_Default
{
	function PollingTick(float DeltaSeconds)
	{
	}

	function BeginState()
	{
		// STATS
		local int i;
		if (StateEvent.EventTarget != None && StateEvent.EventTarget.bIsNPCPawn && !EPawn(StateEvent.EventTarget).bNotInStatsIfBodySeen)
		{
			for (i = 0; i < Level.Game.pPlayerList.Length; i++)
				EPlayerController(Level.Game.pPlayerList[i]).MISSION.AddStats(STAT_EnemyKnockedDeadFound, StateEvent.EventTarget);
		}

		bInRevive = true;
		bInSearch = true;
		bInAttack = false;

		//SendBarkRequest(StateEvent.EventType);
		WaitModeBeginTime = 0.0f;

		//CurrentChangedActor = StateEvent.EventTarget;
		//CurrentEventType = StateEvent.EventType;
		//plog("s_Revive BEGINSTATE CurrentChangedActor " $ CurrentChangedActor $ " CurrentEventType " $ CurrentEventType);
	}

	function EndState()
	{
		bInRevive = false;

		//if the state as terminated normally, remove the changed actor from all NPCs AcknowledgeList.
		//else readd the changed actor to the ChangedActorsList
		if (SaveEvent.bFinished && !SaveEvent.bFinishedBecauseCleanUp)
		{
			AI.AIManager.ChangedActorManager.RemoveFromAllUsersAcknowledgeList(SaveEvent.EventTarget);
		}
		else
		{
			AddToChangedActors(SaveEvent.EventTarget, SaveEvent.EventType);
		}
	}


	function Tick(float DeltaTime)
	{
		if (CheckForNPCTalking())
			return;

		CheckFollowerStatus();

		if (WaitModeBeginTime > 0)
			WaitModeBeginTime -= DeltaTime;

		if (CurrentStep == 0)
		{
			TestFor180DegreeTurn(DeltaTime, 'IDRevive');

			if (VSize(StateEvent.EventTarget.Location - AI.EPawn.Location) < DISTANCE_ToBody)
			{
				UpdateGoal('IDRevive', , AI.EPawn.Location);
			}
		}

		TickFlashlight(DeltaTime);
	}

	function CheckFollower(int step, name label, EAIEvent EventToSave, bool RetrieveStateEvent)
	{
		//if step is STEP_WaitFollowerMsg or STEP_WaitPause, backupStep is already set and good
		if (!(step == STEP_WaitFollowerMsg || step == STEP_WaitPause))
			BackupStep = step;

		ContinueLabel = label;
		SaveEvent = EventToSave;
		bRetrieveStateEvent = RetrieveStateEvent;
		Jump('CheckForFollower');
	}

HEAR_WHISPER:
	if (!IsInChangedActorList(NewEvent.EventTarget))
		Jump('SwitchWait');
	else
		Jump('hear_whisper_def');

HELP_REQUEST:
	SwitchBehaviorIfNecessary(InitLeading);
	Jump('NoSwitchBehavior');

CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
	AddAndGoToNextBehavior(Revive, 'Begin', NewEvent);

SearchRequest:
	AddAndGoToNextBehavior(Search, 'Begin', NewEvent);

NoSwitchBehavior:
	if (NewEvent.Follower != None)
	{
		Follower = EAIPawn(NewEvent.Follower);
		NewEvent.EventTypeB = NewEvent.EventType;
		NewEvent.EventType = AI_FOLLOWER_REACT;
		SendAIMessage(NewEvent.Follower, NewEvent);
		CheckFollower(CurrentStep, 'SwitchWait', StateEvent, true);
	}
	else
	{
		//Temporarely commented
		/*if (WaitModeBeginTime <= 0)
		{
		Reaction(NewEvent);
		WaitModeBeginTime = 5.0f;

		//stop and look in direction of the event for few seconds
		Goal_Wait('IDStopAndLook', 15, , NewEvent.EventLocation, 1.0f + 2.0f * FRand());
		}*/
		if (CurrentStep != 3)
			Goal_Wait('IDStopAndLook', 15, , NewEvent.EventLocation, 1.0f + 1.0f * FRand());
	}

	Jump('SwitchWait');


STRESSLEVEL_CHANGED:
	Jump('SwitchWait');

///////////////////////////////////////////FOLLOWER & LEADER STUFF///////////////////////////////////////////////
StuffWhenEventFromFollower:
	//Anims, Barks
	Goal_Wait('WaitStuff', 21, , , 0.3);
	Jump('WaitForPause');

WaitForPause:
	CurrentStep = STEP_WaitPause;
	WaitForGoal(GOAL_Wait, , , 'WaitStuff');
	Jump('LeaderReady');
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

SwitchWait:
	switch (CurrentStep)
	{
		case 0:	Jump('WaitMove');	break;
		case 1:	Jump('WaitTest');	break;
		case 2:	Jump('WaitPeek');	break;
		case 3:	Jump('WaitRevive');	break;
		case 5:	Jump('PostBegin');	break;
		case STEP_WaitFollowerMsg: Jump('WaitForFollowerReadyMsg'); break;
		case STEP_WaitPause: Jump('WaitForPause'); break;
		default:
			plog("No corresponding case to CurrentStep : " $ CurrentStep);
			break;
	}

WaitMove:
	CurrentStep = 0;
	WaitForGoal(GOAL_MoveTo, , 'NeedHelp');
	Jump('AfterMove');

AfterMove:
	if (IsBodyPokable(StateEvent.EventTarget))
	{
		//TODO:We could have different kind of Poke animations
		if (VSize(StateEvent.EventTarget.Location - AI.EPawn.Location) > DISTANCE_ToBody - 10.0f)
			Goal_Anim('IDPoke', , 10, AI.EPawn.ACheckDeadBody, MOVE_StandWalk, , StateEvent.EventTarget.Location, , , , , , , , , , , true);
		else
			Goal_Anim('IDPoke', , 10, AI.EPawn.ACheckDeadBody, MOVE_StandWalk, , , , , , , , , , , , , true);
		Jump('WaitTest');
	}
	else
	{
		StateEvent.bFinished = true;
		Goal_Anim('IDPeek', , 10, AI.EPawn.ALookForward, MOVE_StandWalk, , StateEvent.EventTarget.Location, , , , , , , , , , , true);
		Jump('WaitPeek');
	}

WaitPeek:
	CurrentStep = 2;
	WaitForGoal(GOAL_Anim, , , 'IDPeek');
	Jump('NeedHelp');

WaitTest:
	CurrentStep = 1;
	WaitForGoal(GOAL_Anim, , , 'IDPoke');
	Jump('AfterTest');

AfterTest:
	if (EPawn(StateEvent.EventTarget).Health > 0 && EAIPawn(StateEvent.EventTarget).AI != None && !(EAIPawn(StateEvent.EventTarget).bDisableAI) && EAIPawn(StateEvent.EventTarget).AI.AmIOnMyNavMesh(true, true))
	{
		SendBarkRequest(AI_BARK_POKE_DEAD_UNCONSCIOUS);
		Jump('ReviveNPC');
	}
	else
	{
		SendBarkRequest(AI_BARK_POKE_DEAD_RECENT);
		Jump('NeedHelp');
	}

ReviveNPC:
	Goal_Anim('IDHeal', , 10, AI.EPawn.AReviveBody, MOVE_StandWalk, , StateEvent.EventTarget.Location);
	Jump('WaitRevive');

WaitRevive:
	CurrentStep = 3;
	WaitForGoal(GOAL_Anim, , , 'IDHeal');

	//If the body is no more reachable, go get help
	if (!IsBodyPokable(StateEvent.EventTarget))
	{
		SendBarkRequest(AI_BARK_POKE_DEAD_RECENT);
		Jump('NeedHelp');
	}

	ReviveNPC(StateEvent.EventTarget);
	SendBarkRequest(AI_REVIVED);
	StateEvent.bFinished = true;
	//TODO : Go in Search Team with revived NPC
	NewEvent = ResettedEvent;
	NewEvent.EventLocation = AI.EPawn.Location;
	if (StateEvent.EventTarget != None && EAIPawn(StateEvent.EventTarget).AI != None && EAIPawn(StateEvent.EventTarget).AI.Pattern != None)
	{
		EAIPawn(StateEvent.EventTarget).AI.Pattern.AddAndGoToNextBehavior(EAIPawn(StateEvent.EventTarget).AI.Pattern.Search, 'StartSecondBranch', NewEvent);
	}

	if (BehaviorList.Length > 1)
	{
		GoToNextBehavior();
	}
	else
	{
		AddAndGoToNextBehavior(Search, 'StartSecondBranch', NewEvent);
	}

NeedHelp:
	if (!StateEvent.bValueB)
		StateEvent.bFinished = true;
	NewEvent = ResettedEvent;

	if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 1000.0f, true))
	{
		plog("Try to reach alarm panel before looking for the player.");
		NewEvent.iValue = SEARCH_RANDOM;
		AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
	}
	else if (Follower == None && FindArmedNPCToHelpAtLocation(NewEvent.EventTarget, NewEvent.EventLocationB) && !AI.bNeededByOtherNPC)
	{
		NewEvent.EventType = AI_NONE;
		NewEvent.EventActor = StateEvent.EventTarget;
		NewEvent.EventLocationB = StateEvent.EventLocationB;
		AddAndGoToNextBehavior(ReachHelp, 'Begin', NewEvent);
	}
	else
	{
		if (StateEvent.bValueB)
			Jump('SeeAlert');

		if (BehaviorList.Length > 1)
		{
			GoToNextBehavior();
		}
		else
		{
			NewEvent = ResettedEvent;
			NewEvent.EventType = AI_NONE;
			NewEvent.EventLocation = AI.EPawn.Location;
			AddAndGoToNextBehavior(Search, 'StartSecondBranch', NewEvent);
		}
	}

Begin:
	RemoveChangedActorPLUS(StateEvent);

	//Check if the NPC I want to revive collapse in my face, if so, go in attack.
	if (StateEvent.EventTarget != None)
	{
		if (EPawn(StateEvent.EventTarget).TimeOfDeath != -1 && ((Level.TimeSeconds - EPawn(StateEvent.EventTarget).TimeOfDeath) < 2))
		{
			StateEvent.bValueB = true;
			if (bIsCivilian)
			{
				Jump('NeedHelp');
			}
			else if (EPawn(StateEvent.EventTarget).KillerActor != None)
			{
				plog(StateEvent.EventTarget @ " collapse in my face, so I go in attack against his killer" @ EPawn(StateEvent.EventTarget).KillerActor);

				NewEvent = ResettedEvent;
				NewEvent.EventType		= StateEvent.EventType;
				NewEvent.EventTarget	= EPawn(StateEvent.EventTarget).KillerActor;
				AI.UpdateEnemyLocation(EPawn(StateEvent.EventTarget).KillerActor, false, true);
				CleanUpAndGoToNextBehavior(Fire, 'begin', NewEvent);
			}
			else
			{
				if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 800.0f, true))
				{
					plog(StateEvent.EventTarget @ " collapse in my face, but I don't know his killer so I go to an alarm panel.");
					CleanUpAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
				}
			}
		}
	}

Begin2:
	//I saw a dead/unconscious body, so I do a Bark/Reaction.
	//Then I check if I can reached the dead/unconscious body to check if he is dead or not.
	//If I cannot reached it, I check if somebody else that is enable can reached it.
	//If somebody else can reached it, foward the StateEvent to him and let me go in search.
	//If not, let me go in search.

	//Drop all attached items like a mop when going in revive
	AI.EPawn.DropAttachedItems();

	ResetGoals(1);
	if (bShouldMakeReaction && !StateEvent.bShouldNotMakeReaction)
	{
		SendBarkRequest(StateEvent.EventType);

		if (StateEvent.Follower == None)
		{
			Reaction(StateEvent);
		}
		else
		{
			NewEvent = StateEvent;
			Follower = EAIPawn(NewEvent.Follower);
			NewEvent.EventTypeB = NewEvent.EventType;
			NewEvent.EventType = AI_FOLLOWER_REACT;
			SendAIMessage(Follower, NewEvent);
			CheckFollower(5, 'PostBegin', StateEvent, true);
		}
	}

	Jump('PostBegin');

PostBegin:
	CurrentStep = 5;
	//If I cannot reach the body
	if (!(AI.Pattern.IsBodyReachableForRevive(StateEvent.EventTarget, StateEvent.EventLocationB)))
	{
		plog("I cannot reach the lying body " @ StateEvent.EventTarget);
		//Check if someone else can.
		TmpActor = IsSomeoneAbleToReachBody(StateEvent.EventTarget);
		if (TmpActor != None)
		{
			plog("But" @ TmpActor @ "can reach the lying body" @ StateEvent.EventTarget @ "So I tell him to go check and I will go search near the body.");
			//Someone can, so make him go revive the body
			NewEvent = StateEvent;
			NewEvent.bShouldNotMakeReaction = true;
			SendAIMessage(TmpActor, NewEvent);

			//Go in search and put back Changed Actor to let TmpActor remove him.
			NewEvent = StateEvent;
			NewEvent.bChangedActor = false;
			StateEvent.bFinished = true;
			CleanUpAndGoToNextBehavior(Search, 'Begin', NewEvent);
		}
		else
		{
			//Go in search without putting back changed actor
			NewEvent = StateEvent;
			NewEvent.bChangedActor = false;
			StateEvent.bFinished = true;
			//AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
			Jump('NeedHelp');
		}
	}
	else
	{
		StateEvent.bLocationFound = true;
	}

	//Jog if body lying there for some time
	//Walk stressed/careful when body just dead, Enemy likely near.
	if (Level.TimeSeconds - StateEvent.ReceivedTime > 5.0f)
	{
		StateEvent.bJogSearch = true;
		Goal_MoveTo('IDRevive', 10, StateEvent.EventLocationB, MOVE_StandJog, StateEvent.EventTarget.Location);
	}
	else
	{
		StateEvent.bJogSearch = false;
		Goal_MoveTo('IDRevive', 10, StateEvent.EventLocationB, MOVE_StandWalkSearch, StateEvent.EventTarget.Location);
	}
	Jump('WaitMove');

ContinueBehavior:
	CurrentStep = 0;

	RemoveChangedActorPLUS(StateEvent);

	ResetGoals(1);
	if (StateEvent.bLocationFound)
	{
		if (StateEvent.bJogSearch)
			Goal_MoveTo('IDRevive', 10, StateEvent.EventLocationB, MOVE_StandJog, StateEvent.EventTarget.Location);
		else
			Goal_MoveTo('IDRevive', 10, StateEvent.EventLocationB, MOVE_StandWalkSearch, StateEvent.EventTarget.Location);
		Jump('WaitMove');
	}
	else
	{
		Jump('PostBegin');
	}
}

//////////////////////////////////////////////////////////////////////////////////////////
//ReachHelp behavior (Reach an Armed NPC near US)
//	EventLocationB = location returned by FindLocationForLyingBody of s_Revive
//	EventTarget = ArmedNPC
//	EventActor = DeadBody
//  bValue = check if message already sent
//////////////////////////////////////////////////////////////////////////////////////////
state s_ReachHelp extends s_Default
{
	function BeginState()
	{
	}

	function PollingTick(float DeltaSeconds)
	{
	}

	function Tick(float DeltaTime)
	{
		CheckFollowerStatus();

		if (CurrentStep == 0)
		{
			UpdateGoal('IDReachHelp', , GetLeaderOffsetLocation(StateEvent.EventTarget));

			//Using var bValue to check if message already sent
			//Send message to tell leader pawn to focus at us
			if (!StateEvent.bValue && VSize(StateEvent.EventTarget.Location - AI.EPawn.Location) < 500.0f)
			{
				StateEvent.bValue = true;
				NewEvent = ResettedEvent;
				NewEvent.EventType = AI_INCOMING_PAWN;
				NewEvent.Follower = AI.EPawn;
				SendAIMessage(StateEvent.EventTarget, NewEvent);
			}
		}
	}



SearchRequest:
	if (CurrentStep == 0)
	{
		//stop and look in direction of the event for few seconds
		Goal_Wait('IDStopAndLook', 15, , NewEvent.EventLocation, 2.0f + 2.0f * FRand());
		Jump('WaitMove');
	}
	else
		Jump('WaitNotify');

STRESSLEVEL_CHANGED:
	if (CurrentStep == 0)
		Jump('WaitMove');
	else
		Jump('WaitNotify');

ACKNOWLEDGE:
	ResetGoals(1);
	switch (CurrentStep)
	{
		case 4: Jump('PartnerAck');	break;
		default:
			plog("ACKNOWLEDGE with no Corresponding Step " $ CurrentStep);
			Stop;
	}

SwitchWait:
	switch (CurrentStep)
	{
		case 0: Jump('WaitMove');	break;
		case 1: Jump('WaitNotify');	break;
		case 2:	Jump('WaitRevive');	break;
		case 3: Jump('WaitPeek');	break;
		case 4: Jump('WaitAck');	break;
		default:
			plog("SwitchWait with no Corresponding Step " $ CurrentStep);
			Stop;
	}

PartnerAck:
	StateEvent.EventActor = StateEvent.EventTarget;
	StateEvent.bFinished = true;
	AddAndGoToNextBehavior('s_Follower', 'Begin', StateEvent);


WaitMove:
	WaitForGoal(GOAL_MoveTo, , 'Alternate');
	CurrentStep = 1;
	Jump('AskHelp');

AskHelp:
	//Ask the NPC to help US
	//TODO: SendBarkRequest, The request should send notify when completed
	//Jump('WaitNotify');
	NewEvent = ResettedEvent;
	NewEvent.EventType = AI_HELP_REQUEST;
	NewEvent.EventTypeB = AI_FOUND_DEAD_BODY;
	NewEvent.EventTarget = StateEvent.EventActor;
	NewEvent.EventLocation = StateEvent.EventLocationB;
	NewEvent.Follower = AI.EPawn;
	SendAIMessage(StateEvent.EventTarget, NewEvent);
	Goal_Wait('WaitForAck', 15, , , , , StateEvent.EventTarget);
	Jump('WaitAck');

WaitAck:
	CurrentStep = 4;
	WaitForGoal(GOAL_Wait, , 'WaitForAck');
	Jump('PartnerBusy');

PartnerBusy:
	GoToNextBehavior();

WaitNotify:
	//Wait the BarkManager the Notify the end of conversation
	//WaitStateNotify();

AfterNotify:
	//Send Backup_Search: transmit infos to NPC
	Help(StateEvent.EventTarget);

Alternate:
	NewEvent.EventType = AI_NONE;
	if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation))
	{
		AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
	}
	else
	{
		//TODO: Maybe should hide himself?
		if (BehaviorList.Length > 1)
		{
			GoToNextBehavior();
		}
		else
		{
			NewEvent = ResettedEvent;
			NewEvent.EventType = AI_NONE;
			NewEvent.EventLocation = AI.EPawn.Location;
			AddAndGoToNextBehavior(Search, 'StartSecondBranch', NewEvent);
		}
	}

ContinueBehavior:
Begin:
	CurrentStep = 0;
	SendBarkRequest(StateEvent.EventType);
	Goal_MoveTo('IDReachHelp', 10, GetLeaderOffsetLocation(StateEvent.EventTarget), MOVE_StandJog);
	Jump('WaitMove');
}

//////////////////////////////////////////////////////////////////////////////////////////
//s_Follower behavior (Following a leader when in team mode)
//  EventActor = LEADER
//////////////////////////////////////////////////////////////////////////////////////////
state s_Follower extends s_Default
{
	function PollingTick(float DeltaSeconds)
	{
		if (IsEnemyInMyFaceWhileThinking())
			CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
	}

	function BeginState()
	{
		bIsInTeam = true;
		bIsFollower = true;
		AI.bPatternControlSpeed = true;
		AI.bFocusWithGun = false;

		//Speeches are not launch when bInSearch is true
		if (!bTeamFromPattern)
		{
			bInSearch = true;
			bInAttack = false;
		}

		if (Leader != None)
			Leader.AI.Pattern.FollowerGrabbedTimeStamp = 0.0f;

	}

	function MoveFlags GetFollowerMoveFlag()
	{
		if (IsStressed())
			return MOVE_FollowerSearchStressed;
		else
			return MOVE_StandWalkSlow;
	}

	function float ComputeFollowerMovementRatio()
	{
		local float fLeaderSpeed;
		local float fPawnTargetMovementRatio;

		fLeaderSpeed = Leader.m_AnimSetA.m_fMoveStandSpeed * (1.0 - Leader.MovementRatio) + Leader.m_AnimSetB.m_fMoveStandSpeed * Leader.MovementRatio;
		fPawnTargetMovementRatio = (fLeaderSpeed - AI.EPawn.m_AnimSetA.m_fMoveStandSpeed) / (AI.EPawn.m_AnimSetB.m_fMoveStandSpeed - AI.EPawn.m_AnimSetA.m_fMoveStandSpeed);

		if (fPawnTargetMovementRatio < 0.0f)
			fPawnTargetMovementRatio = 0.0f;

		if (fPawnTargetMovementRatio > 1.0f)
			fPawnTargetMovementRatio = 1.0f;

		return fPawnTargetMovementRatio;
	}

	function EndState()
	{
		bIsInTeam = false;
		bIsFollower = false;
		AI.bPatternControlSpeed = false;
		AI.bFocusWithGun = false;
		AI.bSwitchFocus = false;
		bTeamFromPattern = false;

		//TODO : are there other state than s_door where we want the s_Follower to stay in stack ?
		if (Leader != None && !AI.bDoorMode && !AI.bLadderMode)
		{
			ResetLeader();
		}
	}

	function bool IsLeaderMoving()
	{
		return (Leader.Physics == PHYS_RootMotion) || (vsize(Leader.Velocity) > 10.0f);
	}

	function bool DoIContinueToWaitForLeader()
	{
		local float fDist;
		//plog("DoIContinueToWaitForLeader");
		// Dont start to move until the leader is fSearchTeam_TooCloseDist + 10% away to avoid noise on the movement.
		fDist = VSize(Leader.Location - AI.EPawn.Location);
		if ((fDist < (fSearchTeam_TooCloseDist * 1.1f)) || IsActorGoingInMyDirection(Leader))
		{
			return true;
		}
		else
		{
			return false;
		}
	}

	function Tick(float DeltaTime)
	{
		local float fDist;
		local float fDistToLeader;
		local float fLeaderMovementRatio;

		if (Leader.TimeOfDeath != -1)
		{
			if (Leader.TimeOfDeath + 2.0f < Level.TimeSeconds)
			{
				StateEvent.bFinished = true;
				NewEvent = ResettedEvent;
				NewEvent.EventType = AI_HEAR_WHISPER;
				NewEvent.EventLocation = Leader.Location;
				NewEvent.bJogSearch = true;
				EventJump('SearchRequest_def');
			}
			return;
		}

		// If we are closer to the destination than the leader, switch position.
		if (AmICloserToLeaderDestination())
		{
			log(AI.ePawn @ "###### switching with leader ######");
			NewEvent = ResettedEvent;
			NewEvent.EventType = AI_PATH_BLOCKED;
			NewEvent.EventTarget = Leader;
			EventJump('PATH_BLOCKED');
			return;
		}

		if (AI.bFlashlight && fTimeBeginState + 2.5f < Level.TimeSeconds)
		{
			AI.bFlashlight = false;
			AI.EPawn.ToggleLight(false);
		}

		if (Leader.Controller.GetStateName() == 's_Grabbed' && NPCSeePoint(Leader.Location, Leader, , true))
		{
			AI.UpdateEnemyLocation(AI.EnemyInfo[AI.iEnemy].EPawn, false, true);
			NewEvent.EventTarget	    = AI.EnemyInfo[AI.iEnemy].EPawn;
			NewEvent.EventLocation		= AI.EnemyInfo[AI.iEnemy].EPawn.Location;
			CleanUpAndGoToNextBehavior(StateNPCGrabbed, 'Begin', NewEvent);
			return;
		}

		fDistToLeader = VSize(Leader.Location - AI.EPawn.Location);
		if (CurrentStep == 3)  // WaitFollow
		{
			if (vsize(Leader.Velocity) > 10.0f && fDistToLeader > 100.0f)
				TestFor180DegreeTurn(DeltaTime, '');

			//TODO
			//If leader going towards us, focus away from leader
			//Stop and turn around from time to time
			//If Distance too far, accelerate
			if ((!AI.IsMovingBackward() || (AI.IsMovingBackward() && Level.TimeSeconds > MinBackwardStop)) &&
					(fDistToLeader < fSearchTeam_TooCloseDist
						|| IsActorGoingInMyDirection(Leader))
				)
			{
				ResetGoals(1);
				EventJump('DoWaitTooClose');
				return;
			}
			else if (ShouldSwitchWithLeader())
			{
				log(AI.ePawn @ "###### switching with leader ######");
				NewEvent = ResettedEvent;
				NewEvent.EventType = AI_PATH_BLOCKED;
				NewEvent.EventTarget = Leader;
				EventJump('PATH_BLOCKED');
				return;
			}
			else
			{
				if (!IsNPCReachable(Leader))
				{
					plog("Leader" @ Leader @ "is unreachable, stop following");
					EventJump('STOP_FOLLOW');
					return;
				}
				UpdateGoal('Following', , GetLeaderOffsetLocation(Leader));
				UpdateGoal('Following', GetFollowerMoveFlag());

				fDist = MinEnemiesDist(AI.EPawn.Location, StateEvent.iValue, false);
				fLeaderMovementRatio = Leader.MovementRatio;

				if (fDistToLeader < fSearchTeam_SlowDownDist)
				{
					if (IsStressed())
						TargetMovementRatio = 1.0f;
					else
						TargetMovementRatio = 0.0f;
				}
				else if (fDistToLeader < fSearchTeam_FollowLeaderSpeed)
				{
					if (IsStressed())
						TargetMovementRatio = ComputeFollowerMovementRatio();
					else
						TargetMovementRatio = fLeaderMovementRatio;
				}
				else
				{
					if (IsStressed())
						TargetMovementRatio = 0.0f;
					else
						TargetMovementRatio = 1.0f;
				}
			}
		}
		else if (CurrentStep == 4)   // WaitTooClose
		{
			if (!bWaitFocus)
			{
				UpdateGoal('WaitTooClose', , , Leader.Location + vect(0.0f, 0.0f, 87.5f));
			}

			if (IsLeaderMoving())
			{
				if (!DoIContinueToWaitForLeader())
				{
					ResetGoals(1);
					EventJump('WaitTooCloseEnd');
					return;
				}
			}
		}
	}

PATH_BLOCKED:
	plog(" ## PATH_BLOCKED in basePattern ## ");
	//todo : Check if follower in wait ?
	if (NewEvent.EventTarget == Leader)
	{
		Leader.AI.Pattern.Leader = EAIPawn(AI.EPawn);
		Leader.AI.Pattern.Follower = None;

		Leader = None;
		Follower = EAIPawn(NewEvent.EventTarget);

		//Retrieve stack from old leader
		RetrieveStack(Follower);

		//Go in follower mode
		NewEvent = ResettedEvent;
		NewEvent.EventType = AI_GO_STATE_FOLLOWER;
		NewEvent.EventTarget = AI.EPawn;
		SendAIMessage(Follower, NewEvent);
		CurrentBehaviorID = -1;

		if (AI.IsMovingBackward())
		{
			Goal_Wait('StopMovement', 40, GetFollowerMoveFlag(), , 0.2f);
			WaitForGoal(GOAL_Wait, , , 'StopMovement');
			AI.m_bCurrentlyMovingBackward = false;
		}

		GoToNextBehavior();
	}
	Jump('SwitchWait');

ExitDoorRadius:
	plog("### ExitDoorRadius ### in state Follower CurrentStep" $ CurrentStep);
	if (FindExitDoorLocation(StateEvent.EventActor, StateEvent.EventNormal, Leader.Location, StateEvent.EventLocation))
	{
		ResetGoals(1);
		Goal_MoveTo('IDExitDoorRadius', 25, StateEvent.EventLocation, GetFollowerMoveFlag());
		Jump('WaitDoorExit');
	}
	else
	{
		Goal_Wait('WaitCantFindExitDoorLocation', 10, , , 1.0f);
		Jump('WaitCantFindExitDoorLocation');
	}
	Jump('Follow');

WaitCantFindExitDoorLocation:
	CurrentStep = 10;
	WaitForGoal(GOAL_MoveTo, , , 'WaitCantFindExitDoorLocation');
	Jump('Follow');

WaitDoorExit:
	CurrentStep = 8;
	WaitForGoal(GOAL_MoveTo, , , 'IDExitDoorRadius');
	Jump('Follow');

AimAtDoor:
	AI.bFocusWithGun = true;
	AI.bSwitchFocus = true;
	Goal_Wait('Guarding', 15, MOVE_CrouchWalk, StateEvent.EventLocationB - vect(0, 0, 100));
	Jump('WaitGuard');

LEADER_DOOR_END:
	ResetGoals(1, 'Guarding');
	AI.bFocusWithGun = false;
	AI.bSwitchFocus = false;
	Jump('Follow');

LEADER_DOOR_START:
	ResetGoals(1);
	StateEvent.EventLocation = NewEvent.EventLocation;
	StateEvent.EventLocationB = NewEvent.EventLocationB;
	Goal_MoveTo('GoToDoorGuard', 10, StateEvent.EventLocation, GetFollowerMoveFlag(), StateEvent.EventLocationB);
	Jump('WaitGoToDoorGuard');

WaitGoToDoorGuard:
	CurrentStep = 7;
	WaitForGoal(GOAL_MoveTo, , 'GoToDoorGuard');
	Leader.AI.bDoorFollowerReady = true;
	Jump('AimAtDoor');

WaitGuard:
	CurrentStep = 6;
	WaitForGoal(GOAL_Wait, , 'WaitGuard');
	Jump('Follow');

STOP_FOLLOW:
	ResetLeader();
	ResetGoals(1);

	//If we have changed actors to revive in our acknowledgelist go revive them
	if (AI != None && AI.AIManager != None && AI.AIManager.ChangedActorManager != None)
		AI.AIManager.ChangedActorManager.CheckAcknowledgeList(AI.EPawn);

	GoToNextBehavior();

LEADER_CHANGED_EVENT:
	ResetGoals(1);
	Jump('Follow');

ACKNOWLEDGE:
	ResetGoals(1);
	switch (CurrentStep)
	{
		case 2: Jump('Follow');	break;
		default:
			plog("ACKNOWLEDGE with no Corresponding Step " $ CurrentStep);
			Stop;
	}


CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
	//If dead body is leader, then addandgo to revive behavior
	if (Leader == NewEvent.EventTarget)
	{
		StateEvent.bFinished = true;
		AddAndGoToNextBehavior(Revive, 'Begin', NewEvent);
	}

HEAR_WHISPER:
	if (Leader == NewEvent.EventTarget && bWasAlreadyInAttack)
	{
		CurrentIdx = AI.GetEnemyIdx(Leader.KillerActor);

		//Be sure the enemy idx is valid
		if (CurrentIdx >= 0)
		{
			if (AI.EnemyInfo[CurrentIdx].bEnemyBonesSeen)
			{
				AI.UpdateEnemyLocation(Leader.KillerActor, false, true);
				StateEvent.EventTarget = Leader.KillerActor;
				CleanUpAndGoToNextBehavior(Fire, 'SprayFire', StateEvent);
			}
		}
	}
HEAR_SCREAM:
	if (Leader == NewEvent.EventTarget)
	{
		StateEvent.bFinished = true;
		NewEvent.bJogSearch = true;
		Jump('SearchRequest_def');
	}

CHANGED_LIGHT_SWITCHED:
SearchRequest:
	NewEvent.Follower = AI.EPawn;
	SendAIMessage(Leader, NewEvent);
	//ResetGoals(1, , false);
	//Jump('Follow');
	Jump('SwitchWait');

FOLLOWER_REACT:
	NewEvent.EventType = NewEvent.EventTypeB;
	ResetGoals(1);
	SendBarkRequest(AI_BARK_SEARCH_PRIMARY_END);
	if (!NewEvent.bOrganic || NewEvent.TimeSinceLastOrganicEvent > 3.0f)
	{
		Reaction(NewEvent);
		Jump('WaitForReaction');
	}
	else
	{
		NewEvent = ResettedEvent;
		NewEvent.EventType = AI_FOLLOWER_READY;
		SendAIMessage(Leader, NewEvent);
		Jump('Follow');
	}

SwitchWait:
	switch (CurrentStep)
	{
		case 1: Jump('WaitTalk');			break;
		case 3: Jump('WaitFollow');			break;
		case 4: Jump('WaitTooClose');		break;
		case 5: Jump('WaitForReaction');	break;
		case 6: Jump('WaitGuard');			break;
		case 7:	Jump('WaitGoToDoorGuard');	break;
		case 8: Jump('WaitDoorExit');		break;
		case 9: Jump('WaitStart');			break;
		case 10:Jump('WaitCantFindExitDoorLocation'); break;
		default:
			plog("SwitchWait with no Corresponding Step " $ CurrentStep);
			Stop;
	}

WaitForReaction:
	CurrentStep = 5;
	if (AI.GetNPCCurrentGoalID() == NAME_DefaultReact)
		WaitForGoal(GOAL_Anim, , , NAME_DefaultReact);
	else if (AI.GetNPCCurrentGoalID() == 'ReactWait')
		WaitForGoal(GOAL_Wait, , , 'ReactWait');

	NewEvent = ResettedEvent;
	NewEvent.EventType = AI_FOLLOWER_READY;
	SendAIMessage(Leader, NewEvent);
	Jump('Follow');

Follow:
	bIsInTeam = true;
	bIsFollower = true;
	Leader.AI.bDoorFollowerReady = true;

	plog("Follow");
	if (DoIContinueToWaitForLeader())
	{
		Jump('DoWaitTooClose');
	}
	else
	{
		GOAL_MoveTo('Following', 10, GetLeaderOffsetLocation(Leader), GetFollowerMoveFlag(), , , , , , , , , , , , false);
		Jump('WaitFollow');
	}

DoWaitTooClose:
	if (IsUsingDoor(StateEvent.EventActor, StateEvent.EventNormal))
		Jump('ExitDoorRadius');

	if (!AI.IsMovingBackward())
	{
		fGenericPerStateTimer = Level.TimeSeconds;
		// If the leader is moving, dont wait too long.
		if (!IsLeaderMoving())
		{
			AI.bFocusWithGun = false;
			Goal_Wait('WaitTooClose', 15, , Leader.Location + vect(0.0f, 0.0f, 87.5f), 1.0f + 1.0f * FRand());
			bWaitFocus = false;
		}
		else
		{
			Goal_Wait('WaitTooClose', 15, , FrontVectorFromOrientation(AI.EPawn.Rotation) + vect(0.0f, 0.0f, 87.5f), 0.5f);
			bWaitFocus = true;
		}
		Jump('WaitTooClose');
	}
	else
	{
		Jump('DoWaitFocus');
	}


WaitTooClose:
	CurrentStep = 4;
	WaitForGoal(GOAL_Wait, , 'WaitTooClose');
	Jump('WaitTooCloseEnd');

WaitTooCloseEnd:
	// Dont start to move until the leader is fSearchTeam_TooCloseDist + 10% away to avoid noise on the movement.
	if (VSize(Leader.Location - AI.EPawn.Location) < (fSearchTeam_TooCloseDist * 1.1f))
	{
		// If the leader is moving but still too close, wait a bit more so we can follow in a few frames.
		if (IsLeaderMoving())
			Jump('DoWaitTooClose');
		else
			Jump('DoWaitFocus');
	}
	else
		Jump('Follow');

DoWaitFocus:
	//out of Navmesh investigation
	AI.bFocusWithGun = IsStressed();

	if (Leader.AI.Pattern.IsInOutOfNavMeshSearch())
	{
		StateEvent.EventLocationB = Leader.AI.Pattern.StateEvent.EventLocation;
		AI.bFocusWithGun = false;
	}
	else
	{
		if (!FindFollowerFocusPoint(Leader, StateEvent.EventLocationB))
		{
			StateEvent.EventLocationB = Leader.Location + tmpvect(0, 0, 0.8f * Leader.CollisionHeight);
			AI.bFocusWithGun = false;
		}
	}
	bWaitFocus = true;
	fGenericPerStateTimer = Level.TimeSeconds;
	Goal_Wait('WaitTooClose', 15, , StateEvent.EventLocationB, 1.5f + 1.5f * FRand(), ,);
	Jump('WaitTooClose');

WaitFollow:
	CurrentStep = 3;
	WaitForGoal(GOAL_MoveTo, , 'Following');
	Jump('Follow');

Begin:
Start:
	fTimeBeginState = Level.TimeSeconds;
	m_vLeaderSearchDest = vect(0, 0, 0);

	if (StateEvent.bValue)//Hand Signal
	{
		CurrentStep = 0;
		ResetGoals(1);
		Leader = EAIPawn(StateEvent.EventActor);

		AI.AIManager.ChangedActorManager.SyncAcknowledgedList(Leader, AI.EPawn);

		if (Leader.AI.Pattern.bShouldHandSignal)
			Goal_Wait('WaitStartFollow', 10, , Leader.Location, 3.5f);
		else
			Goal_Wait('WaitStartFollow', 10, , Leader.Location, 1.5f);
		Jump('WaitStart');
	}
	else
	{
		Jump('ContinueBehavior');
	}

WaitStart:
	CurrentStep = 9;
	WaitForGoal(GOAL_Wait, , , 'WaitStartFollow');
	Jump('ContinueBehavior');

HAND_SIGNAL_OVER:
ContinueBehavior:
	AI.bFlashlight = false;
	AI.EPawn.ToggleLight(false);

	if (Leader != None)
	{
		AI.AIManager.ChangedActorManager.SyncAcknowledgedList(Leader, AI.EPawn);

		ResetGoals(1);
		Jump('Follow');
	}
	else
		GoToNextBehavior();
}

//////////////////////////////////////////////////////////////////////////////////////////
//s_DeadBodyHelper behavior (Someone found a body and reached us)
//	EventTarget = DeadBody
//  EventActor = NPC who found the body
//  EventLocation = Location of dead body
//////////////////////////////////////////////////////////////////////////////////////////
state s_DeadBodyHelper extends s_Default
{
	function BeginState()
	{
	}

	function PollingTick(float DeltaSeconds)
	{
	}

	function Tick(float DeltaTime)
	{
		CheckFollowerStatus();

		//Moving to dead body
		if (CurrentStep == 1)
		{
			//When do we want to stop and poke ?
			if (VSize(StateEvent.EventTarget.Location - AI.EPawn.Location) < DISTANCE_ToBody)
			{
				UpdateGoal('GoToBody', , AI.EPawn.Location);
			}
		}
	}

SwitchWait:
	switch (CurrentStep)
	{
		case 1: Jump('WaitMoveBody');		break;
		case 2: Jump('WaitPoke');		break;
		case 3: Jump('WaitPeek');	break;
		default:
			plog("SwitchWait with no Corresponding Step " $ CurrentStep);
			Stop;
	}

WaitMoveBody:
	CurrentStep = 1;
	WaitForGoal(GOAL_MoveTo, , 'MoveBodyFailed', 'GoToBody');
	if (IsBodyPokable(StateEvent.EventTarget))
	{
		//TODO: We could have different kind of Poke animations
		Goal_Anim('IDPoke', , 10, AI.EPawn.ACheckDeadBody, MOVE_StandWalk, , StateEvent.EventTarget.Location);
		Jump('WaitPoke');
	}
	else
	{
		Goal_Anim('IDPeek', , 10, AI.EPawn.ALookForward, MOVE_StandWalk, , StateEvent.EventTarget.Location);
		Jump('WaitPeek');
	}

WaitPoke:
	CurrentStep = 2;
	WaitForGoal(GOAL_Anim, , , 'IDPoke');
	Jump('Done');

MoveBodyFailed:
	NewEvent = ResettedEvent;
	NewEvent.EventType = AI_NONE;
	NewEvent.EventLocation = AI.EPawn.Location;
	AddAndGoToNextBehavior(Search, 'StartSecondBranch', NewEvent);

WaitPeek:
	CurrentStep = 3;
	WaitForGoal(GOAL_Anim, , , 'IDPeek');
	Jump('Done');

Done:
	StateEvent.bFinished = true;
	if (BehaviorList.Length > 1)
	{
		GoToNextBehavior();
	}
	else
	{
		NewEvent = ResettedEvent;
		NewEvent.EventType = AI_NONE;
		NewEvent.EventLocation = AI.EPawn.Location;
		AddAndGoToNextBehavior(Search, 'StartSecondBranch', NewEvent);
	}

Begin:
	//Nerver keep this behavior. NPC is dead, just going there for confirmation anyways.
	StateEvent.bFinished = true;
	Goal_MoveTo('GoToBody', 10, StateEvent.EventLocation, MOVE_StandWalk);
	Jump('WaitMoveBody');

ContinueBehavior:
	Jump('Begin');

}

//////////////////////////////////////////////////////////////////////////////////////////
//s_InitLeading behavior (Someone coming to us for help)
//
//  Follower = NPC Needing Help
//////////////////////////////////////////////////////////////////////////////////////////
state s_InitLeading extends s_Default
{
	function PollingTick(float DeltaSeconds)
	{
	}

	function BeginState()
	{
		bLeaderReady = false;
		bFollowerReady = false;
	}

	function EndState()
	{
		if (!bFollowerReady)
		{
			if (StateEvent.Follower == None)
			{
				NewEvent = ResettedEvent;
				NewEvent.EventType = AI_LEADER_CHANGED_EVENT;
				SendAIMessage(Follower, NewEvent);
			}
		}
		bFollowerReady = false;
		bLeaderReady = false;
	}

	function Tick(float DeltaTime)
	{
		CheckFollowerStatus();
	}

SwitchWait:
	switch (CurrentStep)
	{
		case 1: Jump('WaitForTalkAnim');	break;
		default:
			plog("SwitchWait with no Corresponding Step " $ CurrentStep);
			Stop;
	}

StartLeading:
	bIsInTeam = true;
	bIsLeader = true;
	ResetGoals(1);
	GoToNextBehavior();
	/*if (StateEvent.EventTypeB == AI_FOUND_DEAD_BODY)
	{
		StateEvent.EventType = AI_FOUND_DEAD_BODY;
		AddAndGoToNextBehavior('s_DeadBodyHelper', 'Begin', StateEvent);
	}
	else
	{
		plog("StateEvent.EventTypeB : " $ StateEvent.EventTypeB);
		Stop;
	}*/

WaitForTalkAnim:
	CurrentStep = 1;
	WaitForGoal(GOAL_Anim, , , 'IDTalkBB');
	bLeaderReady = true;
	if (bFollowerReady)
	{
		Jump('StartLeading');
	}
	else
	{
		Goal_Wait('WaitForFollower', 10, , , , , Follower);
		Jump('WaitForFollower');
	}

WaitForFollower:
	WaitForGoal(GOAL_Wait, , , 'WaitForFollower');
	GoToNextBehavior();

ContinueBehavior:
Begin:
	StateEvent.bFinished = true;
	CurrentStep = 0;
	Follower = EAIPawn(StateEvent.Follower);
	NewEvent = ResettedEvent;
	NewEvent.EventType = AI_ACKNOWLEDGE;
	SendAIMessage(Follower, NewEvent);

	//No talk anim, start leading immediatly
	Jump('StartLeading');

	Goal_Wait('IDTurnToSwitch', 15, , Follower.Location, 0.3f);
	Goal_Anim('IDTalkBB', , 10, AI.EPawn.AConvStNmTB, , Follower);
	Jump('WaitForTalkAnim');
}

//////////////////////////////////////////////////////////////////////////////////////////
//ReachAlarmSwitch behavior (Reach an Alarm Switch near US)
//////////////////////////////////////////////////////////////////////////////////////////
state s_ReachAlarmSwitch extends s_Default
{

	function BeginState()
	{
		AI.Pawn.StopAllVoicesActor();
		bReachingAlarmPanel = true;
		AI.EPawn.DropAttachedItems(true);
	}

	function EndState()
	{
		bReachingAlarmPanel = false;
	}

	function PollingTick(float DeltaSeconds)
	{
	}

	function Tick(float DeltaTime)
	{
		local vector NewLoc;

		//follow organic
		if (DoOrganicFollow(NewLoc) && bInAttack)
			AI.UpdateEnemyLocation(FollowTarget, false, true);

		CheckFollowerStatus();

		//CurrentStep==1 is when doing anim to trigger alarm.
		if (CurrentStep != 1 && !CheckEnemyForAlarm())
		{
			StateEvent.EventTarget = AI.EnemyInfo[AI.iEnemy].EPawn;
			CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
		}

	}

BACKUP_ATTACK:
STRESSLEVEL_CHANGED:
SearchRequest:
SwitchWait:
	if (CurrentStep == 0)
		Jump('WaitMove');
	else
		Jump('WaitInteract');

HEAR_RICOCHET:
HEAR_GUNFIRE:
	if (bInAttack)
		AI.UpdateEnemyLocation(FollowTarget, false, true);
	else
	{
		StateEvent.EventTarget = AI.EnemyInfo[AI.iEnemy].EPawn;
		CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
	}
	Jump('SwitchWait');

HEAR_WHISTLE:
HEAR_HEAVY_FOOTSTEP:
HEAR_QUIET_FOOTSTEP:
HEAR_OTHER_ENEMY:
	SetOrganicFollow(NewEvent.EventTarget);
	Jump('SwitchWait');

WaitMove:
	WaitForGoal(GOAL_MoveTo, , 'AfterInteract');
	Jump('Interact');

Interact:
	Goal_Anim('IDAlarm', , 10, EAIPawn(AI.EPawn).AAlarmInteract, , , StateEvent.EventTarget.Location);
	Jump('WaitInteract');

WaitInteract:
	CurrentStep = 1;
	WaitForGoal(GOAL_Anim, , , 'IDAlarm');
	StateEvent.EventTarget.Interaction.InitInteract(AI);
	AI.Interaction.Interact(AI);
	StateEvent.bFinished = true;
	CurrentStep = 2;
	Jump('AfterInteract');

DESTINATION_OCCUPIED:

	if (NewEvent.EventTarget.bIsNPCPawn)
	{
		//send message to blocking NPC
		EAIPawn(NewEvent.EventTarget).AI.AIEvent.EventType		= AI_SWITCH_ALARM;
		EAIPawn(NewEvent.EventTarget).AI.AIEvent.EventLocation	= StateEvent.EventLocation;
		EAIPawn(NewEvent.EventTarget).AI.AIEvent.EventTarget	= StateEvent.EventTarget;
		AI.AIManager.AIEventCallBack(EAIPawn(NewEvent.EventTarget).AI, EAIPawn(NewEvent.EventTarget).AI.AIEvent);

		bReachingAlarmPanel = false;
		Jump('AfterInteract');
	}
	Jump('SwitchWait');

AfterInteract:
	if (bIsCivilian)
	{
		NewEvent = ResettedEvent;
		NewEvent.EventTarget = AI.Enemy;
		CleanUpAndGoToNextBehavior(Stay, 'Begin', NewEvent);
	}

	//TODO: Maybe should hide himself?
	StateEvent.EventLocation = AI.Enemy.Location; //hack

	NewEvent.EventLocation = StateEvent.EventLocation;
	AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
	Stop;

ContinueBehavior:
Begin:
	//Move to the alarm switch location (Don't forget to considere the OFFSET of the panel)
	if (StateEvent.iValue == SEARCH_ENEMY || StateEvent.iValue == SEARCH_RANDOM)
	{
		bInAttack = false;
		bInSearch = true;
	}
	else
	{
		bInAttack = true;
		bInSearch = false;
	}

	ResetGoals(1);
	CurrentStep = 0;
	Goal_MoveTo('IDReachAlarm', 10, StateEvent.EventLocation, MOVE_CombatFastJog);
	Jump('WaitMove');
}


//////////////////////////////////////////////////////////////////////////
// s_TriggerObject
//////////////////////////////////////////////////////////////////////////
state s_TriggerObject extends s_Default
{
	function Tick(float DeltaSeconds)
	{
		CheckFollowerStatus();

		if (TriggerObject == None)
		{
			// Glass (or switch) was broken.
			// React here?
			GoToNextBehavior();
		}

		TickFlashlight(DeltaSeconds);
	}

	function PollingTick(float DeltaSeconds)
	{
	}

	function BeginState()
	{
		AI.bPatternControlSpeed = true;
		bInSearch = true;
	}

	function EndState()
	{
		AI.bPatternControlSpeed = false;
		TriggerObject.ActionComponent.Locked = false;
		TriggerObject = None;

		//if the state as terminated normally, remove the changed actor from all NPCs AcknowledgeList.
		//else readd the changed actor to the ChangedActorsList
		if (SaveEvent.bFinished)
		{
			AI.AIManager.ChangedActorManager.RemoveFromAllUsersAcknowledgeList(SaveEvent.EventTarget);
		}
		else
		{
			AddToChangedActors(SaveEvent.EventTarget, SaveEvent.EventType);
		}
	}

	function NotifyAction()
	{
		if (AI.GetNPCCurrentGoalID() == 'AnimTO')
		{
			//plog("s_TriggerObject NotifyAction function TriggerObject=" @ TriggerObject);
			TriggerObject.Trigger(None, AI.EPawn, 'TriggedByAI');
			//if (TriggerObject.IsInState('s_Opaque'))
			//    TriggerObject.Trigger(None, AI.EPawn, 'Activate');
			//else
			//    TriggerObject.Trigger(None, AI.EPawn);
			StateEvent.bFinished = true;
		}
	}

	function NotifyWeapon1()
	{
		TriggerObject.Trigger(None, AI.EPawn, 'AI_Zippo');
	}

	function Stunned()
	{
		if (CurrentStep == 3 && TriggerObject != None)
			TriggerObject.EndEvent();
	}

GRABBED:
	plog("########### NPC GRABBED in s_TriggerObject ############");
	TriggerObject.EndEvent();
	Stop;

CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
	if (StateEvent.bFinished)
	{
		// TriggerObject has been triggered; jump to next behaviour
		AddAndGoToNextBehavior(Revive, 'Begin', NewEvent);
	}
	else
	{
		// TriggerObject has not yet been triggered, stack behaviour
		AddBehavior(Revive, 'Begin', NewEvent, , true);
		Jump('IncomingEvent');
	}

CHANGED_LIGHT_SWITCHED:
	//If light off: go turn on the light
	//remove changed object from list when mission completed
	AddBehavior(LightSwitched, 'Begin', NewEvent, , true);
	Jump('IncomingEvent');

CANDLE_OUT:
candle_out_def:
	AddBehavior(StateAction, 'Begin', NewEvent, , true);
	Jump('IncomingEvent');

SearchRequest:
	AddBehavior(Search, 'Begin', NewEvent, , true);
	Jump('IncomingEvent');

IncomingEvent:
	//Check if NPC can see it ?
	SetTimedFocus(NewEvent.EventLocation, 3.0f);
	SendBarkRequest(NewEvent.EventType);
	GoFaster();

	/*
	//TODO : Make better reaction depending on interruption type/location
	if (IsInPawnZone(NewEvent.EventLocation))
	{
		//GoFaster
		//Check if BothPointInFront ?
	}
	*/

	Jump('SwitchWait');

SwitchWait:
	Switch (CurrentStep)
	{
		case 1: Jump('WaitGotoTOLocation');
		case 2: Jump('WaitTurnToTORotation');
		case 3: Jump('WaitAnimTO');
		default:
			plog("SWITCHWAIT missing case : " $ CurrentStep);
			GoToNextBehavior();
	}

WaitGotoTOLocation:
	CurrentStep = 1;
	WaitForGoal(GOAL_MoveTo, , , 'GotoTOLocation');
	Goal_Wait('TurnToTORotation', 15, , GetTORotationFocus(TriggerObject), 0.3f);
	Jump('WaitTurnToTORotation');

WaitTurnToTORotation:
	CurrentStep = 2;
	WaitForGoal(GOAL_Wait, , , 'TurnToTORotation');
	Goal_Anim('AnimTO', , 10, GetTOAnim(TriggerObject));
	Jump('WaitAnimTO');

WaitAnimTO:
	CurrentStep = 3;
	WaitForGoal(GOAL_Anim, , 'AnimFailed', 'AnimTO');
	StateEvent.bFinished = true;
	if (TriggerObject.ActionComponent.NbTriggerLeft > 0)
		TriggerObject.ActionComponent.NbTriggerLeft--;

	GoToNextBehavior();

AnimFailed:
	StateEvent.bFinished = true;
	Stop;

PostBegin:
	Goal_MoveTo('GoToTOLocation', 10, GetTOLocation(TriggerObject), MOVE_StandWalk);
	CurrentStep = 1;
	Jump('WaitGotoTOLocation');

Begin:
	CurrentStep = 0;
	ResetGoals(1);

	//Drop all attached items like a mop when going in revive
	AI.EPawn.DropAttachedItems();

	RemoveChangedActorPLUS(StateEvent);

	if (StateEvent.bChangedActor)
	{
		if (bShouldMakeReaction && !StateEvent.bShouldNotMakeReaction)
		{
			SendBarkRequest(StateEvent.EventType);
			Reaction(StateEvent);
		}
	}
	TriggerObject = EGameplayObject(StateEvent.EventTarget);
	TriggerObject.ActionComponent.Locked = true;
	//TriggerObject = EGameplayObject(StateEvent.EventTarget.Owner);
	Jump('PostBegin');

ContinueBehavior:
	ResetGoals(1);

	RemoveChangedActorPLUS(StateEvent);

	TriggerObject = EGameplayObject(StateEvent.EventTarget);
	//TriggerObject = EGameplayObject(StateEvent.EventTarget.Owner);
	Jump('PostBegin');
}


//////////////////////////////////////////////////////////////////////////////////////////
//Light behavior ( AI_CHANGED_LIGHT_OUT & AI_CHANGED_LIGHT_SWITCHED)
//////////////////////////////////////////////////////////////////////////////////////////
state s_Light extends s_Default
{
	function PollingTick(float DeltaSeconds)
	{
	}

	function BeginState()
	{
		bBehaviorAdded = false;
		CurrentOwnerID = -1;
		bAllowNotifyAction = false;
	}

	function EndState()
	{
		AI.bPatternControlSpeed = false;
		CurrentOwnerID = -1;
		bAllowNotifyAction = false;

		//if the state as terminated normally, remove the changed actor from all NPCs AcknowledgeList.
		//else readd the changed actor to the ChangedActorsList
		//plog("s_Light function EndState SaveEvent.bFinished" @ SaveEvent.bFinished @ "SaveEvent.EventTarget" @ SaveEvent.EventTarget);
		if (SaveEvent.bFinished)
		{
			AI.AIManager.ChangedActorManager.RemoveFromAllUsersAcknowledgeList(SaveEvent.EventTarget);
		}
		else
		{
			AI.AIManager.ChangedActorManager.RemoveFromAllUsersAcknowledgeList(SaveEvent.EventTarget, AI.EPawn);
			AddToChangedActors(SaveEvent.EventTarget, SaveEvent.EventType);
		}
	}

	function Tick(float DeltaTime)
	{
		CheckFollowerStatus();
	}

	function NotifyAction()
	{
		if (bAllowNotifyAction)
			LightSwitch.Trigger(None, AI.EPawn, 'Activate');
	}

	function CheckFollower(int step, name label, EAIEvent EventToSave, bool RetrieveStateEvent)
	{
		//if step is STEP_WaitFollowerMsg or STEP_WaitPause, backupStep is already set and good
		if (!(CurrentStep == STEP_WaitFollowerMsg || CurrentStep == STEP_WaitPause))
			BackupStep = CurrentStep;

		CurrentStep = step;
		ContinueLabel = label;
		SaveEvent = EventToSave;
		bRetrieveStateEvent = RetrieveStateEvent;
		Jump('CheckForFollower');
	}

SwitchWait:
	Switch (CurrentStep)
	{
		case 1: Jump('WaitGoSwitch');
		case 2: Jump('WaitForTurnToSwitch');
		case 3: Jump('WaitForAnimLitUp');
		case STEP_WaitPause: Jump('WaitForPause');
		case STEP_WaitFollowerMsg: Jump('WaitForFollowerReadyMsg');
		default:
			plog("SWITCHWAIT missing case : " $ CurrentStep);
			GoToNextBehavior();
	}

WaitGoSwitch:
	CurrentStep = 1;
	WaitForGoal(GOAL_MoveTo, , , 'IDGoToSwitch');

	if (StateEvent.EventTarget.Owner.GetStateName() == 's_ON')
	{
		plog("The light was ON when I reached the light switch!");
		StateEvent.bFinished = true;
		GoToNextBehavior();
	}

	//AI.EPawn.m_orientationEnd was set by SetInteractLocation
	AI.EPawn.m_locationStart = FrontVectorFromOrientation(LightSwitchRotation);
	//Turn to Switch
	Goal_Wait('IDTurnToSwitch', 15, , AI.EPawn.m_locationStart, 0.3f);
	Jump('WaitForTurnToSwitch');

WaitForTurnToSwitch:
	CurrentStep = 2;
	WaitForGoal(GOAL_Wait, , , 'IDTurnToSwitch');
	//We have reach the switch remove from changed Actor list
	//Level.RemoveChange(StateEvent.EventTarget);
	//We remove the Changed Actor to our acknowledge list
	//AI.AIManager.ChangedActorManager.RemoveFromAcknowledgeList(AI.EPawn, StateEvent.EventTarget);

	bAllowNotifyAction = true;
	//If it's a generator kick it!!
	if (StateEvent.EventTarget.Owner != None && StateEvent.EventTarget.Owner.IsA('EGenerator'))
	{
		if (IsStressed())
		{
			if (AI.EPawn.WeaponHandedness == 2)
				Goal_Anim('IDLitUp', , 10, 'KickStNrFd2');
			else
				Goal_Anim('IDLitUp', , 10, 'KickStNrFd1');
		}
		else
			Goal_Anim('IDLitUp', , 10, 'KickStNrFd1');
	}
	else
		Goal_Anim('IDLitUp', , 10, AI.EPawn.ALightSwitchInteract);
	Jump('WaitForAnimLitUp');

WaitForAnimLitUp:
	CurrentStep = 3;
	WaitForGoal(GOAL_Anim, , , 'IDLitUp');
	StateEvent.bFinished = true;
	Goal_Wait('IDEndLight', 15);

	if (StateEvent.EventTarget != None && StateEvent.EventTarget.Owner != None && StateEvent.EventTarget.Owner.GetStateName() != 's_ON')
	{
		plog("The light is broken!");
		SendBarkRequest(AI_CHANGED_LIGHT_OUT);
	}

	GoToNextBehavior();


PostBegin:
	TmpVectDest = AI.EPawn.m_locationEnd;
	TmpRotator = AI.EPawn.m_orientationEnd;
	LightSwitch.Interaction.SetInteractLocation(AI.EPawn);
	LightSwitchLocation = AI.EPawn.m_locationEnd;
	LightSwitchRotation = AI.EPawn.m_orientationEnd;
	AI.EPawn.m_locationEnd = TmpVectDest;
	AI.EPawn.m_orientationEnd = TmpRotator;
	//m_locationEnd was set by SetInteractLocation
	Goal_MoveTo('IDGoToSwitch', 10, LightSwitchLocation, MOVE_StandWalkSearch);

	CurrentStep = 1;
	Jump('SwitchWait');

ContinueBehavior:
	ResetGoals(1);
	LightSwitch = EGameplayObject(StateEvent.EventTarget.Owner);
	Jump('PostBegin');
}

state s_LightSwitched extends s_Light
{
	function PollingTick(float DeltaSeconds)
	{
	}

	function BeginState()
	{
		bInAttack = false;
		bInSearch = true;
		Super.BeginState();
	}

	function Tick(float DeltaTime)
	{
		CheckFollowerStatus();

		//Maybe we should check if we see the light
		//if (StateEvent.EventTarget.Owner.GetStateName() == 's_On' && CurrentStep <= 1)
		//{
		//	//Light is back on
		//	plog("The light we were investigating is back ON!!!");
		//	SendBarkRequest(AI_BARK_LIGHT_SWITCHED_ON);
		//	StateEvent.bFinished = true;
		//	NewEvent = ResettedEvent;
		//	NewEvent.EventType		= AI_HEAR_OBJECT;
		//	NewEvent.EventLocationB	= LightSwitchLocation;
		//	NewEvent.bLocationFound = true;
		//	AddAndGoToNextBehavior(Search, 'ContinueBehavior', NewEvent);
		//}
	}

SwitchWait:
	Switch (CurrentStep)
	{
		case 1: Jump('WaitGoSwitch');
		case 2: Jump('WaitForTurnToSwitch');
		case 3: Jump('WaitForAnimLitUp');
		case STEP_WaitPause: Jump('WaitForPause');
		case 7: Jump('WaitLookAround');
		case STEP_WaitFollowerMsg: Jump('WaitForFollowerReadyMsg');
		default:
			plog("SWITCHWAIT missing case : " $ CurrentStep);
			GoToNextBehavior();
	}

///////////////////////////////////////////FOLLOWER & LEADER STUFF///////////////////////////////////////////////
StuffWhenEventFromFollower:
	//Anims, Barks
	Goal_Wait('WaitStuff', 21, , , 0.3);
	Jump('WaitForPause');

WaitForPause:
	CurrentStep = STEP_WaitPause;
	WaitForGoal(GOAL_Wait, , , 'WaitStuff');
	Jump('LeaderReady');
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////
CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
	AddAndGoToNextBehavior(Revive, 'Begin', NewEvent);

SearchRequest:
	//AI.bPatternControlSpeed = true;
	if (PointInLightSwitchVolume(NewEvent.EventLocation, LightSwitch))
	{
		UpdateBehavior(CurrentOwnerID, NewEvent);
		if (IsInPawnZone(LightSwitchLocation))
		{
			//TargetMovementRatio = 1.0f;
			if (Level.TimeSeconds > LastReactEventTime + 3.0f)
			{
				LastReactEventTime = Level.TimeSeconds;
				SendBarkRequest(NewEvent.EventType);
				UpdateGoal('IDGoToSwitch', MOVE_StandJog);
			}
		}
		//Add Search Behavior after s_LightSwitch, so the NPC will go search after opening the light
		NewEvent.bShouldNotMakeReaction = true;
		AddBehavior(Search, 'Begin', NewEvent, , true);
	}
	else
	{
		AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
	}

	Jump('SwitchWait');

HELP_REQUEST:
	AddAndGoToNextBehavior(InitLeading, 'Begin', NewEvent);

NoSwitchBehavior:
	if (NewEvent.Follower != None)
	{
		Follower = EAIPawn(NewEvent.Follower);
		NewEvent.EventTypeB = NewEvent.EventType;
		NewEvent.EventType = AI_FOLLOWER_REACT;
		SendAIMessage(NewEvent.Follower, NewEvent);
		CheckFollower(CurrentStep, 'SwitchWait', StateEvent, true);
	}
	else
		Goal_Wait('IDStopAndLook', 15, , NewEvent.EventLocation, 1.0f + 1.0f * FRand());

	Jump('SwitchWait');

WaitForAnimLitUp:
	CurrentStep = 3;
	WaitForGoal(GOAL_Anim, , , 'IDLitUp');
	StateEvent.bFinished = true;

	if (StateEvent.EventTarget != None && StateEvent.EventTarget.GetStateName() == 's_Destructed')
	{
		plog("The light is broken! State is" @ StateEvent.EventTarget.GetStateName());
		SendBarkRequest(AI_CHANGED_LIGHT_OUT);
	}

	GOAL_Anim('IDLookA', , 13, AI.EPawn.ALookBackwards, MOVE_StandWalk, , StateEvent.EventLocation);
	GOAL_Anim('IDLookB', , 12, AI.EPawn.ALookLeft, MOVE_StandWalk, , StateEvent.EventLocation);
	Jump('WaitLookAround');
	//GOAL_Anim('IDLookC', 11, AI.EPawn.ALookRight, MOVE_StandWalk, , StateEvent.EventLocation);

WaitLookAround:
	CurrentStep = 7;
	WaitForGoal(GOAL_Anim, , , 'IDLookB');

	if (BehaviorList.Length > 0)
	{
		GoToNextBehavior();
	}
	else
	{
		NewEvent = ResettedEvent;
		NewEvent.EventType = AI_NONE;
		NewEvent.EventLocation = AI.EPawn.Location;
		AddAndGoToNextBehavior(Search, 'StartSecondBranch', NewEvent);
	}

Begin:
	RemoveChangedActorPLUS(StateEvent);

	//call pre search triggers
	SendPreSearchPatternEvent();

	//plog("StateEvent.EventTarget.Owner" @ StateEvent.EventTarget.Owner @ StateEvent.EventTarget.Owner.GetStateName());
	if (StateEvent.EventTarget.Owner.GetStateName() == 's_Off' || StateEvent.EventTarget.Owner.GetStateName() == 's_Malfunctioning' || StateEvent.EventTarget.GetStateName() != 's_On')
	{
		if (bShouldMakeReaction && !StateEvent.bShouldNotMakeReaction)
			SendBarkRequest(AI_BARK_LIGHT_SWITCHED_OFF);
	}
	else
	{
		//light is on, no need to switch light on
		SendBarkRequest(AI_BARK_LIGHT_SWITCHED_ON);
		Jump('GoNext');
	}

	//Make sure the destination is reachable before continuing s_LightSwitched state
	//If not, go in search
	LightSwitch = EGameplayObject(StateEvent.EventTarget.Owner);
	TmpVectDest = AI.EPawn.m_locationEnd;
	TmpRotator = AI.EPawn.m_orientationEnd;
	LightSwitch.Interaction.SetInteractLocation(AI.EPawn);
	LightSwitchLocation = AI.EPawn.m_locationEnd;
	LightSwitchRotation = AI.EPawn.m_orientationEnd;
	AI.EPawn.m_locationEnd = TmpVectDest;
	AI.EPawn.m_orientationEnd = TmpRotator;

	if (!IsDestinationReachable(LightSwitchLocation))
	{
		plog(AI.EPawn @ "Lightswitch" @ LightSwitch @ "not reachable. Location of switch is" @ LightSwitchLocation);
		NewEvent = StateEvent;
		NewEvent.bChangedActor = false;
		StateEvent.bFinished = true;
		AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
	}

	CurrentStep = 0;

	ResetGoals(1);

	if (bShouldMakeReaction && !StateEvent.bShouldNotMakeReaction)
	{
		if (StateEvent.Follower == None)
		{
			Reaction(StateEvent);
			Jump('PostBegin');
		}
		else
		{
			NewEvent = StateEvent;
			Follower = EAIPawn(NewEvent.Follower);
			NewEvent.EventTypeB = NewEvent.EventType;
			NewEvent.EventType = AI_FOLLOWER_REACT;
			SendAIMessage(Follower, NewEvent);
			CheckFollower(0, 'PostBegin', StateEvent, true);
		}
	}

	Jump('PostBegin');

ContinueBehavior:

	RemoveChangedActorPLUS(StateEvent);

	ResetGoals(1);

	//Check if light still on/off
	if (StateEvent.EventTarget.Owner.GetStateName() != 's_Off' && StateEvent.EventTarget.Owner.GetStateName() != 's_Malfunctioning')
	{
		Jump('GoNext');
	}

	LightSwitch = EGameplayObject(StateEvent.EventTarget.Owner);
	Jump('PostBegin');

GoNext:
	StateEvent.bFinished = true;

	RemoveChangedActorPLUS(StateEvent);

	if (BehaviorList.Length > 1)
	{
		GoToNextBehavior();
	}
	else
	{
		NewEvent = StateEvent;
		NewEvent.bChangedActor = false;
		NewEvent.EventType = AI_NONE;
		AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
	}

	//Do what when light switched to on
	//GoToNextBehavior();
	Stop;
}


state s_LightSearch extends s_Light
{
	function PollingTick(float DeltaSeconds)
	{
	}

	function BeginState()
	{
		bInAttack = false;
		bInSearch = true;
		Super.BeginState();
	}

	function EndState()
	{
		Super.EndState();
	}

	function Tick(float DeltaTime)
	{
		CheckFollowerStatus();
	}

///////////////////////////////////////////FOLLOWER & LEADER STUFF///////////////////////////////////////////////
StuffWhenEventFromFollower:
	//Anims, Barks
	Goal_Wait('WaitStuff', 21, , , 0.3);
	Jump('WaitForPause');

WaitForPause:
	CurrentStep = STEP_WaitPause;
	WaitForGoal(GOAL_Wait, , , 'WaitStuff');
	Jump('LeaderReady');
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////

SearchRequest:
	AI.bPatternControlSpeed = true;
	SearchEventCount++;
	if (PointInLightSwitchVolume(NewEvent.EventLocation, LightSwitch))
	{
		UpdateBehavior(CurrentOwnerID, NewEvent);
		if (IsInPawnZone(LightSwitchLocation))
		{
			if (Level.TimeSeconds > LastReactEventTime + 2.0f)
			{
				if (BothPointInFront(NewEvent.EventLocation, LightSwitchLocation))
				{
					if (Level.TimeSeconds > LastReactEventTime + 5.0f && VSize(LightSwitchLocation - AI.EPawn.Location) > 100.0f)
					{
						LastReactEventTime = Level.TimeSeconds;
						if (AI.GetNPCCurrentMoveFlag() != MOVE_CrouchWalk)
							Reaction(NewEvent);
						else
							Goal_Wait('IDPause1', 15, MOVE_CrouchWalk, NewEvent.EventLocation, 1.0f);
					}
					else if (SearchEventCount > 1)
					{
						UpdateGoal('IDGoToSwitch', MOVE_CrouchWalk);
						if (VSize(LightSwitchLocation - AI.EPawn.Location) > 100.0f)
							Goal_Wait('IDPause2', 15, MOVE_CrouchWalk, NewEvent.EventLocation, 1.5f);
					}
					else
					{
						//Pause
						if (VSize(LightSwitchLocation - AI.EPawn.Location) > 100.0f)
							Goal_Wait('IDPause3', 15, , NewEvent.EventLocation, 1.5f);
					}
				}
				else
				{
					if (AI.GetNPCCurrentMoveFlag() == MOVE_CrouchWalk)
						UpdateGoal('IDGoToSwitch', MOVE_StandWalk);
					GoFaster();
				}
			}

		}
		else
		{
			GoFaster();
		}
	}
	else
	{
		AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
	}

	Jump('SwitchWait');

NoSwitchBehavior:
	//if we get here, then we're continuing in our state
	if (NewEvent.Follower == None)
		Goal_Wait('IDPause', 15, , NewEvent.EventLocation, 1.5f);
	else
	{
		Follower = EAIPawn(NewEvent.Follower);
		NewEvent.EventTypeB = NewEvent.EventType;
		NewEvent.EventType = AI_FOLLOWER_REACT;
		SendAIMessage(NewEvent.Follower, NewEvent);
		CheckFollower(CurrentStep, 'SwitchWait', StateEvent, true);
	}
	Jump('SwitchWait');

Begin:
	CurrentStep = 0;
	ResetGoals(1);
	CurrentOwnerID = StateEvent.OwnerID;
	LightSwitch = EGameplayObject(StateEvent.EventTarget);

	//Check if light still on/off
	if (LightSwitch.GetStateName() != 's_Off')
	{
		Jump('GoNext');
	}

	Jump('PostBegin');

ContinueBehavior:
	ResetGoals(1);
	CurrentOwnerID = StateEvent.OwnerID;
	LightSwitch = EGameplayObject(StateEvent.EventTarget);

	//Check if light still on/off
	if (LightSwitch.GetStateName() != 's_Off')
	{
		Jump('GoNext');
	}

	Jump('PostBegin');

GoNext:
	StateEvent.bFinished = true;

	RemoveChangedActorPLUS(StateEvent);

	//Do what when light switched to on
	GoToNextBehavior();
	Stop;
}

//////////////////////////////////////////////////////////////////////////////////////////
//Search behavior (search events)
//////////////////////////////////////////////////////////////////////////////////////////
state s_Search extends s_Default
{
	function PollingTick(float DeltaSeconds)
	{
		local vector NewLoc;

		if (IsEnemyInMyFaceWhileThinking())
		{
			CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
			return;
		}

		if (DoOrganicFollow(NewLoc))
		{
			if (AI.GetNPCCurrentGoalID() == 'TooMuchOrganic' && !AreOrganicEventsNear())
				UpdateGoal('TooMuchOrganic', , , NewLoc, , , , , 2.0f);
		}
	}

	/*function MoveFlags GetWalkFlag()
	{
		if (bStressed)
			return
		else
			return
	}*/


//Task List
//Open light if we enter in a dark Room
//Light search location if location in darkness
//Look under object if object tagged

	function ResetStateVariables()
	{
		bFollowSearch = false;
		bJogSearch = false;
		bCrouchSearch = false;
		CurrentEnemy = None;
		SearchEventCount = 0;
		SearchSwitchCount = 0;
		LastReactEventTime = 0;
		bSearchLockEnemy = false;
		SecondBranchSearchPoint = None;
	}

	function BeginState()
	{
		CurrentStep = -1;
		bInAttack = false;
		bInSearch = true;
		bBehaviorAdded = false;
		AI.Pawn.StopAllVoicesActor(true);
		m_f180DegreeTurnTimer = 4.0f;
		fGenericPerStateTimer = -1.0f;
		//check for pre search actions
		//TODO
	}

	function EndState()
	{
		//drop it no matter what for now because it's not handle in other states
		if (bHasFlareInHand)
			DropFlare(true);

		//if the state as terminated normally, remove the changed actor from all NPCs AcknowledgeList.
		//else readd the changed actor to the ChangedActorsList
		//if (SaveEvent.bFinished)
		//{
		//	AI.AIManager.ChangedActorManager.RemoveFromAllUsersAcknowledgeList(SaveEvent.EventTarget);
		//}
		//else
		//{
		//	AddToChangedActors(SaveEvent.EventTarget, SaveEvent.EventType);
		//}
	}

	function bool IsInOutOfNavMeshSearch()
	{
		if (CurrentStep == 8)
			return true;

		return false;
	}

	function TestLitFlare(bool _bONMEndSearch, optional vector Dest)
	{
		if (CanLitFlare(Dest))
		{
			Flare = GetFlare();
			bUseFlareOnce = true;
			if (Flare != None)
			{
				bONMEndSearch = _bONMEndSearch;
				AI.EPawn.FullInventory.SetSelectedItem(Flare);
				Flare.bHidden = true;
				if (!(AI.EPawn.CurrentWeapon != AI.EPawn.HandItem && !AI.EPawn.bHasHolster))
					AI.EPawn.CurrentWeapon.bHidden = false;
				if (AI.EPawn.CurrentWeapon.Magazine != None)
					AI.EPawn.CurrentWeapon.Magazine.bHidden = false;

				EventJump('LitFlare');
				return;
			}
		}
	}


	function Tick(float DeltaTime)
	{
		local vector NewLoc;
		local Name	GoodAnim;
		local float fDotDelta;
		local bool bCanAimLoc;

		if (CheckForNPCTalking())
			return;

		CheckFollowerStatus();
		SetSearchAwareness();

		if (DoOrganicFollow(NewLoc))
		{
			if (AI.GetNPCCurrentGoalID() == 'TooMuchOrganic' && !AreOrganicEventsNear())
				UpdateGoal('TooMuchOrganic', , , NewLoc, , , , , 2.0f);
		}

		AI.AIManager.DoSomethingIfAnotherNPCIsOnTheSameEvent(AI);

		//If the EventType is HEAR_GAZ, stop at 3 meter from the Gaz origin
		if (StateEvent.EventType == AI_HEAR_GAZ && StateEvent.EventLocationB != AI.EPawn.Location && VSize(StateEvent.EventLocationB - AI.EPawn.Location) < 300.0f && NPCSeePoint(StateEvent.EventLocationB, StateEvent.EventTarget))
		{
			StateEvent.EventLocationB = AI.EPawn.Location;
			plog("I see gaz, I'm close enough, so I stop");
			UpdateGoal('IDSearch', , AI.EPawn.Location);
		}

		//check for recent follow events
		if (StateEvent.bFollowSearch && (Level.TimeSeconds - StateEvent.ReceivedTime) < 1.5f)
		{
			if (VSize(StateEvent.EventTarget.Velocity) < 10.0f)
			{
				if (VSize(StateEvent.EventLocationB - AI.EPawn.Location) < 400.0f)
					UpdateGoal('IDSearch', MOVE_SearchApproach);
			}

			//Follow the target velocity if the enemy is going away from us
			else if (!IsActorGoingInMyDirection(StateEvent.EventTarget))
			{
				//Do not follow velocity if close from target
				if (VSize(StateEvent.EventTarget.Location - AI.EPawn.Location) > fSearchTeam_TooCloseDist)
					UpdateGoal('IDSearch', , , , true);
				else
				{
					StateEvent.bFollowSearch = false;
					UpdateGoal('IDSearch', , , , false);
				}
			}

			//stop if the enemy is going in our direction (*maybe walk backward*)
			else if (!AI.bFlashlight)
			{
				if ((Level.TimeSeconds - LastSearchWait) > 10.0f)
				{
					LastSearchWait = Level.TimeSeconds;
					if (bIsCivilian)
					{
						EventJump('SeeAlert');
						return;
					}
					else
					{
						//only when NPC is moving
						if (AI.EPawn.Velocity != vect(0, 0, 0))
						{
							if (AI.EPawn.HandItem == AI.EPawn.CurrentWeapon)//Use gun up ?
								Goal_Wait('IDWarningStop', 15, , StateEvent.EventTarget.Location, 2.0f + 2.0f * FRand(), , , , true);
							else
								Goal_Wait('IDWarningStop', 15, , StateEvent.EventTarget.Location, 2.0f + 2.0f * FRand(), , , , false);

							if (bHasFlareInHand)
							{
								UpdateGoal('IDWarningStop', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
								UpdateGoal('IDSearch', , , , , , , , , AI.EPawn.AFlareArmUp, , true, , , AI.EPawn.FlareBlendBone);
							}
						}
					}
				}
				else if (AI.GetNPCCurrentGoalID() == 'IDWarningStop')
				{
					UpdateGoal('IDWarningStop', , , StateEvent.EventTarget.Location);
				}

			}
		}
		else
		{
			//check for last approach
			if (IsStressed() && Follower == None)
			{
				TestFor180DegreeTurn(DeltaTime, 'IDSearch');
			}
			else
			{
				if (VSize(StateEvent.EventLocationB - AI.EPawn.Location) < 400.0f)
					UpdateGoal('IDSearch', MOVE_SearchApproach);
			}

			StateEvent.bFollowSearch = false;
			UpdateGoal('IDSearch', , , , false);
		}

		//Detect circular patterns during the investigation
		if (CheckCircularPatterns())
		{
			EventJump('CircularPattern');
			return;
		}

		TestLitFlare(false);

		if (CurrentStep == 0 && StateEvent.EventType == AI_CHANGED_LIGHT_OUT && !StateEvent.bValueB)
		{
			if (NPCSeePoint(StateEvent.EventTarget.Location, StateEvent.EventTarget))
			{
				StateEvent.bValueB = true;
				FindPointOnPath(StateEvent.EventLocationB, 300.0f);
				UpdateGoal('IDSearch', , StateEvent.EventLocationB);
			}
		}

		else if (CurrentStep == 0 && (StateEvent.EventType == AI_HEAR_WHISTLE || StateEvent.EventType == AI_CHANGED_STICKY_CAMERA || StateEvent.EventType == AI_CHANGED_WALLMINE) &&
			StateEvent.EventTarget != None && !StateEvent.EventTarget.bIsPlayerPawn && !StateEvent.bValueB)
		{
			if (NPCSeePoint(StateEvent.EventTarget.Location, StateEvent.EventTarget))
			{
				SeenActors[SeenActors.Length] = StateEvent.EventTarget;
				if (IsStressed())
				{
					StateEvent.bValueB = true;
					if (StateEvent.EventType == AI_CHANGED_WALLMINE)
					{
						FindPointOnPath(StateEvent.EventLocationB, 550.0f);
						if (StateEvent.EventLocationB == AI.EPawn.Location)
							bWallMineShoot = false;
						else
						{
							bWallMineShoot = true;
							UpdateGoal('IDSearch', , StateEvent.EventLocationB, StateEvent.EventTarget.Location);
						}
					}
					else
					{
						FindPointOnPath(StateEvent.EventLocationB, 250.0f);

						UpdateGoal('IDSearch', , StateEvent.EventLocationB, StateEvent.EventTarget.Location);
					}
				}
			}
		}

		else
		{
			//Focus on event? only if not secondbranch.
			if (StateEvent.EventType != AI_NONE && NPCSeePoint(StateEvent.EventNormal, StateEvent.EventTarget))
			{
				UpdateGoal('IDSearch', , , StateEvent.EventLocation);
			}
		}

		if (bJumping != AI.bJumpMode)
		{
			bJumping = AI.bJumpMode;
			if (!bJumping && bHasFlareInHand)
				SetStaticBlend(AI.EPawn.AFlareArmUp, 1.0f);
		}

		if (!bCheckedForLightVolume && CurrentStep == 0 && IsInPawnZone(StateEvent.EventLocationB))
		{
			bCheckedForLightVolume = true;
			//plog("Call to ShouldSwitchLight@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@");
			if (ShouldSwitchLight(StateEvent.EventLocationB, LightSwitch))
			{
				//plog("ShouldSwitchLight##############################################################################################");
				NewEvent.EventType = AI_NONE;
				NewEvent.EventTarget = LightSwitch.GetFirstTriggeredObject();

				//CHECK IF LIGHTSWITCHLOCATION IS REACHABLE
				LightSwitch = EGameplayObject(NewEvent.EventTarget.Owner);
				TmpVectDest = AI.EPawn.m_locationEnd;
				TmpRotator = AI.EPawn.m_orientationEnd;
				LightSwitch.Interaction.SetInteractLocation(AI.EPawn);
				LightSwitchLocation = AI.EPawn.m_locationEnd;
				LightSwitchRotation = AI.EPawn.m_orientationEnd;
				AI.EPawn.m_locationEnd = TmpVectDest;
				AI.EPawn.m_orientationEnd = TmpRotator;

				if (IsDestinationReachable(LightSwitchLocation))
				{
					//be sure to keep our current behavior on the stack (specially if we are in a second branch search)
					StateEvent.bFinished = false;

					//AddAndGoToNextBehavior(LightSearch, 'Begin', NewEvent, CurrentBehaviorID);
					AddAndGoToNextBehavior(LightSwitched, 'Begin', NewEvent, CurrentBehaviorID);
				}
			}
		}

		//Currently doing Goal_Wait('OutOfNavmeshWait',10,,StateEvent.EventLocation);
		if (CurrentStep == 8)
		{
			if (LastSearchRequest + 20.0f < Level.TimeSeconds)
			{
				plog("############No more ONM#########");
				ResetGoals(1, 'OutOfNavmeshWait');
				GoToNextBehavior();
			}

			if (IsStressed())
				AI.bFocusWithGun = true;

			bPointSeen = NPCSeePoint(StateEvent.EventLocation, StateEvent.EventTarget);

			if (AI.EPawn.Velocity == vect(0, 0, 0))
			{
				UpdateGoal('OutOfNavmeshWait', , , StateEvent.EventLocation);
				bCanAimLoc = CanAimLocation(StateEvent.EventLocation);

				if (!bPointSeen || !bCanAimLoc)
				{
					if (AI.GetNPCCurrentGoalID() != 'IDONMBackMove' && !bCanAimLoc &&
					   (StateEvent.EventLocation.Z > AI.EPawn.Location.Z) &&  StateEvent.EventTarget != None)
					{
						plog("NPC does'nt see Search Location & does not move!");

						//check for backward walk
						if (FindBackDest(TmpVectDest, , , StateEvent.EventTarget, true))
						{
							Goal_MoveTo('IDONMBackMove', 10, TmpVectDest, MOVE_StandWalk, StateEvent.EventLocation, , true);
							AI.bFocusWithGun = false;
						}
					}
				}
				else
				{
					//TODO : Use Random
					if ((LastReactionTime + 5.0f + (3.0f * FRand())) < Level.TimeSeconds &&
						(LastSearchRequest + 5.0f + (3.0f * FRand())) > Level.TimeSeconds)
					{
						LastReactionTime = Level.TimeSeconds;

						if (bPointSeen)
						{
							if (StateEvent.EventType != AI_HEAR_OBJECT &&
								IsStressed() && LastShootTime + 8.0f < Level.TimeSeconds &&
								LastSearchRequest + 3.0f > Level.TimeSeconds)
							{
								//SendBarkRequest(AI_BARK_STOP_SNEAKERING);
								if (NeedToReload()) //temp: Need to do a reload step
									HackReload();


								//SAM is whistling?
								if (StateEvent.EventType == AI_HEAR_WHISTLE && StateEvent.EventTarget != None && StateEvent.EventTarget.bIsPlayerPawn)
									TmpFloat = 1.5f; //be more agressive
								else
									TmpFloat = 0.5f;

								GOAL_Shoot('ONMShoot', 20, StateEvent.EventTarget, , true, AI.EPawn.AWaitGU, TmpFloat, StateEvent.EventLocation, , , , true);
								LastShootTime = Level.TimeSeconds;
							}
							else
							{
								//SendBarkRequest(StateEvent.EventType);

								GoodAnim = AI.EPawn.ALookForward;
								fDotDelta = Vector(AI.EPawn.Rotation) dot Normal(StateEvent.EventLocation - AI.EPawn.Location);

								//choose good animation
								if (fDotDelta < 0.80f)
								{
									if (StateEvent.EventLocation.Z > AI.EPawn.Location.Z)
										GoodAnim = AI.EPawn.ALookUpwards;
									else
										GoodAnim = AI.EPawn.ALookDownwards;
								}

								GOAL_Anim('OutOfNavmeshAnim', , 11, GoodAnim, MOVE_StandWalk, , StateEvent.EventLocation);

								//Make anim flare friendly
								if (bHasFlareInHand)
									UpdateGoal('OutOfNavmeshAnim', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , , AI.EPawn.FlareBlendBone, 0.2f, 1.0f, OBJECT_OVERRIDE_CHANNEL);
							}
						}
					}
				}
			}
			else
			{
				if (AI.GetNPCCurrentGoalID() == 'IDONMBackMove')
				{
					AI.bFocusWithGun = false;
					if (!CanAimLocation(StateEvent.EventLocation))
					{
						if ((StateEvent.EventLocation.Z > AI.EPawn.Location.Z)
							&&  StateEvent.EventTarget != None)
						{
							//check for backward walk
							if (FindBackDest(TmpVectDest, , , StateEvent.EventTarget, true))
							{
								UpdateGoal('IDONMBackMove', , TmpVectDest);
							}
						}
					}
					else
					{
						plog("While in IDONMBackMove ... I can now AimLocation!");
						ResetGoals(1, 'IDONMBackMove');
					}
				}
			}
		}
		else
		{
			AI.bFocusWithGun = false;
		}

	}

	function CheckFollower(int step, name label, EAIEvent EventToSave, bool RetrieveStateEvent)
	{
		//if step is STEP_WaitFollowerMsg or STEP_WaitPause, backupStep is already set and good
		if (!(CurrentStep == STEP_WaitFollowerMsg || CurrentStep == STEP_WaitPause))
			BackupStep = CurrentStep;

		CurrentStep = step;
		ContinueLabel = label;
		SaveEvent = EventToSave;
		bRetrieveStateEvent = RetrieveStateEvent;
		EventJump('CheckForFollower');
		return;
	}

	function DropFlare(optional bool bDropNoMatterWhat)
	{
		if (Flare != None && bHasFlareInHand)
		{
			if (bDropNoMatterWhat || (!bDropNoMatterWhat && AI.GetNPCCurrentGoalID() != 'ReachSearchAnim'))
			{
				plog("Drop flare!!!");
				if (Flare.AttachmentBone == '')
				{
					AI.ePawn.DetachFromBone(Flare);
					Flare.TakeHit();
				}

				Flare.Throw(AI, vect(0, 0, 0));
				bHasFlareInHand = false;
				SetStaticBlend(AI.EPawn.AFlareArmUp, 0.0f);
				//Put dummy anim in AnimB
				UpdateGoal('IDSearch', , , , , , , , , 'adf', , true);
				//Put invalid channel for flare
				UpdateGoal('OutOfNavmeshWait', , , , , , , , , , , , , , , , , , 999);
				AI.EPawn.FullInventory.SetSelectedItem(AI.EPawn.CurrentWeapon);

				if (AI.EPawn.CurrentWeapon != AI.EPawn.HandItem && !AI.EPawn.bHasHolster)
					AI.EPawn.CurrentWeapon.bHidden = true;

				Flare = None;
			}
		}
	}

	function bool PlayForwardFlareAnim()
	{
		if (AI.ePawn.FastPointCheck(AI.ePawn.Location + (AI.ePawn.ToWorld(vect(70, 0, 0)) - AI.ePawn.Location), vect(35, 10, 10), ETT_AsProj, true))
		{
			if (AI.ePawn.FastPointCheck(AI.ePawn.Location + (AI.ePawn.ToWorld(vect(70, 0, 0)) - AI.ePawn.Location), vect(35, 35, 10), ETT_AsProj, true))
			{
				GOAL_Anim('ReachSearchAnim', , 12, AI.EPawn.AFlarStGDSh, MOVE_StandWalk, , StateEvent.EventLocation, , , , , , , , , , , , , , , , , , , true);
			}
			else
			{
				GOAL_Anim('ReachSearchAnim', , 12, AI.EPawn.ALookDownwards, MOVE_StandWalk);
				UpdateGoal('ReachSearchAnim', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , , AI.EPawn.FlareBlendBone, 0.2f, 1.0f, OBJECT_OVERRIDE_CHANNEL);
			}
			return true;
		}
		return false;
	}


	function PlayONMEndFlare()
	{
		plog("PlayONMEndFlare -  bHasFlareInHand:" $ bHasFlareInHand $ " Flare:" $ Flare);

		if (bHasFlareInHand)
		{
			//Out of Nav mesh?
			if (StateEvent.EventLocation.Z < AI.EPawn.Location.Z)
			{
				if (!PlayForwardFlareAnim())
				{
					Goal_Wait('ReachSearchWait', 10, , , 1.5f);
					if (bHasFlareInHand)
						UpdateGoal('ReachSearchWait', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
				}
			}
			else
			{
				DropFlare();
			}
		}
	}

	function NotifyEnterDoorRadius(eDoorStatus doorStatus)
	{
		if (doorStatus == DST_Closed && bHasFlareInHand)
			DropFlare(true);
	}

	function NotifyFlareLightOut()
	{
		bUseFlareOnce = false;

		if (bHasFlareInHand)
			DropFlare();
	}

	function Stunned()
	{
		if (bHasFlareInHand)
			DropFlare();
	}

	function float CalculateFlareFlyingTime(float distance)
	{
		local float time;
		time = (distance / 800.0f);
		time = FMin(time, 1.3f);
		time = FMax(time, 0.8f);
		return time;
	}

	function NotifyAction()
	{
		if (bHasFlareInHand && Flare != None)
		{
			Flare.Use();
			UpdateGoal('IDSearch', , , , , , , , , AI.EPawn.AFlareArmUp, , true, , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
			UpdateGoal(NAME_DefaultReact, , , , , , , , , AI.EPawn.AFlareArmUp, , , , , , AI.EPawn.FlareBlendBone, 0.2f, 1.0f, OBJECT_OVERRIDE_CHANNEL);
			UpdateGoal('ReacWait', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
			UpdateGoal('OutOfNavmeshWait', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
		}
	}

	function UpdateGoalFlags()
	{
		if (StateEvent.bFollowSearch)
			UpdateGoal('IDSearch', , , , true, StateEvent.EventTarget);
		if (StateEvent.bJogSearch && !bCrouchSearch)
			UpdateGoal('IDSearch', MOVE_StandJog);
		if (StateEvent.bJogSearch && bCrouchSearch)
			UpdateGoal('IDSearch', MOVE_CrouchJog);
	}

	function EAIController.eOpenDoorType GetOpenDoorType(INT iOutroZone)
	{
		return ODT_Normal;
	}

	function bool IsHandlingEvent(EAIEvent aiEvent)
	{
		if (StateEvent.EventType == aiEvent.EventType && StateEvent.EventTarget == aiEvent.EventTarget)
		{
			//plog("### IsHandlingEvent ### returns true");
			return true;
		}
		else
		{
			//plog("### IsHandlingEvent ### returns false : Current " @ StateEvent.EventType @ " " @ StateEvent.EventTarget @ " New" @ aiEvent.EventType @ " " @ aiEvent.EventTarget);
			return false;
		}
	}

	function processMultiplayer()
	{
		//plog("EventTarget : " $ NewEvent.EventTarget $ " CurrentEnemy : " $ CurrentEnemy);

		//Code for multiplayer
		//Behavior when hearing and seeing low visual events from different enemies.
		//It's a mess. Will work on it later. nhoang
		if (CurrentEnemy != None && NewEvent.EventTarget.bIsPlayerPawn && CurrentEnemy != NewEvent.EventTarget
			&& NewEvent.bFollowSearch && NewEvent.EventType <= StateEvent.EventType)
		{
			if (SearchEventCount >= 3 || SearchSwitchCount >= 2)
			{
				if (Level.TimeSeconds - LastReactEventTime < 4.0f)
				{
					bSearchLockEnemy = true;
					//plog("***********************************TOO MANY EVENTS***********************************");
					EventJump('SwitchWait');
					return;
				}
			}

			if (bSearchLockEnemy)
			{
				//If lock but new event really close
				if (VSize(NewEvent.EventLocation - AI.EPawn.Location) < 500.0f &&
					VSize(StateEvent.EventLocationB - AI.EPawn.Location) > VSize(NewEvent.EventLocation - AI.EPawn.Location) + 200.0f)
				{
					Goal_Wait('IDSearchStop', 30, , NewEvent.EventLocation, 1.5f + 1.0f * FRand());
				}
				else
				{
					EventJump('SwitchWait');
					return;
				}

				//plog("***********************************LOCK ON ONE TARGET***********************************");
				//Jump('SwitchWait');
			}

			//NPC if not currently doing reaction
			if (AI.GetNPCCurrentGoalID() != NAME_DefaultReact && AI.GetNPCCurrentGoalID() != 'IDSearchStop')
			{
				if (Level.TimeSeconds - LastReactEventTime < 6.0f)
				{
					if (AI.GetNPCCurrentGoalID() != 'IDSearchStop')
					{
						Goal_Wait('IDSearchStop', 30, , StateEvent.EventLocation, 1.5f + 1.0f * FRand());
						Goal_Wait('IDSearchStop', 30, , NewEvent.EventLocation, 1.5f + 1.0f * FRand());
					}
				}

				LastReactEventTime = Level.TimeSeconds;
				//Reaction(NewEvent);
				if (SearchSwitchCount >= 2 && SearchEventCount < 3)
				{
					SearchEventCount++;
					bSearchLockEnemy = true;
					//plog("***********************************NOT SWITCHING, TOO MANY SWITCHING***********************************");
					if (AI.GetNPCCurrentGoalID() != 'IDSearchStop')
					{
						Goal_Wait('IDSearchStop', 30, , StateEvent.EventLocation, 1.0f + 0.5f * FRand());
						Goal_Wait('IDSearchStop', 30, , NewEvent.EventLocation, 1.0f + 0.5f * FRand());
					}
					EventJump('SwitchWait');
					return;
				}
				else if (SearchEventCount >= 2)
				{
					//TODO: jog
					Reaction(NewEvent);
					SearchEventCount = 0;
					SearchSwitchCount++;
					//plog("***********************************SWITCHING ENEMY BECAUSE ANNOYING***********************************");
				}
				else
				{
					if (VSize(StateEvent.EventLocationB - AI.EPawn.Location) > VSize(NewEvent.EventLocation - AI.EPawn.Location) + 200.0f)
					{
						Reaction(NewEvent);
						SearchEventCount = 0;
						SearchSwitchCount++;
						//plog("***********************************SWITCHING ENEMY BECAUSE OF DISTANCE***********************************");
					}
					else
					{
						SearchEventCount++;
						if (AI.GetNPCCurrentGoalID() != 'IDSearchStop')
						{
							Goal_Wait('IDSearchStop', 30, , StateEvent.EventLocation, 1.0f + 0.5f * FRand());
							Goal_Wait('IDSearchStop', 30, , NewEvent.EventLocation, 1.0f + 0.5f * FRand());
						}
						//plog("***********************************NOT SWITCHING, NEW EVENT IS FURTHER***********************************");
						EventJump('SwitchWait');
						return;
					}
				}
			}
			else if (LastReactEventTime + 1.5f > Level.TimeSeconds)
			{
				//Reaction(NewEvent);
				SearchEventCount = 0;
				SearchSwitchCount++;
				//plog("***********************************SWITCHING ENEMY BECAUSE EVENT WHILE REACTING***********************************");
			}
			else
			{
				if (SearchSwitchCount >= 2)
				{
					bSearchLockEnemy = true;
					//plog("***********************************LOCK ON ONE TARGET***********************************22");
				}
				SearchEventCount++;
				EventJump('SwitchWait');
				return;
			}
		}
	}

STRESSLEVEL_CHANGED:
	//show to the Enemy that your stress level change
	//Flee OR continue Search event location
	Jump('WaitSearch');

CHANGED_LIGHT_SWITCHED:
	//If light off: go turn on the light
	//remove changed object from list when mission completed
	AddAndGoToNextBehavior(LightSwitched, 'Begin', NewEvent);

///////////////////////////////////////////FOLLOWER & LEADER STUFF///////////////////////////////////////////////
StuffWhenEventFromFollower:
	//Anims, Barks
	Goal_Wait('WaitStuff', 21, , , 0.3);
	Jump('WaitForPause');

WaitForPause:
	CurrentStep = STEP_WaitPause;
	WaitForGoal(GOAL_Wait, , , 'WaitStuff');
	Jump('LeaderReady');
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////START OF LitFlare/////////////////////////////////////////////////////
LitFlare:
	bHasFlareInHand = true;
	bShouldLitFlare = false;

	//Attached to dummy attach in Goal_Anim
	if (IsStressed())
		Goal_Anim('FlareUp', , 40, AI.EPawn.AFlarStGDBg, , Flare, , , , , , , , , , true, , , , 'FlareBone');
	else
		Goal_Anim('FlareUp', , 40, AI.EPawn.AFlarStGDBgRelax, , Flare, , , , , , , , , , true, , , , 'FlareBone');

	if (bONMEndSearch)
	{
		bONMEndSearch = false;
		Jump('ONMWaitReached');
	}

	Jump('SwitchWait');


///////////////////////////////////////////////END OF LitFlare/////////////////////////////////////////////////////
///////////////////////////////////////////////START OF ThrowFlare/////////////////////////////////////////////////////
ThrowFlare:
	BackupStep = CurrentStep;
	plog("CurrentStep " $ CurrentStep);
	CurrentStep = -3;
//	bThrowFailed = false;

	plog("FlareLocation " $ FlareLocation);

	Goal_Wait('TurnGrenadeTarget', 21, , FlareLocation, 0.5f, AI.EPawn.AFlareArmUp, , , , 'B Spine1', bHasFlareInHand);

	FlareFlyingTime = CalculateFlareFlyingTime(VSize(AI.EPawn.Location - FlareLocation));

	plog("Distance to Target : " $ VSize(AI.EPawn.Location - FlareLocation) $ " Flying Time : " $ FlareFlyingTime);

	//if (!bHasFlareInHand)
	//	GOAL_Throw('ThrowFlare', 20, "EchelonIngredient.EFlare", AI.EPawn.AFlareThrow, FlareLocation,  6.5f / 12.0f, FlareFlyingTime, false, false);
	//else

	GOAL_Throw('ThrowFlare', 20, "EchelonIngredient.EFlare", AI.EPawn.AFlareThrow, FlareLocation,  /*13.0f/23.00f*/6.5f / 12.0f, FlareFlyingTime, false, false, true, Flare);

	WaitForGoal(GOAL_ThrowGrenade, , 'ThrowFailure', 'ThrowFlare', true);
	Flare = None;
	bHasFlareInHand = false;
	//CurrentStep might have change during the polling
	if (CurrentStep != -3)
		BackupStep = CurrentStep;

	//If we play the anim, this code must be executed, that's why we set bPolling=true;
	//AI.EPawn.HandItem.bHidden = false;

	CurrentStep = BackupStep;
	BackupStep = -1;
	Jump('SwitchWait');
	//GoToNextBehavior();

ThrowFailure:
	plog("################# ThrowFailure ############## CurrentStep: " $ CurrentStep);
	CurrentStep = BackupStep;
	BackupStep = -1;

	if (CurrentStep == 8)
	{
		PlayONMEndFlare();
	}
	else
	{
		DropFlare();
	}

	Jump('SwitchWait');
///////////////////////////////////////////////END OF ThrowFlare/////////////////////////////////////////////////////

SwitchWait:
	Switch (CurrentStep)
	{
		case 0: Jump('WaitSearch');		break;
		case 4: Jump('UpdateSearch');	break;
		case 7: Jump('PostBegin');		break;
		case 8: Jump('WaitOutOfNavMesh'); break;
		case 10: Jump('ONMWaitMove');	break;
		case 11: Jump('AfterThrowFlare'); break;
		case 12: Jump('WaitAfterThrowFlare'); break;
		case 13: Jump('WaitSecondBranchFocus'); break;
		case 14: Jump('WaitHandSignal'); break;
		case 15: Jump('WaitSearchAnim'); break;
		case 16: Jump('WaitSpecialSearchAnim'); break;
		case STEP_WaitFollowerMsg: Jump('WaitForFollowerReadyMsg');	break;
		case STEP_WaitPause: Jump('WaitForPause');	break;
		default: plog("No corresponding case to CurrentStep : " $ CurrentStep); break;
	}

SearchRequest:
	log("BaseCivilian s_Search SearchRequest: StateEvent.EventType" @ StateEvent.EventType @ "NewEvent.EventType" @ NewEvent.EventType @ "StateEvent.EventTypeB" @ StateEvent.EventTypeB @ "StateEvent.EventActorB" @ StateEvent.EventActorB @ "NewEvent.EventTarget" @ NewEvent.EventTarget);
	if (StateEvent.fValue < Level.TimeSeconds)
	{
		StateEvent.fValue = Level.TimeSeconds + 30.0f;
	}
	else
	{
		StateEvent.fValue += 30.0f;
	}

	if (CurrentStep == -1)
	{
		plog("Current Step (-1) - Starting a new search...");
		AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
	}

	//Handle this here instead of in AddAndGoToNextBehavior
	//because things get get weird after bFinished is true. AddAndGoToNextBehavior will delete current one and pop
	//another search because of it.
	if ((NewEvent.EventType == AI_HEAR_WHISTLE || NewEvent.EventType == AI_CHANGED_STICKY_CAMERA) &&
		(StateEvent.EventType == AI_HEAR_WHISTLE  || NewEvent.EventType == AI_CHANGED_STICKY_CAMERA) &&
		NewEvent.EventTarget == StateEvent.EventTarget && !StateEvent.EventTarget.bIsPlayerPawn)
	{
		//log("################################ whistle target" @ NewEvent.EventTarget);
		Jump('Switchwait');
	}

	//Handle this here instead of in AddAndGoToNextBehavior
	//because things get get weird after bFinished is true. AddAndGoToNextBehavior will delete current one and pop
	//another search because of it.
	if (Level.bMultiplayerMap &&
		(NewEvent.EventType == AI_HEAR_DISFUNCTION || NewEvent.EventType == AI_CHANGED_MALFUNCTIONING) &&
		(((StateEvent.EventType == AI_HEAR_DISFUNCTION  || StateEvent.EventType == AI_CHANGED_MALFUNCTIONING) && NewEvent.EventTarget == StateEvent.EventTarget) ||
		 (StateEvent.EventTypeB == AI_HEAR_DISFUNCTION  || StateEvent.EventTypeB == AI_CHANGED_MALFUNCTIONING) && NewEvent.EventTarget == StateEvent.EventActorB))
	{
		log("################################ malfunctioning target" @ NewEvent.EventTarget);
		Jump('Switchwait');
	}

	//Handle AI_HEAR_GAZ coming from sticky cam that we just shot.
	if (NewEvent.EventType == AI_HEAR_GAZ && StateEvent.EventType == AI_HEAR_WHISTLE &&
		NewEvent.EventTarget == StateEvent.EventTarget && !StateEvent.EventTarget.bIsPlayerPawn)
	{
		//log("#########################HearGaz target " @ NewEvent.EventTarget);
		Jump('Switchwait');
	}


	processMultiplayer();



	/***********************************************************************************************************/
	AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
	/***********************************************************************************************************/

HELP_REQUEST:
	AddAndGoToNextBehavior(InitLeading, 'Begin', NewEvent);

NoSwitchBehavior:

	plog("NewEvent is  -  bOutOfNavmesh:" $ AI.SearchManager.bOutOfNavmesh $ " bOrganic:" $ StateEvent.bOrganic);

	//Keep trace of Far Ricochet?
	if (StateEvent.EventType == AI_HEAR_OBJECT && StateEvent.bOrganic)
	{
		SearchRicochetNb++;

		if (IsStressed() && SearchRicochetNb > 3)
		{
			if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 1000.0f, true))
			{
				SearchRicochetNb = 0; //reset

				plog("Too much FAR Ricochet... Try to reach alarm panel before looking around.");
				NewEvent.iValue = SEARCH_RANDOM;
				AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
			}
		}
	}

	//Out of NavMesh
	if (CurrentStep == 8 || CurrentStep == 10)
	{
		if (NewEvent.bOrganic)
			Jump('ONMSearchRequest');
	}

	if (IsRelatedEvent(StateEvent, NewEvent))
		Jump('SwitchWait');

	if (bSpecialSearch && IsRelatedSpecialSearch(NewEvent.EventLocation))
	{
		Jump('SwitchWait');
	}

	//log(AI.ePawn @ "### " @ NewEvent.EventType @ StateEvent.EventType @ NewEvent.bFollowSearch);
	if (NewEvent.EventType >= StateEvent.EventType || NewEvent.bFollowSearch)
	{
		//log(AI.ePawn @ "### NewEvent.bNotifyStepChanged" @ NewEvent.bNotifyStepChanged @ "Follower" @ NewEvent.Follower);
		if (NewEvent.bNotifyStepChanged)
		{
			if (NewEvent.Follower == None)
			{
				//log(AI.ePawn @ "### NewEvent.TimeSinceLastOrganicEvent" @ NewEvent.TimeSinceLastOrganicEvent @ "NewEvent.bOrganic" @ NewEvent.bOrganic);
				if (!NewEvent.bOrganic || NewEvent.TimeSinceLastOrganicEvent > 3.0f)
				{
					SendBarkRequest(NewEvent.EventType, , , NewEvent.StressStep);
					Reaction(NewEvent);
				}
			}
			else
			{
				Follower = EAIPawn(NewEvent.Follower);
				NewEvent.EventTypeB = NewEvent.EventType;
				NewEvent.EventType = AI_FOLLOWER_REACT;
				SendAIMessage(NewEvent.Follower, NewEvent);
				if (StateEvent.bLocationFound)
					CheckFollower(4, 'UpdateSearch', StateEvent, true);
				else
					CheckFollower(7, 'PostBegin', StateEvent, true);
			}
		}

		if (StateEvent.bLocationFound)
		{
			//log(AI.ePawn @ "### iNbConsecutiveOrganicEvent" @ iNbConsecutiveOrganicEvent @ "Velocity" @ VSize(NewEvent.EventTarget.Velocity));
			if (iNbConsecutiveOrganicEvent > 3 && !AreOrganicEventsNear() &&
				(VSize(NewEvent.EventTarget.Velocity) > 200.0f || NewEvent.EventType == AI_HEAR_OBJECT))
			{
				if (AI.GetNPCCurrentGoalID() != 'TooMuchOrganic')
				{
					if (bIsCivilian)
						Jump('SeeAlert');
					else
					{
						ResetGoals(1, 'IDWarningStop');
						if (AI.EPawn.HandItem == AI.EPawn.CurrentWeapon)//Use gun up ?
						{
							if (bHasFlareInHand)
							{
								Goal_Wait('TooMuchOrganic', 30, , NewEvent.EventLocation, 3.0f, , , , true);
								UpdateGoal('TooMuchOrganic', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
							}
							else
								Goal_Wait('TooMuchOrganic', 30, , NewEvent.EventLocation, 3.0f, , , , true);
						}
						else
						{
							if (bHasFlareInHand)
							{
								Goal_Wait('TooMuchOrganic', 30, , NewEvent.EventLocation, 3.0f, , , , false);
								UpdateGoal('TooMuchOrganic', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
							}
							else
								Goal_Wait('TooMuchOrganic', 30, , NewEvent.EventLocation, 3.0f, , , , false);
						}
					}
				}
			}
			Jump('UpdateSearch');
		}
		else
		{
			plog("bLocationFound is FALSE - Going to postbegin.");
			Jump('PostBegin');
		}
	}

	Jump('WaitSearch');

WaitSearch:

	//Handle interruption in WaitHandSignal
	if (!StateEvent.bLocationFound && CurrentStep == 14)
	{
		Jump('WaitHandSignal');
	}

	CurrentStep = 0;
	WaitForGoal(GOAL_MoveTo, , 'SecondBranch', 'IDSearch');
	Jump('ReachedSearch');

ReachedSearch:
	//TODO: Look in all intelligent directions (left,right,behind,up,down)

	//if (StateEvent.bChangedActor)
	//{
	//	StateEvent.bChangedActor = false;
	//	//StateEvent.EventTarget=None;
	//	AI.AIManager.ChangedActorManager.RemoveFromAllUsersAcknowledgeList(StateEvent.EventTarget);
	//}

	//AddToMoveLocations(AI.EPawn.Location);

	// ***********************************************************************************************
	// * BEGIN UBI MODIF adesjardins (17 octobre 2003)
	// ***********************************************************************************************
	if (bSpecialSearch)
	{
		GOAL_Anim('SpecialSearch', , 13, SpecialSearchAnimation, MOVE_StandWalk, , StateEvent.EventGenericUsage);
		CurrentStep = 16;
		Jump('WaitSpecialSearchAnim');

	}
	else
	{
	// ***********************************************************************************************
	// * END UBI MODIF
	// ***********************************************************************************************
		CurrentStep = -1;
		StateEvent.bFinished = true;

		//if (SecondBranchSearchPoint != None) OLD

		//Second branch?
		if (StateEvent.EventType == AI_NONE)
			Jump('SecondBranchReached');
		else
			Jump('PrimaryBranchReached');
	}

WaitSpecialSearchAnim:
	WaitForGoal(GOAL_Anim, , , 'SpecialSearch');
	ResetGoals(1);
	StateEvent.bFinished = true;
	if (ContinueAfterSpecialSearch(StateEvent.EventNormal, StateEvent.EventLocationB))
	{
		StateEvent.bFinished = false;
		bSpecialSearch = false;
		Goal_MoveTo('IDSearch', 10, StateEvent.EventLocationB, MOVE_StandWalkSearch);
		Jump('WaitSearch');
	}
	else
		GoToNextBehavior();

PrimaryBranchReached:

	AddToMoveLocations(AI.EPawn.Location);

	plog("bOutOfNavmesh:" $ AI.SearchManager.bOutOfNavmesh $ " bOrganic:" $ StateEvent.bOrganic $ " EventTarget:" $ StateEvent.EventTarget);

	if (AI.SearchManager.bOutOfNavmesh && StateEvent.bOrganic && StateEvent.EventTarget != None)
	{
		//Since we are going in OutOfNavMesh behavior, flag the state as not finished to be sure the noswitchbehavior is called when receiving other organic events.
		StateEvent.bFinished = false;
		LastSearchRequest = Level.TimeSeconds;
		CurrentStep = 8;
		Goal_Wait('OutOfNavmeshWait', 10, , StateEvent.EventLocation);
		if (bHasFlareInHand)
		{
			UpdateGoal('OutOfNavmeshWait', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
		}
		TestLitFlare(true, StateEvent.EventLocation);
		Jump('ONMWaitReached');
	}
	Jump('ReachedSearchAnim');

ONMWaitReached:
	if (bHasFlareInHand && VSize(StateEvent.EventLocation - AI.EPawn.Location) > 250.0f)
	{
		LastShootTime = Level.TimeSeconds;
		FlareLocation = StateEvent.EventLocation;
		Jump('ThrowFlare');
	}

	PlayONMEndFlare();
	Jump('OutOfNavMesh');


ReachedSearchAnim:

	//plog("EventTarget=" @ StateEvent.EventTarget @ "bValueB=" @ StateEvent.bValueB @ "IsStressed()=" @ IsStressed());
	if (bHasFlareInHand)
	{
		if (!PlayForwardFlareAnim())
		{
			Goal_Wait('ReachSearchAnimB', 12, , AI.ePawn.Location + (AI.ePawn.ToWorld(vect(-500, 0, 0)) - AI.ePawn.Location), 1.0f, , , , , , true);
			UpdateGoal('ReachSearchAnimB', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
			GOAL_Anim('ReachSearchAnim', , 11, AI.EPawn.AFlarStGDSh, MOVE_StandWalk);
		}
	}
	else if (StateEvent.EventTarget != None && (StateEvent.EventTarget.IsA('EStickyCamera') || StateEvent.EventTarget.IsA('EWallMine')) &&
			StateEvent.bValueB == true && IsStressed() && !bIsCivilian)
	{
		if (!(StateEvent.EventTarget.IsA('EWallMine')) || bWallMineShoot)
			GOAL_Shoot('ShootStickyCam', 20, StateEvent.EventTarget, , , AI.EPawn.AWaitGU, 1.5f, /*F*/, /*s*/, /*c*/, /*Nt*/, true);
		Goal_Wait('ReachSearchAnim', 19, , , 1.0f);
	}
	else
	{
		StateEvent.EventLocation = FrontVectorFromOrientation(AI.EPawn.Rotation);
		//GOAL_Anim('IDLookA', 14, AI.EPawn.ALookStGDFa, MOVE_StandWalk, , StateEvent.EventLocation);
		//GOAL_Anim('IDLookB', 13, AI.EPawn.ALookLeft, MOVE_StandWalk, , StateEvent.EventLocation);
		//GOAL_Anim('ReachSearchAnim', 12, AI.EPawn.ALookBackwards, MOVE_StandWalk, , StateEvent.EventLocation);
		if (IsStressed())
			ReachedSearchSpotStressed();
		else
			ReachedSearchLook();
	}
	//GOAL_Anim('IDLookC', 11, AI.EPawn.ALookRight, MOVE_StandWalk, , StateEvent.EventLocation);

WaitSearchAnim:
	CurrentStep = 15;
	if (bHasFlareInHand)
		WaitForGoal(GOAL_Anim, , , 'ReachSearchAnim');
	else
		WaitForGoal(GOAL_Wait, , , 'ReachSearchAnim');

	Jump('ReachedSearchEnd');

TestSearchPoint:
	ResetGoals(1);
	SecondBranchSearchPoint = EInfoPoint(StateEvent.EventTarget);
	SecondBranchFocusPoint = None;
	StateEvent.EventLocationB = SecondBranchSearchPoint.Location;
	Goal_MoveTo('IDSearch', 10, StateEvent.EventLocationB, MOVE_StandWalkSearch);
	Jump('WaitSearch');

SecondBranchReached:
	StateEvent.iValue = GetFocusInfo(SecondBranchSearchPoint, SecondBranchFocusPoint, StateEvent.iValueB);
	if (StateEvent.iValue == 1)
	{
		if (StateEvent.iValueB == 1)
			Goal_Wait('SecondBranchFocus', 10, MOVE_CrouchWalk, SecondBranchFocusPoint.Location, 2.0f, , , , true);
		else
			Goal_Wait('SecondBranchFocus', 10, MOVE_StandWalk, SecondBranchFocusPoint.Location, 2.0f, , , , true);

		Jump('WaitSecondBranchFocus');
	}
	else if (StateEvent.iValue == 2)
		Jump('ReachedSearchEnd');
	else// There is no focus point, so do a simple reach search animation
		Jump('ReachedSearchAnim');//Jump('PrimaryBranchReached');

WaitSecondBranchFocus:
	CurrentStep = 13;
	WaitForGoal(GOAL_Wait, , , 'SecondBranchFocus');
	Jump('SecondBranchReached');

ReachedSearchEnd:
	//Bark when enemy was positively identified
	if (bWasAlreadyInAttack)
	{
		//Second branch?
		if (StateEvent.EventType == AI_NONE)
		{
			//From PostAttackSecondBranch
			if (StateEvent.bValue && (Leader != None || Follower != None) && StateEvent.eValue == AI_VALID)
			{
				plog("Second Branch Search End : Give quiet order.");
				SendBarkRequest(AI_BARK_SEARCH_GIVE_QUIETORDER);
			}
			else
			{
				plog("Second Branch Search End : Status Enemy");
				SendBarkRequest(AI_BARK_SECSEARCH_STATUS_ENEMY_END);
				StateEvent.eValue = AI_VALID;
			}
		}
		else
		{
			plog("Primary Search End : Status Enemy");
			SendBarkRequest(AI_BARK_SEARCH_STATUS_ENEMY_END);
		}
	}
	else// Generic bark search end
	{
		plog("Search End : Status Generic");
		SendBarkRequest(AI_BARK_SEARCH_PRIMARY_END);
	}

	if (StateEvent.fValue > Level.TimeSeconds && BehaviorList.Length == 1)
	{
		if (StateEvent.bValue)
			Jump('PostAttackSecondBranch');
		else
		{
			//Only do second branch search if NPC is stressed!
			if (IsStressed())
				Jump('SecondBranch');
		}
	}

	if (bHasFlareInHand)
	{
		if (FindFlarePoint(AI.EPawn.Location, FlareLocation))
		{
			CurrentStep = 11;
			Jump('ThrowFlare');
		}
		else
			DropFlare();
	}
	//If we have changed actors to revive in our acknowledgelist go revive them
	if (AI != None && AI.AIManager != None && AI.AIManager.ChangedActorManager != None)
		AI.AIManager.ChangedActorManager.CheckAcknowledgeList(AI.EPawn);

	GoToNextBehavior();


AfterThrowFlare:
	CurrentStep = 11;
	Goal_Wait('AfterThrowFlareWait', 10, , , 3.0f);
	Jump('WaitAfterThrowFlare');

WaitAfterThrowFlare:
	CurrentStep = 12;
	WaitForGoal(GOAL_Wait, , , 'AfterThrowFlareWait');

	//If we have changed actors to revive in our acknowledgelist go revive them
	if (AI != None && AI.AIManager != None && AI.AIManager.ChangedActorManager != None)
		AI.AIManager.ChangedActorManager.CheckAcknowledgeList(AI.EPawn);

	GoToNextBehavior();

ONMSearchRequest:
	LastSearchRequest = Level.TimeSeconds;
	if (!NewEvent.bOrganic || NewEvent.bNotifyStepChanged)
	{
		LastReactionTime = Level.TimeSeconds;
		SendBarkRequest(NewEvent.EventType);
	}

	if (NewEvent.EventType < StateEvent.EventType)
	{
		plog("NewEvent is Less Important than current...");

		if (AI.GetNPCCurrentGoalID() != 'IDStopAndLook')
		{
			if (NPCSeePoint(NewEvent.EventLocation, NewEvent.EventTarget))
			{
				plog("So only look in direction.");
				Goal_Wait('IDStopAndLook', 15, , NewEvent.EventLocation, 1.0f + 1.0f * FRand());
			}
		}

		Jump('SwitchWait');
	}

	plog("NewEvent Loc: " $ NewEvent.EventLocation $ " StateEvent Loc:" $ StateEvent.EventLocation);
	TmpVectDest = StateEvent.EventLocation; //backup

	StateEvent.EventType		= NewEvent.EventType;
	StateEvent.EventLocation	= NewEvent.EventLocation;
	StateEvent.EventTarget		= NewEvent.EventTarget;
	bPointSeen = false;


	//Far Ricochet?
	if (StateEvent.EventType != AI_HEAR_OBJECT)
	{
		//If the target is the player and the Event Type is AI_SEE_ENEMY..., don't need to do NPCSeePoint, since we saw the player
		if (StateEvent.EventTarget.bIsPlayerPawn)
		{
			if (StateEvent.EventType == AI_SEE_ENEMY_BARELY || StateEvent.EventType == AI_SEE_ENEMY_PARTIALLY || StateEvent.EventType == AI_SEE_ENEMY_MOSTLY)
				bPointSeen = true;
			else
			{
				if (StateEvent.EventType == AI_HEAR_WHISTLE)
				{
					CurrentIdx = AI.GetEnemyIdx(StateEvent.EventTarget);

					//Be sure the enemy idx is valid
					if (CurrentIdx >= 0)
					{
						if (AI.EnemyInfo[CurrentIdx].bEnemyBonesSeen)
						{
							bPointSeen = true;
						}
					}
				}
			}
		}

		if (!bPointSeen)
		{
			plog("Processing NPC point in ONM.");
			bPointSeen = NPCSeePoint(StateEvent.EventLocation, StateEvent.EventTarget);
		}

		bTmpBool = (StateEvent.EventType == AI_HEAR_WHISTLE);

		//If the player moves only wait 3 seconds between gun shots
		if (NewEvent.EventTarget.Velocity != vect(0.0f, 0.0f, 0.0f))
		{
			TmpFloat = 3.0f;
		}
		else//If the player does not move wait a little longer before shooting him.
		{
			TmpFloat = 12.0f;

			if (StateEvent.EventTarget.bIsPlayerPawn)
			{
				bTmpBool = true;

				if (StateEvent.EventType == AI_SEE_ENEMY_BARELY)
					TmpFloat = 10.0f;
				else if (StateEvent.EventType == AI_SEE_ENEMY_PARTIALLY)
					TmpFloat = 7.5f;
				else if (StateEvent.EventType == AI_SEE_ENEMY_MOSTLY)
					TmpFloat = 5.0f;
			}
		}

		if (LastShootTime + TmpFloat < Level.TimeSeconds &&
			((NewEvent.EventTarget.Velocity != vect(0.0f, 0.0f, 0.0f)) || bTmpBool) &&
			bPointSeen && IsStressed())
		{
			if (NeedToReload()) //temp: Need to do a reload step
				HackReload();

			//SAM is whistling?
			if (bTmpBool)
				TmpFloat = 1.5f; //be more agressive
			else
				TmpFloat = 0.5f;

			//SendBarkRequest(AI_BARK_STOP_SNEAKERING);
			GOAL_Shoot('ONMShoot', 20, StateEvent.EventTarget, , true, AI.EPawn.AWaitGU, TmpFloat, StateEvent.EventLocation, /*s*/, /*c*/, /*Nt*/, true);
			LastShootTime = Level.TimeSeconds;
			LastReactionTime = Level.TimeSeconds;
		}
	}

	//Check if target is organic
	if (IsCurrentGoalDefault())
	{
		Goal_Wait('WaitLatentFunction', 10, , , 0.01f);
		if (bHasFlareInHand)
			UpdateGoal('WaitLatentFunction', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
	}

	PollResult = false;
	UpdateSearch(StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventTarget, StateEvent.EventLocationB);

	if (PollResult)
	{
		StateEvent.EventLocationB = PollWorkData.vect;

		//Find real focus
		ComputeSearchFocus(StateEvent.EventLocationB, StateEvent.EventLocation, StateEvent.EventNormal);

		//check if really on navmesh
		if (!AI.SearchManager.bOutOfNavmesh && StateEvent.bOrganic && StateEvent.EventTarget != None)
		{
			if (VSize(StateEvent.EventLocationB - StateEvent.EventLocation) > 200.0f)
				AI.SearchManager.bOutOfNavmesh = true;
		}

		if (CurrentStep == 10)
			UpdateGoal('IDSearch', , StateEvent.EventLocationB, StateEvent.EventLocation);
		else
		{
			if (VSize2D(StateEvent.EventLocationB - AI.ePawn.Location) > 35.0f)
			{
				ResetGoals(1, 'OutOfNavmeshWait');
				Goal_MoveTo('IDSearch', 10, StateEvent.EventLocationB, MOVE_StandWalkSearch);
			}
			else
				Jump('WaitOutOfNavMesh');
		}

		if (AI.SearchManager.bOutOfNavmesh)
			Jump('ONMWaitMove');
		else
			Jump('WaitSearch'); // Back to normal search
	}
	else
	{

		if ((!bPointSeen || !CanAimLocation(StateEvent.EventLocation)) && AI.EPawn.Velocity == vect(0, 0, 0) && AI.GetNPCCurrentGoalID() != 'IDONMBackMove' &&
			(StateEvent.EventLocation.Z > AI.EPawn.Location.Z) &&  StateEvent.EventTarget != None)
		{
			plog("NPC does'nt see Search Location & does not move!");

			//check for backward walk
			if (FindBackDest(TmpVectDest, , , StateEvent.EventTarget, true))
			{
				Goal_MoveTo('IDONMBackMove', 10, TmpVectDest, MOVE_StandWalk, StateEvent.EventLocation, , true);
			}
		}
	}

	Jump('SwitchWait');

OutOfNavMesh:
	Goal_Wait('OutOfNavmeshWait', 10, , StateEvent.EventLocation);
	if (bHasFlareInHand)
		UpdateGoal('OutOfNavmeshWait', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
	Jump('WaitOutOfNavMesh');

WaitOutOfNavMesh:
	CurrentStep = 8;
	WaitForGoal(GOAL_Wait, , , 'OutOfNavmeshWait');
	//'OutOfNavmeshWait' is indefinite wait, never suppose to get here
	plog("############# Goal_Wait OutOfNavmeshWait finished ??? ##############");
	GoToNextBehavior();

ONMWaitMove:
	CurrentStep = 10;
	WaitForGoal(GOAL_MoveTo, , , 'IDSearch');
	Jump('OutOfNavMesh');

StartPostAttackSecondBranch:
	StateEvent.bFinished = true;
	ResetGoals(1);
	ResetStateVariables();
	StopTeamAttack();
	InitSecondarySearchState();

	//Alarm call & Base Alert = Long search
	if (Level.CurrentAlertLevel == 3 && StateEvent.EventTypeB == AI_REACHED_ALARMCALL)
		StateEvent.fValue = Level.TimeSeconds + 130.0f;
	else
		StateEvent.fValue = Level.TimeSeconds + 60.0f;

	StateEvent.bValue = true;
	StateEvent.bLocationFound = true;
	StateEvent.EventTarget = None;

	if (StateEvent.EventTypeB != AI_REACHED_ALARMCALL)
	{
		if (VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) > 100.0f &&
			!TeamAlreadySearchingLoc(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
		{
			plog("*********************** NPC searching LastknownEnemyLocation *************************");
			StateEvent.EventLocationB = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
			Goal_MoveTo('IDSearch', 10, StateEvent.EventLocationB, MOVE_StandWalkSearch);
			Jump('WaitSearch');
		}
	}

PostAttackSecondBranch:
	StateEvent.EventLocationB = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
	DoEnemyLocationDeduction(AI.EPawn);

	if (StateEvent.EventLocationB != AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation &&
	   !TeamAlreadySearchingLoc(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) &&
	   IsDestinationReachable(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
	{
		StateEvent.EventLocationB = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
		Goal_MoveTo('IDSearch', 10, StateEvent.EventLocationB, MOVE_StandWalkSearch);
		if (bHasFlareInHand)
			UpdateGoal('IDSearch', , , , , , , , , AI.EPawn.AFlareArmUp, , true, , , AI.EPawn.FlareBlendBone);

		Jump('WaitSearch');
	}
	else
	{
		plog("************** Give up PostAttackSecondBranch *****************");
		Jump('StartSecondBranch');
	}

StartSecondBranch:
	StateEvent.bFinished = true;
	ResetGoals(1);
	ResetStateVariables();
	StateEvent.bValue = false;
	StateEvent.fValue = Level.TimeSeconds + 60.0f;
	InitSecondarySearchState();

	 //For multiple disfunction/malfunction
	if (Level.bMultiplayerMap)
	{
		StateEvent.EventTypeB	= StateEvent.EventType;
		StateEvent.EventActorB	= StateEvent.EventTarget;
	}

	StateEvent.EventType = AI_NONE; //init second branch
	Jump('SecondBranch');

SecondBranch:
	StateEvent.bFinished = true;

	//If we have changed actors to revive in our acknowledgelist go revive them
	if (AI != None && AI.AIManager != None && AI.AIManager.ChangedActorManager != None)
		AI.AIManager.ChangedActorManager.CheckAcknowledgeList(AI.EPawn);

	if (StateEvent.EventType != AI_NONE)
		InitSecondarySearchState();

	 //For multiple disfunction/malfunction
	if (Level.bMultiplayerMap)
	{
		StateEvent.EventTypeB	= StateEvent.EventType;
		StateEvent.EventActorB	= StateEvent.EventTarget;
	}

	StateEvent.EventType = AI_NONE; //init second branch
	StateEvent.EventTarget = None;

	//Compute second branch of the search
	if (IsCurrentGoalDefault())
	{
		Goal_Wait('WaitLatentFunction', 10, , , 0.01f);
		if (bHasFlareInHand)
			UpdateGoal('WaitLatentFunction', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
	}

	GetSecondarySearchPoint(StateEvent.EventLocationB);

	StateEvent.EventLocationB = PollWorkData.vect;

	SecondBranchSearchPoint = PollWorkData.InfoPoint;
	StateEvent.EventActor = SecondBranchSearchPoint;
	SecondBranchFocusPoint = None;

	if (!PollResult)
	{
		plog("GetSecondarySearchPoint() found nothing");
		if (bHasFlareInHand)
		{
			if (FindFlarePoint(AI.EPawn.Location, FlareLocation))
			{
				CurrentStep = 11;
				Jump('ThrowFlare');
			}
			else
			{
				plog("Flare Point Not Found, dropping Flare");
				DropFlare();
			}
		}
		GoToNextBehavior();
	}
	ResetGoals(1);
	StateEvent.bLocationFound = true;
	Goal_MoveTo('IDSearch', 10, StateEvent.EventLocationB, MOVE_StandWalkSearch);
	if (bHasFlareInHand)
		UpdateGoal('IDSearch', , , , , , , , , AI.EPawn.AFlareArmUp, , true, , , AI.EPawn.FlareBlendBone);
	Jump('WaitSearch');

CircularPattern:
	InitSearchState(); //clean lastmovelocations
	GOAL_Anim('IDWhat', , 14, AI.EPawn.AWhatStNmNt, MOVE_StandWalk);
	//call backup/////////////////////////////
	Jump('WaitSearch');

UpdateSearch:
	CurrentStep = 4;
	SecondBranchSearchPoint = None;
	if (StateEvent.EventTarget.bIsPlayerPawn)
	{
		CurrentEnemy = StateEvent.EventTarget;
	}
	//Keep backup of EventLocation
	StateEvent.EventNormal = StateEvent.EventLocation;
	StateEvent.EventGenericUsage = StateEvent.EventLocation;

	bSpecialSearch = CheckForSpecialSearch(StateEvent.EventGenericUsage, StateEvent.EventLocationB, SpecialSearchAnimation);
	if (!bSpecialSearch)
	{
		if (IsCurrentGoalDefault())
		{
			Goal_Wait('WaitLatentFunction', 10, , , 0.01f);
			if (bHasFlareInHand)
				UpdateGoal('WaitLatentFunction', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
		}
		//plog("UpdateSearch.2");
		UpdateSearch(StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventTarget, StateEvent.EventLocationB);

		if (PollResult)
		{
			StateEvent.EventLocationB = PollWorkData.vect;

			//Find real focus
			ComputeSearchFocus(StateEvent.EventLocationB, StateEvent.EventLocation, StateEvent.EventNormal);

			//check if really on navmesh
			if (!AI.SearchManager.bOutOfNavmesh && StateEvent.bOrganic && StateEvent.EventTarget != None)
			{
				if (VSize(StateEvent.EventLocationB - StateEvent.EventLocation) > 200.0f)
					AI.SearchManager.bOutOfNavmesh = true;
			}

			UpdateGoal('IDSearch', , StateEvent.EventLocationB, StateEvent.EventLocation);
			if (bHasFlareInHand)
				UpdateGoal('IDSearch', , , , , , , , , AI.EPawn.AFlareArmUp, , true, , , AI.EPawn.FlareBlendBone);
		}
	}
	else//It's a contextual search! Update the goal to go to the InfoPoint.
	{
		UpdateGoal('IDSearch', , StateEvent.EventLocationB, StateEvent.EventLocation);
	}

	UpdateGoalFlags();

	Jump('WaitSearch');

FollowSearch:
	ResetStateVariables();
	bFollowSearch = true;
	Jump('PostBegin');

JogSearch:
	ResetStateVariables();
	bJogSearch = true;
	Jump('PostBegin');

WaitFollower:
	WaitForGoal(GOAL_Wait, , 'WaitFollowerReaction');
	plog("##############################WaitFollower##########################");
	GoToNextBehavior();

Begin:
	StateEvent.bValue = false;
	SecondBranchSearchPoint = None;
	if (bInfiniteSearch)
	{
		StateEvent.fValue = Level.TimeSeconds + 600.0f;
		ResetStateVariables();
		Jump('SecondBranch');
	}
	StateEvent.fValue = Level.TimeSeconds + 30.0f;
	LastSearchWait = Level.TimeSeconds;

	if (bShouldMakeReaction && !StateEvent.bShouldNotMakeReaction)
	{
		if (bIsCivilian && IsStressed())
		{
			SendBarkRequest(AI_BARK_CIV_NEEDHELP);
		}
		else
		{
			SendBarkRequest(StateEvent.EventType, , , StateEvent.StressStep);
		}
	}

	//Set Curious Emotion
	if (AI != None && AI.EPawn != None && AI.EPawn.Emotions != None)
		AI.EPawn.Emotions.SetMood(AI.EPawn.Emotions.EMT_Curious, 255, 0.5, 0.0, -1, true);

	ResetStateVariables();

	//RemoveChangedActorPLUS(StateEvent);

	//call pre search triggers
	SendPreSearchPatternEvent();

	if (StateEvent.Follower != None)
	{
		Follower = EAIPawn(StateEvent.Follower);
		NewEvent = StateEvent;
		NewEvent.EventTypeB = NewEvent.EventType;
		NewEvent.EventType = AI_FOLLOWER_REACT;
		SendAIMessage(NewEvent.Follower, NewEvent);
		CheckFollower(7, 'PostBegin', StateEvent, true);
	}

	//Call post search of the other member with the same group id that are in default state.
	SendOtherGroupMemberInPostSearch();

	Jump('PostBegin');

PostBegin:
	CurrentStep = 7;

	InitSearchState();

	//Set up search behavior in function of the event location
	if (StateEvent.EventTarget.bIsPlayerPawn)
	{
		CurrentEnemy = StateEvent.EventTarget;
	}
	//plog("EventTarget : " $ StateEvent.EventTarget $ " Enemy : " $ AI.Enemy);
	// ***********************************************************************************************
	// * BEGIN UBI MODIF adesjardins (17 octobre 2003)
	// ***********************************************************************************************
	//Keep backup of EventLocation
	StateEvent.EventNormal = StateEvent.EventLocation;
	StateEvent.EventGenericUsage = StateEvent.EventLocation;
	bSpecialSearch = CheckForSpecialSearch(StateEvent.EventGenericUsage, StateEvent.EventLocationB, SpecialSearchAnimation);

	ResetGoals(1);
	if (bShouldMakeReaction && !StateEvent.bShouldNotMakeReaction)
	{
		if (StateEvent.Follower == None)
			Reaction(StateEvent);
	}

	if (!bSpecialSearch)
	{
	// ***********************************************************************************************
	// * END UBI MODIF
	// ***********************************************************************************************
		if (IsCurrentGoalDefault())
		{
			Goal_Wait('WaitLatentFunction', 10, , , 0.01f);
			if (bHasFlareInHand)
				UpdateGoal('WaitLatentFunction', , , , , , , , , AI.EPawn.AFlareArmUp, , , , , AI.EPawn.FlareBlendBone, , , , OBJECT_OVERRIDE_CHANNEL);
		}

		//plog("GetPrimarySearchPoint.1");
		GetPrimarySearchPoint(StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventTarget, StateEvent.EventLocationB);
		StateEvent.EventLocationB = PollWorkData.vect;

		//check if really on navmesh
		if (!AI.SearchManager.bOutOfNavmesh && StateEvent.bOrganic && StateEvent.EventTarget != None)
		{
			if (VSize(StateEvent.EventLocationB - StateEvent.EventLocation) > 200.0f)
			{
				AI.SearchManager.bOutOfNavmesh = true;
			}


		}
	}
	//plog("Search loc request: " $ StateEvent.EventLocation $ " Result: " $ StateEvent.EventLocationB $ " Epawn: " $ AI.EPawn.Location);

	if (bShouldMakeReaction && !StateEvent.bShouldNotMakeReaction)
	{
		if (Follower != None && bShouldHandSignal)
		{
			//if (true)//if(VSize(AI.EPawn.Location-Follower.Location) > 800.0f )
			if (VSize(AI.EPawn.Location - Follower.Location) > 800.0f && !IsStressed() && !AI.bChairMode && !AI.bBedMode)
			{
				bShouldHandSignal = false;
				HandSignal(StateEvent);
				SendBarkRequest(AI_BARK_FORM_DUO_FAR);
				Jump('WaitHandSignal');
			}
		}
	}
	else
	{
		plog("No reaction");
	}
	Jump('PostBeginPart2');

WaitHandSignal:
	CurrentStep = 14;
	WaitForGoal(GOAL_Anim, , , 'HandSignal');
	NewEvent = ResettedEvent;
	NewEvent.EventType = AI_HAND_SIGNAL_OVER;
	NewEvent.EventActor = AI.EPawn;
	SendAIMessage(Follower, NewEVent);
	Jump('PostBeginPart2');

PostBeginPart2:
	if (bIsCivilian && IsStressed() && StateEvent.bOrganic)
		Jump('SeeAlert');

	plog("NewEvent Loc: " $ NewEvent.EventLocation $ " StateEvent Loc:" $ StateEvent.EventLocation);

	if (ShouldSwitchChromatic(StateEvent.EventLocation, LightSwitch))
	{
		//plog("ShouldSwitchChromatic");
		NewEvent = ResettedEvent;
		NewEvent.EventTarget = LightSwitch;
		AddAndGoToNextBehavior(StateAction, 'Begin', NewEvent);
	}

	//We decide not to wait for the bark to end, may cause problem in coop. And also, the bark associated with AI_INTERRUPTED_CONV are short.
	//if (StateEvent.EventType == AI_INTERRUPTED_CONV)
	//{
	//	Goal_Wait('WaitForInterruptedConv', 10);

	//	//wait for BARK to finish before moving
	//	WaitForBark(AI_INTERRUPTED_CONV);

	//	ResetGoals(1);
	//}

	//Find real focus
	ComputeSearchFocus(StateEvent.EventLocationB, StateEvent.EventLocation, StateEvent.EventNormal);

	//bShouldMakeReaction = true;
	StateEvent.bLocationFound = true;
	Goal_MoveTo('IDSearch', 10, StateEvent.EventLocationB, MOVE_StandWalkSearch);
	if (bShouldHandSignal)
	{
		bShouldHandSignal = false;
		SendBarkRequest(AI_BARK_FORM_DUO_NEAR);
		UpdateGoal('IDSearch', , , , , , , , , AI.EPawn.ASignFollow, , , , , 'B L Clavicle');
	}

	UpdateGoalFlags();

	if (StateEvent.bFollowSearch)
		UpdateGoal('IDSearch', , , , true, StateEvent.EventTarget);
	if (StateEvent.bJogSearch && !bCrouchSearch)
		UpdateGoal('IDSearch', MOVE_StandJog);
	if (StateEvent.bJogSearch && bCrouchSearch)
		UpdateGoal('IDSearch', MOVE_CrouchJog);
	Jump('WaitSearch');

ContinueBehavior:
	bShouldMakeReaction = false;
	SecondBranchSearchPoint = None;

	RemoveChangedActorPLUS(StateEvent);

	//call pre search triggers
	SendPreSearchPatternEvent();

	if (StateEvent.EventType == AI_NONE && StateEvent.bLocationFound)
	{
		plog("Set SecondBranchSearchPoint");
		SecondBranchSearchPoint = EInfoPoint(StateEvent.EventActor);
		StateEvent.bFinished = true;
	}


	if (StateEvent.bLocationFound)
	{
		ResetGoals(1);
		plog("Continue current search location.");
		Goal_MoveTo('IDSearch', 10, StateEvent.EventLocationB, MOVE_StandWalkSearch);
		Jump('WaitSearch');
	}
	else if (StateEvent.EventType == AI_NONE)
	{
		plog("Start a new secondary search behavior");
		StateEvent.bFinished = true;
		Jump('StartSecondBranch');
	}
	else
	{
		//bBarkOver = true;//since there's no SendBarkRequet in PostBegin, we don't want to stall in WaitForBark
		Jump('PostBegin');
	}

}

//////////////////////////////////////////////////////////////////////////////////////////
//Run OR Walk at a specific destination (Flee OR Take cover OR advance with strategy)
//////////////////////////////////////////////////////////////////////////////////////////
state s_TakeCover extends s_Default
{
	function BeginState()
	{
		bLookAtEnemy = false;
		CurrentStep = 0;
		bInAttack = true;
		bInSearch = false;
		SendPreAttackPatternEvent();
		SetCoverLocation(true, StateEvent.EventLocation);
		AI.bNoSlowDown = true;
	}

	function EndState()
	{
		//always use saveevent in endstate
		if (SaveEvent.bFinished)
		{
			AI.bNoSlowDown = false;
			SetCoverLocation(false);
			CoverLocation = vect(0, 0, 0);
		}
	}

	function ResetStateVariables()
	{
		bFastCover = false;
		bLookAtEnemy = false;
		bTookDamage = false;
	}

	function Tick(float DeltaTime)
	{
		local float Dist;
		//TODO:
		//- if we are not follow path (try to take cover from grenade)
		//	- Try to dodge roll when close enough from location AND Space available

		/*if (bFastCover && CurrentStep != 1)
		{
			if (CheckForDive(StateEvent.EventLocation, Dist))
			{
				ResetGoals(1);
				CurrentStep = 1;
				GOAL_Anim('IDDive', 30, AI.EPawn.ADiveStGDBF, MOVE_StandJog, , , , Dist);
				Jump('WaitDive');
			}
		}
		else
		{
			//check if the NPC should crouch during his run
			if (bLookAtEnemy)
			{
				SetTimedFocus(AI.Enemy.Location, 5.0f);

				if (CheckEnemySeeMe())
				{
					UpdateGoal('IDCover', MOVE_StandJog);
					bLookAtEnemy = false;
				}
				else
					UpdateGoal('IDCover', MOVE_CrouchWalk);
			}
			else
			{
				if (!AI.EnemyInfo[AI.iEnemy].bEnemySeen && CheckCoverInfos())
					UpdateGoal('IDCover', MOVE_CrouchJog);
				else
					UpdateGoal('IDCover', MOVE_StandJog);
			}
		}*/
	}

TAKE_DAMAGE:
	AI.Pawn.StopAllVoicesActor(true);
	bTookDamage = true;

	if (bIsCivilian)
	{
		TmpFloat = AI.EPawn.GetHealthPCT();
		if (TmpFloat < 0.5f)
		{
			SendBarkRequest(AI_BARK_CIV_HITHEALTHLOW);
		}
		else
		{
			SendBarkRequest(AI_BARK_CIV_HITHEALTHHIGH);
		}
	}

SHOT_JUST_MISSED:
HEAR_RICOCHET:
CHANGED_GRENADE:

	if (CurrentStep == 1)
		Jump('WaitDive');
	else
		Jump('WaitMove');


SEE_ENEMY_ALERT:
	if (CurrentStep == 1)
	{
		Jump('WaitDive');
	}
	else
	{
		if (CheckEnemySeeMe())
			Jump('SeeAlert');
		else
		{
			//be stealth
			bLookAtEnemy = true;
			SetTimedFocus(AI.Enemy.Location, 5.0f);
			UpdateGoal('IDCover', MOVE_CrouchWalk);
			Jump('WaitMove');
		}
	}

LOST_ENEMY:
	bLookAtEnemy = false;
	SetTimedFocus(AI.Enemy.Location, 0.0f);
	Jump('WaitMove');

STRESSLEVEL_CHANGED:
	if (CurrentStep == 1)
		Jump('WaitDive');
	else
		Jump('WaitMove');

CHANGED_LIGHT_SWITCHED:
	if (CurrentStep == 1)
		Jump('WaitDive');
	else
		Jump('WaitMove');

CHANGED_UNCONSCIOUS:
CHANGED_DEAD:
	//IF: MoveFlag is WALK(Sneak)
		//GotoSate 'Default' at label CHANGED_UNCONSCIOUS Or CHANGED_DEAD
	//ELSE:
		//Only turn the head in direction if possible
	if (CurrentStep == 1)
		Jump('WaitDive');
	else
		Jump('WaitMove');

HEAR_GUNFIRE:
	if (CurrentStep == 1)
		Jump('WaitDive');
	else
	{
		if (CheckThreat(NewEvent.EventTarget))
		{
			//change move flag to JOGGING
		}
		else
			Jump('WaitMove');
	}

SEE_ENEMY_SURPRISED:
	if (CurrentStep == 1)
		Jump('WaitDive');
	else
		CleanUpAndGoToNextBehavior(Stay, 'BegForLife', NewEvent);


SearchRequest:
	SetTimedFocus(NewEvent.EventLocation, 5.0f);

	//IF: MoveFlag is WALK(Sneak)
		//turn in direction of the event
		//search location -> GotoState 'Search'
	//ELSE:
		//Only turn the head in direction if possible
		//Goto Label 'WaitMove'
	if (CurrentStep == 1)
		Jump('WaitDive');
	else
		Jump('WaitMove');

WaitMove:
	plog("BasePattern.uc s_TakeCover WaitMove");
	WaitForGoal(GOAL_MoveTo, , 'Alternate');
	CleanUpAndGoToNextBehavior(Stay, 'Begin', NewEvent);

Alternate:
	//Update location if necessary
	if (StateEvent.EventTarget != None)
		StateEvent.EventLocationB = StateEvent.EventTarget.Location;

	//try to find another cover
	plog("FindCover.4");
	FindCover(StateEvent.EventTarget, StateEvent.EventLocation);
	StateEvent.EventLocation = PollWorkData.vect;
	if (PollResult)
		Jump('Begin');
	else
		CleanUpAndGoToNextBehavior(Stay, 'BegForLife', NewEvent);


WaitDive:
	WaitForGoal(GOAL_Anim, , , 'IDDive');
	CleanUpAndGoToNextBehavior(Stay, 'AfterDive', NewEvent);

FollowPath:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 0;
	bFastCover = false;
	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_StandJog, , , , true);
	Jump('WaitMove');

FastCover:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 0;
	bFastCover = true;

	//Drop all attached items like a mop
	AI.EPawn.DropAttachedItems();

	CoverLocation = StateEvent.EventLocation;
	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_StandJog, , , , true);
	AI.EPawn.MovementRatio = 0.90f;
	Jump('WaitMove');

Begin:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 0;
	bFastCover = false;

	//Drop all attached items like a mop when going in takecover
	AI.EPawn.DropAttachedItems();

	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_StandJog);
	Jump('WaitMove');

ContinueBehavior:
	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_StandJog, , , , true);
	Jump('WaitMove');
}

state s_Talk
{
	function Tick(float DeltaTime)
	{
		if (AI.EPawn.Interaction.GetStateName() != 's_NpcTalking')
		{
			StateEvent.bFinished = true;
			GoToNextBehavior();
			return;
		}
	}

Begin:
	ResetGoals(1);
	Goal_Wait('Talking', 10, MOVE_StandWalk, ENpcZoneInteraction(AI.EPawn.Interaction).EPC.EPawn.Location);
}

//////////////////////////////////////////////////////////////////////////////////////////
//Stay (Stay there to hide from something,panic or Beg for life)
// bValue = bBackToWall
//////////////////////////////////////////////////////////////////////////////////////////
state s_Stay
{
	function BeginState()
	{
		SetCoverLocation(true, AI.EPawn.Location);
		bInAttack = true;
		bInSearch = false;
		SendPreAttackPatternEvent();
		ResetHideTimer();
	}

	function EndState()
	{
		SetCoverLocation(false);
		AI.ePawn.iNoiseMotion = AI.epawn.BitOp(AI.ePawn.iNoiseMotion, AI.ePawn.NOISEMOTION_SCARED, AI.epawn.BITOP_CLEAR);
	}

	function Tick(float DeltaTime)
	{
		fGenericPerStateTimer += DeltaTime;

		StateEvent.bValue = false;

		//Do this everyframe
		if (IsAnyNPCFiring())
		{
			StateEvent.bValue = true;
			if (CurrentStep == 2) //Beg for life
				UpdateBegForLife();

			Jump('FindNewCover');
			return;
		}

		if (CheckForNPCTalking())
			return;

		if (fGenericPerStateTimer > 1.0f)
		{
			//Currently crouched
			if (CurrentStep == 1)
			{
				if (NPCSeeEnemy())
				{
					ResetHideTimer();
					if (VSize(AI.EPawn.Location - AI.Enemy.Location) > 500.0f)
						Jump('FindNewCover');
				}
				// Time to stop hiding ?
				else if ((fCivilianHideStartTime + CIVILIAN_HIDE_TIME) < Level.TimeSeconds)
				{
					plog("Stopping Hide/Stay; going back to default.");
					ResetGoals(1);
					GoToNextBehavior();
				}
			}
			else if (CurrentStep == 2) //Beg for life
			{
				ResetHideTimer();
				if (NPCSeeEnemy())
				{
					if (VSize(AI.EPawn.Location - AI.Enemy.Location) > 500.0f)
						Jump('FindNewCover');
					else
					{
						UpdateBegForLife();
					}
				}
				else
				{
					Jump('FindNewCover');
				}
			}

			fGenericPerStateTimer -= 1.0f;
		}
	}

	function ResetHideTimer()
	{
		fCivilianHideStartTime = Level.TimeSeconds;
	}

	function UpdateBegForLife()
	{
		if (PointIsBehindNPC(AI.Enemy.Location, 45))
			UpdateGoal('IDBegForLife', , , , , , , 'FearStAlCl0');
		else if (VSize(AI.EPawn.Location - AI.Enemy.Location) > 250.0f)
			UpdateGoal('IDBegForLife', , , , , , , 'FearStAlFr0');
		else if (VSize(AI.EPawn.Location - AI.Enemy.Location) > 150.0f)
			UpdateGoal('IDBegForLife', , , , , , , 'FearStAlSr0');
		else
			UpdateGoal('IDBegForLife', , , , , , , 'FearStAlCl0');
	}

RECOVER_FROM_STUNNED:
	Jump('BegForLife');

NAVMESH_CHANGED:
	if (bIsCivilian)
	{
		CleanUpAndGoToNextBehavior('s_RetreatCivil', 'Begin', NewEvent);
	}
	Jump('SwitchWait');

SwitchWait:
	switch (CurrentStep)
	{
		case 1: Jump('WaitStay');		break;
		case 2: Jump('WaitBegForLife');		break;
		default: plog(GetStateName() @ "No corresponding case to CurrentStep : " $ CurrentStep); break;
	}
	Stop;

FindNewCover:
	if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 400.0f, true))
	{
		plog(AI.EPawn @ " Civilian going to switch alarm");
		CleanUpAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
	}

	plog("FindCover.5");
	FindCover(AI.Enemy, StateEvent.EventLocation);
	StateEvent.EventLocation = PollWorkData.vect;
	StateEvent.EventNormal = PollWorkData.dir;
	if (PollResult)
		CleanUpAndGoToNextBehavior(TakeCover, 'FollowPath', StateEvent);

	plog("##### Civilian couln't find cover ####" @ GetStateName());

	if (CurrentStep == 1)
		Jump('WaitStay');
	else if (CurrentStep == 2) //Was in beg for life, go to stay crouch
	{
		if (StateEvent.bValue)
			Jump('Begin');
		else
			Jump('WaitBegForLife');
	}

TAKE_DAMAGE:
	if (bIsCivilian)
	{
		TmpFloat = AI.EPawn.GetHealthPCT();
		if (TmpFloat < 0.5f)
		{
			SendBarkRequest(AI_BARK_CIV_HITHEALTHLOW);
		}
		else
		{
			SendBarkRequest(AI_BARK_CIV_HITHEALTHHIGH);
		}
	}

SHOT_JUST_MISSED:
HEAR_GUNFIRE:
HEAR_RICOCHET:
	Jump('FindNewCover');

/*SEE_ENEMY_ALERT:
SEE_ENEMY_SURPRISED:
    fGenericPerStateTimer = 1.1f;
    Stop;*/

//Wait crouch
ContinueBehavior:
Begin:
	ResetGoals(1);

	//Drop all attached items like a mop
	AI.EPawn.DropAttachedItems();

	SendBarkRequest(AI_BARK_CIV_CRYFORHELP);

	Goal_Wait('IDNormalWait', 10, MOVE_CrouchWalk, StateEvent.EventTarget.Location);
	AI.ePawn.iNoiseMotion = AI.epawn.BitOp(AI.ePawn.iNoiseMotion, AI.ePawn.NOISEMOTION_SCARED, AI.epawn.BITOP_OREQUAL);
	Jump('WaitStay');

Panic:
BegForLife:
	ResetGoals(1);
	AI.Pawn.StopAllVoicesActor(true);
	SendBarkRequest(AI_BARK_CIV_BEGFORLIFE);

	//Drop all attached items like a mop
	AI.EPawn.DropAttachedItems();

	if (VSize(AI.EPawn.Location - AI.Enemy.Location) > 250.0f)
		GOAL_Wait('IDBegForLife', 11, , StateEvent.EventTarget.Location, , 'FearStAlFr0');
	else if (VSize(AI.EPawn.Location - AI.Enemy.Location) > 150.0f)
		GOAL_Wait('IDBegForLife', 11, , StateEvent.EventTarget.Location, , 'FearStAlSr0');
	else
		GOAL_Wait('IDBegForLife', 11, , StateEvent.EventTarget.Location, , 'FearStAlCl0');

	AI.ePawn.iNoiseMotion = AI.epawn.BitOp(AI.ePawn.iNoiseMotion, AI.ePawn.NOISEMOTION_SCARED, AI.epawn.BITOP_OREQUAL);
	Jump('WaitBegForLife');

AfterDive:
	ResetGoals(1);
	GOAL_Anim('IDTransition', , 30, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);
	WaitForGoal(GOAL_Anim);
	Jump('Begin');

WaitBegForLife:
	CurrentStep = 2;
	WaitForGoal(GOAL_Wait);
	AI.ePawn.iNoiseMotion = AI.epawn.BitOp(AI.ePawn.iNoiseMotion, AI.ePawn.NOISEMOTION_SCARED, AI.epawn.BITOP_CLEAR);
	Jump('BegForLife');

WaitStay:
	CurrentStep = 1;
	WaitForGoal(GOAL_Wait);
	AI.ePawn.iNoiseMotion = AI.epawn.BitOp(AI.ePawn.iNoiseMotion, AI.ePawn.NOISEMOTION_SCARED, AI.epawn.BITOP_CLEAR);
	Jump('Begin');

SearchRequest:
	SetTimedFocus(NewEvent.EventLocation, 5.0f);
	Jump('WaitStay');

}

state s_WaitHelp extends s_Default
{
	function BeginState()
	{
		bInSearch = true;
		bInAttack = false;
		bTmpBool = false;
	}

	function EndState()
	{
		//TODO : are there other state than s_door where we want the s_Follower to stay in stack ?
		if (Helper != None && !AI.bDoorMode)
		{
			plog("########################### Resetting Helper/HelpRequester variables ###########################");
			Helper.AI.Pattern.HelpRequester = None;
			Helper = None;
		}
	}

	function PollingTick(float DeltaSeconds)
	{
		if (Helper != None && Helper.AI.Pattern.HelpRequester == None && Leader == None)
		{
			NewEvent = ResettedEvent;
			NewEvent.EventTarget = AI.Enemy;
			CleanUpAndGoToNextBehavior(Stay, 'Panic', NewEvent);
		}
	}

	function Tick(float DeltaTime)
	{
		if (Helper != None && Helper.AI.Pattern.HelpRequester == None && Leader == None)
		{
			NewEvent = ResettedEvent;
			NewEvent.EventTarget = AI.Enemy;
			CleanUpAndGoToNextBehavior(Stay, 'Panic', NewEvent);
		}
		else if (CurrentStep == 1 && VSize(AI.EPawn.Location - Helper.Location) < 250.0f)
		{
			ResetGoals(1);
			Jump('DoWait');
		}
		else if (CurrentStep == 1)
			UpdateGoal('GoToHelper', , GetLeaderOffsetLocation(Helper));
	}

BACKUP_ATTACK:
	Jump('SeeAlert');

CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
	//If dead body is leader, then addandgo to revive behavior
	if (Leader == NewEvent.EventTarget)
	{
		StateEvent.bFinished = true;
		AddAndGoToNextBehavior(Revive, 'Begin', NewEvent);
	}

HEAR_SCREAM:
HEAR_WHISPER:
	if (Leader == NewEvent.EventTarget)
	{
		StateEvent.bFinished = true;
		NewEvent.bJogSearch = true;
		Jump('SearchRequest_def');
	}

CHANGED_LIGHT_SWITCHED:
SearchRequest:
	NewEvent.Follower = AI.EPawn;
	if (Helper == None)
	{
		log("############################### Helper is None in SearchRequest s_WaitHelp, this is problematic ###############################");
		GoToNextBehavior();
	}
	SendAIMessage(Helper, NewEvent);
	Jump('SwitchWait');


SwitchWait:
	switch (CurrentStep)
	{
		case 1: Jump('WaitGoToHelper');		break;
		case 2: Jump('WaitHelper');		break;
		default: plog("No corresponding case to CurrentStep : " $ CurrentStep); break;
	}

FOLLOWER_REACT:
	if (!NewEvent.bOrganic || NewEvent.TimeSinceLastOrganicEvent > 3.0f)
		Reaction(NewEvent);
	Jump('SwitchWait');

NoSwitchBehavior:
	Reaction(NewEvent);
	Jump('SwitchWait');

GO_STATE_FOLLOWER:
GO_STATE_FOLLOWER_FROMSCRIPTEDPATTERN:
	CleanUpAndGoToNextBehavior(StateFollower, 'ContinueBehavior', NewEvent);

WaitHelper:
	CurrentStep = 2;
	WaitForGoal(GOAL_Wait, , , 'IDWaitHelper');
	//Never suppose to get here
	Stop;

WaitGoToHelper:
	CurrentStep = 1;
	WaitForGoal(GOAL_MoveTo, , , 'GoToHelper');
	Jump('DoWait');

DoWait:
	GOAL_Wait('IDWaitHelper', 10);
	Jump('WaitHelper');

Begin:
	CurrentStep = 0;
	ResetGoals(1);
	if (Helper == None)
	{
		log("############################### Helper is None in Begin s_WaitHelp, this is problematic ###############################");
		GoToNextBehavior();
	}

	if (bIsCivilian && !bTmpBool)
	{
		SendBarkRequest(AI_BARK_CIV_ASKHELP);
	}

	Goal_MoveTo('GoToHelper', 10, GetLeaderOffsetLocation(Helper), MOVE_StandWalk);
	Jump('WaitGoToHelper');

ContinueBehavior:
	log("############################### s_WaitHelp ContinueBehavior ###############################");
	bTmpBool = true;
	Jump('Begin');
}

state s_ProvideHelp extends s_Default
{
	function BeginState()
	{
	}

	function EndState()
	{
		HelpRequester = None;
	}

	function Tick(float DeltaTime)
	{
		if (HelpRequester == None)
			GoToNextBehavior();
		else if (CurrentStep == 1)
			UpdateGoal('GoToHelpRequester', , GetLeaderOffsetLocation(HelpRequester));
	}

SwitchWait:
	switch (CurrentStep)
	{
		case 1: Jump('WaitGoToHelp');		break;
		default: plog("No corresponding case to CurrentStep : " $ CurrentStep); break;
	}

NoSwitchBehavior:
	if (NewEvent.bNotifyStepChanged)
	{
		if (NewEvent.Follower != None)
		{
			Follower = EAIPawn(NewEvent.Follower);
			NewEvent.EventTypeB = NewEvent.EventType;
			NewEvent.EventType = AI_FOLLOWER_REACT;
			SendAIMessage(NewEvent.Follower, NewEvent);
		}
		else
		{
			Reaction(NewEvent);
		}
	}
	Jump('SwitchWait');

WaitGoToHelp:
	CurrentStep = 1;
	WaitForGoal(GOAL_MoveTo, , , 'GoToHelpRequester');
	StateEvent.bFinished = true;
	//Follower Variable
	HelpRequester.AI.Pattern.Leader = EAIPawn(AI.EPawn);
	//Send Message to HelpRequester to go into follow mode
	NewEvent = ResettedEvent;
	NewEvent.EventType = AI_GO_STATE_FOLLOWER;
	NewEvent.EventActor = AI.EPawn;
	SendAIMessage(HelpRequester, NewEvent);
	Follower = HelpRequester;
	GoToNextBehavior();

Begin:
ContinueBehavior:
	CurrentStep = 0;
	ResetGoals(1);
	Goal_MoveTo('GoToHelpRequester', 10, GetLeaderOffsetLocation(HelpRequester), MOVE_StandWalkSearch);
	Jump('WaitGoToHelp');

}

defaultproperties
{
    fSearchTeam_TooCloseDist=100.0000000
    fSearchTeam_SlowDownDist=140.0000000
    fSearchTeam_FollowLeaderSpeed=170.0000000
    bIsCivilian=True
    Revive="s_Revive"
    ReachHelp="s_ReachHelp"
    ReachAlarmSwitch="s_ReachAlarmSwitch"
    Search="s_Search"
    TakeCover="s_TakeCover"
    Stay="s_Stay"
    LightSwitched="s_LightSwitched"
    LightSearch="s_LightSearch"
    DeadBodyHelper="s_DeadBodyHelper"
    InitLeading="s_InitLeading"
    StateAction="s_TriggerObject"
    StateFollower="s_Follower"
    StateDoor="s_Door"
    StateLadder="s_Ladder"
    StateWaitHelp="s_WaitHelp"
    StateProvideHelp="s_ProvideHelp"
    bDefault=True
}