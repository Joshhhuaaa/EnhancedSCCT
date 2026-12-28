///////////////////////////////////////////////////////////////////////////////////////
//BaseSoldier.uc
class BaseSoldier extends BaseCivilian dependson(EAIManager)
	native;

struct native SCorner
{
	var int				IdxA;  //Summit 1 of Edge (good corner)
	var int				IdxB;  //Summit 2 of Edge
	var int				Norm;  //Normal for peeking
	var int				TriangleIdx;
	var int				BorderInfo;
	var int				PeekDir;
	var int				AttachedNode;
	var int				iChokeID;
	var int				FocusIdx;
	var int				DynEventIdx;
	var vector			RealNorm;
	var vector			FinalLoc;
	var vector			BTWNormal;
	var vector			vNorm;
	var float			CornerDist;
	var float			BTWCornerDist;
	var float			fRatio;
	var float			DistOnPath;
	var float			DistFromPath;
	var float			DistFromNPC;
	var float			CWDist;
	var float			WDistFromEnemy;
	var	bool			bDynEvent;
	var bool			bPeekUp;
	var bool			bBTW;
	var bool			bChokePath;
	var bool			bChokeAdvantage;
	var bool			bNoFinal;
	var bool			bDirectLine;
	var EBaseDoor		Door;
	var array<int>		AvoidTri;
	var array<int>		Path;
};



struct native SPeekMem
{
	var int		CornerIdx;
	var float	CDist;
	var vector	EnemyLoc;
};

struct native sCurDynEvent
{
	var	int		DynEventIdx;
	var	vector	Location;
	var vector	Focus;
	var	Name	Anim;
};


struct native sAPoint
{
	var int		TriangleIdx;
	var vector	Loc;
	var float	fDist;
};

struct native sPollAttackPoint
{
	var int				CurrentIndex;
	var int				CurrentStep;
	var	array<int>		ResultPath;
	var array<sAPoint>	Points;
};


//Polling Structures//////////////////////////////////////
struct native SPollFindCorner
{
	var int				SrcIdx;
	var array<vector>	BasePath;
	var array<SCorner>	Corners;
	var array<SCorner>	SortedCorners;
	var int				CurrentIndex;
	var int				CurrentStep;
	var bool			bAdvance;
	var float			WDistFromEnemy;
	var ENavMesh		Nav;
	var Name			SubNav;
	var bool			bSubNavChanged;
	var actor			Target;
	var actor			RetreatHelper;
	var vector			TargetLoc;
	var int				TargetIdx;
	var int				TargetChokeZone;
};

struct native SPollWorkDataCorner
{
	var vector  vect;
	var vector  normal;
	var vector  focus;
	var int     dir;
};


//Poll Structs
var SPollFindCorner     PollFindCorner;
var SPollWorkDataCorner PollWorkDataCorner;


var	vector				ChokeAttackLoc;
var sPollAttackPoint	PollAttackPoint;

/////////////////



var EAIEvent TmpEvent;
var sCurDynEvent CurDynEvent;

var bool	bPeekCover;
var bool	bNeedToFire;
var bool	bNeedPeekCover;
var bool	bNeedSprayFire;
var bool	bFireRelocate;
var bool	bFastApproach;
var bool	bNeedFireRelocate;
var bool	bCheckingCover;
var bool	bPrepareToPeek;
var bool	bReadyToAdvance;
var bool	bChargeRelocate;
var bool	bGunInGeometry;
var bool	bMoveAndShoot;
var bool	bFaceBack;
var bool	bUseBestLimit;
var bool	bCoverMode;
var bool	bFirstLook;
var bool	bShotMissed;
var bool	bIsRight;
var bool	bShotWasBlocked;
var bool	bBackShoot;
var bool	bNoPeekOut;
var bool	bAvoidFinal;
var bool	bUseMachinery;
var bool	bNoStand;
var bool	bNoCrouch;
var bool	bNoCoverAvailable;
var bool	bLookAfter;
var bool	bCanRun;
var bool	bAvoidCurrent;
var bool	bAdvance;
var bool	bCoopRejection;
var bool	bPeekFocusFailed;
var bool	bPeekFocusSecondTry;
var bool	bTmpPeekUp;
var bool	bLastEventEnemy;
var bool	bGoalWaitBark;
var bool	bSecondBranchAfterReachedSearch;
var	bool	bWaitDontCheckDistance;
var	bool	bGoLeft;
var bool	bInSearchTeam;
var bool	bPendingFindValidFlarePoint;
var bool	bThrowFailed;
var bool	bShouldResetGoals;
var bool	bSplitting;
var bool	bEnemyHit;
var bool	bTryToAdvance;
var bool	ForcedToAdvance;
var bool	bFirstTimeChokeDoor;
var bool	bWaitGrenadeThrower;
var bool	bChoke;
var bool	bPeekInFast;
var bool	bBoneSeenFire;
var bool	bFromPeek;
var bool	bWasAttacked;
var bool	bSprayFire;
var bool	bFromFastCover;
var bool	bAttackPoint;
var bool	bAlreadyDive;
var bool	bSwitchBrainRequested;
var bool	bLastTooCloseToAim;
var bool	bCheckingNearestAttackCorner;

var float	TimeBeginWait;
var float	LastTimedFocus;
var float	FaceToFaceTimer;
var float	DelayBeforeFaceToFace;
var float	LostEnemyTime;
var float	TimedShoot;
var float	DelaySinceRelocate;
var float	TimedMove;
var float	fStateBeginTime;
var float	PeekLookAt;
var float	PeekTime;
var float	LookUpTime;
var float	LastShotMissed;
var float	LastStepBack;
var float	LastTimeBlocked;
var float	TimeBeforeShoot;
var float	LastLookAtTime;
var float	LastTimeCoverFound;
var float	WaitPartnerTimer;
var float	DistanceToPartner;
var float	LastTimeTooCloseToAim;
var float   NextTimeA;
var float	TimeInTargetView;
var	float	CurrentIdx;
var float	TimeBeforeNxtShootOneHanded;
var float	LastTimeChokePressure;
var float	TimeSinceTeamNotInDanger;
var float	ChargeRelocateFailedTime;
var float	fTimeSinceAttack;

var	int		LastDir;
var int		CriticalCorner;



var Vector		LastCornerLoc;
var vector		CurrentDefendLookDir;
var vector		TempVectA;


var MoveFlags	PeekMoveFlag;
var SCorner		PeekCorner;
var SCorner		TempCorner;

var array<Vector>	InvalidCorners;
var array<SPeekMem>	PeekMemory;

var vector		PrimarySearchLocation;
var vector		SplitCorner;
var vector      MeetingPoint;
var array<int>  SplitContour;
var int			iSplitContourIndexBegin;
var int			iSplitContourIndexEnd;
var int			iCorner1BorderIndex;
var int			iCorner2BorderIndex;
var int			MeetingBorderFirstIndex;
//var int			CurrentEnemyChokeZone;
//var int			CurrentNPCChokeZone;

var array<Vector> IntermediatePointList;
var array<Vector> PartnerIntermediatePointList;
var vector		vCornerLeft;
var vector		vCornerRight;
var vector		vHandSignalFocus;
var int			indexLastExtContourFound;

var	int			prevStep;

var actor		  PeekHelper;
var array<Vector> ContourPoints;
var array<int>	  StrategyPath;
var BaseSoldier	PP; //PartnerPattern;


var int			iResult;
var vector		StandStillFocus;
var EInfoPoint	FlareInfoPoint;
var Actor		CurrentTimedShootActor;
var float		SplitDistance;
var int			iNbSearchEvent;
var float		NextValidUseBarkSneaky;
var float		NextValidUseBarkContinueSearch;
var float		NextValidSingleBark;
var float		NextValidStepsBark;


native(1490) final function DetectCorners(vector SearchLoc, vector SearchFoc, out vector NearestCornerLoc, out int Dir, out vector LookDir, out float ReachDist);
native(1493) final function bool CurrentCornerIsValid(vector TargetLoc);
native(1495) final function bool RelocateOnCorner(out vector NewCornerLoc, out vector Focus, out int bFwd, out int NoGround, bool bMoving);
native(1496) final function bool GunIsInGeometry();
native(1559) final function bool CheckNPCIsInLineOfFire(optional bool bCheckCorner, optional Pawn _Enemy);
native(1561) final function bool SetCoverFireMode(bool bCoverFire);
native(1562) final function bool IsTeamReadyForCoverFire();
native(1563) final function PrepareTeamForCoverFire(bool bCoverFire);
native(1564) final function ComputePeekingFocus(out vector CornerFocus, bool bPeekUp, optional vector TargetLoc);
native(1566) final function bool IsTeamInAttackMode();
native(1567) final function bool TestPeekingLocation();
native(1571) final function SetPeekingMemory(int Idx, vector EnemyLoc);
native(1572) final function	bool FindCloseMove(int EnemyIdx, out vector NewMoveLoc, out int Right, optional bool Multiple);
native(1580) final function	bool AmIBestNPCToAdvance();
native(1582) final function	bool CheckForProneDive(out vector ProneLoc);
native(1583) final function	bool LocationIsOkForProne(vector Target);
native(1584) final function	CheckBestDefendLookDir(out vector LookDir, bool bUseLastKnownLocation);
native(1589) final function	bool CheckSpaceForSpray(vector _TargetLoc, optional int EnemyIdx);
native(1590) final function	bool GetRollLocation(out vector _RollDir, out int dir);
native(1592) final function	bool IsTeamInDanger(optional bool TestOnlyNPC, optional bool bTestShotMissed);
native(1595) final function	bool TeamIsAlreadyFighting();
native(1596) final function bool CanNPCShoot(optional Pawn _Enemy, optional vector SourceLoc);
native(1598) final function RequestFinalApproach(optional bool bForced);
native(1509) final function bool SetFinalApproachPath(bool bLeader);
native(1504) final function bool TeamSeeEnemy();
native(1670) final function float CheckFurthestMemberDist();
native(1671) final function bool CanHitEnemyStand();


native(1673) final function StopFinalApproach();
native(1674) final function ShootMoveTo(bool bShoot, optional vector Focus, optional bool NoTweenTest, optional bool bForceFire);
native(1675) final function bool FindFinalFocus(out vector NewFocus);
native(1676) final function UpdateFinalApproachPath();
native(1677) final function CheckForMachineryAround(out actor Machine);
native(1678) final function bool ShouldIBeFiring(vector TargetLoc);
native(1684) final function bool CheckIfLeaderShouldTalk();
native(1685) final function float ClosestDistanceFromLocation(vector TestLoc);
native(2107) final function bool CanIDoFinalApproach();
native(2108) final function bool CheckForRadioCall();
native(2109) final function bool CheckTeamTimeTargetView();
native(2110) final function bool CanHandleChokeDoor(EBaseDoor BD);
native(2111) final function bool ShouldIThrowFragGrenade(out vector Destination, optional bool bUsePeekCorner);
native(2112) final function vector GetRelocatePos(vector DestLoc);
native(2113) final function bool ComputeFocus(vector DestLoc, out vector NewFocus);
native(3478) final function bool PathGoingThroughtLadder();
native(3479) final function bool GetAttackPoint(Actor Target, out vector Dest, optional bool bUseJump, optional bool bUseLadder);
native(3486) final function bool ComputePortalFocus(vector DestLoc, out vector NewFocus);
native(3494) final function bool ShouldForceFire(optional vector StartLoc);
native(3498) final function bool SwitchWithOtherEnemy(EPawn Enemy);



//native(2112) final function bool CanReachChokeZone(int iChokeIdx);

//native() final function bool ShouldIGoBack();

native(1500) final function bool DetectSplit(vector SearchLoc, out vector Corner1, out vector Corner2, out vector MeetingPointEnd);
native(1568) final function SetPartner();
native(1586) final function bool SetCorners(vector Destination, vector Corner1, vector Corner2);
native(1588) final function bool ArePawnsCloseEnough(vector loc1, vector loc2);
native(1511) final function EInfoPoint FindGoToFlarePoint(vector searchLocation);

native(2100) final function int FindValidFlarePoint(vector searchLocation, out vector FlarePoint);
native(2101) final function int WhatKindOfProbe(vector Source, vector Destination);

native(1512) final function bool IsThereContourBetweenPoints(vector Loc1, vector Loc2);
native(1510) final function vector FindClosestContourPoint(vector Location);
native(1519) final function bool GetFinalApproachDiffDist(EPawn Leader, float DiffDist);
native(1521) final function bool CornerCanSeePoint(vector Point, optional bool bTestVisualModifiers, optional bool bTestEnemy);
native(1522) final function bool CheckIfTeamIsInAttack(EPawn TestNPC);
native(1523) final function MergeAttackingGroups();
native(2102) final function bool IsTeamReadyForFinalApproach();
native(2103) final function bool ShouldWeGoForOtherEnemy(Pawn OtherEnemy); // COOP
native(2104) final function SetTimedShoot(Pawn Enemy);
native(2105) final function UnLockDoor();
native(2106) final function bool TooCloseToAim(vector Loc);


//latent
native(1491) final latent function CheckNearestAttackCorner(Actor Target, Name SubNav, vector initCornerLoc, vector initNormal, vector initFocus, int initPeekDir, optional actor RetreatHelper, optional int TargetChokeZone);
native(1497) final latent function ShouldNPCAdvance(Actor Target, vector initCornerLoc, vector initNormal, vector initFocus, int initPeekDir, optional int TargetChokeZone);
native(1412) final latent function WaitPartner(optional bool DontCheckDistance);
native(2115) final latent function GetChokeAttackPoint();

function PostBeginPlay()
{
	//TmpEvent   = Spawn(class'EAIEvent', Level);
	PeekCorner.IdxA = -1;
	Super.PostBeginPlay();

}

event LookForPlayer()
{
	plog("Stop current attack...");
	NewEvent.EventType = AI_NONE;
	CleanUpAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
}

function bool InternEventShouldInterrupt(EAIEvent E)
{
	if (E.EventType == AI_STOP_ATTACK)
		return true;

	return false;
}

//////////////////////////////////////////////////////////////////////////////////////////
//
//////////////////////////////////////////////////////////////////////////////////////////
function ProcessTimedShoot()
{
	if (AI.GetNPCCurrentGoalID() != 'IDTimedShoot')
	{
		AI.bFocusWithGun = false;
		if (VSize(AI.EnemyInfo[AI.iEnemy].EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 150.0f)
		{
			if (AI.EnemyInfo[AI.iEnemy].bLineTrace || AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
			{
				TimedShoot = 5.0f;

				if (CanNPCShoot(AI.EnemyInfo[AI.iEnemy].EPawn))
				{
					AI.bFocusWithGun = true;
					if (NPCIsCrouched())
						GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iEnemy].EPawn, MOVE_CrouchJog, true, AI.EPawn.AWaitCrouchGU, TimedShoot);
					else
						GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iEnemy].EPawn, MOVE_StandJog, true, AI.EPawn.AWaitGU, TimedShoot);

					TimedShoot = 8.0f;
				}
			}
		}
	}
	else
	{
		AI.bFocusWithGun = true;
		if (ShouldForceFire())
			UpdateGoal('IDTimedShoot', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true);
		else
			UpdateGoal('IDTimedShoot', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, false);
	}
}


//////////////////////////////////////////////////////////////////////////////////////////
//
//////////////////////////////////////////////////////////////////////////////////////////
function SendBarkRequest(AIEventType EventID, optional EPawn Partner, optional EBarkChoice eBarkChoice, optional int StressStep)
{
	local bool bSendBark;

	bSendBark = true;

	if ((EchelonLevelInfo(Level).BarkEvents[EventID].Restriction == BR_SOLOONLY) && (!AmIAloneInTeam()))
	{
		//log(GetAIEventString(EventID)  @ " solo only!");
		bSendBark = false;
	}

	if ((EchelonLevelInfo(Level).BarkEvents[EventID].Restriction == BR_TEAMONLY))
	{
		//log(GetAIEventString(EventID)  @ " team only!");

		if (AmIAloneInTeam())
			bSendBark = false;
		else
		{
			eBarkChoice = BaC_BARK_STEPS;
		}
	}



	if (bSendBark)
	{
		AI.AIManager.BarkManager.SendBarkRequest(AI.EPawn, EventID, true, Partner, eBarkChoice, StressStep);
	}
}

//////////////////////////////////////////////////////////////////////////////////////////
//
//////////////////////////////////////////////////////////////////////////////////////////
function CheckSAMSurrounded()
{
	if ((Level.TimeSeconds - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyTime) > 10.0f)
	{
		if (!bPrepareForCoverFire && !bCoverFireNeeded)
			SendBarkRequest(AI_BARK_ATT_TEAM_SAMSURROUNDED);
	}
}


//////////////////////////////////////////////////////////////////////////////////////////
//
//////////////////////////////////////////////////////////////////////////////////////////
function DamageBark()
{
	AI.Pawn.StopAllVoicesActor(true);
	//SendBarkRequest(AI_BARK_ATT_SOLO_HIT);

	if (AI.EPawn.Health < 50.0f)
	{
		SendBarkRequest(AI_BARK_ATT_TEAM_HITHEAVY);
	}
	else
	{
		SendBarkRequest(AI_BARK_ATT_TEAM_HIT);
	}
}


//////////////////////////////////////////////////////////////////////////////////////////
//
//////////////////////////////////////////////////////////////////////////////////////////
function CheckIfEnemyMoving()
{
	if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE &&
		VSize(AI.Enemy.Velocity) > 10.0f)
	{
		SendBarkRequest(AI_BARK_ATT_TEAM_SAMMOVING);
	}
}


//////////////////////////////////////////////////////////////////////////////////////////
//SetRandomTimedFocus (should be call every frame)
//////////////////////////////////////////////////////////////////////////////////////////
function SetRandomTimedFocus(float DeltaTime)
{
	local float TmpTime;

	LastTimedFocus -= DeltaTime;

	if (LastTimedFocus < 0.0f)
	{
		TmpTime = FRand();

		if (TmpTime < 0.20f)
			LastDir = -2;
		else if (TmpTime < 0.50f)
			LastDir = -1;
		else if (TmpTime < 0.80f)
			LastDir = 0;
		else
			LastDir = 1;

		LastTimedFocus = 0.4f + (0.6f * FRand());
	}
	if (LastDir == -2)
	{
		CurrentIdx = AI.GetEnemyIdx(NewEvent.EventTarget);
		if (CurrentIdx >= 0)
		{
			if (AI.EnemyInfo[CurrentIdx].bLineTrace)
			{
				SetTimedFocus(AI.EnemyInfo[CurrentIdx].LastKnownEnemyLocation, 0.25f); //look at the enemy
			}
		}
	}
	if (LastDir == -1)
		SetTimedFocus(AI.EPawn.Location + Vect(0, 0, 50.0f) + (vect(25.0f, 200.0f, 0) >> AI.EPawn.Rotation), 0.25f);
	else if (LastDir == 1)
		SetTimedFocus(AI.EPawn.Location + Vect(0, 0, 50.0f) + (vect(25.0f, -200.0f, 0) >> AI.EPawn.Rotation), 0.25f);

}

function PollingTick(float DeltaSeconds)
{
	local float DistFromCurrent, DistFromOther;
	local bool	bSeeCurrent, bSeeOther;
	local Pawn EnemyToFire;
	local vector EnemyFocus;

	bSeeCurrent = false;
	bSeeOther = false;
	DistFromCurrent = 0.0f;
	DistFromOther = 0.0f;

	TimedShoot -= DeltaSeconds;

	if (!bProne)
	{
		if (bShouldHandleOtherEnemy)
		{
			//if we are too close from other enemy
			if (VSize2D(AI.EPawn.Location - AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation) < 100.0f &&
				AI.EnemyInfo[AI.iOtherEnemy].bLineTrace)
			{
				if (SwitchWithOtherEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
				{
					ResetLatent();
					AI.SetEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn);
					return;
				}
			}


			//other enemy is visible... so time shoot
			if (AI.EnemyInfo[AI.iOtherEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE
				&& TimedShoot < 0.0f)
			{

				if (CanNPCShoot(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
					bSeeOther = true;
			}
		}

		//do we see our current enemy
		if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE &&
			TimedShoot < 0.0f)
		{
			if (CanNPCShoot(AI.EnemyInfo[AI.iEnemy].EPawn))
				bSeeCurrent = true;
		}

		if (bSeeCurrent || bSeeOther)
		{
			if (bSeeCurrent && bSeeOther)
			{
				DistFromCurrent = VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].EPawn.Location);
				DistFromOther = VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iOtherEnemy].EPawn.Location);

				//take closest
				if (DistFromCurrent < DistFromOther)
					EnemyToFire = AI.EnemyInfo[AI.iEnemy].EPawn;
				else
					EnemyToFire = AI.EnemyInfo[AI.iOtherEnemy].EPawn;
			}
			else if (bSeeCurrent)
			{
				EnemyToFire = AI.EnemyInfo[AI.iEnemy].EPawn;
				EnemyFocus = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
			}
			else
			{
				EnemyToFire = AI.EnemyInfo[AI.iOtherEnemy].EPawn;
				EnemyFocus = AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation;
			}

			ResetGoals(1, 'IDTimedShoot');
			AI.bFocusWithGun = true;

			if (NPCIsCrouched())
				GOAL_Shoot('IDTimedShoot', 20, EnemyToFire, MOVE_CrouchJog, , AI.EPawn.AWaitCrouchGU, 1.5f, EnemyFocus);
			else
				GOAL_Shoot('IDTimedShoot', 20, EnemyToFire, MOVE_StandJog, , AI.EPawn.AWaitGU, 1.5f, EnemyFocus);

			CurrentTimedShootActor = EnemyToFire;
			TimedShoot = 4.0f;
		}
	}
}

//////////////////////////////////////////////////////////////////////////////////////////
//Basic behavior
//////////////////////////////////////////////////////////////////////////////////////////
auto state s_Default
{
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
		SearchRicochetNb = 0;

		if (AI != None)
			AI.bFocusWithGun = false;

		//Check if NPC was in attack
		if (bWasAlreadyInAttack)
			SendPostAttackPatternEvent();

		//Check if NPC was in search
		else if (bWasInSearch)
			SendPostSearchPatternEvent();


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

	function Tick(float DeltaTime)
	{
		Super.Tick(DeltaTime);
		TickFlashlight(DeltaTime);
		CheckFollowerStatus();

		if (AI.GetNPCCurrentGoalID() == 'IDLookSearchFriend' && AI.EPawn.Velocity == vect(0, 0, 0))
			AI.bFocusWithGun = true;
		else
			AI.bFocusWithGun = false;
	}


CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
changed_dead_def:
	AddAndGoToNextBehavior(Revive, 'Begin', NewEvent);

CHANGED_LIGHT_SWITCHED:
	//If light off: go turn on the light
	//remove changed object from list when mission completed
	AddAndGoToNextBehavior(LightSwitched, 'Begin', NewEvent);

CHANGED_DOOR_BROKEN:
CHANGED_DOOR_OPENING:
CHANGED_LIGHT_OUT:
CHANGED_BROKEN_OBJECT:
CHANGED_BROKEN_CAMERA:
CHANGED_FLYING_OBJECT:
CHANGED_WALLMINE:
CHANGED_DOOR_OPENED:
	Jump('ChangedSearchRequest');

HEAR_WHISTLE:
	if (!bInAttack && (bWasAlreadyInAttack || Level.CurrentAlertLevel == 3) && NewEvent.EventTarget.bIsPlayerPawn)
	{
		Jump('HEAR_RICOCHET');
	}

	if (NewEvent.EventTarget != None && !NewEvent.EventTarget.bIsPlayerPawn)
	{
		if (SeenTarget(NewEvent.EventTarget))
		{
			SetStress();
			//Jump('SwitchWait');
		}
	}
HEAR_DOOR:
HEAR_OBJECT:
BACKUP_SEARCH:
INTERRUPTED_CONV:
CHANGED_FOG:
HEAR_LITTLE_VOICE:
HEAR_VOICE:
HEAR_SHOUT:
HEAR_QUIET_FOOTSTEP:
HEAR_HEAVY_FOOTSTEP:
SEE_ENEMY_BARELY:
SEE_ENEMY_SHADOW:
SEE_ENEMY_PARTIALLY:
SEE_ENEMY_MOSTLY:
	Jump('SearchRequest');

SEE_SMOKE:
	if (!bInAttack)
	{
		if (CheckAlarmSwitch(StateEvent.EventTarget, StateEvent.EventLocation, 1500.0f))
		{
			Reaction(NewEvent);
			RemoveChangedActorPLUS(NewEvent);
			SendBarkRequest(StateEvent.EventType, , , StateEvent.StressStep);

			bInSearch = true;
			StateEvent.EventType = NewEvent.EventType;
			StateEvent.iValue = SEARCH_LOCATION;
			StateEvent.EventLocationB = NewEvent.EventLocation;

			CleanUpAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', StateEvent);
		}
		else
		{
			Jump('SearchRequest');
		}
	}
	Jump('SwitchWait');


HEAR_WHISPER:
hear_whisper_def:
	if (VSize(NewEvent.EventLocation - AI.EPawn.Location) < 200.0f &&
		NPCSeePoint(NewEvent.EventLocation, NewEvent.EventTarget))
	{
		plog("EventTarget:" $ NewEvent.EventTarget $ "  KillerActor:" $ EPawn(NewEvent.EventTarget).KillerActor);

		AI.UpdateEnemyLocation(EPawn(NewEvent.EventTarget).KillerActor, false, true);

		NewEvent.EventTarget = EPawn(NewEvent.EventTarget).KillerActor;
		Jump('SeeAlert');
	}

HEAR_SCREAM:
HEAR_BIG_SHATTER:
HEAR_SMALL_SHATTER:
	NewEvent.bJogSearch = true;
	Jump('SearchRequest');

ALARM:
	if (!bInAttack)
	{
		plog("Receiving Alarm call...");
		CleanUpAndGoToNextBehavior(AlarmCall, 'Begin', NewEvent);
	}
	Jump('SwitchWait');

NPC_GRABBED:
	CleanUpAndGoToNextBehavior(StateNPCGrabbed, 'Begin', NewEvent);
	Jump('SwitchWait');

SHOT_JUST_MISSED:
HEAR_RICOCHET:
	CurrentIdx = AI.GetEnemyIdx(NewEvent.EventTarget);

	//Be sure the enemy idx is valid
	if (CurrentIdx < 0)
		Stop;

	AI.Pawn.StopAllVoicesActor(true);
	MergeAttackingGroups();
	SendBarkRequest(AI_BARK_ATT_SOLO_ALERT, , BaC_SINGLE_BARK);
	SendBarkRequest(AI_BARK_ATT_TEAM_TAKECOVER, , BaC_SINGLE_BARK);
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);

	if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 200.0f))
	{
		if (!bInAttack)
			Reaction(NewEvent);

		bInAttack = true;
		bInSearch = false;
		NewEvent.iValue = 0;
		AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
	}

	else if (CheckForStayDive(StateEvent.EventLocation) &&  MinEnemiesDist(StateEvent.EventLocation, NewEvent.iValue) > 500.0f)
	{
		StateEvent.EventTarget = NewEvent.EventTarget;
		StateEvent.EventLocationB = NewEvent.EventTarget.Location;
		CleanUpAndGoToNextBehavior(TakeCover, 'DiveCover', StateEvent);
	}
	else if (AI.EnemyInfo[CurrentIdx].bEnemyBonesSeen)
	{
		if (!bInAttack)
			Reaction(NewEvent);

		CleanUpAndGoToNextBehavior(Fire, 'SprayFire', NewEvent);
	}
	else
	{
		if (!bInAttack)
			Reaction(NewEvent);

		if (AI.AIManager.FindCoverLocked == None && !AI.bChairMode && !AI.bBedMode)
		{
			plog("Try to find fast cover...");

			bInAttack = true;
			bInSearch = false;
			FindCover(NewEvent.EventTarget, StateEvent.EventLocation);
			StateEvent.EventLocation = PollWorkData.vect;
			if (PollResult)
			{
				StateEvent.EventTarget = NewEvent.EventTarget;
				StateEvent.EventLocationB = NewEvent.EventTarget.Location;
				CleanUpAndGoToNextBehavior(TakeCover, 'FastCover', StateEvent);
			}
		}
	}

	if (!bInAttack)
		Reaction(NewEvent);

	plog("Just fire...");
	CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);

//CHANGED_GRENADE:
HEAR_GRENADE:
hear_grenade_def:
	MergeAttackingGroups();
	if (VSize(NewEvent.EventTarget.Location - AI.EPawn.Location) < 400.0f  || IsActorGoingInMyDirection(NewEvent.EventTarget))
	{
		NewEvent.EventActor = NewEvent.EventTarget.Instigator; //set the thrower
		CleanUpAndGoToNextBehavior('s_GrenadeCover', 'Begin', NewEvent);
	}

	//Set player
	NewEvent.EventTarget = NewEvent.EventTarget.Instigator;

	Jump('StartAttack');

TAKE_DAMAGE_OTHER_ENEMY:
	AI.SetEnemy(Pawn(NewEvent.EventTarget));
	Jump('take_damage_def');

HEAR_EXPLOSION:

	if (!bInAttack)
	{
		StateEvent.iValue = 800.0f;

		if (NewEvent.EventActor.IsA('EFragGrenade'))
			StateEvent.iValue = 1500.0f;
		else if (NewEvent.EventActor.IsA('EFlashGrenade'))
			StateEvent.iValue = 1000.0f;

		plog("Explosion of:" $ StateEvent.EventActor $ " Radius:" $ VSize(NewEvent.EventTarget.Location - AI.EPawn.Location) $ " Attenuation:" $ NewEvent.fValue);

		//search zone
		if (!NewEvent.EventTarget.bIsPlayerPawn || VSize(NewEvent.EventLocation - AI.EPawn.Location) > StateEvent.iValue)
		{
			NewEvent.bJogSearch = true;
			Jump('SearchRequest');
		}

		//Alert&Search zone
		if (NewEvent.fValue < 0.51f ||
			(VSize(NewEvent.EventLocation - AI.EPawn.Location) > (StateEvent.iValue / 2.0f)))
		{
			StateEvent = ResettedEvent;
			if (CheckAlarmSwitch(StateEvent.EventTarget, StateEvent.EventLocation, 1000.0f, true))
			{
				Reaction(NewEvent);

				plog("Try to reach alarm panel before looking for intruder.");
				StateEvent.iValue = SEARCH_LOCATION;
				StateEvent.EventLocationB = NewEvent.EventLocation;
				CleanUpAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', StateEvent);
			}
		}

		if (NewEvent.fValue < 0.51f && NewEvent.EventTarget.bIsPlayerPawn)
		{
			if (!bInSearch)
				CleanUpAndGoToNextBehavior(Search, 'Begin', NewEvent);
			else
			{
				NewEvent.bJogSearch = true;
				Jump('SearchRequest');
			}
		}
	}

	Reaction(NewEvent);
	bInAttack = true;
StartAttack:
HEAR_GUNFIRE:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	CurrentIdx = AI.GetEnemyIdx(NewEvent.EventTarget);
	if (AI.EnemyInfo[CurrentIdx].bEnemyBonesSeen)
	{
		if (!bInAttack)
			Reaction(NewEvent);

		CleanUpAndGoToNextBehavior(Fire, 'SprayFire', NewEvent);
	}
TAKE_DAMAGE:
take_damage_def:
	AI.Pawn.StopAllVoicesActor(true);
	DamageBark();
	MergeAttackingGroups();
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);

	if (!bInAttack)
		Reaction(NewEvent);

	bInAttack = true;
	bInSearch = false;

	if (TooMuchDamaged())
		Jump('TooMuchDamaged');
	else if (AI.AIManager.FindCoverLocked == None)
	{
		FindCover(NewEvent.EventTarget, StateEvent.EventLocation);
		StateEvent.EventLocation = PollWorkData.vect;
		if (PollResult)
		{
			StateEvent.EventTarget = NewEvent.EventTarget;
			StateEvent.EventLocationB = NewEvent.EventTarget.Location;
			CleanUpAndGoToNextBehavior(TakeCover, 'FastCover', StateEvent);
		}
	}
	else if (CheckForStayDive(StateEvent.EventLocation) &&  MinEnemiesDist(StateEvent.EventLocation, NewEvent.iValue) > 500.0f)
	{
		StateEvent.EventTarget = NewEvent.EventTarget;
		StateEvent.EventLocationB = NewEvent.EventTarget.Location;
		CleanUpAndGoToNextBehavior(TakeCover, 'DiveCover', StateEvent);
	}

	plog("Just fire...");
	CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);

SEE_OTHER_ENEMY:
	AI.UpdateEnemyLocation(Pawn(NewEvent.EventTarget), false, true);

	if (!bInAttack && NewEvent.EventTypeB >= AI_SEE_ENEMY_ALERT)
	{
		AI.SetEnemy(Pawn(NewEvent.EventTarget));
		Jump('SeeAlert');
	}
	NewEvent.EventType = NewEvent.EventTypeB;
	Jump('SearchRequest');

SEE_ENEMY_SURPRISED:
SEE_ENEMY_ALERT:
	Jump('SeeAlert');


HEAR_FRIENDLY_GUNFIRE:
BACKUP_ATTACK:
backup_attack_def:

	if (!bInAttack)
	{
		SendBarkRequest(AI_BARK_ATT_SOLO_ALERT);
		SendBarkRequest(AI_BARK_ATT_TEAM_TAKECOVER);
	}

	CurrentIdx = AI.GetEnemyIdx(NewEvent.EventTarget);

	//Be sure the enemy idx is valid
	if (CurrentIdx < 0)
	{
		plog("PROBLEM: The Enemy index is not valid!");
		Jump('Switchwait');
	}

	AI.SetEnemy(NewEvent.EventTarget, false); //set our current enemy
	bInAttack = true;
	bInSearch = false;

	Goal_Wait('IDWaitForStrategy', 10, MOVE_StandJog, AI.EnemyInfo[CurrentIdx].LastKnownEnemyLocation);

	//check if instigator of the call is in the same group
	if (AI.EPawn.GroupID !=  EAIController(NewEvent.EventActor).EPawn.GroupID)
	{
		MergeAttackingGroups();
	}

	//player close & enemy bone seen
	if ((AI.EnemyInfo[CurrentIdx].bLineTrace || AI.EnemyInfo[CurrentIdx].bEnemyBonesSeen) &&
		VSize(AI.EnemyInfo[CurrentIdx].EPawn.Location - AI.EPawn.Location) < 500.0f)
	{
		Reaction(NewEvent);
		CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);
	}

	//check for radio alarm call
	if ((!CheckEnemyGunOut() || !AI.EnemyInfo[CurrentIdx].bLineTrace) && CheckForRadioCall() &&
		VSize(NewEvent.EventTarget.Location - AI.EPawn.Location) > 500.0f)
	{
		StateEvent.iValue = 0;
		CleanUpAndGoToNextBehavior('s_RadioCall', 'begin', StateEvent);
	}

	else if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 1000.0f, true))
	{
		NewEvent.iValue = 0;
		CleanUpAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
	}

	if (AI.AIManager.FindCornerLocked == None)
	{

		//check if we can find a cover point
		CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, NewEvent.EventLocation, NewEvent.EventNormal, NewEvent.EventLocationB, NewEvent.iValueB);

		if (PollResult)
		{
			if (PathGoingThroughtLadder())
			{
				plog("Path going throught ladder...");
				if (GetAttackPoint(NewEvent.EventTarget, NewEvent.EventLocation, false, false))
				{
					plog("AttackPoint found.");
					CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', NewEvent);
				}
			}

			NewEvent.EventLocation = PollWorkDataCorner.vect;
			NewEvent.EventNormal = PollWorkDataCorner.normal;
			NewEvent.EventLocationB = PollWorkDataCorner.focus;
			NewEvent.iValueB = PollWorkDataCorner.dir;
			NewEvent.EventActor = None;

			CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', NewEvent);
		}
		else
		{
			plog("No attack corner was found after BACKUP_ATTACK");
		}
	}
	else
	{
		if (AI.AIManager.FindCoverLocked == None)
		{
			Goal_Wait('IDWait', 10, MOVE_StandJog, AI.EnemyInfo[CurrentIdx].LastKnownEnemyLocation);

			FindCover(NewEvent.EventTarget, StateEvent.EventLocation);
			StateEvent.EventLocation = PollWorkData.vect;

			if (PollResult)
			{
				StateEvent.EventTarget = NewEvent.EventTarget;
				StateEvent.EventLocationB = NewEvent.EventTarget.Location;
				CleanUpAndGoToNextBehavior(TakeCover, 'FastCover', StateEvent);
			}
		}
		else
		{
			if (CanNPCShoot())
			{
				Reaction(NewEvent);
				CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);
			}
			else
			{
				//go crouch
				Goal_Wait('IDWait', 10, MOVE_CrouchJog, AI.EnemyInfo[CurrentIdx].LastKnownEnemyLocation);


				if (GetAttackPoint(NewEvent.EventTarget, NewEvent.EventLocation, false, false))
				{
					plog("AttackPoint found.");
					CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', NewEvent);
				}


				//check if we can find a cover point
				CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, NewEvent.EventLocation, NewEvent.EventNormal, NewEvent.EventLocationB, NewEvent.iValueB);


				if (PollResult)
				{
					NewEvent.EventLocation = PollWorkDataCorner.vect;
					NewEvent.EventNormal = PollWorkDataCorner.normal;
					NewEvent.EventLocationB = PollWorkDataCorner.focus;
					NewEvent.iValueB = PollWorkDataCorner.dir;
					NewEvent.EventActor = None;

					CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', NewEvent);
				}
				else
				{
					plog("No attack corner was found after BACKUP_ATTACK");
				}
			}
		}
	}

	if (AmIAloneInTeam() && AI.EnemyInfo[CurrentIdx].EPawn.bIsPlayerPawn)
	{
		SendBarkRequest(AI_BARK_ATT_SOLO_CRY);
		CleanUpAndGoToNextBehavior(TakeCover, 'ChargeRelocate', NewEvent);
	}

	Reaction(NewEvent);
	CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);

ENEMY_DEAD:
	AI.Pawn.StopAllVoicesActor(true);

	if (AI.AIManager != None && AI.AIManager.BarkManager != None)
	{
		AI.AIManager.BarkManager.ClearBarkRequestLists();
	}

	//Send Enemy Dead bark only if we killed a player
	if (NewEvent.EventTarget != None && NewEvent.EventTarget.bIsPlayerPawn)
	{
		SendBarkRequest(NewEvent.EventType);
	}

	StopTeamAttack();
	ResetBehaviors();
	GoToNextBehavior();

STOP_ATTACK:
	if (bInAttack)
	{
		plog("Stop current attack...");
		NewEvent.EventType = AI_NONE;
		CleanUpAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
	}
	Jump('SwitchWait');


STRESSLEVEL_CHANGED:
	//show to the Enemy that your stress level change
	Jump('SearchRequest');

HELP_REQUEST:
	AddAndGoToNextBehavior('s_InitLeading', 'Begin', NewEvent);

ChangedSearchRequest:
	//Acknowledge change actor but don't remove it.
	RemoveChangedActorPLUS(NewEvent, false);
	Jump('SearchRequest');

SearchRequest:
SearchRequest_def:
	if (AI.EPawn.bIgnoreSearchRequest)
	{
		//Acknowledged the changed actor but don't remove it from the list since we're not treating it.
		if (NewEvent.bChangedActor)
		{
			AI.AIManager.ChangedActorManager.AddToAcknowledgeList(AI.EPawn, NewEvent.EventTarget);
		}

		if (NewEvent.bOrganic && NewEvent.TimeSinceLastOrganicEvent < 3.0f)
		{
			//Follow Organic events
			ResetGoals(1);
			Goal_Wait('NoSearchAllowed', 15, , NewEvent.EventLocation, 2.0f, AI.EPawn.AWaitGD, /*NewEvent.EventTarget*/, , true);
		}
		else
		{
			//Always same reaction independant of the stess level and EventType
			NewEvent.EventType	= AI_CASUAL_EVENT;
			//NewEvent.StressStep = 2;
			Reaction(NewEvent);
		}
		Jump('SwitchWait');
	}
	else
	{
		AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
	}

SeeAlert:
	SendBarkRequest(AI_BARK_ATT_SOLO_ALERT);
	SendBarkRequest(AI_BARK_ATT_TEAM_TAKECOVER);
	MergeAttackingGroups();
	Reaction(NewEvent);
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);

	if (!CheckEnemyGunOut() && CheckForRadioCall() && NewEvent.EventType != AI_SEE_ENEMY_SURPRISED &&
		VSize(NewEvent.EventTarget.Location - AI.EPawn.Location) > 500.0f)
	{
		AddAndGoToNextBehavior('s_RadioCall', 'begin', NewEvent);
	}

	else if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 200.0f))
	{
		NewEvent.iValue = 0;
		AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
	}
	CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);

TooMuchDamaged:
	//The NPC is really dammaged, he has difficulty to move and he is bleeding a lot.
	CleanUpAndGoToNextBehavior(Stay, 'BegForLife', NewEvent);

SWITCH_ALARM:
	NewEvent.iValue = 0;
	AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
	Stop;

////////////////////////////////////////////// MULTIPLE ENEMIES  ///////////////////////////////////////////////
ENEMY_CHANGED:
	if (bInAttack || NewEvent.bValue)
	{
		bInAttack = true;
		if (CheckNPCIsInLineOfFire(false))
		{
			//plog("FindCover.6");
			FindCover(NewEvent.EventTarget, StateEvent.EventLocation, true);
			StateEvent.EventLocation = PollWorkData.vect;
			if (PollResult)
			{
				StateEvent.EventTarget = NewEvent.EventTarget;
				StateEvent.EventLocationB = NewEvent.EventTarget.Location;
				CleanUpAndGoToNextBehavior(TakeCover, 'FastCover', StateEvent);
			}
		}

		// If we are already in the state, make sure we switch our context.
		if (GetStateName() == Fire)
		{
			BeginState();
			if (NeedToReload())
				HackReload(true);
		}

		CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);
	}
	Stop;

COOP_DEAD:
	//team is still attacking
	if (IsTeamInAttackMode() ||
	   (AI.AIManager.GetNPCLastZone(Pawn(NewEvent.EventTarget)) == AI.EPawn.CurrentEAIZone))
	{
		if (SwitchWithOtherEnemy(EPawn(NewEvent.EventTarget)))
		{
			//switch to another enemy
			AI.SetEnemy(Pawn(NewEvent.EventTarget));
			CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);
		}
	}
	else
	{
		//the new enemy loc was updated recently ( < 20 sec. )
		if ((Level.TimeSeconds - AI.EnemyInfo[NewEvent.iValue].LastKnownEnemyTime) < 20.0f)
		{
			if (SwitchWithOtherEnemy(EPawn(NewEvent.EventTarget)))
			{
				AI.SetEnemy(Pawn(NewEvent.EventTarget));
				CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);
			}
		}
		else
		{
			StopTeamAttack();

			//search the player
			NewEvent.EventType = AI_NONE;
			CleanUpAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
		}
	}

	StopTeamAttack();

	//search the player
	NewEvent.EventType = AI_NONE;
	CleanUpAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
	Stop;

///////////////////////////////////////////FOLLOWER & LEADER STUFF///////////////////////////////////////////////
FOLLOWER_READY:
	if (bInAttack)
	{
		Jump('SwitchWait');
	}
	else
	{
		bFollowerReady = true;
		if (bLeaderReady)
		{
			bFollowerReady = false;
			bLeaderReady = false;
			ResetGoals(1, , , true, 20);
			Jump('StartLeading');
		}
		else
			Jump('SwitchWait');
	}

StartLeading:
	CurrentStep = BackupStep;
	//plog("CurrentStep " $ CurrentStep);

	if (bRetrieveStateEvent)
		StateEvent = SaveEvent;
	else
		NewEvent = SaveEvent;

	Jump(ContinueLabel);


CheckForFollower:
	ResetGoals(1, , , true, 20);
	Jump('StuffWhenEventFromFollower');

LeaderReady:
	bLeaderReady = true;
	if (bFollowerReady)
	{
		bFollowerReady = false;
		bLeaderReady = false;
		Jump('StartLeading');
	}
	else
	{
		Goal_Wait('WaitForFollowerReadyMsg', 21, , Follower.Location);
		Jump('WaitForFollowerReadyMsg');
	}

WaitForFollowerReadyMsg:
	CurrentStep = STEP_WaitFollowerMsg;
	WaitForGoal(GOAL_Wait, , , 'WaitForFollowerReadyMsg');
	plog("################  WaitForFollowerReadyMsg  ################");
	GoToNextBehavior();

SwitchWait:
	Stop;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
}


//////////////////////////////////////////////////////////////////////////////////////////
//Alarm communication with walkie-talkie
//////////////////////////////////////////////////////////////////////////////////////////
state s_RadioCall
{
	function BeginState()
	{
		fTimeBeginState = Level.TimeSeconds;
		bReachingAlarmPanel = true;
	}

	function EndState()
	{
		bReachingAlarmPanel = false;
	}

	function Tick(float deltaSeconds)
	{
		local vector NewLoc;

		//follow organic
		if (DoOrganicFollow(NewLoc))
			AI.UpdateEnemyLocation(FollowTarget, false, true);

		//shoot the enemy while we are waiting for the explosion if we see him
		if (VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 200.0f &&
			AI.EnemyInfo[AI.iEnemy].bLineTrace)
		{
			StateEvent.EventTarget = AI.EnemyInfo[AI.iEnemy].EPawn;
			AI.Pawn.StopAllVoicesActor(true);
			AI.SetEnemy(Pawn(StateEvent.EventTarget));

			CleanUpAndGoToNextBehavior(Fire, 'Begin', StateEvent);
		}

		if (bShouldHandleOtherEnemy)
		{
			//shoot the enemy while we are waiting for the explosion if we see him
			if (VSize(AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 200.0f &&
				AI.EnemyInfo[AI.iEnemy].bLineTrace)
			{
				if (SwitchWithOtherEnemy(EPawn(StateEvent.EventTarget)))
				{
					StateEvent.EventTarget = AI.EnemyInfo[AI.iOtherEnemy].EPawn;
					AI.Pawn.StopAllVoicesActor(true);
					AI.SetEnemy(Pawn(StateEvent.EventTarget));
					CleanUpAndGoToNextBehavior(Fire, 'Begin', StateEvent);
				}
			}
		}

		//give a delay before starting the alarm
		if (!StateEvent.bValue && (Level.TimeSeconds - fTimeBeginState) > 1.5f)
		{
			StateEvent.bValue = true;
			AI.EPawn.CurrentEAIZone.StartAlarm(AI.EPawn, AI.EPawn.Location);
		}
	}

WaitCommunicate:
	WaitForGoal(GOAL_Wait, , , 'WalkieTalkieComm');
	Jump('GetBackToWork');

GetBackToWork:

	if (StateEvent.iValue == 1)
	{
		//go back in peeking OR go back in wait grenade behavior
		GotoNextBehavior();
	}
	else
	{
		StateEvent.EventTarget = AI.Enemy;
		CleanUpAndGoToNextBehavior(Fire, 'Begin', StateEvent);
	}

TAKE_DAMAGE:
TAKE_DAMAGE_OTHER_ENEMY:
	AI.Pawn.StopAllVoicesActor(true);
	AI.SetEnemy(Pawn(NewEvent.EventTarget));
	CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);

HEAR_WHISTLE:
HEAR_HEAVY_FOOTSTEP:
HEAR_QUIET_FOOTSTEP:
HEAR_OTHER_ENEMY:
	SetOrganicFollow(NewEvent.EventTarget);
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	Jump('WaitCommunicate');


HEAR_GRENADE:
	if (VSize(NewEvent.EventTarget.Location - AI.EPawn.Location) < 400.0f  || IsActorGoingInMyDirection(NewEvent.EventTarget))
	{
		//is it the same grenade we are already hiding from
		if (StateEvent.EventActor != NewEvent.EventTarget.Instigator)
		{
			NewEvent.EventActor = NewEvent.EventTarget.Instigator; //set the thrower
			CleanUpAndGoToNextBehavior('s_GrenadeCover', 'Begin', NewEvent);
		}
	}
	Jump('WaitCommunicate');

FromGrenadeCover:
	StateEvent.iValue = 1;
	Jump('SetUpRadioAnim');


FromPeek:
	StateEvent.iValue = 1;
	StateEvent.EventActor = None;
	Jump('SetUpRadioAnim');


begin:
ContinueBehavior:
	StateEvent.iValue = 0;
	StateEvent.EventActor = None;
	GOAL_Wait('BeforeWalkieTalkie', 31, , , 0.1f);
	Jump('SetUpRadioAnim');

SetUpRadioAnim:
	CurrentStep = 0;
	StateEvent.bValue = false;
	TempVectA = AI.EPawn.Location;
	TempVectA.Z += AI.EPawn.CollisionHeight / 2.0f;
	GOAL_Wait('WalkieTalkieComm', 30, , TempVectA + (vect(150.0f, -150.0f, -150.0f) >> AI.EPawn.Rotation), 3.0f, AI.EPawn.ARadioCall, , , , 'B L Upperarm');
	Jump('WaitCommunicate');
}

//////////////////////////////////////////////////////////////////////////////////////////
//Wait for grenade to explode
//////////////////////////////////////////////////////////////////////////////////////////
state s_GrenadeCover
{
	function BeginState()
	{
		bInAttack = true;
		bInSearch = false;
		bAlreadyDive = false;
		fTimeBeginState = Level.TimeSeconds;
		AI.AIManager.NPCReactingToGrenade++;
	}

	function EndState()
	{
		StateEvent.EventTarget = AI.Enemy;
		AI.AIManager.NPCReactingToGrenade--;
	}

	function Tick(float DeltaSec)
	{
		local bool bSetEnemy, bGrenadeExploded;
		local int iEnemyIdx;
		local vector NewLoc;

		bSetEnemy = false;

		bGrenadeExploded = (StateEvent.EventTarget == None || StateEvent.EventTarget.bDeleteMe);

		//follow organic
		if (DoOrganicFollow(NewLoc))
			AI.UpdateEnemyLocation(FollowTarget, false, true);


		if (CurrentStep == 1)
		{

			//check if enemies are too close from us to be prone
			if (bProne && MinEnemiesDist(AI.EPawn.Location, iEnemyIdx, false) < 500.0f)
			{
				//go back crouch
				bProne = false;
				GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);
			}


			//check radio alarm call
			if (!bProne && NextTimeA > 0.0f && (Level.TimeSeconds - NextTimeA) > 0.0f && !AI.EnemyInfo[AI.iEnemy].bLineTrace)
			{
				//we are out of explosion radius... so then check for radio call
				if (CheckForRadioCall())
				{
					AddAndGoToNextBehavior('s_RadioCall', 'FromPeek', StateEvent);
					return;
				}
			}

			//shoot the enemy while we are waiting for the explosion if we see him
			if (!bProne && AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE &&
				AI.GetNPCCurrentGoalID() != 'IDTimedShoot')
			{
				AI.bFocusWithGun = true;
				if (NPCIsCrouched())
					GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iEnemy].EPawn, MOVE_CrouchJog, , AI.EPawn.AWaitCrouchGU, 2.0f, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
				else
					GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iEnemy].EPawn, MOVE_StandJog, , AI.EPawn.AWaitGU, 2.0f, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

			}
			else if (AI.GetNPCCurrentGoalID() == 'IDTimedShoot')
			{
				UpdateGoal('IDTimedShoot', , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
			}


			//The grenade did'nt explode
			if (!bGrenadeExploded)
			{
				//the grenade has no speed & the NPC is not in explosion range
				if (StateEvent.EventTarget.Velocity == vect(0, 0, 0))
				{
					if (bProne && VSize(AI.EPawn.Location - StateEvent.EventTarget.Location) > 400.0f)
					{
						bSetEnemy = true;
					}
				}

				if (!bProne && VSize2D(StateEvent.EventTarget.Velocity) < 300.0f)
				{
					if (!bCheckingCover)
					{
						if (!StateEvent.bValue)
						{
							EventJump('FindCover');
							return;
						}

						else if (Level.TimeSeconds - LastTimeCoverFound > 0.5f &&
							NPCSeePoint(StateEvent.EventTarget.Location, StateEvent.EventTarget))
						{
							EventJump('FindCover');
							return;
						}
					}
				}

			}

			//check if the grenade explode OR we should stand up and attack
			if (bGrenadeExploded)
			{
				bSetEnemy = true;
			}
			else
			{
				//we already ran for cover
				if (StateEvent.bValue && AI.GetNPCCurrentGoalID() == 'IDWaitExplosion')
				{
					//Are we still inside grenade explosion radius
					if (VSize(AI.EPawn.Location - StateEvent.EventTarget.Location) < 400.0f &&
						NPCSeePoint(StateEvent.EventTarget.Location, StateEvent.EventTarget))
					{
						//dive?
						if (CheckForGrenadeDive(StateEvent.EventTarget, StateEvent.EventLocationB, StateEvent.iValue, bAlreadyDive))
						{
							if (StateEvent.iValue == 1)
							{
								StateEvent.EventLocation = StateEvent.EventLocationB;
								EventJump('GoCover');
							}
							else
								EventJump('Dive');

							return;
						}
					}
				}
			}
		}
		else
		{
			if (CurrentStep == 2)
			{
				if (VSize2D(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 250.0f &&
					AI.EnemyInfo[AI.iEnemy].bLineTrace)
				{
					plog("Enemy is really close so I fire him!!!");
					EventJump('SetEnemy');
					return;
				}
			}

			if (bGrenadeExploded)
			{
				bSetEnemy = true;
			}
		}


		if (bSetEnemy)
		{
			if (bProne)
			{
				bProne = false;
				GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);
			}
			EventJump('SetEnemy');
			return;
		}
	}

FindCover:
	bCheckingCover = true;
	FindCover(StateEvent.EventTarget, StateEvent.EventLocation, false);
	StateEvent.EventLocation = PollWorkData.vect;
	StateEvent.bValue = true;
	bCheckingCover = false;

	//put a delay to try again
	LastTimeCoverFound = Level.TimeSeconds;

	//do not take useless cover if NPC is already out of range
	if (VSize2D(AI.EPawn.Location - StateEvent.EventTarget.Location) < 450.0f)
	{
		if (PollResult)
		{
			CoverLocation = StateEvent.EventLocation; //reserve location

			if ((Level.TimeSeconds - fTimeBeginState) < LookUpTime)
			{
				bPolling = true;
				Sleep(LookUpTime - (Level.TimeSeconds - fTimeBeginState));
				bPolling = false;
			}

			Jump('GoCover');
		}

	}
	else
	{
		plog("NPC is already out of range for the grenade.");
	}

	Jump('WaitExplosion');

GoCover:
	bProne = false;
	CurrentStep = 2;
	ResetGoals(1);
	Goal_MoveTo('IDGrenadeRun', 10, StateEvent.EventLocation, MOVE_CombatFastJog);
	Jump('WaitCoverRun');

WaitCoverRun:
	WaitForGoal(GOAL_MoveTo);
	NextTimeA = Level.TimeSeconds + 0.3f;
	Jump('SetNormalWaitExplo');

SetEnemy:
	//set enemy
	StateEvent.EventTarget = StateEvent.EventActor;
	AI.SetEnemy(StateEvent.EventTarget);

	//force update location
	//AI.UpdateEnemyLocation(StateEvent.EventTarget, false, true);

	CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);


WaitDive:
	WaitForGoal(GOAL_Anim, , , 'IDTransition', , 'IDTransGrenadeDive');

	//go back crouch
	bProne = false;
	GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);

SetWaitExplo:
	CurrentStep = 1;
	Goal_Wait('IDWaitExplosion', 10, MOVE_CrouchWalk, StateEvent.EventActor.Location, , AI.EPawn.ADivePrGDNt);
	Jump('WaitExplosion');

SetNormalWaitExplo:
	CurrentStep = 1;
	UnLockDoor();
	Goal_Wait('IDWaitExplosion', 10, MOVE_CrouchWalk, StateEvent.EventActor.Location);
	Jump('WaitExplosion');

WaitExplosion:
	WaitForGoal(GOAL_Wait);

begforlife:
	//There is no way to dive

Dive:
	bProne = true;
	CurrentStep = 3;
	bAlreadyDive = true;
	GOAL_Anim('IDTransition', 'IDTransGrenadeDive', 30, AI.EPawn.ADiveStGDBF, MOVE_StandJog, , StateEvent.EventLocationB, , , , , , , , true); //rootmotion
	Jump('WaitDive');

HEAR_EXPLOSION:
	if (!bProne)
	{
		ResetGoals(1);
		Reaction(NewEvent);
	}
	Jump('SetEnemy');

SEE_ENEMY_SURPRISED:
	if (CurrentStep == 2)
	{
		ResetGoals(1);
		Jump('SetEnemy');
	}

HEAR_WHISTLE:
HEAR_HEAVY_FOOTSTEP:
HEAR_QUIET_FOOTSTEP:
HEAR_OTHER_ENEMY:
	SetOrganicFollow(NewEvent.EventTarget);
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	Jump('SwitchWait');

HEAR_GRENADE:
	//Our current grenade already exploded?
	if (StateEvent.EventTarget == None || StateEvent.EventTarget.bDeleteMe)
	{
		Jump('begin');
	}
	Jump('SwitchWait');


DoGrenadeDive:

	ResetGoals(1);
	if (StateEvent.iValue == 1)
	{
		StateEvent.EventLocation = StateEvent.EventLocationB;
		Jump('GoCover');
	}
	else
		Jump('Dive');


SwitchWait:
	Switch (CurrentStep)
	{
		case 0:
			Jump('DoGrenadeDive');
			break;
		case 1:
			Jump('WaitExplosion');
			break;
		case 2:
			Jump('WaitCoverRun');
			break;
		case 3:
			Jump('WaitDive');
			break;
	}

ContinueBehavior:
begin:
	CurrentStep = 0;
	ResetGoals(1);
	LastTimeCoverFound = 0.0f;
	NextTimeA = -1.0f;

	if (!(AI.bBedMode || AI.bChairMode))
	{
		Goal_Anim('ReactToGrenade', , 11, AI.EPawn.AReactGrenade);
		LookUpTime = 1.0f / AI.AIManager.NPCReactingToGrenade;
	}

	AI.SetEnemy(StateEvent.EventActor);

	//force update location
	AI.UpdateEnemyLocation(StateEvent.EventActor, false, true);

	//dive?
	if ((FRand() <= AI.EPawn.fFragPercentageReaction) &&
		CheckForGrenadeDive(StateEvent.EventTarget, StateEvent.EventLocationB, StateEvent.iValue))
	{
		plog("Prepare to dive!");
		Sleep(LookUpTime);
		Jump('DoGrenadeDive');
	}
	else
	{
		plog("No dive found for grenade reaction...");
		Jump('SetNormalWaitExplo');
	}
}

//////////////////////////////////////////////////////////////////////////////////////////
//ReachAlarmSwitch behavior (Reach an Alarm Switch near US)
//////////////////////////////////////////////////////////////////////////////////////////
state s_ReachAlarmSwitchB extends s_ReachAlarmSwitch
{

	function PollingTick(float DeltaSeconds)
	{
		local vector NewLoc;

		//follow organic
		if (DoOrganicFollow(NewLoc) && bInAttack)
			AI.UpdateEnemyLocation(FollowTarget, false, true);

		if ((VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EnemyInfo[AI.iEnemy].EPawn.Location) < 150.0f) &&
			(AI.EnemyInfo[AI.iEnemy].bLineTrace || AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen))
		{
			if (VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 350.0f)
			{
				StateEvent.EventTarget = AI.EnemyInfo[AI.iEnemy].EPawn;
				CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
				return;
			}

			ProcessTimedShoot();
		}
	}

AfterInteract:

	StateEvent.bFinished = true;
	StateEvent.EventTarget = AI.EnemyInfo[AI.iEnemy].EPawn;

	if (StateEvent.iValue == 911)
	{
		//alarm switch was pushed ... so go back to previous behavior
		GoToNextBehavior();
	}
	if (StateEvent.iValue == SEARCH_ENEMY)
	{
		//search the player
		NewEvent.EventType = AI_NONE;
		AddAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
	}
	else
	{
		//Do I see Enemy? || Am I in the same choke zone?
		if ((StateEvent.iValue != SEARCH_RANDOM) &&
			NPCSeeEnemy() || CheckIfInSameTeamChokeZone(, AI.AIManager.GetNPCLastKnownLoc(AI.Enemy)) || IsTeamInAttackMode())
		{
			//goal wait
			Goal_Wait('Wait', 20, , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

			//Check if we see the enemy
			if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
			{
				//Timed Normal Shoot
				AI.bFocusWithGun = true;
				GOAL_Shoot('IDTimedShoot', 20, AI.Enemy, , , AI.EPawn.AWaitGU, 5.0f, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
			}
			else
			{
				if (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen && CheckSpaceForSpray(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
				{
					AI.bFocusWithGun = true;
					GOAL_Shoot('IDShoot', 20, AI.Enemy, , , AI.EPawn.ASprayFire, 5.0f, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true);
				}

			}

			TimeBeginWait = Level.TimeSeconds;

			//Take cover
			CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB);


			//Block event execution
			bPolling = true;
			Sleep(FMin(1.5f, Level.TimeSeconds - (TimeBeginWait + 1.5f)));
			bPolling = false;

			if (PollResult)
			{
				if (PathGoingThroughtLadder())
				{
					plog("Path going throught ladder...");
					if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, false, false))
					{
						plog("AttackPoint found.");
						CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
					}
				}

				StateEvent.EventLocation = PollWorkDataCorner.vect;
				StateEvent.EventNormal = PollWorkDataCorner.normal;
				StateEvent.EventLocationB = PollWorkDataCorner.focus;
				StateEvent.iValueB = PollWorkDataCorner.dir;
				StateEvent.EventActor = None;

				CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
			}
			else
				CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
		}

		else
		{
			if (StateEvent.iValue == SEARCH_LOCATION)
			{
				NewEvent.EventType = StateEvent.EventType; //No reaction
				NewEvent.EventLocation = StateEvent.EventLocationB;
				AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
			}
			else
			{
				//Go search
				NewEvent.EventType = AI_NONE; //No reaction
				NewEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
				AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
			}
		}
	}
}


//////////////////////////////////////////////////////////////////////////////////////////
//When a Soldier respond to an alarm
//////////////////////////////////////////////////////////////////////////////////////////
state s_AlarmCall extends s_Default
{
	function PollingTick(float DeltaSeconds)
	{
		if (TestIfImTooCloseFromDangerSource())
		{
			EventJump('FireAtEnemy');
			return;
		}
	}

	function bool TestIfImTooCloseFromDangerSource()
	{
		if (vsize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 500.0f &&
			AI.EnemyInfo[AI.iEnemy].bLineTrace &&
			AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
		{
			return true;
		}
		else
		{
			return false;
		}
	}


	function BeginState()
	{
		LastLookAtTime = Level.TimeSeconds + 2;
		if (!bInAttack)
			bInSearch = true;
	}


	function Tick(float DeltaTime)
	{
		local int	TeamId;
		local bool	bResponsive;
		local int	iEnemyIdx;

		bResponsive = false;

		//check if we have a caller
		if (StateEvent.EventTarget != None && StateEvent.EventTarget.bIsNPCPawn)
		{
			TeamId = EAIPawn(StateEvent.EventTarget).GroupID;

			//check if the calling group is responsive
			if ((EAIPawn(StateEvent.EventTarget).CurrentEAIZone == AI.EPawn.CurrentEAIZone) &&
			  CheckIfTeamIsResponsive(EPawn(StateEvent.EventTarget)) &&
			  CheckIfTeamIsInAttack(EPawn(StateEvent.EventTarget)))
			{
				bResponsive = true;

				//update our lastknownEnemylocation
				AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation	= AI.AIManager.GetNPCLastKnownLoc(AI.Enemy);

				UpdateGoal('AlarmRun', , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

				//check if we are in a same choke zone  of a calling member
				if (CheckIfInSameTeamChokeZone(EPawn(StateEvent.EventTarget)) && !bCheckingCover)
				{
					bInAttack = true;
					bInSearch = false;
					MergeAttackingGroups();
					EventJump('EnterCombat');
					return;
				}

			}
			else
			{
				//go now to EventLocation
				UpdateGoal('AlarmRun', , StateEvent.EventLocation);
			}
		}

		if (!bResponsive)
		{
			bInAttack = false;

			//check if we have eye contact with destination
			if (CheckIfInSameTeamChokeZone(, StateEvent.EventLocation) && SameNPCPortalZone(StateEvent.EventLocation) &&
			   VSize(StateEvent.EventLocation - AI.EPawn.Location) < 800.0f &&
			   NPCSeePoint(StateEvent.EventLocation, StateEvent.EventTarget, , true))
			{
				EventJump('EyeContact');
				return;
			}
		}

		// If the enemy is around us and visible, take a look in his direction.
		if (LastLookAtTime < Level.TimeSeconds)
		{
			LastLookAtTime = Level.TimeSeconds + 2;
			if (MinEnemiesDist(AI.EPawn.Location, iEnemyIdx) < 700.0f)
			{
				if (AI.EnemyInfo[iEnemyIdx].EPawn.LuminosityFactor > Level.Game.VisBarelyThreshold)
				{
					if ((Normal(AI.EnemyInfo[iEnemyIdx].EPawn.Location - AI.EPawn.Location) dot Vector(AI.EPawn.Rotation)) > 0.34f)
						SetTimedFocus(AI.EnemyInfo[iEnemyIdx].EPawn.Location, 1.0f);
				}
			}
		}

		if (TestIfImTooCloseFromDangerSource())
		{
			EventJump('FireAtEnemy');
			return;
		}
	}

SEE_ENEMY_BARELY:
SEE_ENEMY_PARTIALLY:
SEE_ENEMY_MOSTLY:
	if (!bInAttack)
		AddAndGoToNextBehavior(Search, 'Begin', NewEvent);
	Jump('WaitMove');

CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
	if (!bInAttack)
		AddAndGoToNextBehavior(Revive, 'Begin', NewEvent);
	Jump('WaitMove');

SearchRequest:
WaitMove:
	WaitForGoal(GOAL_MoveTo, , , 'AlarmRun');
	Jump('AfterMove');

EyeContact:
	//Reset move_to & go after move
	ResetGoals(1);


AfterMove:
	NewEvent.EventType = AI_REACHED_ALARMCALL;
	BroadcastEventToGroup(NewEvent);

REACHED_ALARMCALL:
	//search around
	NewEvent.EventType = AI_NONE;
	NewEvent.EventTypeB = AI_REACHED_ALARMCALL;
	CleanUpAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);

FireAtEnemy:
	NewEvent.EventTarget = AI.EnemyInfo[AI.iEnemy].EPawn;
	NewEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].EPawn.Location;

SEE_ENEMY_SURPRISED:
	CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', NewEvent);

SeeAlert:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);

	//find nearest corner OR Fire
	bCheckingCover = true;
	CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB);
	bCheckingCover = false;

	//merge groups
	if (StateEvent.EventTarget != None && StateEvent.EventTarget.bIsNPCPawn)
	{
		//AI.EPawn.GroupID = EAIPawn(StateEvent.EventTarget).GroupID;
		MergeAttackingGroups();
	}

	StateEvent.EventTarget = AI.Enemy;

	if (PollResult)
	{
		if (PathGoingThroughtLadder())
		{
			plog("Path going throught ladder...");
			if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, false, false))
			{
				plog("AttackPoint found.");
				CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
			}
		}

		StateEvent.EventLocation = PollWorkDataCorner.vect;
		StateEvent.EventNormal = PollWorkDataCorner.normal;
		StateEvent.EventLocationB = PollWorkDataCorner.focus;
		StateEvent.iValueB = PollWorkDataCorner.dir;
		StateEvent.EventActor = None;

		CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
	}
	else
	{
		CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);
	}

EnterCombat:
	//find nearest corner OR Continue moving
	bCheckingCover = true;
	CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB);
	bCheckingCover = false;

	if (PollResult)
	{
		if (PathGoingThroughtLadder())
		{
			plog("Path going throught ladder...");
			if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, false, false))
			{
				plog("AttackPoint found.");
				CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
			}
		}

		StateEvent.EventLocation = PollWorkDataCorner.vect;
		StateEvent.EventNormal = PollWorkDataCorner.normal;
		StateEvent.EventLocationB = PollWorkDataCorner.focus;
		StateEvent.iValueB = PollWorkDataCorner.dir;
		StateEvent.EventActor = None;
		StateEvent.EventTarget = AI.Enemy;
		CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
	}

	Jump('WaitMove');

ContinueBehavior:
	//check if we see our destination
	if (NPCSeePoint(StateEvent.EventLocation, StateEvent.EventTarget))
	{
		EventJump('EyeContact');
	}
	Goal_MoveTo('AlarmRun', 10, StateEvent.EventLocation, MOVE_StandJog);
	Jump('WaitMove');

begin:
	plog("Begin alarm call state");

	ResetGoals(1);

	////////////////////////////////////////////////////////////////////////////
	//TODO: Check if Alarm call location is reachable

	//////////////////////////////////////////////////////////////////////
	//Broadcast alarm to other members of the group
	if (StateEvent.EventActor == None)
	{
		StateEvent.EventActor = AI;
		BroadcastEventToGroup(StateEvent);
	}

	//check if we have a caller
	if (StateEvent.EventTarget != None)
	{
		//go to lastknownEnemyLocation of the Manager
		Goal_MoveTo('AlarmRun', 10, AI.AIManager.GetNPCLastKnownLoc(AI.Enemy), MOVE_StandJog);
	}
	else
	{
		//go to EventLocation
		Goal_MoveTo('AlarmRun', 10, StateEvent.EventLocation, MOVE_StandJog);
	}
	Jump('WaitMove');

}



//////////////////////////////////////////////////////////////////////////////////////////
//Search behavior (search events)
//////////////////////////////////////////////////////////////////////////////////////////
state s_SearchB extends s_Search
{
	function PollingTick(float DeltaSeconds)
	{
		if (IsEnemyInMyFaceWhileThinking())
		{
			CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
			return;
		}

		Super.PollingTick(DeltaSeconds);
	}

	function BeginState()
	{
		AI.bFocusWithGun = false;
		Super.BeginState();
	}

	function ResetStateVariables()
	{
		bFastApproach = false;
		Super.ResetStateVariables();
	}

	function EAIController.eOpenDoorType GetOpenDoorType(INT iOutroZone)
	{
		plog("Stressed:" $ IsStressed() $ " HandItem:" $ AI.EPawn.HandItem $ " Follower:" $ Follower $ " Outro:" $ iOutroZone $ " StateEvent.Zone:" $ StateEvent.Zone);

		if (IsStressed() && Follower == None && ShouldIKick(iOutroZone))
			return ODT_Kick;

		//No gun in hand i.e 1-handed
		if (AI.EPawn.HandItem != AI.EPawn.CurrentWeapon)
			return ODT_Normal;

		if (StateEvent.Zone == iOutroZone)
		{
			if (Follower == None || Follower.AI.Pattern.bIsCivilian)
				return ODT_Cautious;
			else
				return ODT_Side;
		}
		//always ODT_Side when with a follower ? For now yes so that we see it more often.
		if (Follower != None && !Follower.AI.Pattern.bIsCivilian)
			return ODT_Side;

		if (Follower == None && AI.EPawn.HandItem == AI.EPawn.CurrentWeapon)
			return ODT_Cautious;

		return ODT_Normal;
	}

	function Tick(float DeltaTime)
	{
		local int Dir;
		local float ReachDist;
		local vector NearestCornerLoc, LookDir;

		//we see moving shadows and we have seen the enemy before
		if (AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation != vect(0, 0, 0) &&
			AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE && AI.EnemyInfo[AI.iEnemy].LastKnownEnemyTime > 0
			&& AI.TimePlayerFirstSeen > 0.0f && !AI.EnemyInfo[AI.iEnemy].EPawn.bIsStealth &&
			VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 600.0f)
		{
			NewEvent.EventTarget	= AI.EnemyInfo[AI.iEnemy].EPawn;
			NewEvent.EventLocation	= AI.EnemyInfo[AI.iEnemy].EPawn.Location;

			EventJump('SeeAlert');
			return;
		}

		//Check if Jogging to search location
		/*if (bFastApproach)
		{
			DetectCorners(StateEvent.EventLocationB, StateEvent.EventLocation, NearestCornerLoc, Dir, LookDir, ReachDist);

			//slow down when approaching
		    if (NearestCornerLoc != vect(0, 0, 0) &&	ReachDist < 120.0f)
				UpdateGoal('IDSearch', MOVE_CrouchWalk);
			else if (NearestCornerLoc != vect(0, 0, 0) &&	ReachDist < 200.0f)
				UpdateGoal('IDSearch', MOVE_CrouchJog);

			if (LookDir != vect(0, 0, 0))
			{
				SetTimedFocus(LookDir, 0.8f);
				LastTimedFocus = 1.0f;
			}
			else
			{
				//slow down when near location
				if (VSize(StateEvent.EventLocationB - AI.EPawn.Location) < 300.0f)
					UpdateGoal('IDSearch', MOVE_StandWalk);
				else
					SetRandomTimedFocus(DeltaTime);
			}

			Super.Tick(DeltaTime);
		}*/


		//Detect corners in Nav Mesh geometry
		else if (!bHasFlareInHand && !StateEvent.bFollowSearch && (Level.TimeSeconds - LastSearchWait) > 8.0f)
		{
			/*DetectCorners(StateEvent.EventLocationB, StateEvent.EventLocation, NearestCornerLoc, Dir, LookDir, ReachDist);

			//stop when at the corner
			if (LookDir != vect(0, 0, 0))
			{
				Goal_Wait('IDWaitCornerBegin', 18, MOVE_CrouchWalk, LookDir, 1.5f, 'WalkStGUFd2');
				switch (Dir)
				{
				//left
				case 0:
					Goal_Anim('LookTrIn', 17, 'PeekCrTrLt2', MOVE_CrouchWalk);
					Goal_Wait('IDWaitCornerL', 16, MOVE_CrouchWalk, , 1.5f, 'WaitCrAlLt2', , 2);
					Goal_Anim('LookTrOut', 15, 'PeekCrTrLt2', MOVE_CrouchWalk, , , true);
					break;
				//Right
				case 1:
					Goal_Anim('LookTrIn', 17, 'PeekCrTrRt2', MOVE_CrouchWalk,);
					Goal_Wait('IDWaitCornerR', 16, MOVE_CrouchWalk, , 1.5f, 'WaitCrAlRt2', , 2);
					Goal_Anim('LookTrOut', 15, 'PeekCrTrRt2', MOVE_CrouchWalk, , , true);
					break;
				}
				Goal_Wait('IDWaitCornerEnd', 14, MOVE_CrouchWalk, LookDir, 2.0f, 'WalkStGUFd2');
				LastSearchWait = Level.TimeSeconds;
			}


			//slow down when approaching
			else if (NearestCornerLoc != vect(0, 0, 0) &&	ReachDist < 180.0f)
			{
				//plog("Approaching a corner - So I go CrouchWalk - Loc:" $ NearestCornerLoc $ " Dist:" $ ReachDist);
				UpdateGoal('IDSearch', MOVE_CrouchWalk);
			}
			else
			{
				UpdateGoal('IDSearch', MOVE_StandWalk);
				Super.Tick(DeltaTime);
			}*/
			if (CurrentStep == 0 || CurrentStep == 16)
			{
				if (bUseFlareOnce || (!bUseFlareOnce && GetFlare() == None))
					TickFlashlight(DeltaTime);
			}

			if (!StateEvent.bJogSearch)
				UpdateGoal('IDSearch', MOVE_StandWalkSearch);

			Super.Tick(DeltaTime);
		}


		//Base Pattern Tick
		else
		{
			if (CurrentStep == 0 || CurrentStep == 16)
			{
				if (bUseFlareOnce || (!bUseFlareOnce && GetFlare() == None))
					TickFlashlight(DeltaTime);
			}

			if (!StateEvent.bJogSearch)
				UpdateGoal('IDSearch', MOVE_StandWalkSearch);

			Super.Tick(DeltaTime);
		}
	}

NEED_RELOAD:
	HackReload();
	Jump('SwitchWait');

SeeAlert:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', NewEvent);

HEAR_WHISTLE:
	//Was in Attack OR base Alert?
	if (!bInAttack && (bWasAlreadyInAttack || Level.CurrentAlertLevel == 3) && NewEvent.EventTarget.bIsPlayerPawn)
	{
		Jump('HEAR_RICOCHET');
	}

	if (NewEvent.EventTarget != None && !NewEvent.EventTarget.bIsPlayerPawn)
	{
		if (SeenTarget(NewEvent.EventTarget))
		{
			//Jump('SwitchWait');
			SetStress();
			Jump('SearchRequest');
		}
	}
HEAR_QUIET_FOOTSTEP:
HEAR_HEAVY_FOOTSTEP:
	SetOrganicFollow(NewEvent.EventTarget);
	Jump('SearchRequest');

	//if (bFastApproach)
	//{
	//	UpdateGoal('IDSearch', , AI.Enemy.Location);
	//}
	//else
	//{
	//	Jump('SearchRequest');
	//}


FastApproach:
	ResetStateVariables();
	bFastApproach = true;
	StateEvent.bJogSearch = true;
	bJogSearch = true;
	bShouldMakeReaction = false;
	Jump('PostBegin');

FastCrouchApproach:
	ResetStateVariables();
	bFastApproach = true;
	StateEvent.bJogSearch = true;
	bJogSearch = true;
	bCrouchSearch = true;
	bShouldMakeReaction = false;
	Jump('PostBegin');

}

function PartnerJump(Name LabelName);

//////////////////////////////////////////////////////////////////////////////////////////
//Change Navigation surface in attack
//////////////////////////////////////////////////////////////////////////////////////////
state s_Retreat
{
	function EndState()
	{
		//always use saveevent in endstate
		if (SaveEvent.bFinished)
		{
			SetCoverLocation(false);
			CoverLocation = vect(0, 0, 0);
		}
	}

	function Tick(float Delta)
	{
	}

WaitMove:
	WaitForGoal(GOAL_MoveTo, , , 'IDRetreat');
	CleanUpAndGoToNextBehavior(PeekFire, 'begin', StateEvent);
	Stop;


ContinueBehavior:
Begin:
	plog("--- Begin Retreat ---");
	ResetGoals(1);
	PeekCorner = TempCorner;
	CoverLocation = StateEvent.EventLocation;
	Goal_MoveTo('IDRetreat', 10, StateEvent.EventLocation, MOVE_CombatFastJog);
	Jump('WaitMove');

}





//////////////////////////////////////////////////////////////////////////////////////////
//Take cover then organize attack
//////////////////////////////////////////////////////////////////////////////////////////
state s_TakeCoverB extends s_TakeCover
{
	function ResetStateVariables()
	{
		bPeekCover = false;
		bFireRelocate = false;
		bChargeRelocate = false;
		bChoke = false;
		DelayBeforeFaceToFace = 0.0f;
		TimedShoot = 1.5f;
		DelaySinceRelocate = 0.0f;
		bCheckingCover = false;
		bMoveAndShoot = false;
		bFaceBack = false;
		//bProne = false;
		bTookDamage = false;
		bShotMissed = false;
		bFinalApproach = false;
		bBackShoot = false;
		bUseMachinery = false;
		AI.bFocusWithGun = false;
		bCanRun = true;
		TimeInTargetView = 0.0f;
		bAttackPoint = false;
		Super.ResetStateVariables();
	}

	function BeginState()
	{
		bInAttack = true;
		bInSearch = false;
		CurrentStep = 0;

		if (bNeedReload)
		{
			HackReload();
		}

		fStateBeginTime = Level.TimeSeconds;
		ResetGoals(1, , false);
		SendPreAttackPatternEvent();
		Super.BeginState();
	}

	function EndState()
	{
		//always use saveevent in endstate
		if (SaveEvent.bFinished)
		{
			if (bPeekCover)
				SetCoverFireMode(false);

			AI.bFocusWithGun = false;
			bLookAfter = false;

			CriticalCorner = -1;
			ResetStateVariables();
			Super.EndState();
		}
	}

	function EAIController.eOpenDoorType GetOpenDoorType(INT iOutroZone)
	{
		if (bPeekCover || bFinalApproach || bFireRelocate || bChargeRelocate)
		{
			return ODT_Kick;
		}
		return ODT_Normal;
	}

	event bool ReflexCallBack(EAIEvent Event)
	{
		if (bPolling)
		{
			if (Event.EventType == AI_HEAR_OBJECT)
			{
				if (AI.GetNPCCurrentGoalID() == 'IDAfterFastCover')
				{
					Reaction(Event);
					return true;
				}
			}
		}

		return false;
	}


	//while polling
	function PollingTick(float DeltaSeconds)
	{
		local float DiffDist;
		local vector NewLoc;
		local int iEnemyIdx;

		//follow organic
		if (DoOrganicFollow(NewLoc))
			AI.UpdateEnemyLocation(FollowTarget, false, true);


		CheckIfEnemyMoving();

		if (NeedToReload())
		{
			HackReload();
		}

		//check if someone is going for final approach during our run
		if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None)
		{
			if (CurrentStep == 0)
			{
				if (GetFinalApproachDiffDist(AI.AIManager.GetFinalApproachNPC(AI.Enemy), DiffDist))
				{
					//check the leader in approach
					if (DiffDist < 0.0f)
					{
						plog("Join Final Approach!");
						EventJump('FinalApproach');
						return;
					}
				}
			}
		}

		if (bShouldHandleOtherEnemy)
		{
			//the other enemy is aiming us
			if (CheckNPCIsInLineOfFire(false, AI.EnemyInfo[AI.iOtherEnemy].EPawn))
			{
				ResetGoals(1, 'IDTimedShoot');
				TimedShoot = 5.0f;
			}
		}

		//the current enemy is aiming us
		if (CheckNPCIsInLineOfFire(false, AI.EnemyInfo[AI.iEnemy].EPawn))
		{
			ResetGoals(1, 'IDTimedShoot');
			TimedShoot = 5.0f;
		}

		//NPC is looking looking for nearest corner
		if (AI.GetNPCCurrentGoalID() == 'IDAfterFastCover')
		{
			UpdateGoal('IDAfterFastCover', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

			if (CheckNPCIsInLineOfFire(false))
			{
				plog("We are looking for nearest corner, but we are in line of fire");
				CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
			}

			if (MinEnemiesDist(AI.EPawn.Location, iEnemyIdx, true) < 300.0f)
			{
				if (AI.EnemyInfo[iEnemyIdx].bLineTrace || AI.EnemyInfo[iEnemyIdx].bEnemyBonesSeen)
				{
					plog("Enemy is close while IDAfterFastCover...");
					StateEvent.EventTarget = AI.EnemyInfo[iEnemyIdx].EPawn;
					CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
				}
			}

			ProcessTimedShoot();
		}

		Global.PollingTick(DeltaSeconds);
	}


	function Tick(float DeltaTime)
	{
		local float Dist, DistToCover, DiffDist;
		local int bFwd, NoGround, iEnemyIdx;
		local vector Focus, Dir, NewFocus, FocusPoint;
		local bool bIntarget, bEnemyInFOV, bSeeAlert, bGunOut, bCurIsCover, bTeamFighting, bCanShoot;
		local vector NewLoc;

		//follow organic
		if (DoOrganicFollow(NewLoc))
			AI.UpdateEnemyLocation(FollowTarget, false, true);

		if (AI.EPawn.Flashlight != None && AI.EPawn.Flashlight.bHidden == false)
			TickFlashlight(DeltaTime, true, true);

		DelayBeforeFaceToFace += DeltaTime;
		TimedMove -= DeltaTime;
		CheckIfEnemyMoving();

		if (!bProne)
			TimedShoot -= DeltaTime;

		if (NeedToReload())
			HackReload();

		//while waiting for corner
		if (AI.GetNPCCurrentGoalID() == 'IDAfterFastCover')
		{
			UpdateGoal('IDAfterFastCover', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
		}
		else
		{
			//not diving
			if (CurrentStep != 1 && !bFinalApproach)
			{
				//waiting to get throught door
				if (AI.IsWaitingForDoor())
				{
					UpdateGoal('IDCover', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

					if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE
						&& TimedShoot < 0.0f)
					{
						plog("I see enemy while waiting at the door");
						TimedShoot = 2.0f;
						NewEvent.EventTarget = AI.Enemy;
						EventJump('GOTimedShoot');
						return;
					}
				}
			}
		}




		if (bShouldHandleOtherEnemy)
		{
			//if we are too close from other enemy
			if (VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation) < 100.0f)
			{
				if (SwitchWithOtherEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
				{
					AI.SetEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn);
				}
			}

			//the other enemy is aiming us
			if (CheckNPCIsInLineOfFire(false, AI.EnemyInfo[AI.iOtherEnemy].EPawn))
			{
				ResetGoals(1, 'IDTimedShoot');
				TimedShoot = 3.0f;
			}
		}


		//check if we have to get out from wait final approach
		if (CurrentStep == 2)
		{
			//update focus
			if (AI.EnemyInfo[AI.iEnemy].bLineTrace || AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
			{
				UpdateGoal('IDAfterFinal', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
			}

			if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) == None)
			{
				plog("Stop final approach during IDAfterFinal");
				EventJump('STOP_FINAL');
				return;
			}

			else if (TeamSeeEnemy() || TeamIsAlreadyFighting())
			{
				plog("Team Sees Enemy ... No longer IDAfterFinal");
				CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
				return;
			}

			else if (IsTeamInDanger(, true) || IsTeamInDanger(true, true))
			{
				if (AI.GetNPCCurrentGoalID() != 'IDTimedShoot')
				{
					if (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen && AI.EnemyInfo[AI.iEnemy].bLineTrace)
						EventJump('GOTimedShoot');
				}
				else
				{
					if (ShouldForceFire())
						UpdateGoal('IDTimedShoot', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true);
					else
						UpdateGoal('IDTimedShoot', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, false);
				}
			}
		}


		/////////////////////////////////////////////////////////////////
		// Final approach
		if (bFinalApproach && !bFastCover && !bPeekCover)
		{
			AI.bFocusWithGun = true;
			UpdateFinalApproachPath();

			bTeamFighting = TeamIsAlreadyFighting();

			//update state variable
			StateEvent.EventLocation = GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
			UpdateGoal('IDCover', , StateEvent.EventLocation, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);


			//check if final approach destination changed too much
			/*if (VSize(StateEvent.EventLocation - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) > 500.0f)
			{
				plog("Final approach destination changed too much!");
				CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
				return;
			}*/


			UpdateGoal('IDCover', MOVE_CombatFinalApproach);
			AI.EPawn.TargetMult = 0.5f;
			ShootMoveTo(false);

			if (IsTeamInDanger(, true) || IsTeamInDanger(true, true) || bTeamFighting || TimeSinceTeamNotInDanger < 2.0f)
			{
				plog("Team OR ME IS In Danger during final approach");

				TimeSinceTeamNotInDanger = 0.0f;
				AI.EPawn.TargetMult = 1.5f;

				if (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
				{
					AI.EPawn.TargetRatio = 0.0f;

					if (AI.EPawn.MovementRatio == 0.0f)
						ShootMoveTo(true, , , true);
				}
				else
				{
					UpdateGoal('IDCover', MOVE_CombatFastJog);
				}
			}
			else
			{
				TimeSinceTeamNotInDanger += DeltaTime;
				AI.EPawn.TargetRatio = 0.0f;

				if (AI.NPCFinalDist < 950.0f &&
						AI.AIManager.GetFinalApproachNPC(AI.Enemy) != AI.EPawn)
				{
					if (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
						AI.EPawn.TargetRatio = 1.0f;
					else
					{
						if (AI.NPCFinalDist < 700.0f)
						{
							if (AI.LastAvoidObject != None)
								AI.EPawn.TargetRatio = 0.75f;
							else
								AI.EPawn.TargetRatio = 0.45f;
						}
						else
							AI.EPawn.TargetRatio = 0.15f;

					}
				}
				else if (AI.NPCFinalDist < 700.0f &&
						AI.AIManager.GetFinalApproachNPC(AI.Enemy) == AI.EPawn)
				{
					AI.EPawn.TargetRatio = 0.5f;

					if (AI.NPCFinalDist < 400.0f)
						AI.EPawn.TargetRatio = 1.0f;
				}
				else
				{
					if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) == AI.EPawn)
					{
						//check if we are too fast for the team
						if (!bTeamFighting)
						{
							Dist = CheckFurthestMemberDist();

							if (Dist > 100.0f)
							{
								plog("************ Slow down during final approach! *************");
								AI.EPawn.TargetRatio = 0.5f;
							}
							else
							{
								plog("************* RUN during final approach *******************");
								AI.EPawn.TargetRatio = 0.0f;
							}
						}
					}
					else if (GetFinalApproachDiffDist(AI.AIManager.GetFinalApproachNPC(AI.Enemy), DiffDist))
					{
						//increase speed if we are moving to slow in final approach
						if (DiffDist > 200.0f)
						{
							plog("I'm too far from the leader, so I Stand up to run...");
							AI.EPawn.TargetRatio = 0.0f;
						}
						else
						{
							AI.EPawn.TargetRatio = 0.5f;
						}
					}
				}
			}

			if (VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 150.0f)
			{
				StateEvent.EventLocation = AI.EPawn.Location;
				UpdateGoal('IDCover', , StateEvent.EventLocation, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
				StopFinalApproach();
				EventJump('STOP_FINAL');
				return;

			}

			//Check if I can see the enemy
			else if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE ||
			  (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE &&  AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen && TeamSeeEnemy()))
			{
				StopFinalApproach();
				AI.UpdateEnemyLocation(AI.EnemyInfo[AI.iEnemy].EPawn, false, true);
				StateEvent.EventTarget = AI.EnemyInfo[AI.iEnemy].EPawn;

				if (CanNPCShoot())
				{
					CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
					return;
				}

			}


			return;
		}
		else
		{
			//check if someone is going for final approach during our run
			if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None)
			{
				if (CurrentStep == 0)
				{
					if (GetFinalApproachDiffDist(AI.AIManager.GetFinalApproachNPC(AI.Enemy), DiffDist))
					{
						//check the leader in approach
						if (DiffDist < 0.0f)
						{
							plog("Join Final Approach!");
							EventJump('FinalApproach');
							return;
						}
					}
				}
			}
		}

		////////////////////////////////////////////////////////////////////



		/////////////////////////////////////////////////////////////////
		//Back Shoot

		if (bBackShoot)
		{
			if (TooCloseToAim(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
				AI.bFocusWithGun = false;
			else
				AI.bFocusWithGun = true;

			if (AI.bFocusWithGun && AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen && CanNPCShoot())
				ShootMoveTo(true, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true, true);
			else
				ShootMoveTo(true, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true, false);


			UpdateGoal('IDCover', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
			Dist = VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location);

			if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE &&
				IsActorGoingInMyDirection(AI.Enemy) && (Level.TimeSeconds - LastStepBack) > 2.5f)
			{

				/*if (!NPCIsCrouched() && Dist < 150.0f)
				{
					//step back
					if (FindBackDest(Dir, true))
					{
						plog("Step back");
						LastStepBack = Level.TimeSeconds;
						GOAL_Anim('IDTransition', 90, 'WalkStGUBk2', MOVE_StandJog, , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, , 70.0f, , Dir, false);
						CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
						return;
					}
				}
				else*/
				if (Dist < 700.0f)
				{
					if (FindBackDest(StateEvent.EventLocation, , true))
					{
						SendBarkRequest(AI_BARK_ATT_SOLO_CRY);
						UpdateGoal('IDCover', , StateEvent.EventLocation);
					}
					else
					{
						//cannot go further
						CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
						return;
					}
				}
			}
			//when the enemy does not move
			else if (AI.Enemy.Velocity == vect(0, 0, 0) && Dist < 400.0f)
			{
				//check for backward walk
				if (FindBackDest(StateEvent.EventLocation, , true))
				{
					UpdateGoal('IDCover', , StateEvent.EventLocation);
				}
				else
				{
					//cannot go further
					CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
					return;
				}
			}


			//Check if we NEED HELP
			if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) == None && CheckNPCIsInLineOfFire(false) &&
				AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE && VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 500.0f)
			{
				plog("#### Requested final approach! ###");
				SendBarkRequest(AI_BARK_ATT_SOLO_FIRING, , BaC_SINGLE_BARK); // MClarke: Check bark match.

				//request final approach
				RequestFinalApproach();
			}

			return;
		}

		//////////////////////////////////////////////////////////////////

		if (bMoveAndShoot)
		{
			SetTimedFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, 0.2f);

			if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
			{
				AI.bFocusWithGun = true;
				ShootMoveTo(true);
			}
			else
			{
				AI.bFocusWithGun = false;
				ShootMoveTo(false);
			}


			if (TimedMove < 0)
			{
				CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
				return;
			}
		}

		if (bFastCover || bPeekCover)
		{
			AI.bFocusWithGun = false;

			if (AI.LastAvoidObject != None)
			{
				if (AI.LastAvoidObject.bIsDoor && AI.ObstacleTimer > 0.0f && AI.EnemyInfo[iEnemyIdx].bLineTrace)
				{
					plog("Blocked by a door while reaching my cover...");
					CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
					return;
				}
			}
		}

		if (bFastCover)
		{
			if (VSize(StateEvent.EventLocation - AI.EPawn.Location)  < 125.0f)
			{
				bCanRun = false;
				UpdateGoal('IDCover', FastCoverWaitFlag);
			}
		}

		if (bPeekCover)
		{
			if (LocationIsOccupied(StateEvent.EventLocation))
			{
				plog("********* Destination for PeekCover is occupied **********");
				Jump('LocationIsOccupied');
			}
		}

		//if running for Cover point
		if (CurrentStep != 1 && (bPeekCover || bFastCover))
		{
			if (MinEnemiesDist(AI.EPawn.Location, iEnemyIdx) < 700.0f)
			{
				if (AI.EnemyInfo[iEnemyIdx].EPawn.LuminosityFactor > Level.Game.VisBarelyThreshold)
				{
					SetTimedFocus(AI.EnemyInfo[iEnemyIdx].LastKnownEnemyLocation, 2.0f);
				}
			}


			//check if we are too close from one of our enemy
			if (MinEnemiesDist(AI.EPawn.Location, iEnemyIdx, true) < 300.0f)
			{
				if (iEnemyIdx == AI.iEnemy && AI.EnemyInfo[iEnemyIdx].bLineTrace &&
					AI.EnemyInfo[iEnemyIdx].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
				{
					plog("I met my Enemy while running to my cover...");
					StateEvent.EventTarget = AI.EnemyInfo[iEnemyIdx].EPawn;
					CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
				}

				//be sure he is not our current enemy
				else if (iEnemyIdx != AI.iEnemy &&
				   AI.EnemyInfo[iEnemyIdx].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
				{
					plog("I met an Enemy while running to my cover...");
					AI.SetEnemy(AI.EnemyInfo[iEnemyIdx].EPawn);
					return;
				}
			}

			if (bPeekCover)
			{
				if (!CurrentCornerIsValid(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
				{
					plog("Peeking corner no longer valid ... So I do a Face-To-Face Fire.");
					CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
					return;
				}
				RelocateOnCorner(StateEvent.EventLocation, StateEvent.EventNormal, bFwd, NoGround, true);

				if (NoGround == 1)
				{
					//our peeking destination is not valid anymore
					//For test: Go prone
					plog("Relocate failed!");
					EventJump('RelocateWrong');
					return;
				}
				else
					UpdateGoal('IDCover', , StateEvent.EventLocation);
			}

			bIntarget   = CheckNPCIsInTarget();
			bEnemyInFOV = IsActorInMyFOV(AI.Enemy);
			bSeeAlert   = (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent >= AI_SEE_ENEMY_ALERT);
			bGunOut		= CheckEnemyGunOut();
			bCurIsCover = (AI.GetNPCCurrentGoalID() == 'IDCover');
			DistToCover = VSize(StateEvent.EventLocation - AI.EPawn.Location);


			/////////////////////////////////////////////
			//Check if NPC face back the enemy
			if (NPCFaceBackEnemy() && bIntarget && (Level.TimeSeconds - fStateBeginTime) > 2.0f)
			{
				if (!bFaceBack)
				{
					bFaceBack = true;
					TimedShoot = -1.0f;
				}
			}
			else
			{
				if (TimedShoot < 4.0f)
					bFaceBack = false;
			}
			/////////////////////////////////////////////

			if (CheckNPCIsInLineOfFire(false))
				TimedShoot -= (1.5f * DeltaTime);

			//TODO: LastKnownLocation correspond to TEAM and I see_barely.. so bSeeAlert

			if (NPCFaceBackEnemy() &&  TimedShoot < 0.0f && (bPeekCover || bFastCover) &&
				IsActorGoingInMyDirection(AI.Enemy) &&
				VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 300.0f)
			{
				plog("Enemy is running after me ... so I go timed shoot");
				TimedShoot = 1.5f;
				NewEvent.EventTarget = AI.Enemy;
				EventJump('GOTimedShoot');
				return;

			}

			if (bCurIsCover && bSeeAlert && CheckEnemyGunReloading() && TimedShoot < 0.0f)
			{
				plog("Enemy is clearly visible and Reloading so I do a timed shoot.");
				SendBarkRequest(AI_BARK_ATT_TEAM_SAMRELOAD);
				TimedShoot = 1.5f;
				NewEvent.EventTarget = AI.Enemy;
				EventJump('GOTimedShoot');
				return;
			}
			else if (bCurIsCover && !NeedToReload() && bSeeAlert && !bIntarget && bEnemyInFOV && TimedShoot < 0.0f)
			{
				plog("I see Enemy (In my FOV), I'm not the target, so I do a timed shoot.");
				TimedShoot = 1.0f;
				NewEvent.EventTarget = AI.Enemy;
				EventJump('GOTimedShoot');
				return;
			}

			else if (bCurIsCover && !NeedToReload() && bPeekCover && bSeeAlert && !bGunOut && TimedShoot < 0.0f)
			{
				plog("I'm moving for Peeking and I see Enemy UnArmed so I shoot.");
				TimedShoot = 1.5f;
				NewEvent.EventTarget = AI.Enemy;
				EventJump('GOTimedShoot');
				return;

			}
			else if (bCurIsCover && !NeedToReload() && AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE
					 && TimedShoot < 0.0f && (Level.TimeSeconds - AI.EnemyInfo[AI.iEnemy].LastDamageTime[0]) > 1.5f &&
					 DistToCover > 150.0f)
			{
				//be sure our cover destination still valid
				if (!bCheckingCover && bFastCover && (!CheckIfWayIsFree(StateEvent.EventLocation, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation)
				   || VSize(EnemyUsedForLimit - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) > NPC_RADIUS))
				{
					plog("***** Fast cover no longer valid ****");
					//Todo: Find a new fastcover
					EventJump('CheckCover');
					return;
				}

				plog("I see something that looks like an enemy... so I shoot 0.5 sec.");
				TimedShoot = 0.5f;
				NewEvent.EventTarget = AI.Enemy;
				EventJump('GOTimedShoot');
				return;
			}

			else if (AI.GetNPCCurrentGoalID() == 'IDCover' && (bIntarget || bTookDamage || bShotMissed))
			{
				//Check if the enemy is in our way & we are not facing our next cover
				if (bPeekCover && bSeeAlert && bEnemyInFOV && DelayBeforeFaceToFace > 1.5f &&
					!IsActorInMyFOV(, StateEvent.EventLocation) && (DistToCover > 200.0f))
				{
					plog("I'm facing the Enemy and I'm the target, So I do a Face-To-Face Fire.");
					CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
					return;
				}

				//If player aiming at us start to run
				else if ((AI.GetNPCCurrentMoveFlag() != MOVE_CombatFastJog) && NPCIsCrouched() && TimedShoot < 0.0f)
				{
					plog("I'm in the target so I UnCrouch to move faster.");
					EventJump('RunNow');
					return;
				}

				//check if we can dive to our cover location
				else if (CurrentStep != 1 && (AI.GetNPCCurrentMoveFlag() == MOVE_CombatFastJog) &&
					(MinEnemiesDist(StateEvent.EventLocation, iEnemyIdx) > 500.0f) &&
					CheckForDive(StateEvent.EventLocation, Dist))
				{
					ResetGoals(1);
					CurrentStep = 1;
					bProne = true;
					plog(" Setting diving... DistFromDiveLoc:" $ VSize(StateEvent.EventLocation - AI.Enemy.Location));
					GOAL_Anim('IDTransition', 'IDTransDive', 30, AI.EPawn.ADiveStGDBF_Run, MOVE_StandJog, , StateEvent.EventLocation, , Dist);
					EventJump('WaitDive');
					return;
				}
			}
			else if (bIntarget || bTookDamage)
			{
				//We are Timed Shoot

			}
		}

		//Are we relocating ourself
		else if (CurrentStep != 1 && (bFireRelocate || bChargeRelocate))
		{
			bCanShoot = CanNPCShoot();

			if (!bAttackPoint && !bChoke)
			{
				StateEvent.EventLocation = GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
				UpdateGoal('IDCover', , StateEvent.EventLocation, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
			}

			DelaySinceRelocate += DeltaTime;

			//If NPC see clearly the enemy - Stay there and fire
			if (AI.EnemyInfo[AI.iEnemy].bLineTrace && !TooCloseToAim(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation)
				&& bCanShoot)
			{
				if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
				{
					plog("If NPC see clearly the enemy - Stay there and fire");
					CleanUpAndGoToNextBehavior(Fire, 'AfterRelocate', StateEvent);
					return;
				}
				else if (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
				{
					plog("If NPC see bones of the enemy - Stay there and force fire");
					CleanUpAndGoToNextBehavior(Fire, 'AfterRelocateBoneSeen', StateEvent);
					return;
				}
			}


			UpdateGoal('IDCover', MOVE_CombatFastJog);
			ShootMoveTo(false);
			AI.bFocusWithGun = false;

			if (IsTeamInDanger())
				TimeSinceTeamNotInDanger = 0.0f;
			else
				TimeSinceTeamNotInDanger += DeltaTime;

			if (bChargeRelocate && !StateEvent.bValue)
			{
				if (TimeSinceTeamNotInDanger > 2.0f)
				{
					plog("The team is no longer in danger during charge relocate...");
					CleanUpAndGoToNextBehavior(Fire, 'AfterRelocate', StateEvent);
					return;
				}
				else
				{
					if (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen && AI.EnemyInfo[AI.iEnemy].bLineTrace &&
						VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 800.0f &&
						bCanShoot)
					{
						DiffDist = VSize2D(AI.EnemyInfo[AI.iEnemy].EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

						if (VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 500.0f &&
							DiffDist < 35.0f)
						{
							CleanUpAndGoToNextBehavior(Fire, 'AfterRelocate', StateEvent);
						}
						else
						{
							plog("ChargeRelocate: EnemyBonesSeen & close enough to shoot..");
							AI.EPawn.TargetMult = 1.5f;

							if (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
							{
								UpdateGoal('IDCover', MOVE_CombatFinalApproach);
								AI.bFocusWithGun = true;
								AI.EPawn.TargetRatio = 0.0f;

								if (AI.EPawn.MovementRatio == 0.0f &&  DiffDist < 35.0f)
									ShootMoveTo(true, , , true);
							}
						}
					}
				}
			}


			if (!bAttackPoint && bFireRelocate && DelaySinceRelocate >= 1.0f && !StateEvent.bValue) //****** Maybe use TooCloseToAim **************
			{
				if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE
					&&  AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen && bCanShoot)
				{
					CleanUpAndGoToNextBehavior(Fire, 'SprayFire', StateEvent);
					return;
				}
				else if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE && !bLookAfter)
				{
					StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
					StateEvent.EventLocationB = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

					if (NPCIsCrouched() && VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 300.0f)
						CleanUpAndGoToNextBehavior(Search, 'FastCrouchApproach', StateEvent);
					else
					{
						StateEvent.EventLocation	= AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
						StateEvent.EventTarget		= AI.EnemyInfo[AI.iEnemy].EPawn;
						CleanUpAndGoToNextBehavior(Search, 'FastApproach', StateEvent);
					}

					return;
				}
			}
		}
	}

//NAV MESH CHANGED//////////
NAVMESH_CHANGED:

	//update attack location
	bCheckingCover = true;
	CheckNearestAttackCorner(AI.Enemy, NewEvent.Label, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB, NewEvent.EventActor);
	bCheckingCover = false;

	if (PollResult)
	{
		TmpEvent.EventLocation = PollWorkDataCorner.vect;
		TmpEvent.EventNormal = PollWorkDataCorner.normal;
		TmpEvent.EventLocationB = PollWorkDataCorner.focus;
		TmpEvent.iValueB = PollWorkDataCorner.dir;
		TmpEvent.EventActor = NewEvent.EventActor;
		TmpEvent.EventTarget = AI.Enemy;
		CleanUpAndGoToNextBehavior('s_Retreat', 'Begin', TmpEvent);
	}

	Jump('SwitchWait');


//COOP MODE ////////////////////////////////////////////////////////////////////////////////////
SEE_OTHER_ENEMY:
	//The enemy is going in my direction?
	if (IsActorGoingInMyDirection(NewEvent.EventTarget) &&
		VSize(AI.EPawn.Location - NewEvent.EventTarget.Location) < 600.0f)
	{
		AI.SetEnemy(Pawn(NewEvent.EventTarget));
	}

	else if (ShouldWeGoForOtherEnemy(Pawn(NewEvent.EventTarget)))
	{
		//change enemy
		AI.SetEnemy(Pawn(NewEvent.EventTarget));
	}

	if (TimedShoot < 0.0f)
	{
		TimedShoot = 1.0f;
		Jump('GOTimedShoot');
	}
	else
	{
		Jump('SwitchWait');
	}

TAKE_DAMAGE_OTHER_ENEMY:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);

	//shoot back
	if ((Level.TimeSeconds - AI.EnemyInfo[AI.iOtherEnemy].LastDamageTime[1]) > 1.5f  && VSize(AI.EPawn.Location - NewEvent.EventLocation) > 200.0f)
	{
		if (ShouldWeGoForOtherEnemy(Pawn(NewEvent.EventTarget)))
		{
			//change enemy
			AI.SetEnemy(Pawn(NewEvent.EventTarget));
		}
		else
		{
			if (TimedShoot < 0.0f)
			{
				TimedShoot = 1.0f;
				Jump('GOTimedShoot');
			}
		}
	}
	else
	{
		//change enemy
		AI.SetEnemy(Pawn(NewEvent.EventTarget));
	}

	Jump('SwitchWait');

HEAR_OTHER_ENEMY:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);

	CurrentIdx = AI.GetEnemyIdx(NewEvent.EventTarget);

	//Enemy is relevant?
	if (CurrentIdx >= 0)
	{
		if (AI.EnemyInfo[CurrentIdx].bLineTrace)
		{
			SetTimedFocus(AI.EnemyInfo[CurrentIdx].LastKnownEnemyLocation, 1.2f, true);
			if (ShouldWeGoForOtherEnemy(Pawn(NewEvent.EventTarget)))
			{
				//change enemy
				AI.SetEnemy(Pawn(NewEvent.EventTarget));
			}
		}
	}
	Jump('SwitchWait');

////////////////////////////////////////////////////////////////////////////////////////////////
//PATH_BLOCKED:
LocationIsOccupied:
	CleanUpAndGoToNextBehavior(Fire, 'AfterDestOccupied', StateEvent);

GOTimedShoot:
	if (TimedShoot > 0.0f && CanNPCShoot(Pawn(NewEvent.EventTarget)))
	{
		if (NPCIsCrouched())
			GOAL_Shoot('IDTimedShoot', 20, NewEvent.EventTarget, MOVE_CrouchJog, true, AI.EPawn.AWaitCrouchGU, TimedShoot);
		else
			GOAL_Shoot('IDTimedShoot', 20, NewEvent.EventTarget, MOVE_StandJog, true, AI.EPawn.AWaitGU, TimedShoot);

		TimedShoot = 8.0f;
	}

	Jump('SwitchWait');

REQUEST_FINALA:
	if (CurrentStep == 0)
	{
		Jump('FinalApproach');
	}
	Jump('SwitchWait');


PANEL_TOUCHED:
	plog("Alarm panel was touched!!");

	//check if we are in the same choke zone
	if (CurrentStep != 1 && (bFireRelocate || bPeekCover) && !StateEvent.bFinished)
	{
		if (!AI.EPawn.CurrentEAIZone.bZoneIsInAlarm && NPCSeePoint(NewEvent.EventLocation, NewEvent.EventTarget))
		{
			NewEvent.iValue = 911;

			//push alarmswitch behavior
			AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
		}
	}


	Jump('SwitchWait');

JOIN_FINAL:

	if (CheckIfLeaderShouldTalk() &&
		VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) > 300.0f)
	{
		if (NewEvent.iValue == 0)
		{
			SendBarkRequest(AI_BARK_ATT_TEAM_FLANKMOVE, , BaC_SINGLE_BARK);
			UpdateGoal('IDCover', , , , , , , , , AI.EPawn.ASignStGUFd);
		}
		else if (NewEvent.iValue == 1)
		{
			SendBarkRequest(AI_BARK_ATT_TEAM_FLANKLEFT, , BaC_SINGLE_BARK);
			UpdateGoal('IDCover', , , , , , , , , AI.EPawn.ASignStGULt);
		}
		else if (NewEvent.iValue == 2)
		{
			SendBarkRequest(AI_BARK_ATT_TEAM_FLANKRIGHT, , BaC_SINGLE_BARK);
			UpdateGoal('IDCover', , , , , , , , , AI.EPawn.ASignStGURt);
		}
	}

	Jump('SwitchWait');



HEAR_WHISTLE:
HEAR_HEAVY_FOOTSTEP:
HEAR_QUIET_FOOTSTEP:
	SetOrganicFollow(NewEvent.EventTarget);
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	CurrentIdx = AI.GetEnemyIdx(NewEvent.EventTarget);
	if (CurrentIdx >= 0)
	{
		if (AI.EnemyInfo[CurrentIdx].bLineTrace)
		{
			SetTimedFocus(AI.EnemyInfo[CurrentIdx].LastKnownEnemyLocation, 0.8f);
		}
	}
	Jump('SwitchWait');

FOLLOWER_READY:
BACKUP_ATTACK:
HEAR_EXPLOSION:
CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
SwitchWait:
SearchRequest:
ChangedSearchRequest:
	//Acknowledge change actor but don't remove it.
	RemoveChangedActorPLUS(NewEvent, false);
	Switch (CurrentStep)
	{
		case 0:
			Jump('WaitMove');
			break;
		case 1:
			Jump('WaitDive');
			break;
		case 2:
			Jump('WaitAfterFinal');
			break;

	}

SHOT_JUST_MISSED:
	SendBarkRequest(AI_BARK_ATT_SOLO_ALERT, , BaC_SINGLE_BARK);
	bShotMissed = true;
	Jump('SwitchWait');

TAKE_DAMAGE:
	AI.Pawn.StopAllVoicesActor(true);
	DamageBark();
	bTookDamage = true;
	if (CurrentStep != 1)
	{
		if (bFireRelocate)
		{
			FindCover(StateEvent.EventTarget, StateEvent.EventLocation);
			StateEvent.EventLocation = PollWorkData.vect;
			if (PollResult)
			{
				//TODO: Find cover only between US and our destination (avoid to show our back to enemy)
				plog("I took damage during FireRelocate... so I try to find fast cover.");
				StateEvent.EventLocationB = StateEvent.EventTarget.Location;
				SendBarkRequest(AI_BARK_ATT_SOLO_ALERT, , BaC_SINGLE_BARK);
				CleanUpAndGoToNextBehavior(TakeCover, 'FastCover', StateEvent);
			}
		}
		else
		{
			if (AI.GetNPCCurrentGoalID() == 'IDTimedShoot')
			{
				plog("TakeDamage during TimedShoot so Reset IDTimedShoot...");
				SendBarkRequest(AI_BARK_ATT_SOLO_ALERT, , BaC_SINGLE_BARK);
				ResetGoals(1, 'IDTimedShoot');
			}
			else
			{
				//if I'm shot... shoot back
				if ((Level.TimeSeconds - AI.EnemyInfo[AI.iEnemy].LastDamageTime[1]) > 1.5f  && VSize(AI.EPawn.Location - StateEvent.EventLocation) > 200.0f)
				{
					plog("I'm shot... so I shoot back");
					//SendBarkRequest(AI_BARK_ATT_SOLO_HIT, , BaC_SINGLE_BARK);  // MClarke: Check bark match.
					GOAL_Shoot('IDTimedShoot', 20, AI.Enemy, MOVE_StandJog, true, AI.EPawn.AWaitGU, 1.5f);
					TimedShoot = 8.0f;
				}
				else if (bFinalApproach && AI.EnemyInfo[AI.iEnemy].bLineTrace)
				{
					CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
				}
			}
		}
		Jump('RunNow');
	}
	else
		Jump('SwitchWait');

NEED_RELOAD:
	HackReload();
	Jump('SwitchWait');

RunNow:
	if (bCanRun && TimedShoot < 0.0f)
	{
		//check if point is supposed to be in a safe zone
		if (NPCLocationIsSafe() && bPeekCover && PeekMoveFlag != MOVE_CombatFastJog &&
		  (Level.TimeSeconds - AI.EnemyInfo[AI.iEnemy].LastDamageTime[0]) > 2.5f)
		{
			plog("NPC is safe he does not Stand...");

			//continue
			Jump('SwitchWait');
		}
		else
			UpdateGoal('IDCover', MOVE_CombatFastJog, StateEvent.EventLocation);
	}
	Jump('SwitchWait');

LOST_ENEMY:
	if (AmIAloneInTeam() && bFireRelocate && !bAttackPoint)
	{
		//if we lost the enemy while relocating then Spray fire in direction
		CleanUpAndGoToNextBehavior(Fire, 'SprayFire', StateEvent);
	}
	Jump('SwitchWait');


//GET_DOWN:
//	if (CurrentStep != 1)
//	{
//		plog("Crouching while moving...");
//		UpdateGoal('IDCover', MOVE_CrouchJog);
//	}
//	Jump('SwitchWait');

SEE_ENEMY_SURPRISED:
	if (bPeekCover || bFastCover || bFireRelocate || bChargeRelocate || bFinalApproach)
	{
		plog("I'm running and I see the enemy surprised... So I do a Face-To-Face");
		CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', NewEvent);
	}

SEE_ENEMY_ALERT:
	//
	//TODO: If enemy in our way then fire...
	//

	if (bFireRelocate)
		CleanUpAndGoToNextBehavior(Fire, 'AfterRelocate', NewEvent);
	else if ((bPeekCover || bFastCover) && IsActorInMyFOV(AI.Enemy) && !IsPointBetweenNPCAndEnemy(StateEvent.EventLocation))
	{
		plog("The enemy is my FOV and the point I want to reach is behind the enemy ... so I go face-to-face!");
		CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', NewEvent);
	}
	else
		Jump('SwitchWait');


SEE_ENEMY_BARELY:
SEE_ENEMY_PARTIALLY:
SEE_ENEMY_MOSTLY:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	Jump('SwitchWait');

CheckCover:
	bCheckingCover = true;
	//plog("FindCover.8");
	FindCover(StateEvent.EventTarget, StateEvent.EventLocation);
	StateEvent.EventLocation = PollWorkData.vect;
	bCheckingCover = false;
	if (PollResult)
	{
		StateEvent.EventLocationB = StateEvent.EventTarget.Location;
		Jump('FastCover');
	}
	Jump('SwitchWait');

STOP_FINAL:
	StateEvent.bFinished = true;
	if (TeamSeeEnemy() || TeamIsAlreadyFighting() || IsTeamInDanger())
	{
		plog("Stop final approach to combat...");
		StateEvent.EventTarget = AI.Enemy;
		CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
	}
	else
	{
		plog("Stop final approach to search...");
		NewEvent.EventType = AI_NONE;
		AddAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
	}
	plog("******STOP_FINAL: Not supposed to go there ********");
	Stop;

WaitAfterFinal:
	WaitForGoal(GOAL_Wait, , , 'IDAfterFinal');
	plog("After goal wait IDAfterFinal ...");
	StateEvent.bFinished = true;
	NewEvent.EventType = AI_NONE;
	AddAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);


WaitMove:
	WaitForGoal(GOAL_MoveTo, , , 'IDCover');
	plog("Move_to in TakeCover is finished... TargetDest:" $ StateEvent.EventLocation $ " RealDest:" $ AI.EPawn.Location);
	StateEvent.bFinished = true;
	if ((bChargeRelocate || bFinalApproach) && !bFastCover)
	{
		if (bFinalApproach)
		{
			if (VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 100.0f)
				StopFinalApproach();
			else
			{
				if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None)
				{
					plog("I reached the max I can on my Nav Mesh for final approach so I Wait...");

					//remove coverfire request
					if (bPeekCover)
						SetCoverFireMode(false);

					CurrentStep = 2;
					bFinalApproach = false;
					Goal_Wait('IDAfterFinal', 9);
					Jump('SwitchWait');
				}
			}
		}

		if (bChargeRelocate)
		{
			if (VSize2D(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) > 100.0f)
			{
				plog("I was not able to reach the location of charge relocate...");
				ChargeRelocateFailedTime = Level.TimeSeconds;
				CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
			}
		}

		//Search continuously to find enemy
		StateEvent.bFinished = true;
		NewEvent.EventType = AI_NONE;
		AddAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);

	}
	else if (bAttackPoint)
	{
		CleanUpAndGoToNextBehavior(Fire, 'AfterAttackPoint', StateEvent);
	}

	else if (bFireRelocate)
	{
		if (bLookAfter)
			CleanUpAndGoToNextBehavior(Fire, 'LookAfter', StateEvent);
		else
			CleanUpAndGoToNextBehavior(Fire, 'AfterRelocate', StateEvent);

	}
	else if (bUseMachinery)
		CleanUpAndGoToNextBehavior('s_UsingMachinery', 'begin', StateEvent);
	else if (bPeekCover)
	{
		//be sure we are at desired location
		if (VSize2D(StateEvent.EventLocation - AI.EPawn.Location) > 10.0f)
		{
			plog("**** PROBLEM: PeekCover destination was not reached ****");
			CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
		}

		CleanUpAndGoToNextBehavior(PeekFire, 'begin', StateEvent);
	}
	else if (bMoveAndShoot || bBackShoot)
	{
		if (bBackShoot)
			LastBackShoot = Level.TimeSeconds;

		CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
	}
	else if (bFastCover)
	{

		StateEvent = TmpEvent;

		//check for final approach
		if (PollResult && bFinalApproach && IsTeamReadyForFinalApproach())
		{
			if (TeamIsAlreadyFighting() || AmIBestNPCToAdvance())
			{
				HackReload();
				Jump('FinalApproach');
			}

		}
		else if (PollResult)
		{
			HackReload();

			if (PathGoingThroughtLadder())
			{
				plog("Path going throught ladder...");
				if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, false, false))
				{
					plog("AttackPoint found.");
					CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
				}
			}

			Jump('PeekCover');
		}
		else
		{
			plog("After move: no nearest corner available... So I go Face-To-Face");
			CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
		}

	}
	plog("Not supposed to go there...");
	CleanUpAndGoToNextBehavior(Fire, 'AfterRelocate', StateEvent);

RelocateWrong:
	if (VSize(AI.Enemy.Location - AI.EPawn.Location) > 800.0f &&
		VSize(AI.Enemy.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) > 600.0f &&
		LocationIsOkForProne(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
	{
		CleanUpAndGoToNextBehavior(Fire, 'ProneFire', StateEvent);
	}
	CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);

WaitDive:
	WaitForGoal(GOAL_Anim, , , 'IDTransition', , 'IDTransDive');
	AI.EPawn.bWantsToCrouch = true;
	StateEvent.bFinished = true;
	bNoCrouch = false;

	plog("*********** Event Loc: " $ StateEvent.EventLocation $ "  Pawn Loc: " $ AI.EPawn.Location $ " Diff: " $ VSize2D(StateEvent.EventLocation - AI.EPawn.Location));

	if (bFastCover && NPCLocationIsSafe())
	{
		StateEvent = TmpEvent;

		if (PollResult)
		{
			//transition to get back from prone
			GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);

			HackReload();
			Jump('PeekCover');
		}
	}

	if (LocationIsOkForProne(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
		CleanUpAndGoToNextBehavior(Fire, 'ProneFire', StateEvent);

	//transition to get back from prone
	GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);
	bProne = false;

	if (bPeekCover)
		CleanUpAndGoToNextBehavior(PeekFire, 'AfterDive', StateEvent);
	else
	{
		if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
		{
			if (!AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
				CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
			else
				CleanUpAndGoToNextBehavior(Fire, 'SprayFire', StateEvent);
		}
		else
		{
			plog("After dive I can see enemy... So I go face-to-face");
			CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
		}
	}

MoveAndShoot:
	ResetStateVariables();
	CurrentStep = 0;
	bMoveAndShoot = true;
	if (NPCIsCrouched())
	{
		ResetGoals(1);
		Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_CrouchJog);
	}
	else
	{
		ResetGoals(1);
		Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_StandJog);
	}
	AI.EPawn.MovementRatio = 0.50f;
	TimedMove = 1.0f;
	Jump('WaitMove');

FireRelocateChoke:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 0;
	bLookAfter = false;
	bFireRelocate = true;
	bChoke = true;
	StateEvent.bValue = true;
	CoverLocation = StateEvent.EventLocation;
	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_CombatFastJog, , true);
	Jump('WaitMove');

ChargeRelocateSee:
	StateEvent.bValue = true;
	Jump('GoCharge');

ChargeRelocate:
	StateEvent.bValue = false;
	Jump('GoCharge');

GoCharge:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 0;
	AI.bFocusWithGun = false;
	bChargeRelocate = true;
	TimeSinceTeamNotInDanger = 0.0f;
	StateEvent.EventLocation = GetRelocatePos(StateEvent.EventLocation);
	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_CombatFastJog);
	Jump('WaitMove');

GoAttackPoint:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 0;
	AI.bFocusWithGun = false;
	bAttackPoint = true;
	bFireRelocate = true;
	CoverLocation = StateEvent.EventLocation;
	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_CombatFastJog, , , , true);
	Jump('WaitMove');

FireRelocate:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 0;
	AI.bFocusWithGun = false;
	bFireRelocate = true;
	StateEvent.bValue = false;
	StateEvent.EventLocation = GetRelocatePos(StateEvent.EventLocation);

	if (bLookAfter)
	{
		AI.bFocusWithGun = true;
		Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_StandWalk);
	}
	else
		Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_CombatFastJog);

	Jump('WaitMove');

FastCover:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 0;
	bFastCover = true;
	AI.bFocusWithGun = false;
	CoverLocation = StateEvent.EventLocation;
	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_CombatFastJog);
	AI.EPawn.MovementRatio = 0.90f;

	TmpEvent.EventTarget = AI.Enemy;
	Goal_Wait('IDAfterFastCover', 9, FastCoverWaitFlag);

	//check if we can find a cover point
	bUseBestLimit = true;
	TmpEvent = StateEvent;
	CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB);
	bUseBestLimit = false;

	if (PollResult && !bFinalApproach)
	{
		TmpEvent.EventLocation = PollWorkDataCorner.vect;
		TmpEvent.EventNormal = PollWorkDataCorner.normal;
		TmpEvent.EventLocationB = PollWorkDataCorner.focus;
		TmpEvent.iValueB = PollWorkDataCorner.dir;
		TmpEvent.EventActor = None;
		CoverLocation = TmpEvent.EventLocation; //reserve location
	}

	Jump('WaitMove');

PeekCover:
	ResetGoals(1);
	CurrentStep = 0;
	PeekCorner = TempCorner;
	SetCoverFireMode(true);
	AI.bFocusWithGun = false;
	CoverLocation = StateEvent.EventLocation;
	ResetStateVariables();
	bPeekCover = true;
	PeekMoveFlag = MOVE_CombatFastJog;

	if (PeekCorner.bChokePath)
	{
		Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, PeekMoveFlag, , true);
	}
	else
	{
		//check if the current cover is a dynamic cover
		if (PeekCorner.bDynEvent)
		{
			if (bAdvance)
				Goal_MoveTo('IDDynCover', 12, CurDynEvent.Location, PeekMoveFlag, , , , true);
			else
				Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, PeekMoveFlag, , , , , , , , , , , true);


			GOAL_Anim('IDDoDyn', , 11, CurDynEvent.Anim, MOVE_StandJog, , CurDynEvent.Focus, , , , , , , CurDynEvent.DynEventIdx);
			Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, PeekMoveFlag); //Shortest path

		}
		else
		{
			if (bAdvance)
				Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, PeekMoveFlag, , , , true);
			else
				Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, PeekMoveFlag, , , , , , , , , , , true);

		}
	}

	Jump('SwitchWait');

FinalApproach:
	ResetGoals(1);
	CurrentStep = 0;
	TimedMove = 0;
	SetCoverFireMode(true);
	ResetStateVariables();
	bFinalApproach = true;
	CoverLocation = vect(0, 0, 0);
	AI.EPawn.TargetMult = 0.5f;
	TimeSinceTeamNotInDanger = 2.1f;

	plog("LastKnownLocation: " $ AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

	if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None)
	{
		SetFinalApproachPath(false);

		if (AI.NPCFinalDist < 950.0f)
		{
			AI.EPawn.TargetRatio = 1.0f;
			AI.EPawn.MovementRatio = 1.0f;
		}
	}
	else
	{

		SendBarkRequest(AI_BARK_ATT_TEAM_FLANKMOVE, , BaC_SINGLE_BARK); // MClarke: Check bark match.
		SetFinalApproachPath(true); //leader call
	}

	//StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
	StateEvent.EventLocation = GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_CombatFinalApproach, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true);
	Jump('WaitMove');

DiveCover:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 1;
	AI.bFocusWithGun = false;
	bProne = true;
	GOAL_Anim('IDTransition', 'IDTransDive', 30, AI.EPawn.ADiveStGDBF, MOVE_StandJog, , StateEvent.EventLocation, , , , , , , , true); //rootmotion
	Jump('WaitDive');

BackShoot:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 0;
	bBackShoot = true;
	if (TooCloseToAim(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
		AI.bFocusWithGun = false;
	else
		AI.bFocusWithGun = true;
	AI.EPawn.MovementRatio = 0.00f;
	SendBarkRequest(AI_BARK_ATT_TEAM_KILL, , BaC_SINGLE_BARK);
	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_StandWalk, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, , true, , true); //backward walk AND Shoot
	Jump('WaitMove');

UseMachinery:
	ResetGoals(1);
	ResetStateVariables();
	CurrentStep = 0;
	bUseMachinery = true;
	Goal_MoveTo('IDGoToMachinery', 10, AI.EPawn.Machinery.ToWorld(vect(-40.0f, 0.0f, 0.0f)), MOVE_StandWalk);
	Jump('WaitMove');

ContinueBehavior:
	Goal_MoveTo('IDCover', 10, StateEvent.EventLocation, MOVE_CombatFastJog, , , , true);
	Jump('WaitMove');
}


//////////////////////////////////////////////////////////////////////////////////////////
//Shoot the Enemy (Open Fire)
//
//CurrentStep 0 = Standard shoot
//CurrentStep 1 = Reloading
//CurrentStep 2 = Spray fire
//
//
//////////////////////////////////////////////////////////////////////////////////////////
state s_Fire extends s_Default
{
	function BeginState()
	{
		//if (bInAttack || bInSearch)
		//	ResetGoals(1, , false);

		AI.bFocusWithGun = true;
		AI.AIManager.UnSubscribeToChangedActorManager(AI.EPawn);
		bInAttack = true;
		bInSearch = false;
		CriticalCorner = -1;
		bFinalApproach = false;
		CoverLocation = vect(0, 0, 0);
		SendPreAttackPatternEvent();
		bNoCrouch = false;
		TimeInTargetView = 0.0f;
		TimeBeforeNxtShootOneHanded = 0.0f;
		fTimeBeginState = Level.TimeSeconds;
		ResetStateVariables();
	}

	function EndState()
	{
		AI.bFocusWithGun = false;
		AI.AIManager.SubscribeToChangedActorManager(AI.EPawn);

		if (bProne)
		{
			GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);
			bProne = false;
		}
	}

	function ResetStateVariables()
	{
		bNeedSprayFire = false;
		bNeedFireRelocate = false;
		bNeedPeekCover = false;
		FaceToFaceTimer = -1.0f;
		LostEnemyTime = 0.0f;
		TimedMove = 0.0f;
		TimedShoot = 0.0f;
	}

	function bool InternEventShouldInterrupt(EAIEvent E)
	{
		if (bShouldHandleOtherEnemy)
		{
			if (E.EventType == AI_TAKE_DAMAGE_OTHER_ENEMY && E.EventTarget.bIsPlayerPawn)
				return true;

			if (E.EventType == AI_COOP_DEAD)
				return true;
		}

		return Global.InternEventShouldInterrupt(E);
	}


	function HandleFiring()
	{
		local Name ShootAnim, WaitAnim;
		local MoveFlags MFlag;
		local name CurrentAnimSeq;
		local float CurrentFrame, CurrentRate, NumFrames;


		if (NPCIsCrouched())
		{
			ShootAnim = AI.EPawn.AShotCrGuNt;
			WaitAnim = AI.EPawn.AWaitCrouchGU;
			MFlag = MOVE_CrouchJog;
		}
		else
		{
			ShootAnim = AI.EPawn.AShotStGuNt;
			WaitAnim = AI.EPawn.AWaitGU;
			MFlag = MOVE_StandJog;
		}

		if ((AI.EPawn.bIsCrouched == AI.EPawn.bWantsToCrouch)  && (TimeBeforeNxtShootOneHanded > 0.0f))
		{
			AI.ePawn.GetAnimParams(0, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrames);
			if (CurrentAnimSeq != ShootAnim)
			{
				UpdateGoal('IDShoot', MFlag, , , , , , ShootAnim, , , , , , 1);
				AI.EPawn.SetAnimFrame(0, CurrentFrame);
			}
		}

		if (AI.bFiring)
		{
			if (AI.EPawn.WeaponHandedness == 1)
			{
				AI.EPawn.SetAnimFrame(0, 0.0f);
				TimeBeforeNxtShootOneHanded = 0.8f;
			}
			else
				TimeBeforeNxtShootOneHanded = 0.0f;

			UpdateGoal('IDShoot', MFlag, , , , , , ShootAnim, , , , , , 1);
		}
		else
		{
			if (TimeBeforeNxtShootOneHanded <= 0.0f)
			{
				TimeBeforeNxtShootOneHanded = 0.0f;
				UpdateGoal('IDShoot', MFlag, , , , , , WaitAnim, , , , , , 1);
			}
		}

	}

	function OtherTick(float DeltaSeconds)
	{
		local vector NewLoc;

		TimeBeforeNxtShootOneHanded -= DeltaSeconds;

		//follow organic
		if (DoOrganicFollow(NewLoc))
			AI.UpdateEnemyLocation(FollowTarget, false, true);

		if (!bProne && CurrentStep == 0)
		{
			if (AI.GetNPCCurrentGoalID() == 'IDShoot')
			{
				if (bLastTooCloseToAim)
				{
					UpdateGoal('IDShoot', , , , false); //No force fire

					if (NPCIsCrouched())
						UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.AWaitCrPkFd);
					else
						UpdateGoal('IDShoot', MOVE_StandJog, , , , , , AI.EPawn.AWaitStPkFd);
				}
				else
				{
					HandleFiring();
				}
			}
		}
	}

	function UpdateIDShoot(vector PortalFocus, bool bForceFire, bool bTooCloseTooAim)
	{
		if (bForceFire && !GunIsInGeometry() && !bTooCloseTooAim)
			UpdateGoal('IDShoot', , , PortalFocus, true, AI.Enemy);
		else
			UpdateGoal('IDShoot', , , PortalFocus, false, AI.Enemy);
	}


	//while polling
	function PollingTick(float DeltaSeconds)
	{
		local bool bTooCloseTooAim, bForceFire;
		local float Dist, DiffDist;
		local vector NewLoc, PortalFocus;

		TimeBeforeNxtShootOneHanded -= DeltaSeconds;

		//AM I in danger?
		if (IsTeamInDanger(true) && bCheckingNearestAttackCorner)
		{
			if (AI.AIManager.FindCornerLocked != AI.EPawn  &&  AI.AIManager.FindCoverLocked == None)
			{
				plog("**** I'm in danger = Taking fast cover opportunity ****");
				ResetLatent();
				EventJump('FindCover');
				return;
			}
		}

		//follow organic
		if (DoOrganicFollow(NewLoc))
			AI.UpdateEnemyLocation(FollowTarget, false, true);

		//Get portal focus for lastKnownEnemyLocation
		if (!ComputePortalFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, PortalFocus))
			PortalFocus = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

		//Do we have enough space to aim with the gun (geometry check)
		bTooCloseTooAim = TooCloseToAim(PortalFocus);
		AI.bFocusWithGun = !bTooCloseTooAim;

		bForceFire = false;
		CheckIfEnemyMoving();
		CheckSAMSurrounded();

		if (NeedToReload())
		{
			HackReload(true);
			return;
		}

		//////////////////////////////////////////////////////////////////////////////////////////
		//check for final approach
		if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None &&
			(AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE))
		{
			if (GetFinalApproachDiffDist(AI.AIManager.GetFinalApproachNPC(AI.Enemy), DiffDist))
			{
				//Should I Do Final Approach?
				if (CurrentStep == 0)
				{
					//check the leader in approach
					if (bProne)
					{
						if (DiffDist < 100.0f && FaceToFaceTimer <= 0)
						{
							plog("Join Final Approach!");
							bFinalApproach = true;
							CleanUpAndGoToNextBehavior(TakeCover, 'FinalApproach', StateEvent);
							return;
						}
					}
					else
					{
						if (DiffDist < -45.0f)
						{
							plog("Join Final Approach!");
							bFinalApproach = true;
							CleanUpAndGoToNextBehavior(TakeCover, 'FinalApproach', StateEvent);
							return;
						}
					}
				}
			}
		}
		////////////////////////////////////////////////////////////////////////////////////////////

		Dist = VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
		DiffDist = VSize2D(AI.EnemyInfo[AI.iEnemy].EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

		//Waiting to find a cover
		if (AI.GetNPCCurrentGoalID() == 'IDStandWait')
		{
			if (AI.AIManager.FindCornerLocked == AI.EPawn || AI.AIManager.FindCoverLocked == AI.EPawn)
			{
				Goal_Anim('IDLookForCover', , 25, AI.EPawn.AReactGrenade);
				//Call this to NOT use flashlight during this anim.
				TickFlashlight(DeltaSeconds, true);
			}

			UpdateGoal('IDStandWait', , , PortalFocus, , , , , , , false);

			//put the gun up if we are close from enemy
			if (Dist < 700.0f && DiffDist < 35.0f)
				UpdateGoal('IDStandWait', , , PortalFocus, , , , , , , true);


			if (Dist < 200.0f && AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
			{
				plog("I'm polling after Spray fire but the enemy is too close ... so face-to-face");
				EventJump('FaceToFace');
				return;
			}
		}

		if (AI.GetNPCCurrentGoalID() == 'IDShoot')
		{
			if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
			{
				//Am I in danger?
				if (IsTeamInDanger(true) || fTimeSinceAttack < 3.0f)
				{
					if (AI.EnemyInfo[AI.iEnemy].bLineTrace || ShouldForceFire())
					{
						bForceFire = true;
					}
				}
				else if (CurrentStep == 0 && ShouldForceFire())
				{
					bForceFire = true;
				}

			}

			//if (!bForceFire && !bTooCloseTooAim && CanNPCShoot())
			//	bForceFire = true;

			UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);

		}

		//The NPC is proning?
		if (!bProne)
		{
			bMoveAndShoot = false;
			AI.EPawn.bDontPlayDamageAnim = false;

			//Check if we are about to find a cover
			if (AI.AIManager.FindCornerLocked != AI.EPawn && AI.AIManager.FindCoverLocked != AI.EPawn
				&& AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
			{
				if (Dist < 350.0f)
				{
					//check for backward walk
					if (FindBackDest(StateEvent.EventLocation))
					{
						plog("Polling Tick: The enemy is to close... So I walk backward.");
						CleanUpAndGoToNextBehavior(TakeCover, 'BackShoot', StateEvent);

						return;
					}
				}
			}

			//Are we moving?
			if (AI.GetNPCCurrentGoalID() == 'IDMoveAndShoot')
			{
				AI.bFocusWithGun = false; //be sure the gun is down when we are moving
			}
			else
			{
				if (bTooCloseTooAim)
				{
					UpdateGoal('IDShoot', , , , false); //No force fire

					if (NPCIsCrouched())
						UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.AWaitCrPkFd);
					else
						UpdateGoal('IDShoot', MOVE_StandJog, , , , , , AI.EPawn.AWaitStPkFd);
				}
				else
				{
					HandleFiring();
				}


				if (bShouldHandleOtherEnemy)
				{
					//the other enemy is aiming us
					if (CheckNPCIsInLineOfFire(false, AI.EnemyInfo[AI.iOtherEnemy].EPawn))
					{
						//StateEvent.EventLocation = AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation;
						if (FindCloseMove(AI.iOtherEnemy, StateEvent.EventLocation, StateEvent.iValue, true))
							bMoveAndShoot = true;
					}
				}

				//the other enemy is aiming us
				if (!bMoveAndShoot && CheckNPCIsInLineOfFire(false, AI.EnemyInfo[AI.iEnemy].EPawn))
				{
					//StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
					if (FindCloseMove(AI.iEnemy, StateEvent.EventLocation, StateEvent.iValue, true))
						bMoveAndShoot = true;
				}

				if (bMoveAndShoot && FaceToFaceTimer <= 0.0f)
				{
					AI.bFocusWithGun = false;
					if (NPCIsCrouched())
					{
						Goal_MoveTo('IDMoveAndShoot', 25, StateEvent.EventLocation, MOVE_CrouchJog);
					}
					else
					{
						Goal_MoveTo('IDMoveAndShoot', 25, StateEvent.EventLocation, MOVE_StandJog);
					}
					AI.EPawn.MovementRatio = 0.50f;

					return;
				}
			}

			//Global call
			Global.PollingTick(DeltaSeconds);
		}
		else
		{
			//Do not play dammage animation during prone
			AI.EPawn.bDontPlayDamageAnim = true;

			//Multiple enemies?
			if (bShouldHandleOtherEnemy)
			{
				//check if the enemy is too close from us
				if (VSize(AI.EnemyInfo[AI.iOtherEnemy].EPawn.Location - AI.EPawn.Location) < 500.0f)
				{
					//get up from prone position
					bProne = false;
					GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);
				}
			}

			//check if the enemy is too close from us
			if (VSize(AI.EnemyInfo[AI.iEnemy].EPawn.Location - AI.EPawn.Location) < 500.0f)
			{
				//get up from prone position
				bProne = false;
				GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);
			}
		}
	}


	function Tick(float DeltaTime)
	{
		local float Dist, DiffDist, fEnemyDiff, TestA, TestB;
		local vector Dir;
		local bool bForceFire, bFireEnemy, bGoBack, bTooCloseTooAim;
		local int GoBack;
		local MoveFlags MoveF;
		local vector NewLoc, PortalFocus;

		TickFlashlight(DeltaTime, true);

		//follow organic
		if (DoOrganicFollow(NewLoc))
			AI.UpdateEnemyLocation(FollowTarget, false, true);

		if (!ComputePortalFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, PortalFocus))
			PortalFocus = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

		//Do we have enough space to aim with the gun (geometry check)
		bTooCloseTooAim = TooCloseToAim(PortalFocus);
		AI.bFocusWithGun = !bTooCloseTooAim;


		CheckIfEnemyMoving();
		CheckSAMSurrounded();

		TimedShoot -= DeltaTime;
		TimeBeforeNxtShootOneHanded -= DeltaTime;
		bForceFire = false;

		if (AI.GetNPCCurrentGoalID() == 'IDStandWait')
			UpdateGoal('IDStandWait', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

		if (CurrentStep == 2)
			UpdateGoal('IDShoot', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

		if (CurrentStep != 1 && !bCheckingCover)
		{
			if (NeedToReload())
			{
				EventJump('NEED_RELOAD');
				return;
			}
		}

		if (bBoneSeenFire)
		{
			if (ShouldForceFire())
				bForceFire = true; //force fire
			else
				bBoneSeenFire = false;
		}
		else
		{
			if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
			{
				if (IsTeamInDanger(true) || fTimeSinceAttack < 3.0f)
				{
					if (AI.EnemyInfo[AI.iEnemy].bLineTrace || ShouldForceFire())
					{
						bForceFire = true;
					}
				}
			}
		}


		if (!bShouldHandleOtherEnemy && IsTeamInDanger() && (Level.TimeSeconds - ChargeRelocateFailedTime) > 2.0f &&
			AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
		{
			//not reloading?
			if (CurrentStep != 1)
			{
				if (ShouldForceFire())
				{
					bForceFire = true; //force fire
				}
				else
				{

					TestA = VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
					TestB = VSize2D(AI.EnemyInfo[AI.iEnemy].EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

					if (!AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen ||
						TestA  > 600.0f ||
						TestB  > 35.0f)
					{
						plog("Team is in danger so charge relocate to help... TestA: " $ TestA $ " TestB: " $ TestB);


						if (bProne)
						{
							//do not get up from prone strategy if not useful
							if (!AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen && AI.EnemyInfo[AI.iEnemy].EPawn.bIsPlayerPawn)
							{
								//get up from prone position
								bProne = false;
								GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);

								if (VSize2D(GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) - AI.EPawn.Location) > 0.1f)
								{
									StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
									CleanUpAndGoToNextBehavior(TakeCover, 'ChargeRelocate', StateEvent);
									return;
								}
							}
						}
						else if (AI.EnemyInfo[AI.iEnemy].EPawn.bIsPlayerPawn)
						{
							if (VSize2D(GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) - AI.EPawn.Location) > 0.1f)
							{
								StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
								CleanUpAndGoToNextBehavior(TakeCover, 'ChargeRelocate', StateEvent);
								return;
							}
						}
					}
				}
			}
		}

		if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE && TeamSeeEnemy())
		{
			//I don't see enemy but someone in the team does
			SendBarkRequest(AI_BARK_ATT_TEAM_SAMNOTVISIBLE);
		}

		//damage
		if (bProne)
			AI.EPawn.bDontPlayDamageAnim = true;
		else
			AI.EPawn.bDontPlayDamageAnim = false;

		fEnemyDiff = VSize(AI.EnemyInfo[AI.iEnemy].LastLocationEnemySeen - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);


		//always update if we see something like the enemy
		if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
			AI.UpdateEnemyLocation(AI.Enemy, true, false);


		////////////////////////////////////////////////////////////////////////////////
		//Check if we need to put pressure on the player
		if (AI.EnemyInfo[AI.iEnemy].EPawn.bIsPlayerPawn &&
			AI.EnemyInfo[AI.iEnemy].iChokeZone >= 0 &&
			  CurrentNPCChokeZone != AI.EnemyInfo[AI.iEnemy].iChokeZone &&
			  AI.EnemyInfo[AI.iEnemy].LastTimeChokeZoneChanged > 0.0f &&
			 (Level.TimeSeconds - AI.EnemyInfo[AI.iEnemy].LastTimeChokeZoneChanged) > 2.0f &&
			 (Level.TimeSeconds - LastTimeChokePressure) > 0.5f)
		{
			if (!AI.EnemyInfo[AI.iEnemy].bLineTrace)
			{
				if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE ||
					CheckNPCIsInLineOfFire(false, AI.EnemyInfo[AI.iEnemy].EPawn))
				{
					if (!bCheckingCover)
					{
						plog("Put pressure on the player");
						EventJump('ChokeCover');
					}
					return;
				}
			}
		}

		//////////////////////////////////////////////////////////////////////////////
		//Are we too far from the enemy
		if (VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) > 700.0f &&
			AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE && !bProne)
		{
			if (!AmIAloneInTeam() && AmIBestNPCToAdvance())
			{
				if (!bCheckingCover)
				{
					EventJump('TooFarFromEnemy');
					return;
				}
			}
		}

		//the NPC is in a door Radius?
		if (AI.GetNPCCurrentGoalID() != 'IDExitDoorRadius' && (Level.TimeSeconds - TimedMove) > 2.0f)
		{
			if (ExitDoorRadius(StateEvent.EventLocation, GoBack))
			{
				plog("Try to exit door radius. GoBack:" $ GoBack);

				if (bProne)
				{
					bProne = false;
					GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);
				}

				bGoBack = false;
				AI.EPawn.MovementRatio = 0.90f;
				AI.bFocusWithGun = false;
				MoveF = MOVE_StandJog;

				//if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
				//{
				if (GoBack == 1 /*|| !IsPointBetweenNPCAndEnemy(StateEvent.EventLocation)*/)
				{
					bGoBack = true;
					bFireEnemy = true;
					AI.bFocusWithGun = true;
					MoveF = MOVE_StandWalk;
					AI.EPawn.MovementRatio = 0.00f;
				}
			//}


				Goal_MoveTo('IDExitDoorRadius', 25, StateEvent.EventLocation, MoveF, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, , bGoBack, , bFireEnemy);
			}
		}
		else
		{
			//We are trying get out from door radius

			DiffDist = VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location);

			if (PointIsBehindNPC(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, 90) &&
				(AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE || DiffDist < 100.0f))
			{
				AI.bFocusWithGun = true;
				ShootMoveTo(true);
			}
			else
			{
				if (AI.EPawn.Velocity == vect(0, 0, 0) && AI.LastAvoidObject != None)
				{
					plog("Avoiding object while ExitDoorRadius");
					TimedMove = Level.TimeSeconds;
					ResetGoals(1, 'IDExitDoorRadius');
				}

				AI.bFocusWithGun = false;
				ShootMoveTo(false);
			}
			return;
		}



		//COOP
		if (bShouldHandleOtherEnemy && !bProne)
		{
			if (CheckNPCIsInTarget(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
			{
				UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.AWaitCrouchGU);
			}

			if (CheckNPCIsInLineOfFire(false, AI.EnemyInfo[AI.iOtherEnemy].EPawn))
			{
				if (SwitchWithOtherEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
				{
					AI.SetEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn);
					return;
				}
			}

			DiffDist = VSize(AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation - AI.EPawn.Location);

			//The other enemy is really close
			if (DiffDist < 500.0f && AI.EnemyInfo[AI.iOtherEnemy].bLineTrace)
			{
				DiffDist = VSize(AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation - AI.EnemyInfo[AI.iOtherEnemy].EPawn.Location);

				if (DiffDist < 100.0f)
				{
					if (SwitchWithOtherEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
					{
						AI.SetEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn);
						return;
					}
				}
			}

			//if NPC is not reloading
			if (CurrentStep != 1)
			{
				if ((AI.EnemyInfo[AI.iOtherEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE || AI.EnemyInfo[AI.iOtherEnemy].bLineTrace) &&
					AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE && !bProne &&
					TimedShoot < 0.0f)
				{
					DiffDist = VSize(AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation - AI.EnemyInfo[AI.iOtherEnemy].EPawn.Location);

					//be sure we are not cheating on location
					if (DiffDist < 100.0f)
					{
						if (!AI.EnemyInfo[AI.iEnemy].bLineTrace && SwitchWithOtherEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
						{
							plog("No line trace with current & other enemy visible = switch enemy");
							AI.SetEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn);
							return;
						}
						else
						{
							if (NPCIsCrouched())
								GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iOtherEnemy].EPawn, MOVE_CrouchJog, , AI.EPawn.AWaitCrouchGU, 1.0f);
							else
								GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iOtherEnemy].EPawn, MOVE_StandJog, , AI.EPawn.AWaitGU, 1.0f);

							CurrentTimedShootActor = AI.EnemyInfo[AI.iOtherEnemy].EPawn;
							TimedShoot = 1.2f;
						}
					}
				}
			}

			//update timed spray focus
			if (AI.GetNPCCurrentGoalID() == 'IDTimedShoot')
			{
				UpdateGoal('IDTimedShoot', , , AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation, true);
			}
		}


		//update focus of Spray
		if (CurrentStep == 2)
			UpdateGoal('IDStandWait', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

		//check if the enemy is too close from us
		if (bProne && VSize(AI.Enemy.Location - AI.EPawn.Location) < 500.0f)
		{
			bProne = false;
			GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);
		}

		//////////////////////////////////////////////////////////////////////////////////////////
		//check for final approach
		if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None &&
		  (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE))
		{
			if (GetFinalApproachDiffDist(AI.AIManager.GetFinalApproachNPC(AI.Enemy), DiffDist))
			{
				//Should I Do Final Approach?
				if (CurrentStep == 0)
				{
					//check the leader in approach
					if (bProne)
					{
						if (DiffDist < 100.0f && FaceToFaceTimer <= 0)
						{
							plog("Join Final Approach!");
							bFinalApproach = true;
							CleanUpAndGoToNextBehavior(TakeCover, 'FinalApproach', StateEvent);
							return;
						}
					}
					else
					{
						if (DiffDist < -45.0f)
						{
							plog("Join Final Approach!");
							bFinalApproach = true;
							CleanUpAndGoToNextBehavior(TakeCover, 'FinalApproach', StateEvent);
							return;
						}
					}
				}
			}
		}
		////////////////////////////////////////////////////////////////////////////////////////////

		//I lost the enemy, and I wait before updating my strategy
		if (CurrentStep == 0)
		{
			//if the enemy is visible again - Stop the timer
			if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE || bBoneSeenFire)
			{
				LostEnemyTime = 0.0f;
			}

			//update the lost enemy timer
			else if (LostEnemyTime > 0.0f)
			{
				LostEnemyTime -= DeltaTime;

				if (LostEnemyTime <= 0.0f)
				{
					UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
					EventJump('AfterLostEnemy');
					return;
				}
			}
			else if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE &&
					!AI.EnemyInfo[AI.iEnemy].bLineTrace && !AI.EnemyInfo[AI.iEnemy].bEnemySeen)
			{
				UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
				EventJump('CheckCoverNearest');
				return;
			}
		}

		if (CurrentStep == 2 && AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE && !bProne)
		{
			plog("I can see enemy during spray so I stop Spray");
			AI.EnemyInfo[AI.iEnemy].bEnemySeen = true; //Reset vision to be sure we still update LastKnownLocation
			UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
			EventJump('AfterShoot');
			return;
		}

		//check if the enemy disappeared in the dark
		if (CurrentStep == 0 && AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE
			&& AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen && !bProne && !bBoneSeenFire &&
			CheckSpaceForSpray(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
		{
			if (AmIAloneInTeam() ||
				VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 800.0f)
			{
				plog("The Enemy disappeared in the dark so I spray fire in his direction.");
				EventJump('SprayFire');
				return;
			}
		}



		if (!bTooCloseTooAim)
			LastTimeTooCloseToAim = Level.TimeSeconds;

		if (CurrentStep == 1 && !bProne)
		{
			if (NPCIsCrouched())
				UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.AWaitCrouchGU);
			else
				UpdateGoal('IDShoot', MOVE_StandJog, , , , , , AI.EPawn.AWaitGU);

		}


		if (CurrentStep == 0 || CurrentStep == 2)
		{
			Dist = VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location);

			//plog("LastKnown:" $ AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation $ " NPC:" $ AI.EPawn.Location $ " Dist for FindBackDest: " $ Dist);

			if ((Level.TimeSeconds - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyTime) < 1.0f)
			{
				//check if the enemy is going in our direction
				if (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen &&
					(IsActorGoingInMyDirection(AI.Enemy) || bTooCloseTooAim) && (Level.TimeSeconds - LastStepBack) > 2.5f)
				{

					if (Dist < 700.0f)
					{
						//check for backward walk
						if (FindBackDest(StateEvent.EventLocation))
						{
							plog("The enemy is going in my direction... So I walk backward.");
							CleanUpAndGoToNextBehavior(TakeCover, 'BackShoot', StateEvent);
							return;
						}
					}
				}

				//when the enemy does not move
				else if (AI.Enemy.Velocity == vect(0, 0, 0) && Dist < 350.0f)
				{
					//check for backward walk
					if (FindBackDest(StateEvent.EventLocation))
					{
						plog("The enemy is to close... So I walk backward.");
						CleanUpAndGoToNextBehavior(TakeCover, 'BackShoot', StateEvent);
						return;
					}
				}
			}


			//Play good animation when firing
			if (!bProne)
			{
				if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE && bTooCloseTooAim)
				{
					plog("Not able to shoot enemy ... gun in geometry. (Enemy is seen)");
					UpdateGoal('IDShoot', , , , , , , , , , , , true); //No Shoot

					/*if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_SURPRISED)
					{
						if (FindBackDest(StateEvent.EventLocation))
						{
							plog("Go backshoot...");
							CleanUpAndGoToNextBehavior(TakeCover, 'BackShoot', StateEvent);
							return;
						}
					}*/

					if (NPCIsCrouched())
						UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.AWaitCrPkFd);
					else
						UpdateGoal('IDShoot', MOVE_StandJog, , , , , , AI.EPawn.AWaitStPkFd);


					//can I shoot the enemy stand?
					if (NPCIsCrouched() && CanHitEnemyStand())
					{
						UpdateGoal('IDShoot', MOVE_StandJog);
					}
					else
					{
						if (AI.EnemyInfo[AI.iEnemy].EPawn.bIsPlayerPawn)
						{
							TempVectA = GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

							//do not relocate on same place
							if (VSize2D(TempVectA - AI.EPawn.Location) > 0.1f)
							{
								if (CanNPCShoot(, TempVectA))
								{
									StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
									CleanUpAndGoToNextBehavior(TakeCover, 'ChargeRelocateSee', StateEvent);
									return;
								}
							}
						}
					}
				}
				else if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE && bTooCloseTooAim)
				{
					UpdateGoal('IDShoot', , , , , , , , , , , , true); //No Shoot
					UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);

					if (NPCIsCrouched())
						UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.AWaitCrPkFd);
					else
						UpdateGoal('IDShoot', MOVE_StandJog, , , , , , AI.EPawn.AWaitStPkFd);

					//be sure we don't try to find cover every frame...
					if ((Level.TimeSeconds - LastTimeCoverFailed) > 2.0f && LostEnemyTime <= 0.0f)
					{
						UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);

						plog("Not able to shoot enemy ... gun in geometry. (Enemy is invisible)");
						EventJump('LOST_ENEMY');
						return;
					}

					return;
				}
				else
				{
					UpdateGoal('IDShoot', , , , , , , , , , , , false); //Shoot

					HandleFiring();

				}
			}
			else
			{
				if (AI.bFiring)
					UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.ADivePrGUFr);
				else
					UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.ADivePrGUNt);
			}


			//check for Face-To-Face fire
			if (FaceToFaceTimer <= 0.0f)
			{
				//plog("FaceToFaceTimer: " $ FaceToFaceTimer);

				if (!bCheckingCover && AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE &&
					!AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen && CheckNPCIsInLineOfFire(false))
				{
					plog("NPC should move because in line of fire!!!");
					UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
					SendBarkRequest(AI_BARK_ATT_SOLO_ALERT, , BaC_SINGLE_BARK); // MClarke: Check bark match.
					EventJump('NewCover');
					return;
				}

				if (!bCheckingCover && CheckNPCIsInTarget() && GetEnemyAccuracy() < 0.5f)
				{

					if (FRand() < 0.3f && !bProne && CurrentStep != 2)
					{
						if (!NPCIsCrouched())
						{
							if ((Level.TimeSeconds - LastTimeBlocked) > 2.0f)
							{
								plog("Try to crouch while shooting");
								UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.AWaitCrouchGU,);
								FaceToFaceTimer = 5.0f;
							}
						}
					}

					else if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE && !bProne)
					{
						//check if the enemy is not too close to run for cover
						if (VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) > 800.0f
						   && LocationIsOkForProne(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) &&
							VSize(AI.Enemy.Location - AI.EPawn.Location) > 800.0f)
						{
							if (NPCIsCrouched())
							{
								UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
								EventJump('BeforeProne');
								return;
							}
							else
							{
								if (!bProne)
									UpdateGoal('IDShoot', MOVE_CrouchJog);
							}
						}

						else if (VSize(AI.Enemy.Location - AI.EPawn.Location) > 400.0f)
						{
							plog("I'm in target view so I check for better cover.");
							UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
							EventJump('CheckCover');
							return;
						}
						else
						{
							if (!bProne)
							{
								UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
								EventJump('MoveAndShoot');
								return;
							}
						}
					}
				}



				//we don't see the enemy anymore
				if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE && LostEnemyTime <= 0.0f && !bPolling)
				{
					if (!ShouldForceFire())
					{
						UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
						EventJump('LOST_ENEMY');
						return;
					}
					else
					{
						//force fire
						bForceFire = true;
					}
				}

				//if (!bForceFire && !bTooCloseTooAim && CanNPCShoot())
				//	bForceFire = true;

				UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);


				if (!bProne)
				{
					if (CheckNPCIsInLineOfFire(false))
					{
						if (!NPCIsCrouched())
						{
							plog("I'm not proning and I'm in the line of fire... So I crouch.");
							UpdateGoal('IDShoot', MOVE_CrouchJog);
						}
					}
					else
					{
						if (NPCIsCrouched() && CanHitEnemyStand() && !AI.EnemyInfo[AI.iEnemy].bLineTrace)
						{
							plog("##### I can shoot the enemy if I stand up ####");
							UpdateGoal('IDShoot', MOVE_StandJog);
						}
					}
				}
			}

			//FACE-TO-FACE
			else
			{
				//Check if we need help
				if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) == None && CheckNPCIsInLineOfFire(false) &&
					AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE && VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 500.0f)
				{
					//request final approach
					SendBarkRequest(AI_BARK_ATT_SOLO_ALERT, , BaC_SINGLE_BARK);

					RequestFinalApproach();
				}

				FaceToFaceTimer -= DeltaTime;

				if (!bProne && CheckNPCIsInTarget() && CurrentStep != 2)
				{
					if (!NPCIsCrouched())
					{
						if ((Level.TimeSeconds - LastTimeBlocked) > 2.0f)
						{
							if (!((Level.TimeSeconds - fTimeBeginState) < 2.0f &&
								AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE))
							{
								plog("I'm in a face-to-face fire and I'm in target view... so I crouch");
								UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.AWaitCrouchGU,);

								UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
								EventJump('CheckCover');
								return;
							}
						}
					}

					else if (!bCheckingCover && AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen &&
							VSize(AI.Enemy.Location - AI.EPawn.Location) > 800.0f)
					{
						if (LocationIsOkForProne(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
						{
							if (NPCIsCrouched())
							{
								UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
								EventJump('BeforeProne');
								return;
							}
							else
							{
								UpdateGoal('IDShoot', MOVE_CrouchJog);
							}
						}
					}
				}

				//update goal shoot
				if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE &&
					ShouldForceFire())
				{
					bForceFire = true;
				}


				//if (!bForceFire && !bTooCloseTooAim && CanNPCShoot())
				//	bForceFire = true;

				UpdateIDShoot(PortalFocus, bForceFire, bTooCloseTooAim);
			}
		}

		//Follow lastKnownLocation during SprayFire
		if (CurrentStep == 2)
		{
			if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE && bTooCloseTooAim)
			{
				UpdateGoal('IDShoot', MOVE_StandJog, , , false, , , AI.EPawn.AWaitStPkFd);

			}
			else
			{
				UpdateGoal('IDShoot', MOVE_StandJog, , , true, , , AI.EPawn.ASprayFire);
			}

			UpdateGoal('IDShoot', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, , AI.Enemy, ,);
		}

	}

//NAV MESH CHANGED//////////
NAVMESH_CHANGED:

	//update attack location
	bCheckingCover = true;
	CheckNearestAttackCorner(AI.Enemy, NewEvent.Label, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB, NewEvent.EventActor);
	bCheckingCover = false;

	if (PollResult)
	{
		TmpEvent.EventLocation = PollWorkDataCorner.vect;
		TmpEvent.EventNormal = PollWorkDataCorner.normal;
		TmpEvent.EventLocationB = PollWorkDataCorner.focus;
		TmpEvent.iValueB = PollWorkDataCorner.dir;
		TmpEvent.EventActor = NewEvent.EventActor;
		TmpEvent.EventTarget = AI.Enemy;
		CleanUpAndGoToNextBehavior('s_Retreat', 'Begin', TmpEvent);
	}

	Jump('SwitchWait');

//COOP MODE ////////////////////////////////////////////////////////////////////////////////////
SEE_OTHER_ENEMY:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	if (ShouldWeGoForOtherEnemy(Pawn(NewEvent.EventTarget)))
	{
		//change enemy
		AI.SetEnemy(Pawn(NewEvent.EventTarget));
	}

	//the other enemy is aiming at me
	else if (CheckNPCIsInLineOfFire(false, Pawn(NewEvent.EventTarget)))
	{
		//change enemy ... eventually take cover
		AI.SetEnemy(Pawn(NewEvent.EventTarget));
	}

	//other enemy is closer
	else if (VSize(AI.EPawn.Location - NewEvent.EventTarget.Location) < VSize(AI.EPawn.Location - AI.Enemy.Location))
	{
		if (!bProne)
			Jump('TimedShoot');
	}
	Jump('SwitchWait');

HEAR_OTHER_ENEMY:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);

	if (ShouldWeGoForOtherEnemy(Pawn(NewEvent.EventTarget)))
	{
		//change enemy
		AI.SetEnemy(Pawn(NewEvent.EventTarget));
	}

	//if the other enemy is close (do a timed Spray fire)
	else if (VSize(AI.EPawn.Location - NewEvent.EventTarget.Location) < 300.0f)
	{
		if (!bProne)
			Jump('TimedSpray');
	}

	Jump('SwitchWait');


TAKE_DAMAGE_OTHER_ENEMY:

	if (ShouldWeGoForOtherEnemy(Pawn(NewEvent.EventTarget)))
	{
		//change enemy
		AI.SetEnemy(Pawn(NewEvent.EventTarget));
	}

	//other enemy is closer
	else if (VSize(AI.EPawn.Location - NewEvent.EventTarget.Location) < VSize(AI.EPawn.Location - AI.Enemy.Location))
	{
		//change enemy ... eventually take cover
		AI.SetEnemy(Pawn(NewEvent.EventTarget));
	}
	else
	{
		if (!bProne)
			Jump('TimedShoot');
	}

	Jump('SwitchWait');


//////////////////////////////////////////////////////////////////////////////////////////

STOP_FINAL:
	if (!(TeamSeeEnemy() || TeamIsAlreadyFighting() || IsTeamInDanger()))
	{
		StateEvent.bFinished = true;
		NewEvent.EventType = AI_NONE;
		AddAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
	}
	Jump('SwitchWait');

TimedShoot:
	if (TimedShoot < 0.0f)
	{
		TimedShoot = 4.0f;

		if (NPCIsCrouched())
			GOAL_Shoot('IDTimedShoot', 20, NewEvent.EventTarget, MOVE_CrouchJog, , AI.EPawn.AWaitCrouchGU, 2.0f + (1.5f * FRand()));
		else
			GOAL_Shoot('IDTimedShoot', 20, NewEvent.EventTarget, MOVE_StandJog, , AI.EPawn.AWaitGU, 2.0f + (1.5f * FRand()));
	}

	Jump('SwitchWait');

TimedSpray:
	if (TimedShoot < 0.0f)
	{
		CurrentIdx = AI.GetEnemyIdx(NewEvent.EventTarget);

		if (CheckSpaceForSpray(NewEvent.EventTarget.Location, CurrentIdx))
		{
			GOAL_Shoot('IDTimedShoot', 20, NewEvent.EventTarget, , true, AI.EPawn.ASprayFire, 2.0f + (1.5f * FRand()), NewEvent.EventTarget.Location, true);
			TimedShoot = 4.0f;
		}
	}
	Jump('SwitchWait');

HEAR_WHISTLE:
HEAR_HEAVY_FOOTSTEP:
HEAR_QUIET_FOOTSTEP:
	SetOrganicFollow(NewEvent.EventTarget);
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	Jump('SwitchWait');

HEAR_GUNFIRE:
HEAR_EXPLOSION:
BACKUP_ATTACK:
CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
SwitchWait:
	Switch (CurrentStep)
	{
		case 0:
			Jump('WaitShoot');
			break;
		case 1:
			Jump('WaitReload');
			break;
		case 2:
			Jump('WaitSpray');
			break;
		case 3:
			Jump('WaitLook');
			break;
	}

SeeAlert:
	bNeedPeekCover = false;
SearchRequest:
HEAR_RICOCHET:
	Jump('SwitchWait');

SHOT_JUST_MISSED:
	SendBarkRequest(AI_BARK_ATT_TEAM_NEEDHELP, , BaC_SINGLE_BARK);
	AI.UpdateEnemyLocation(NewEvent.EventTarget, true, false);

	if (!bProne && (Level.TimeSeconds - LastTimeBlocked) > 2.0f)
	{
		CurrentIdx = AI.GetEnemyIdx(NewEvent.EventTarget);

		if (CurrentIdx >= 0)
		{
			if (!bCheckingCover && AI.EnemyInfo[CurrentIdx].bEnemyBonesSeen &&
				VSize(NewEvent.EventTarget.Location - AI.EPawn.Location) > 800.0f)
			{
				if (LocationIsOkForProne(AI.EnemyInfo[CurrentIdx].LastKnownEnemyLocation))
				{
					if (NPCIsCrouched())
					{
						Jump('BeforeProne');
					}
				}
			}
		}

		if (NPCIsCrouched())
		{
			plog("I'm crouched & just received SHOT MISSED so I check for Cover.");
			Jump('CheckCover');
		}
		else
		{
			plog("Shot just missed ... so I try to crouch");
			UpdateGoal('IDShoot', MOVE_CrouchJog, , , , , , AI.EPawn.AWaitCrouchGU,);
		}
	}
	Jump('SwitchWait');

REQUEST_FINALA:
	if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
	{
		bFinalApproach = true;
		CleanUpAndGoToNextBehavior(TakeCover, 'FinalApproach', StateEvent);
	}
	Jump('SwitchWait');

CHANGED_GRENADE:
TAKE_DAMAGE:

	DamageBark();
	CurrentIdx = AI.GetEnemyIdx(NewEvent.EventTarget);

	if (bProne)
	{
		if (AI.GetNPCCurrentGoalID() != 'IDTransition')
		{
			//Roll on the side - No tweening
			if (GetRollLocation(StateEvent.EventLocation, LastDir))
				GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGURo, MOVE_CrouchWalk, , , (LastDir == 1), 70.0f, , StateEvent.EventLocation, false);
		}
	}
	else
	{
		if ((Level.TimeSeconds - LastTimeBlocked) > 2.0f)
		{
			if (CurrentIdx >= 0)
			{
				if (!bCheckingCover && AI.EnemyInfo[CurrentIdx].bEnemyBonesSeen &&
					VSize(NewEvent.EventTarget.Location - AI.EPawn.Location) > 800.0f)
				{
					if (LocationIsOkForProne(AI.EnemyInfo[CurrentIdx].LastKnownEnemyLocation))
					{
						if (NPCIsCrouched())
						{
							Jump('BeforeProne');
						}
					}
				}
			}
			plog("I took dammage So I try to crouch.");
			UpdateGoal('', MOVE_CrouchJog, , , , , , AI.EPawn.AWaitCrouchGU,);
		}

		if (!bCheckingCover)
		{
			bCheckingCover = true;
			FindCover(StateEvent.EventTarget, StateEvent.EventLocation, true);
			StateEvent.EventLocation = PollWorkData.vect;
			bCheckingCover = false;

			if (PollResult)
			{
				SendBarkRequest(AI_BARK_ATT_TEAM_RETREAT);

				StateEvent.EventLocationB = StateEvent.EventTarget.Location;
				CleanUpAndGoToNextBehavior(TakeCover, 'FastCover', StateEvent);
			}
			else
			{
				Jump('CheckCoverNearest');
			}
		}
	}

	Jump('SwitchWait');

NewCover:
	bCheckingCover = true;
	FindCover(StateEvent.EventTarget, StateEvent.EventLocation, true);
	StateEvent.EventLocation = PollWorkData.vect;
	bCheckingCover = false;
	if (PollResult)
	{
		StateEvent.EventLocationB = StateEvent.EventTarget.Location;
		CleanUpAndGoToNextBehavior(TakeCover, 'FastCover', StateEvent);
	}
	Jump('SwitchWait');


TooFarFromEnemy:
	if (!AmIAloneInTeam() && AmIBestNPCToAdvance())
	{
		plog("Too far from the enemy so try to advance.");
		bCheckingCover = true;
		ShouldNPCAdvance(AI.Enemy, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB);
		bCheckingCover = false;

		if (PollResult)
		{
			if (bFinalApproach)
			{
				RequestFinalApproach();
			}
			else
			{
				//go to cover
				StateEvent.EventLocation = PollWorkDataCorner.vect;
				StateEvent.EventNormal = PollWorkDataCorner.normal;
				StateEvent.EventLocationB = PollWorkDataCorner.focus;
				StateEvent.iValueB = PollWorkDataCorner.dir;
				StateEvent.EventActor = None;
				CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
			}
		}
	}
	else
	{
		PollResult = false;
	}

	Jump('SwitchWait');


ChokeCover:

	plog("Try to find - Nearest from Enemy choke zone.");
	bCheckingCover = true;
	CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB, , AI.EnemyInfo[AI.iEnemy].iChokeZone);
	bCheckingCover = false;
	LastTimeChokePressure = Level.TimeSeconds;

	if (PollResult && !bFinalApproach)
	{
		//go to cover
		StateEvent.EventLocation = PollWorkDataCorner.vect;
		StateEvent.EventNormal = PollWorkDataCorner.normal;
		StateEvent.EventLocationB = PollWorkDataCorner.focus;
		StateEvent.iValueB = PollWorkDataCorner.dir;
		StateEvent.EventActor = None;
		CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);

	}
	else
	{
		GetChokeAttackPoint();

		if (PollResult)
		{
			if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) == None)
			{
				StateEvent.EventLocation = ChokeAttackLoc;
				StateEvent.EventTarget = AI.Enemy;
				CleanUpAndGoToNextBehavior(TakeCover, 'FireRelocateChoke', StateEvent);
			}
		}
		else
		{
			//Request final approach
			plog("Request Final Approach...");
			RequestFinalApproach();
		}

	}
	Jump('SwitchWait');

CheckCover:

	bFromFastCover = false;
	if (!NPCLocationIsSafe()) //FastCover
	{
		bCheckingCover = true;
		FindCover(StateEvent.EventTarget, StateEvent.EventLocation, CheckNPCIsInLineOfFire(false));
		StateEvent.EventLocation = PollWorkData.vect;
		bCheckingCover = false;
		if (PollResult)
		{
			StateEvent.EventLocationB = StateEvent.EventTarget.Location;
			CleanUpAndGoToNextBehavior(TakeCover, 'FastCover', StateEvent);
		}
		else
		{
			bFromFastCover = true;
			Jump('CheckCoverNearest');
		}
	}
	else
	{
		Jump('CheckCoverNearest');
	}

	Jump('BeginNoTimer');

CheckCoverNearest:
	bCheckingCover = true;
	CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB);
	bCheckingCover = false;

	if (PollResult &&  (!bFinalApproach || bFromFastCover))
	{
		if (PathGoingThroughtLadder())
		{
			plog("Path going throught ladder...");
			if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, false, false))
			{
				plog("AttackPoint found.");
				CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
			}
		}

		SendBarkRequest(AI_BARK_ATT_TEAM_RETREAT);

		StateEvent.EventLocation = PollWorkDataCorner.vect;
		StateEvent.EventNormal = PollWorkDataCorner.normal;
		StateEvent.EventLocationB = PollWorkDataCorner.focus;
		StateEvent.iValueB = PollWorkDataCorner.dir;
		StateEvent.EventActor = None;
		CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
	}
	else
	{
		if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, false, false))
		{
			plog("AttackPoint found.");
			CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
		}

		if (bShouldHandleOtherEnemy && SwitchWithOtherEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
		{
			plog("switch enemy ... because we did'nt find corner.");
			AI.SetEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn);
		}

		if (bNeedReload)
			Jump('ReloadNow');
	}
	Jump('BeginNoTimer');

SHOT_BLOCKED:
	if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, false, false))
	{
		plog("AttackPoint found.");
		CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
	}

	//check nearest attack corner
	bCheckingCover = true;
	CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB);
	bCheckingCover = false;

	if (PollResult && !bFinalApproach)
	{
		StateEvent.EventLocation = PollWorkDataCorner.vect;
		StateEvent.EventNormal = PollWorkDataCorner.normal;
		StateEvent.EventLocationB = PollWorkDataCorner.focus;
		StateEvent.iValueB = PollWorkDataCorner.dir;
		StateEvent.EventActor = None;
		CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
	}
	else
	{
		if (bShouldHandleOtherEnemy && SwitchWithOtherEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
		{
			plog("switch enemy ... because we did'nt find corner.");
			AI.SetEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn);
		}
		else
		{
			TempVectA = GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

			//do not relocate on same place
			if (VSize2D(TempVectA - AI.EPawn.Location) > 0.1f)
			{
				if (CanNPCShoot(, TempVectA))
				{
					StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
					CleanUpAndGoToNextBehavior(TakeCover, 'FireRelocate', StateEvent);
				}
			}
		}
	}

	Jump('SwitchWait');

MoveAndShoot:
	//move and shoot TODO: Find lateral destination
	if (AI.GetNPCCurrentGoalID() != 'IDTransition')
	{
		if (VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) > 125.0f)
		{
			if (FindCloseMove(AI.iEnemy, StateEvent.EventLocation, StateEvent.iValue))
			{
				//StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
				CleanUpAndGoToNextBehavior(TakeCover, 'MoveAndShoot', StateEvent);
			}

		}
		FaceToFaceTimer = 5.0f;
		if (bNeedReload)
			Jump('ReloadNow');
	}
	Jump('SwitchWait');


OUT_OF_SIGHT:
	StateEvent.EventLocation = StateEvent.EventTarget.Location;

	//check if the enemy is moving & Facing Back the NPC
	if (VSize(AI.Enemy.Velocity) > 0.0f && AmIAloneInTeam())
	{
		if (EnemyFaceBackNPC())
		{
			if (CurrentStep == 1)
			{
				bNeedFireRelocate = true;
				Jump('SwitchWait');
			}
			else
			{
				//do not relocate on same place
				if (VSize2D(GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) - AI.EPawn.Location) > 0.1f)
				{
					StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
					CleanUpAndGoToNextBehavior(TakeCover, 'FireRelocate', StateEvent);
				}
			}
		}
	}
	else if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
	{
		plog("The Enemy disappear in the dark so I check for Cover.");
		Jump('CheckCover');
	}

	Jump('SwitchWait');

LOST_ENEMY:
	if (LostEnemyTime <= 0.0f)
	{
		UpdateGoal('IDShoot', , , , , , , , 2.0f);
		LostEnemyTime = FRand() + 1.0f;
	}
	Jump('SwitchWait');

AfterLostEnemy:

	if (!AmIAloneInTeam() && !IsTeamInAttackMode())
	{
		if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 1000.0f, true))
		{
			plog("Try to reach alarm panel before looking for the player.");
			NewEvent.iValue = SEARCH_ENEMY;
			AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
		}

		plog("I lost the enemy and the team is no longer in attack... so go search.");
		StateEvent.EventLocation	= AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
		StateEvent.EventTarget		= AI.EnemyInfo[AI.iEnemy].EPawn;
		CleanUpAndGoToNextBehavior(Search, 'begin', StateEvent);
	}

	if (!ComputePortalFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, StateEvent.EventLocationB))
		StateEvent.EventLocationB = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

	if (!AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen || TooCloseToAim(StateEvent.EventLocationB))
	{
		plog("Try to find - Nearest");
		bCheckingCover = true;
		CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB);
		bCheckingCover = false;

		//check for final approach
		if (PollResult && bFinalApproach)
		{
			StateEvent.EventLocation = PollWorkDataCorner.vect;
			StateEvent.EventNormal = PollWorkDataCorner.normal;
			StateEvent.EventLocationB = PollWorkDataCorner.focus;
			StateEvent.iValueB = PollWorkDataCorner.dir;
			StateEvent.EventActor = None;

			if (IsTeamReadyForFinalApproach())
			{
				plog("Team is ready for final approach");

				if (AmIAloneInTeam())
				{
					plog("I'm alone in the team so check for alarm panels.");
					if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 1000.0f, true))
					{
						plog("Try to reach alarm panel before looking for the player.");
						NewEvent.iValue = SEARCH_ENEMY;
						AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
					}
				}

				if (TeamIsAlreadyFighting())
				{
					plog("Join Final Approach!");
					bFinalApproach = true;
					CleanUpAndGoToNextBehavior(TakeCover, 'FinalApproach', StateEvent);
				}
				else if (AmIBestNPCToAdvance())
				{
					plog("I'm the best NPC to advance... So I go for final approach.");
					CleanUpAndGoToNextBehavior(TakeCover, 'FinalApproach', StateEvent);
				}
			}

			if (ComputeFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, StateEvent.EventLocationB))
			{
				if (ShouldIThrowFragGrenade(StateEvent.EventLocationB))
				{
					AddAndGoToNextBehavior('s_ThrowFragGrenade', 'FromFire', StateEvent);
				}
			}
			//Stay there and wait for partners
			//TODO: Switch focus with last border
			Jump('SwitchWait');
		}
		else
		{
			if (CurrentStep == 1)
			{
				if (PollResult)
					bNeedPeekCover = true;
				Jump('WaitReload');
			}
			else
			{
				if (PollResult)
				{
					if (PathGoingThroughtLadder())
					{
						plog("Path going throught ladder...");
						if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, false, false))
						{
							plog("AttackPoint found.");
							CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
						}
					}

					StateEvent.EventLocation = PollWorkDataCorner.vect;
					StateEvent.EventNormal = PollWorkDataCorner.normal;
					StateEvent.EventLocationB = PollWorkDataCorner.focus;
					StateEvent.iValueB = PollWorkDataCorner.dir;
					StateEvent.EventActor = None;
					CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
				}
				else
				{
					//check if there is no another enemy we could try
					if (bShouldHandleOtherEnemy && SwitchWithOtherEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
					{
						plog("switch enemy ... because we did'nt find corner.");
						AI.SetEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn);
						Jump('SwitchWait');
					}
					else
					{
						StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
						StateEvent.EventLocationB = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

						if (AmIBestNPCToAdvance() || AmIAloneInTeam())
						{
							if (AmIAloneInTeam())
							{
								SendBarkRequest(AI_BARK_ATT_SOLO_FIRING); // MClarke: Check bark match.

								if (ComputeFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, StateEvent.EventLocationB))
								{
									if (ShouldIThrowFragGrenade(StateEvent.EventLocationB))
									{
										AddAndGoToNextBehavior('s_ThrowFragGrenade', 'FromFire', StateEvent);
									}
								}

								//if we are crouched and close from the enemy then stay crouch
								if (NPCIsCrouched() && VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 300.0f)
									CleanUpAndGoToNextBehavior(Search, 'FastCrouchApproach', StateEvent);
								else
								{
									StateEvent.EventLocation	= AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
									StateEvent.EventTarget		= AI.EnemyInfo[AI.iEnemy].EPawn;
									CleanUpAndGoToNextBehavior(Search, 'FastApproach', StateEvent);
								}
							}
							else
							{
								if (IsTeamReadyForFinalApproach() && AI.AIManager.GetFinalApproachNPC(AI.Enemy) == None)
								{
									plog("Instigate final approach...");
									bFinalApproach = true;
									CleanUpAndGoToNextBehavior(TakeCover, 'FinalApproach', StateEvent);
								}
							}

							if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, false, false))
							{
								plog("AttackPoint found.");
								CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
							}
						}
						else
						{
							if (IsTeamReadyForFinalApproach())
							{
								//Request final approach
								plog("Request final approach...");
								RequestFinalApproach();
								Jump('FaceToFace');
							}

							else if (ComputeFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, StateEvent.EventLocationB))
							{
								if (ShouldIThrowFragGrenade(StateEvent.EventLocationB))
								{
									AddAndGoToNextBehavior('s_ThrowFragGrenade', 'FromFire', StateEvent);
								}
							}

							if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, false, false))
							{
								plog("AttackPoint found.");
								CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
							}
						}
					}
				}
			}
		}
	}
	else
	{
		if (IsTeamReadyForFinalApproach())
		{
			//Request final approach
			plog("Request final approach...");
			RequestFinalApproach();
		}

		Jump('LostSeeEnemyBones');
	}

	Jump('SwitchWait');

LostSeeEnemyBones:

	if (AmIBestNPCToAdvance())
	{
		if (AmIAloneInTeam())
		{
			plog("I lost the Enemy but the bones still reachable ... so I go where I think the enemy is");
			StateEvent.EventLocation	= AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
			StateEvent.EventTarget		= AI.EnemyInfo[AI.iEnemy].EPawn;
			CleanUpAndGoToNextBehavior(Search, 'FastApproach', StateEvent);
		}
		else
		{
			Jump('TooFarFromEnemy');
		}
	}
	Jump('SwitchWait');

//SHOT_BLOCKED:
//	if (!bProne && CurrentStep == 0)
//	{
//		if (NewEvent.EventTarget.bIsNPCPawn && !EPawn(NewEvent.EventTarget).bIsCrouched)
//		{
//			Jump('AskToGoDown');
//		}
//
//		//are we crouched?
//		else if (NPCIsCrouched())
//		{
//			//stand up
//			if (AI.GetNPCCurrentMoveFlag() != MOVE_StandJog)
//			{
//				plog("I'm Shot blocked and I'm crouched ... So I stand up");
//				LastTimeBlocked = Level.TimeSeconds;
//				AI.EPawn.bWantsToCrouch = false;
//				UpdateGoal('IDShoot', MOVE_StandJog, , , , , , AI.EPawn.AWaitGU,);
//
//			}
//		}
//		else
//		{
//			Jump('AskToGoDown');
//		}
//	}
//	Jump('SwitchWait');

AskToGoDown:
	if (CurrentStep == 0)
	{
		//check if the target is a NPC pawn
		if (NewEvent.EventTarget.bIsNPCPawn)
		{
			//the blocking NPC is crouhed?
			if (!(EPawn(NewEvent.EventTarget).bIsCrouched /*|| EPawn(NewEvent.EventTarget).bWantsToCrouch*/))
			{
				//Goal_Anim('IdSign', 15, 'SignStAlDn0');

				//tell the NPC to get down
				AI.AIEvent.EventType	= AI_GET_DOWN;
				AI.AIManager.AIEventCallBack(EAIPawn(NewEvent.EventTarget).AI, AI.AIEvent);
			}
		}
	}

	Jump('SwitchWait');

GET_DOWN:
	if (CurrentStep == 0)
	{
		if (!bProne)
		{
			FaceToFaceTimer = 3.0f;
			plog("I received the order to get down... So I Crouch");
			UpdateGoal('IDShoot', MOVE_CrouchJog);
		}
	}
	Jump('SwitchWait');


NEED_RELOAD:
	//check if we need to take cover before reloading
	//The has is gun out OR The player is facing us
	bNeedReload = true;

	//During spray fire?
	if (CurrentStep == 2)
	{
		bNeedReload = true;

		if (CheckAlarmSwitch(TmpEvent.EventTarget, TmpEvent.EventLocation, 800.0f, false))
		{
			plog("After Sprayfire run to an alarm panel...");
			TmpEvent.iValue = 0;
			AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', TmpEvent);
		}

		Jump('CheckCover');
	}

	if (bProne)
	{
		if (!AmIAloneInTeam())
		{
			bNeedReload = true;
			Jump('CheckCover');
		}
		else
			Jump('ReloadNow');
	}

	if (CheckAlarmSwitch(TmpEvent.EventTarget, TmpEvent.EventLocation, 600.0f, false))
	{
		plog("Before reloading run to an alarm panel...");
		TmpEvent.iValue = 0;
		bNeedReload = true;
		AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', TmpEvent);
	}

	if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_SURPRISED)
	{
		plog("I'm too close from the enemy to reload... So I try to find cover.");
		Jump('CheckCover');
	}
	else if (CheckNPCIsInTarget())
	{
		plog("I'm in the target so I go check for cover... before reloading.");
		bNeedReload = true;
		Jump('CheckCover');
	}
	else if (CheckEnemyGunOut())
	{
		PollResult = false;
		bCheckingCover = true;

		//Don't try to advance if someone in fire fight
		if (IsTeamInDanger() || !AmIBestNPCToAdvance())
		{
			plog("Try to find - Nearest");
			CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB);

		}
		else
		{
			plog("Try to find - Advance");
			if (AI.EnemyInfo[AI.iEnemy].iChokeZone >= 0 && CurrentNPCChokeZone != AI.EnemyInfo[AI.iEnemy].iChokeZone)
				ShouldNPCAdvance(AI.Enemy, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB, AI.EnemyInfo[AI.iEnemy].iChokeZone);
			else
				ShouldNPCAdvance(AI.Enemy, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB);
		}
		bCheckingCover = false;

		if (PollResult && !bFinalApproach)
		{
			StateEvent.EventLocation = PollWorkDataCorner.vect;
			StateEvent.EventNormal = PollWorkDataCorner.normal;
			StateEvent.EventLocationB = PollWorkDataCorner.focus;
			StateEvent.iValueB = PollWorkDataCorner.dir;
			StateEvent.EventActor = None;
			HackReload();
			CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
		}
	}

ReloadNow:
	if (CurrentStep != 1)
	{
		AI.EPawn.HandItem.GotoState('s_Reloading'); //be sure weapon is in reloading state
		if (bProne)
		{
			ResetGoals(1);
			Goal_Anim('IdReload', , 15, AI.EPawn.ADivePrGURd);
		}
		else if (NPCIsCrouched())
		{
			ResetGoals(1);
			Goal_Anim('IdReload', , 15, AI.EPawn.AReloCrGUNt, , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, , , , , ,);
		}
		else
		{
			ResetGoals(1);
			Goal_Anim('IdReload', , 15, AI.EPawn.AReloStGUNt, , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, , , , , ,);
		}
		CurrentStep = 1;
		Jump('WaitReload');
	}
	else
		Jump('SwitchWait');

WaitReload:
	WaitForGoal(GOAL_Anim, , , 'IdReload');
	bNeedReload = false;
	EWeapon(AI.EPawn.HandItem).ForceReload();
	if (bProne)
		Jump('ProneFire');
	else if (bNeedFireRelocate)
	{
		//do not relocate on same place
		if (VSize2D(GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) - AI.EPawn.Location) > 0.1f)
		{
			StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
			CleanUpAndGoToNextBehavior(TakeCover, 'FireRelocate', StateEvent);
		}
	}
	if (bNeedPeekCover)
		CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
	else if (bNeedSprayFire)
		Jump('AfterSpray');
	else
		Jump('AfterShoot');

WaitShoot:
	WaitForGoal(GOAL_Shoot, , , 'IDShoot');
	Jump('AfterShoot');

WaitSpray:
	WaitForGoal(GOAL_Shoot, , , 'IDShoot');
	Jump('AfterSpray');

AfterSpray:
	bNeedSprayFire = false;
	CurrentStep = 0;

	GOAL_Shoot('IDShoot', 10, StateEvent.EventTarget, MOVE_StandJog, , AI.EPawn.AWaitGU);

	if (AI.EnemyInfo[AI.iEnemy].bEnemySeen)
		Jump('FireNoReset');
	else
	{
		Goal_Wait('IDStandWait', 11, MOVE_StandJog, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

		//Do not go in search mode, just after lost enemy. Check for cover instead.
		if (!AmIAloneInTeam())
		{
			if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
			{
				if (TeamSeeEnemy() ||  VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EnemyInfo[AI.iEnemy].EPawn.Location) < 350.0f)
					Jump('CheckCover');
				else
				{
					if (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
					{
						RequestFinalApproach();
					}

					Jump('CheckCover');
				}
			}
			else
			{
				Jump('CheckCover');
			}
		}
		else
		{
			if (CheckAlarmSwitch(TmpEvent.EventTarget, TmpEvent.EventLocation, 800.0f, false))
			{
				plog("After Sprayfire run to an alarm panel...");
				TmpEvent.iValue = 0;
				AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', TmpEvent);
			}
			else
			{
				if (ComputeFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, StateEvent.EventLocationB))
				{
					if (ShouldIThrowFragGrenade(StateEvent.EventLocationB))
					{
						AddAndGoToNextBehavior('s_ThrowFragGrenade', 'FromFire', StateEvent);
					}
				}

				if (IsTeamReadyForFinalApproach() ||
					(VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EnemyInfo[AI.iEnemy].EPawn.Location) > 350.0f))
				{
					plog("Ready to approach OR Enemy not standing at lastKnown - After sprayfire go fast approach to lastKnownLocation");
					StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
					StateEvent.EventLocationB = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
					CleanUpAndGoToNextBehavior(Search, 'FastApproach', StateEvent);
				}
				else
				{
					//try to go prone
					if (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen &&
					   LocationIsOkForProne(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
					{
						CleanUpAndGoToNextBehavior(Fire, 'ProneFire', StateEvent);
					}
				}
			}
		}
	}
	Jump('BeginNoTimer');

BeforeProne:
	CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB);

	if (PollResult && !bFinalApproach && VSize(PollWorkDataCorner.vect - AI.EPawn.Location) < 350.0f)
	{
		plog(" * Prone is rejected because a close cover is available *");
		StateEvent.EventLocation = PollWorkDataCorner.vect;
		StateEvent.EventNormal = PollWorkDataCorner.normal;
		StateEvent.EventLocationB = PollWorkDataCorner.focus;
		StateEvent.iValueB = PollWorkDataCorner.dir;
		StateEvent.EventActor = None;
		HackReload();
		CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
	}
	else
		Jump('ProneFire');

ProneFire:
	ResetGoals(1);
	if (!bProne)
	{
		GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk, , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true);
	}
	ResetStateVariables();
	bProne = true;
	FaceToFaceTimer = 5.00f;
	Jump('SetShoot');

SprayFire:
	ResetStateVariables();
	ResetGoals(1);

	if (AmIAloneInTeam() ||
		VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 800.0f)
	{
		if (CheckSpaceForSpray(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
		{
			SendBarkRequest(AI_BARK_ATT_SOLO_FIRING, , BaC_SINGLE_BARK);

			bNeedSprayFire = true;
			AI.bFocusWithGun = true;
			CurrentStep = 2;
			GOAL_Shoot('IDShoot', 10, AI.EnemyInfo[AI.iEnemy].EPawn, , true, AI.EPawn.ASprayFire, 3.0f + (1.5f * FRand()), AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true);
			Jump('WaitSpray');
		}
		else
			Jump('FaceToFace');
	}
	else
	{
		//if (LocationIsOkForProne(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
		//	Jump('BeforeProne');

		Jump('FaceToFace');
	}

AfterRelocateBoneSeen:
	bBoneSeenFire = true;
	ResetStateVariables();
	Jump('SetShoot');

ContinueBehavior:
Begin:
	AI.SetEnemy(StateEvent.EventTarget, false);

	if (bProne)
	{
		FaceToFaceTimer = 3.00f;
	}
	else
	{
		FaceToFaceTimer = 5.00f;
	}

BeginNoTimer:

	ResetGoals(1);

	if (bProne)
	{
		bProne = false;
		GOAL_Anim('IDTransition', , 90, AI.EPawn.ADivePrGDEF, MOVE_CrouchWalk);
	}


	plog("Begin -  bProne:" $ bProne $ " AI.iEnemy:" $ AI.iEnemy $ " LastEnemyVisualEvent:" $ AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent $ " bEnemyBonesSeen:" $ AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen);
	if (!bProne && (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE) && (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen || AI.EnemyInfo[AI.iEnemy].bLineTrace))
		Jump('SprayFire');

	Jump('FireNoReset');

AfterRelocate:
	ResetGoals(1);
	AI.SetEnemy(StateEvent.EventTarget, false);

	if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
	{
		if (!bProne && (AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen || AI.EnemyInfo[AI.iEnemy].bLineTrace))
			Jump('SprayFire');

		FaceToFaceTimer = 3.00f;

		if (!IsTeamInAttackMode() || AmIAloneInTeam())
		{
			plog("I lost the enemy after fire relocate... so go search.");
			StateEvent.bFinished = true;
			NewEvent.EventType = AI_NONE;
			AddAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
		}
	}

	Jump('FireNoReset');

LookAfter:
	ResetGoals(1);
	CurrentStep = 3;
	Goal_Wait('IDLook', 10, MOVE_StandJog, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, 5.0f);
	Jump('WaitLook');

WaitLook:
	WaitForGoal(GOAL_Wait, , , 'IDLook');
	if (!IsTeamInAttackMode() || AmIAloneInTeam())
	{
		plog("I lost the enemy after fire relocate... so go search.");
		StateEvent.bFinished = true;
		StateEvent.EventType = AI_NONE;
		AddAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
	}
	Jump('FireNoReset');

FaceToFacePeek:
	bNoCrouch = true;

AfterDestOccupied:
	ResetGoals(1);
	ResetStateVariables();
	FaceToFaceTimer = 0.00f;
	LostEnemyTime = 0.1f;
	AI.SetEnemy(StateEvent.EventTarget, false);

	if (!ComputePortalFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, StateEvent.EventLocationB))
		StateEvent.EventLocationB = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

	if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE && TooCloseToAim(StateEvent.EventLocationB))
	{
		plog("I see the enemy but I'm too close aim...");
		if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, true, true))
		{
			plog("AttackPoint found.");
			CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
		}
	}

	Jump('SetShoot');

AfterAttackPoint:
FaceToFace:
	ResetGoals(1);
	ResetStateVariables();
	FaceToFaceTimer = 3.00f;
	AI.SetEnemy(StateEvent.EventTarget, false);
	Jump('SetShoot');

AfterShoot:
	if (NeedToReload())
	{
		if (bProne)
			Goal_Wait('IDProneWait', 10, MOVE_CrouchJog, , , 'DivePrGUNt2');
		else
		{
			if (NPCIsCrouched())
				Goal_Wait('IDCrouchWait', 10, MOVE_CrouchJog, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
			else
				Goal_Wait('IDStandWait', 10, MOVE_StandJog, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
		}
		Jump('NEED_RELOAD');
	}

	ResetGoals(1);
	Jump('SetShoot');

HIT_ENEMY:
	bEnemyHit = true;
	Jump('SwitchWait');

FireNoReset:
	ResetStateVariables();
	AI.SetEnemy(StateEvent.EventTarget, false);

SetShoot:
	CurrentStep = 0;
	AI.bFocusWithGun = true;
	bEnemyHit = false;

	if ((Level.TimeSeconds - fTimeBeginState) > 3.0f)
	{
		if (ComputeFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, StateEvent.EventLocationB))
		{
			if (ShouldIThrowFragGrenade(StateEvent.EventLocationB))
			{
				AddAndGoToNextBehavior('s_ThrowFragGrenade', 'FromFire', StateEvent);
			}
		}
	}

	//check for force final approach
	if (VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EnemyInfo[AI.iEnemy].EPawn.Location) > 350.0f)
	{
		plog("The Enemy is not standing anymore at lastKnownlocation...");

		if (AmIAloneInTeam())
		{
			if ((Level.TimeSeconds - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyTime) > 15.0f)
			{
				plog(" so go search");
				NewEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
				NewEvent.EventType = AI_NONE;
				CleanUpAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
			}
		}
		else
		{
			plog(" so trigger final approach");
			RequestFinalApproach(true);
		}
	}


	if (bProne)
	{
		plog("Starting prone fire");
		GOAL_Shoot('IDShoot', 10, StateEvent.EventTarget, MOVE_CrouchJog, , AI.EPawn.ADivePrGUNt);
		Jump('WaitShoot');
	}
	else
	{
		if (!ComputePortalFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, StateEvent.EventLocationB))
			StateEvent.EventLocationB = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

		if (NPCIsCrouched() && AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
		{
			if (TooCloseToAim(StateEvent.EventLocationB) && CanHitEnemyStand())
				bNoCrouch = true;
		}

		if (NPCIsCrouched() && !bNoCrouch)
		{
			plog("I'm crouched so I Stay crouched to fire enemy");


			//Do we have enough space to aim with the gun (geometry check)
			if (TooCloseToAim(StateEvent.EventLocationB))
			{
				AI.bFocusWithGun = false;
				GOAL_Shoot('IDShoot', 10, StateEvent.EventTarget, MOVE_CrouchJog, , AI.EPawn.AWaitCrPkFd, , StateEvent.EventLocationB);
			}
			else
				GOAL_Shoot('IDShoot', 10, StateEvent.EventTarget, MOVE_CrouchJog, , AI.EPawn.AWaitCrouchGU, , StateEvent.EventLocationB);
		}
		else
		{
			plog("I'm Stand so I Stay Stand to fire enemy");
			bNoCrouch = false;

			if (TooCloseToAim(StateEvent.EventLocationB))
			{
				AI.bFocusWithGun = false;
				GOAL_Shoot('IDShoot', 10, StateEvent.EventTarget, MOVE_StandJog, , AI.EPawn.AWaitStPkFd, , StateEvent.EventLocationB);
			}
			else
				GOAL_Shoot('IDShoot', 10, StateEvent.EventTarget, MOVE_StandJog, , AI.EPawn.AWaitGU, , StateEvent.EventLocationB);
		}

		if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE &&  FaceToFaceTimer <= 0)
		{
			if (IsTeamReadyForFinalApproach())
			{
				//Request final approach
				plog("Request final approach...");
				RequestFinalApproach();
			}

			Jump('LOST_ENEMY');
		}
		else
			Jump('WaitShoot');
	}

}

//////////////////////////////////////////////////////////////////////////////////////////
//Shoot the Enemy (Peeking Left-Right-Up)
//
//CurrentStep 0 = Wait corner
//CurrentStep 1 = Peeking
//CurrentStep 2 = Reloading
//CurrentStep 3 = PeekIn
//CurrentStep 4 = Peekout
//
//////////////////////////////////////////////////////////////////////////////////////////
state s_PeekFire extends s_Default
{
	function BeginState()
	{
		bReadyForCoverFire = false;
		bCoverFireNeeded = false;
		bFinalApproach = false;
		bReadyToAdvance = false;
		CriticalCorner = -1;
		bInAttack = true;
		bInSearch = false;
		bCheckingCover = false;
		PeekLookAt = 0.0f;
		LastShotMissed = 0.0f;
		bShotWasBlocked = false;
		bNoPeekOut = false;
		fTimeBeginState = Level.TimeSeconds;
		bNoStand = false;
		bNoCrouch = false;
		bNoCoverAvailable = false;
		bAvoidCurrent = false;
		bPeekFocusSecondTry = false;
		bTmpPeekUp = false;
		AI.AIManager.UnSubscribeToChangedActorManager(AI.EPawn);
		SendPreAttackPatternEvent();
		AI.EPawn.bDontPlayDamageAnim = false;
		UnLockDoor();
		LastTimeCoverFound = Level.TimeSeconds;
		LastTimeCoverFailed = 0.0f;
		TimeInTargetView = 0.0f;
		bFirstTimeChokeDoor = true;
		bWaitGrenadeThrower = false;
		CoverLocation = vect(0, 0, 0);
	}

	function EndState()
	{
		AI.AIManager.SubscribeToChangedActorManager(AI.EPawn);
		if (bReadyToAdvance)
			PrepareTeamForCoverFire(false);
		bReadyToAdvance = true;
		bNoCoverAvailable = false;
		PeekHelper = None;
		bWaitGrenadeThrower = false;
		AI.AimOriginalDir = vect(0, 0, 0);
	}

	event bool CanPerformSwitchTransition()
	{
		if (CurrentStep == 0)
			return true;
		else
			return false;
	}

	event PostSwitchTransition()
	{
		//EventJump('PrepareToPeek');

		if (PeekCorner.BorderInfo == 2 || PeekCorner.BorderInfo == 66)
		{
			PeekMoveFlag = MOVE_CrouchWalk;
			AI.EPawn.UpdatePeekingAnimationSet(StateEvent.iValueB, true, false);
		}
		else
		{
			PeekMoveFlag = MOVE_StandWalk;
			AI.EPawn.UpdatePeekingAnimationSet(StateEvent.iValueB, false, PeekCorner.bBTW);
		}

	}

	function PollingTick(float DeltaTime)
	{
		local float DiffDist;
		local vector NewLoc;

		//follow organic
		if (DoOrganicFollow(NewLoc))
			AI.UpdateEnemyLocation(FollowTarget, false, true);

		if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None)
		{
			if (GetFinalApproachDiffDist(AI.AIManager.GetFinalApproachNPC(AI.Enemy), DiffDist))
			{
				if (CurrentStep == 0)
				{
					//check the leader in approach
					if (DiffDist < -45.0f)
					{
						plog("Join Final Approach!");
						bFinalApproach = true;
						EventJump('Advance');
						return;
					}
				}
			}
		}

		if (AI.EnemyInfo[AI.iEnemy].bLineTrace &&
			VSize(AI.EnemyInfo[AI.iEnemy].EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 200.0f)
		{
			plog("Line Trace with Enemy from Peek Location...");
			CleanUpAndGoToNextBehavior(Fire, 'begin', StateEvent);
			return;
		}
		else if (IsTeamInDanger() && AI.EnemyInfo[AI.iEnemy].EPawn.bIsPlayerPawn)
		{
			if (!CornerCanSeePoint(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true))
			{
				if (VSize2D(GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) - AI.EPawn.Location) > 0.1f)
				{
					plog("Help team if we are not in target view & cannot see enemy by peeking!");
					StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
					StateEvent.EventTarget = AI.Enemy;
					CleanUpAndGoToNextBehavior(TakeCover, 'ChargeRelocate', StateEvent);
					return;
				}
			}
		}
	}

	function Tick(float DeltaTime)
	{
		local int bFwd, NoGround, iEnemyIdx;
		local vector Focus;
		local bool bCornerValid, bRelocate, bTestA, bTestB, bInTarget;
		local float DiffDist;
		local vector NewLoc;

		TickFlashlight(DeltaTime, true);

		//follow organic
		if (DoOrganicFollow(NewLoc))
			AI.UpdateEnemyLocation(FollowTarget, false, true);

		TimedShoot -= DeltaTime;
		bInTarget = CheckNPCIsInTarget(AI.Enemy);
		NoGround = 0;

		//////////////////////////////////////////////////
		//Check if NPC in target view
		if (bInTarget)
			TimeInTargetView += DeltaTime;
		else
			TimeInTargetView = 0.0f;

		/*if (PeekCorner.bBTW)
		{
			if (CurrentStep == 1)
				AI.AimOriginalDir = -Vector(AI.EPawn.Rotation);
			else
				AI.AimOriginalDir = Vect(0, 0, 0);

		}*/


		//force reload if necessary
		if (CurrentStep != 2 && NeedToReload())
		{
			EventJump('NEED_RELOAD');
			return;
		}

		if (!bShouldHandleOtherEnemy && IsTeamInDanger())
		{
			if (CurrentStep == 1)
			{
				bPeekInFast = true;
				EventJump('PeekIn');
				return;
			}


			else if (CurrentStep == 0 && !bInTarget && AI.EnemyInfo[AI.iEnemy].EPawn.bIsPlayerPawn)
			{
				if (!CornerCanSeePoint(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true))
				{
					if (VSize2D(GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) - AI.EPawn.Location) > 0.1f)
					{
						plog("Help team if we are not in target view & cannot see enemy by peeking!");
						StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
						StateEvent.EventTarget = AI.Enemy;
						CleanUpAndGoToNextBehavior(TakeCover, 'ChargeRelocate', StateEvent);
						return;
					}
				}
			}
		}


		////////////////////////////////////////////////////////////////////////////////
		//Check if we need to put pressure on the player
		if (AI.EnemyInfo[AI.iEnemy].EPawn.bIsPlayerPawn &&
			AI.EnemyInfo[AI.iEnemy].iChokeZone >= 0 &&
			AI.EnemyInfo[AI.iEnemy].iChokeZone != PeekCorner.iChokeID &&
			CurrentNPCChokeZone != AI.EnemyInfo[AI.iEnemy].iChokeZone &&
			AI.EnemyInfo[AI.iEnemy].LastTimeChokeZoneChanged > 0.0f &&
			(Level.TimeSeconds - AI.EnemyInfo[AI.iEnemy].LastTimeChokeZoneChanged) > 2.0f &&
			(Level.TimeSeconds - LastTimeChokePressure) > 0.5f)
		{
			if (!bCheckingCover)
			{
				if (CurrentStep == 1)
				{
					EventJump('PeekIn');
				}
				else if (CurrentStep == 0)
				{
					plog("Put pressure on the player");
					EventJump('ChokeCover');
				}
				return;
			}
		}

		//increase speed of team to advance on the enemy
		if (!bPrepareForCoverFire && !bCoverFireNeeded && !AmIAloneInTeam()
			&& AmIBestNPCToAdvance() && !bReadyToAdvance &&
			(AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE ||
			(VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) > 800.0f)))
		{
			if (CurrentStep == 1 && (Level.TimeSeconds - fTimeBeginState) > 5.0f &&
				AI.AIManager.GetFinalApproachNPC(AI.Enemy) == None)
			{
				if (AI.Enemy.bIsPlayerPawn)
				{
					plog("Increase speed of team to advance on the enemy...");
					EventJump('PeekIn');
					return;
				}
			}
		}


		CheckIfEnemyMoving();
		CheckSAMSurrounded();

		//damage
		if (CurrentStep == 1 || CurrentStep == 3 || CurrentStep == 4)
			AI.EPawn.bDontPlayDamageAnim = true;
		else
			AI.EPawn.bDontPlayDamageAnim = false;

		if (CurrentStep == 1)
		{
			PeekTime += DeltaTime;

			if (PeekTime > 0.5f && !bNPCSeeEnemyDuringPeeking)
			{
				if (CheckTeamTimeTargetView())
				{
					plog("I peek in to eventually advance because CheckTeamTimeTargetView");
					EventJump('PeekIn');
					return;
				}
			}
		}

		//Reset enemy if Timed shoot off
		if (TimedShoot < 0.0f)
			CurrentTimedShootActor = AI.EnemyInfo[AI.iEnemy].EPawn;

		//Play shooting anim - if necessary
		if (CurrentStep == 1)
		{
			//update focus
			//UpdateGoal('IDShoot', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

			if (AI.bFiring && AI.EPawn.APeekShoot != '')
				UpdateGoal('IDShoot', PeekMoveFlag, , , , , , AI.EPawn.APeekShoot, , , , , , 0);//Put back tweening
			else
				UpdateGoal('IDShoot', PeekMoveFlag, , , , , , AI.EPawn.APeekOut);
		}


		//check if we are too close from one of our enemy
		if (MinEnemiesDist(AI.EPawn.Location, iEnemyIdx, true) < 400.0f)
		{
			if (AI.EnemyInfo[iEnemyIdx].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE || AI.EnemyInfo[iEnemyIdx].bLineTrace)
			{
				//be sure it's not already our current enemy
				if (AI.EnemyInfo[iEnemyIdx].EPawn != AI.Enemy)
				{
					if (SwitchWithOtherEnemy(AI.EnemyInfo[iEnemyIdx].EPawn))
					{
						plog("Other Enemy very close so I change my enemy...");
						AI.SetEnemy(AI.EnemyInfo[iEnemyIdx].EPawn);

						return;
					}
				}
			}
		}


		//COOP
		if (bShouldHandleOtherEnemy)
		{
			if (CheckNPCIsInLineOfFire(false, AI.EnemyInfo[AI.iOtherEnemy].EPawn))
			{
				if (CurrentStep == 1)
				{
					bPeekInFast = true;
					EventJump('PeekIn');
					return;
				}
				else if (CurrentStep == 0)
				{
					AI.SetEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn);
					return;
				}

				bReadyForCoverFire = false;
				return;
			}

			//ohter enemy is visible but not my current enemy
			if (CurrentStep == 1)
			{
				if (AI.EnemyInfo[AI.iOtherEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE &&
				   AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE &&
				   TimedShoot < 0.0f)
				{
					plog("Other enemy is visible but not my current enemy");
					CurrentTimedShootActor = AI.EnemyInfo[AI.iOtherEnemy].EPawn;
					UpdateGoal('IDShoot', , , AI.EnemyInfo[AI.iOtherEnemy].EPawn.Location, false, CurrentTimedShootActor);
					TimedShoot = 1.0f;
				}
			}

			else if (CurrentStep == 0)
			{
				if ((AI.EnemyInfo[AI.iOtherEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE || AI.EnemyInfo[AI.iOtherEnemy].bLineTrace) &&
					AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE &&
					TimedShoot < 0.0f && !TooCloseToAim(AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation))
				{
					DiffDist = VSize(AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation - AI.EnemyInfo[AI.iOtherEnemy].EPawn.Location);

					//be sure we are not cheating on location
					if (DiffDist < 100.0f)
					{
						if (NPCIsCrouched())
							GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iOtherEnemy].EPawn, MOVE_CrouchJog, , AI.EPawn.AWaitCrouchGU, 2.0f);
						else
							GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iOtherEnemy].EPawn, MOVE_StandJog, , AI.EPawn.AWaitGU, 2.0f);

						CurrentTimedShootActor = AI.EnemyInfo[AI.iOtherEnemy].EPawn;
						TimedShoot = 3.2f;
					}
				}

				//are we shooting the other enemy
				if (AI.GetNPCCurrentGoalID() == 'IDTimedShoot')
				{
					//update focus
					UpdateGoal('IDTimedShoot', , , AI.EnemyInfo[AI.iOtherEnemy].LastKnownEnemyLocation);

					//the current target for TimedShoot is no longer valid
					if (AI.EnemyInfo[AI.iOtherEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE && !AI.EnemyInfo[AI.iOtherEnemy].bLineTrace)
					{
						ResetGoals(1, 'IDTimedShoot');
					}
					else if (AI.EnemyInfo[AI.iOtherEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
					{
						//We still have a line trace but we don't see the enemy
						//change normal shooting by spray fire

						//only when the NPC is stand
						if (!NPCIsCrouched() && AI.EnemyInfo[AI.iOtherEnemy].bEnemyBonesSeen)
						{
							UpdateGoal('IDTimedShoot', MOVE_StandJog, , , true, , true, AI.EPawn.ASprayFire);
						}
						else
						{
							//avoid aiming too frequently useless target
							TimedShoot = 6.0f; //penalty
						}

					}
					else if (AI.EnemyInfo[AI.iOtherEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE && AI.EnemyInfo[AI.iOtherEnemy].bLineTrace)
					{
						//go back to normal
						if (!NPCIsCrouched())
						{
							UpdateGoal('IDTimedShoot', MOVE_StandJog, , , false, , false, AI.EPawn.AWaitGU);
						}
					}
				}
			}
		}


		//check if enemy is too close from me for peeking (The enemy is moving)
		if (IsActorGoingInMyDirection(AI.EnemyInfo[AI.iEnemy].EPawn))
		{

			if (CurrentStep == 1 &&
			   VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 600.0f)
			{
				plog("Enemy going in my direction... so I peek in");
				bPeekInFast = true;
				EventJump('PeekIn');
				return;
			}
			else if (CurrentStep == 0 &&
			   VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 400.0f)
			{
				plog("Enemy going in my direction... so I Go Fire");
				EventJump('GoFire');
				return;
			}
		}

		bCornerValid = true;

		//check corner validity
		if (PeekHelper == None)
			bCornerValid = CurrentCornerIsValid(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);

		if (CurrentStep == 0)
		{
			if (!bCornerValid)
			{
				DiffDist = VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EnemyInfo[AI.iEnemy].EPawn.Location);
				plog("**** The corner is no longer valid!!! So go fire **** Dist: " $ DiffDist);
				EventJump('GoFire');
				return;
			}

			if (AI.AIManager.GrenadeThrower == None && bWaitGrenadeThrower)
			{
				EventJump('GoWait');
				return;
			}

			if (!PeekCorner.bBTW && !PeekCorner.bPeekUp && ((Level.TimeSeconds - LastLookAtTime)  > 0) && (!bCornerValid || PointIsBehindNPC(AI.Enemy.Location)))
			{
				PeekLookAt = 0.0f;

				if (AI.GetNPCCurrentGoalID() != 'LookAt')
				{
					LastLookAtTime = Level.TimeSeconds + 2.0f + 2.0f * FRand();

					if (!NPCIsCrouched())
					{
						plog("* Peek LookAt Animation *");

						//Isleft?
						/*if (StateEvent.iValueB == 0)
						{
							GOAL_Anim('LookAt', 30, 'PeekStLtLbL', MOVE_StandWalk, , , , ,);
							GOAL_Anim('LookAt', 29, 'PeekStLtLbL', MOVE_StandWalk, , , true, ,);
							GOAL_Anim('LookAt', 28, 'PeekStLtLbR', MOVE_StandWalk, , , , ,);
							GOAL_Anim('LookAt', 27, 'PeekStLtLbR', MOVE_StandWalk, , , true, ,);
						}

						//IsRight?
						else if (StateEvent.iValueB == 1)
						{
							GOAL_Anim('LookAt', 30, 'PeekStRtLbL', MOVE_StandWalk, , , , ,);
							GOAL_Anim('LookAt', 29, 'PeekStRtLbL', MOVE_StandWalk, , , true, ,);
							GOAL_Anim('LookAt', 28, 'PeekStRtLbR', MOVE_StandWalk, , , , ,);
							GOAL_Anim('LookAt', 27, 'PeekStRtLbR', MOVE_StandWalk, , , true, ,);
						}*/
					}
				}
			}
			else
			{


				if (PeekLookAt > 0.0f)
				{
					//plog("Peek look at the Enemy");
					PeekLookAt -= DeltaTime;
					if (AI.iEnemy >= 0)
					{
						if (AI.EnemyInfo[AI.iEnemy].bLineTrace)
						{
							SetTimedFocus(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, 0.25f);
						}
					}
				}
				else
					SetRandomTimedFocus(DeltaTime); 		//Look left and right


				if (CurrentStep == 1 && !bCornerValid)
				{
					plog("Corner no longer valid ... SO peek in !!!");
					EventJump('PeekIn');
					return;
				}
			}

		}

		//always update if we see something like the enemy
		if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
			AI.UpdateEnemyLocation(AI.Enemy, true, false);

		if (CurrentStep == 1)
		{
			//be sure our Goal shoot is focusing on
			if (CurrentTimedShootActor == AI.EnemyInfo[AI.iEnemy].EPawn)
			{
				if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
				{
					UpdateGoal('IDShoot', , , AI.Enemy.Location, false);
				}
				else
				{
					if (PeekHelper == None)
						UpdateGoal('IDShoot', , , StateEvent.EventLocationB, true);
					else
						UpdateGoal('IDShoot', , , StateEvent.EventLocationB, false);
				}
			}

			if (bInTarget && GetEnemyAccuracy() < 0.25f && CheckNPCIsInLineOfFire(false))
			{
				//SendBarkRequest(AI_BARK_DEFEND, , BaC_SINGLE_BARK);
				bPeekInFast = true;
				EventJump('PeekIn');
				return;
			}
		}

		//FINAL APPROACH STUFF/////////////////////////////////////
		//
		bNoPeekOut = false;
		if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None)
		{
			if (GetFinalApproachDiffDist(AI.AIManager.GetFinalApproachNPC(AI.Enemy), DiffDist))
			{
				if (CurrentStep == 0 || CurrentStep == 2)
				{
					//Are we the leader?
					if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) == AI.EPawn)
					{
						if (bFinalApproach && CurrentStep == 0)
						{
							plog("Instigate final approach...");
							EventJump('Advance');
							return;
						}
					}
					else
					{
						//check the leader in approach
						if (DiffDist < -45.0f)
						{
							if (CurrentStep == 2 && NeedToReload())
							{
								HackReload();
							}

							plog("Join Final Approach!");
							bFinalApproach = true;
							EventJump('Advance');
							return;
						}

						else if (DiffDist < 150.0f)
						{
							bNoPeekOut = true;
						}
					}
				}
				else if (CurrentStep == 1)
				{
					if (DiffDist < 150.0f)
					{
						plog("Peek In to follow final approach");
						bFinalApproach = true;
						bPeekInFast = true;
						EventJump('PeekIn');
						return;
					}
				}
			}

			if (bFinalApproach)
				return;
		}


		if (PeekHelper == None)
			bRelocate = RelocateOnCorner(StateEvent.EventLocation, Focus, bFwd, NoGround, false);
		else
			bRelocate = false;


		//COVER FIRE STUFF/////////////////////////////////////
		//

		//Need cover fire right now
		if (CurrentStep == 0 && !bRelocate && (NoGround == 0) && bCoverFireNeeded && !bInTarget
			&& TestPeekingLocation() &&  !bSwitchBrainRequested)
		{
			plog("Team requests me to Peek out for CoverFire");

			//do instant reload if under 50%
			if (EWeapon(AI.EPawn.HandItem).GetAmmoRatio() < 0.5f)
				HackReload();

			EventJump('BeforePeekOut');
			return;
		}


		if (CurrentStep == 1 && bCoverMode && !bCoverFireNeeded)
		{
			plog("Cover fire no longer needed!");
			EventJump('PeekIn');
			return;
		}

		//Are we ready for cover fire?
		if (bPrepareForCoverFire)
		{
			if (CurrentStep == 0)
				bReadyForCoverFire = true;
			else
				bReadyForCoverFire = false;

			//Should we advance right now?
			if (CurrentStep == 0 && bReadyToAdvance && IsTeamReadyForCoverFire() &&
				!IsBarkInList(AI_BARK_ATT_TEAM_STOPCOVERFIRE))
			{
				plog("The Team is ready so I advance.");
				EventJump('Advance');
				return;
			}


			//Need to PeekIn to prepare for CoverFire
			if (CurrentStep == 1 && !bCoverFireNeeded)
			{
				plog("Team requests me to prepare myself for CoverFire (So Peek In)");
				EventJump('PeekIn');
				return;
			}
		}
		else
		{
			bReadyForCoverFire = false;
		}
		///////////////////////////////////////////////////////



		if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE &&
			AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen && AI.EnemyInfo[AI.iEnemy].bSureSeen)
		{
			if (CheckNPCIsInLineOfFire(false))
			{
				if (CurrentStep == 0 && !bPrepareToPeek && (Level.TimeSeconds - TimeBeginWait) > 1.0f)
				{
					plog("Wait peeking and Enemy seen...  bEnemyBonesSeen:" $ AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen  $ "bSureSeen:" $ AI.EnemyInfo[AI.iEnemy].bSureSeen);
					EventJump('GoFire');
					return;
				}
				else if (CurrentStep == 2)
				{
					plog("Reloading and Enemy seen...");
					bNeedToFire = true;
				}
			}

			if (!bCornerValid)
			{
				bNeedToFire = true;

				if (CurrentStep == 1 || CurrentStep == 4)
				{
					plog("Corner no longer valid...So Peek IN");
					bPeekInFast = true;
					EventJump('PeekIn');
					return;
				}
			}
		}


		if (!bRelocate && NoGround == 1)
		{
			plog("Relocate on corner found a location not on the ground OR Infinite (more than 1 meter)...");

			EventJump('ChangeCoverNoCritical');
			return;
		}

		//Force PeekOut if the enemy is reloading
		if (CurrentStep == 0 && CheckEnemyGunReloading() && TestPeekingLocation())
		{
			SendBarkRequest(AI_BARK_ATT_TEAM_SAMRELOAD);
			EventJump('PeekOut');
			return;
		}


		//Maybe relocate NPC on the side corner edge
		else if (CurrentStep == 0 && !PeekCorner.bBTW && bCornerValid && !AI.EnemyInfo[AI.iEnemy].bEnemySeen &&
				AI.EnemyInfo[AI.iEnemy].bSureSeen && bRelocate && AI.EPawn.Velocity == vect(0, 0, 0) &&
				AI.EPawn.Acceleration == vect(0, 0, 0) && !bSwitchBrainRequested)
		{
			bGunInGeometry = false;
			bShotWasBlocked = false;

			//AI.EPawn.UpdatePeekingAnimationSet(StateEvent.iValueB, NPCIsCrouched(), false);

			if (NPCIsCrouched())
			{
				plog("relocate crouch");
				if (bFwd == 1)
					GOAL_Anim('IDReloc', , 30, AI.EPawn.APeekCrGDFd, MOVE_CrouchJog, , Focus, , 18.4f, StateEvent.EventLocation);
				else
					GOAL_Anim('IDReloc', , 30, AI.EPawn.APeekCrGDFd, MOVE_CrouchJog, , Focus, true, 18.4f, StateEvent.EventLocation);
			}
			else
			{
				plog("relocate Stand");

				if (bFwd == 1)
					GOAL_Anim('IDReloc', , 30, AI.EPawn.APeekStGDFd, MOVE_StandJog, , Focus, , 18.4f, StateEvent.EventLocation);
				else
					GOAL_Anim('IDReloc', , 30, AI.EPawn.APeekStGDFd, MOVE_StandJog, , Focus, true, 18.4f, StateEvent.EventLocation);
			}

			CurrentStep = 5;
			EventJump('WaitRelocate');
			return;
		}

		///////////////////////////////////////////////////////////////////////////
		//Check if gun is in geometry
		if (CurrentStep == 1 && GunIsInGeometry() && PeekTime > 1.0f)
		{
			bGunInGeometry = true;
			EventJump('PeekIn');
			return;
		}

		if (CurrentStep == 0 && bInTarget && CheckNPCIsInLineOfFire(false))
		{
			if (!NPCIsCrouched())
			{
				PeekCorner.BorderInfo = 2;
				PeekCorner.bBTW = false;
				plog("I have to be crouched before I try to find Fast cover.");
				UpdateGoal('', MOVE_CrouchJog);
				EventJump('PrepareToPeek');
				return;
			}
			else
			{
				//check if direct line between NPC and Enemy LastKnownLocation
				//if (LineBetween(Point, kk))
				//	EventJump('GoFire');
				//else
				if (!bCheckingCover && (Level.TimeSeconds - fTimeBeginState) > 1.0f)
				{
					plog("NPC is in line of fire in wait PEEK... so find fast cover. bRelocate: " $ bRelocate $ " TimeDelta:" $ Level.TimeSeconds - fTimeBeginState);
					bAvoidCurrent = true;
					EventJump('FindFastCover');
					return;
				}
			}
		}

		bTestA = (!bCornerValid && VSize2D(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 500.0f);
		bTestB = VSize2D(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EPawn.Location) < 250.0f;

		//check if enemy is close
		if (bTestA || bTestB)
		{
			if (CurrentStep == 0)
			{
				if (IsTeamInAttackMode())
				{
					//check for backward walk
					if (FindBackDest(StateEvent.EventLocation))
					{
						plog("My Corner is no longer valid and the enemy is close... go backshoot");
						CleanUpAndGoToNextBehavior(TakeCover, 'BackShoot', StateEvent);
						return;
					}
				}
				else
				{
					plog("My Corner is no longer valid and the enemy is close ... So I go search");
					EventJump('GoSearch');
				}

				return;
			}
			else if (CurrentStep == 1)
			{
				plog("I'm peeking, the enemy is close and my corner is not valid... So peek In");
				bPeekInFast = true;
				EventJump('PeekIn');
				return;
			}
		}
	}

//NAV MESH CHANGED//////////
NAVMESH_CHANGED:

	//update attack location
	bCheckingCover = true;
	CheckNearestAttackCorner(AI.Enemy, NewEvent.Label, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB, NewEvent.EventActor);
	bCheckingCover = false;

	if (PollResult)
	{
		TmpEvent.EventLocation = PollWorkDataCorner.vect;
		TmpEvent.EventNormal = PollWorkDataCorner.normal;
		TmpEvent.EventLocationB = PollWorkDataCorner.focus;
		TmpEvent.iValueB = PollWorkDataCorner.dir;
		TmpEvent.EventActor = NewEvent.EventActor;

		CleanUpAndGoToNextBehavior('s_Retreat', 'Begin', TmpEvent);
	}

	Jump('SwitchWait');

//COOP MODE ////////////////////////////////////////////////////////////////////////////////////
SEE_OTHER_ENEMY:
TAKE_DAMAGE_OTHER_ENEMY:
	//see the other enemy while peeking
	/*if (CurrentStep == 1 || CurrentStep == 4)
	{
		Jump('PeekIn');
	}*/
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	//see the other while waiting for next peek
	if (CurrentStep == 0 || CurrentStep == 2)
	{
		if (NeedToReload())
		{
			HackReload();
		}

		AI.SetEnemy(Pawn(NewEvent.EventTarget));
		Jump('GoFire');
	}
	Jump('SwitchWait');

HEAR_OTHER_ENEMY:
	if (NewEvent.EventTarget.bIsPlayerPawn)
	{
		AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
		CurrentIdx = AI.GetEnemyIdx(NewEvent.EventTarget);
		if (CurrentIdx >= 0)
		{
			if (AI.EnemyInfo[CurrentIdx].bLineTrace)
			{
				SetTimedFocus(AI.EnemyInfo[CurrentIdx].LastKnownEnemyLocation, 1.25f);
			}
		}

		//hear the other enemy while peeking
		if (CurrentStep == 1 || CurrentStep == 4)
		{
			Jump('PeekIn');
		}

		else if (CurrentStep == 0)
		{
			if (Level.bMultiplayerMap)
			{
				plog(self $ " s_PeekFire, HEAR_OTHER_ENEMY hack");
			}

			NewEvent.EventType = AI_HEAR_HEAVY_FOOTSTEP; //hack

			//check footsteps
			if (NewEvent.iValue == NewEvent.EventType)// || AIEventType(NewEvent.iValue) == AI_HEAR_QUIET_FOOTSTEP)
			{
				if (TimedShoot < 0.0f)
				{
					if (CanNPCShoot(Pawn(NewEvent.EventTarget)))
					{
						if (NPCIsCrouched())
							GOAL_Shoot('IDTimedShoot', 20, NewEvent.EventTarget, , , AI.EPawn.AWaitCrouchGU, 1.5f);
						else
							GOAL_Shoot('IDTimedShoot', 20, NewEvent.EventTarget, , , AI.EPawn.AWaitGU, 1.5f);

						TimedShoot = 6.0f;
					}
				}

				TimedShoot = 0.5f;
			}
		}

		NewEvent.EventType = AI_HEAR_RICOCHET; //hack

		if (NewEvent.iValue == NewEvent.EventType)
			LastShotMissed = Level.TimeSeconds;

	}

	Jump('SwitchWait');


////////////////////////////////////////////////////////////////////////////////////////////////

BACKUP_ATTACK:
CHANGED_DEAD:
HEAR_EXPLOSION:
CHANGED_UNCONSCIOUS:
SwitchWait:
	Switch (CurrentStep)
	{
		case 0:
			Jump('WaitBack'); //waiting
			break;
		case 1:
			Jump('WaitShoot'); //peeking
			break;
		case 2:
			Jump('WaitReload'); //reloading
			break;
		case 3:
			Jump('WaitPeekIn'); //tran peek in
			break;
		case 4:
			Jump('WaitPeekOut'); //tran peek out
			break;
		case 5:
			Jump('WaitRelocate'); //tran peek out
			break;
	}
	plog("******* Should Not go there! ********");
	Stop;

GoSearch:
	StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
	CleanUpAndGoToNextBehavior(Search, 'Begin', StateEvent);

ChokeCover:

	plog("Try to find - Nearest from Enemy choke zone.");
	bCheckingCover = true;
	CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB, , AI.EnemyInfo[AI.iEnemy].iChokeZone);
	bCheckingCover = false;
	LastTimeChokePressure = Level.TimeSeconds;

	if (PollResult && !bFinalApproach)
	{
		StateEvent.EventLocation = PollWorkDataCorner.vect;
		StateEvent.EventNormal = PollWorkDataCorner.normal;
		StateEvent.EventLocationB = PollWorkDataCorner.focus;
		StateEvent.iValueB = PollWorkDataCorner.dir;
		StateEvent.EventActor = None;
		CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
	}
	else
	{
		GetChokeAttackPoint();

		if (PollResult)
		{
			if (AI.AIManager.GetFinalApproachNPC(AI.Enemy) == None)
			{
				StateEvent.EventLocation = ChokeAttackLoc;
				StateEvent.EventTarget = AI.Enemy;
				CleanUpAndGoToNextBehavior(TakeCover, 'FireRelocateChoke', StateEvent);
			}
		}
		else
		{
			//Request final approach
			plog("Request Final Approach...");
			RequestFinalApproach();
			//CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
		}
	}
	Jump('SwitchWait');

SeeAlert:
SEE_ENEMY_BARELY:
SEE_ENEMY_PARTIALLY:
SEE_ENEMY_MOSTLY:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	if ((Level.TimeSeconds - fTimeBeginState) > 1.0f)
		Jump('SEE');
	else
		Jump('SwitchWait');

SEE_ENEMY_SURPRISED:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);

SEE:
	if (CurrentStep == 0)
	{
		if (VSize(AI.Enemy.Location - AI.EPawn.Location) < 500.0f)
			CleanUpAndGoToNextBehavior(Fire, 'FaceToFace', StateEvent);
		else
		{
			if (!CheckNPCIsInTarget())
			{
				plog("I'm wait peeking and I can see somthing tthat looks like enemy so I go fire.");
				Jump('GoFire');
			}
			else
			{
				Jump('FindFastCover');
			}
		}
	}
	else
		bNPCSeeEnemyDuringPeeking = true;

SearchRequest:
LOST_ENEMY:
	Jump('SwitchWait');


REQUEST_FINALA:
	if (CurrentStep == 1 || CurrentStep == 4)
	{
		bFinalApproach = true;
		Jump('PeekIn');
	}
	else if (CurrentStep == 0)
	{
		bFinalApproach = true;
		Jump('Advance');
	}
	else if (CurrentStep == 2)
	{
		bFinalApproach = true;
	}

	Jump('SwitchWait');

STOP_FINAL:
	if (!(TeamSeeEnemy() || TeamIsAlreadyFighting() || IsTeamInDanger()))
	{
		StateEvent.bFinished = true;
		NewEvent.EventType = AI_NONE;
		AddAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
	}
	Jump('SwitchWait');


HEAR_WHISTLE:
HEAR_HEAVY_FOOTSTEP:
HEAR_QUIET_FOOTSTEP:
	SetOrganicFollow(NewEvent.EventTarget);
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	PeekLookAt = 1.0f;
	Jump('SwitchWait');


GoFire:
	if (CurrentStep == 0 && !CurrentCornerIsValid(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
	{
		//I see lastknownlocation
		if (NPCSeePoint(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, AI.Enemy, true))
		{
			SendBarkRequest(AI_BARK_ATT_SOLO_CRY);
			SendBarkRequest(AI_BARK_ATT_TEAM_NEEDHELP); // MClarke: Check bark match.
			CleanUpAndGoToNextBehavior(Fire, 'FaceToFacePeek', StateEvent);
		}
		else
		{
			CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB);

			if (PollResult && !bFinalApproach)
			{
				StateEvent.EventLocation = PollWorkDataCorner.vect;
				StateEvent.EventNormal = PollWorkDataCorner.normal;
				StateEvent.EventLocationB = PollWorkDataCorner.focus;
				StateEvent.iValueB = PollWorkDataCorner.dir;
				StateEvent.EventActor = None;
				CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
			}
			else
				CleanUpAndGoToNextBehavior(Fire, 'FaceToFacePeek', StateEvent);
		}
	}
	else
	{
		CleanUpAndGoToNextBehavior(Fire, 'FaceToFacePeek', StateEvent);
	}


HEAR_RICOCHET:
HEAR_GUNFIRE:
	LastShotMissed = Level.TimeSeconds;
	if (CurrentStep == 0 && !CurrentCornerIsValid(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
	{
		if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
			Jump('GoFire');
		else
		{
			if (AI.EnemyInfo[AI.iEnemy].bLineTrace)
				CleanUpAndGoToNextBehavior(Fire, 'SprayFire', StateEvent);
			else
				Jump('GoFire');

		}
	}
	Jump('SwitchWait');

CHANGED_GRENADE:
	Jump('SwitchWait');

SHOT_BLOCKED:
	if (CurrentStep == 1)
	{
		bShotWasBlocked = true;
		Jump('PeekIn');
	}
	Jump('SwitchWait');

SHOT_JUST_MISSED:
	//SendBarkRequest(AI_BARK_ATT_UNDERFIRE, , BaC_SINGLE_BARK);
	LastShotMissed = Level.TimeSeconds;
	if (CurrentStep == 1)
	{
		bPeekInFast = true;
		Jump('PeekIn');
	}
	else
		Jump('SwitchWait');

REQUEST_SWITCH_BRAIN:
	if (CurrentStep == 1)
	{
		bSwitchBrainRequested = true;
		bPeekInFast = true;
		Jump('PeekIn');
	}
	else if (CurrentStep == 5)
	{
		bSwitchBrainRequested = true;
		ResetGoals(1, 'IDReloc');
		CurrentStep = 0;
		Jump('WaitBack');
	}
	Jump('SwitchWait');

TAKE_DAMAGE:
	AI.Pawn.StopAllVoicesActor(true);
	DamageBark();
	if (CurrentStep == 1)
	{
		bPeekInFast = true;
		Jump('PeekIn');
	}
	else if (CurrentStep == 3) //We already going in
		Jump('SwitchWait');
	else
	{
		bAvoidCurrent = true;
		Jump('FindFastCover');
	}

FindFastCover:
	//Check if NPC was reloading
	if (CurrentStep == 2)
	{
		bNeedReload = true;
		CurrentStep = 0;
	}

	ResetGoals(1);
	SendBarkRequest(AI_BARK_ATT_SOLO_CRY);

	//be sure to not go back to default goal
	if (PeekCorner.bBTW)
		Goal_Wait('IDPeekWait', 10, PeekMoveFlag, StateEvent.EventNormal, 5.0f, AI.EPawn.APeekIn, , 2);
	else
		Goal_Wait('IDPeekWait', 10, PeekMoveFlag, , 5.0f, AI.EPawn.APeekIn, , 2);

	if (CurrentStep == 0)
		UpdateGoal('', MOVE_CrouchJog);

	bCheckingCover = true;
	FindCover(StateEvent.EventTarget, StateEvent.EventLocation, bAvoidCurrent);
	StateEvent.EventLocation = PollWorkData.vect;
	bCheckingCover = false;
	bAvoidCurrent = false;

	if (PollResult)
	{
		SendBarkRequest(AI_BARK_ATT_TEAM_RETREAT);

		CriticalCorner = PeekCorner.IdxA;
		SetPeekingMemory(PeekCorner.IdxA, AI.Enemy.Location);
		StateEvent.EventLocationB = StateEvent.EventTarget.Location;
		CleanUpAndGoToNextBehavior(TakeCover, 'FastCover', StateEvent);
	}
	else
	{
		bCheckingCover = true;
		CriticalCorner = PeekCorner.IdxA;
		CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, StateEvent.EventLocation, StateEvent.EventNormal, StateEvent.EventLocationB, StateEvent.iValueB);
		bCheckingCover = false;

		if (PollResult)
		{
			SendBarkRequest(AI_BARK_ATT_TEAM_RETREAT);

			StateEvent.EventLocation = PollWorkDataCorner.vect;
			StateEvent.EventNormal = PollWorkDataCorner.normal;
			StateEvent.EventLocationB = PollWorkDataCorner.focus;
			StateEvent.iValueB = PollWorkDataCorner.dir;
			StateEvent.EventActor = None;
			CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
		}
		else
			Jump('GoFire');
	}
	Jump('SwitchWait');


ChangeCover:
	CriticalCorner = PeekCorner.IdxA;

ChangeCoverNoCritical:

	//Check if NPC was reloading
	if (CurrentStep == 2)
	{
		bNeedReload = true;
		CurrentStep = 0;
	}

	ResetGoals(1);

	//be sure to not go back to default goal
	if (PeekCorner.bBTW)
		Goal_Wait('IDPeekWait', 10, PeekMoveFlag, StateEvent.EventNormal, 5.0f, AI.EPawn.APeekIn, , 2);
	else
		Goal_Wait('IDPeekWait', 10, PeekMoveFlag, , 5.0f, AI.EPawn.APeekIn, , 2);

	bCheckingCover = true;

	TmpEvent = StateEvent;
	CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB);
	bCheckingCover = false;

	if (PollResult)
	{
		TmpEvent.EventLocation = PollWorkDataCorner.vect;
		TmpEvent.EventNormal = PollWorkDataCorner.normal;
		TmpEvent.EventLocationB = PollWorkDataCorner.focus;
		TmpEvent.iValueB = PollWorkDataCorner.dir;
		TmpEvent.EventActor = None;
		CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', TmpEvent);
	}
	else
	{
		//check if did'nt find because of our other enemy
		if (bCoopRejection)
		{
			if (SwitchWithOtherEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn))
			{
				plog("Multiple enemies status rejected all possible covers... try to change enemy");

				//try to switch enemy
				AI.SetEnemy(AI.EnemyInfo[AI.iOtherEnemy].EPawn);
				Jump('GoFire');
			}
		}
	}

	Jump('SwitchWait');

NEED_RELOAD:
	bNeedReload = true;
	if (CurrentStep == 1)
		Jump('PeekIn');
	if (CurrentStep == 0) //check if we are peeking
		Jump('ReloadNow');
	else
		Jump('SwitchWait');

ReloadNow:
	if (CurrentStep != 2)
	{
		AI.bFocusWithGun = false;
		AI.EPawn.HandItem.GotoState('s_Reloading'); //be sure weapon is in reloading state

		if (PeekCorner.bBTW)
		{
			Goal_Anim('IdReload', , 15, AI.EPawn.ABackStAlRd, , , StateEvent.EventNormal);
		}
		else
		{
			if (NPCIsCrouched())
			{
				ResetGoals(1);
				Goal_Anim('IdReload', , 15, AI.EPawn.AReloCrPkNt);
			}
			else
			{
				ResetGoals(1);
				Goal_Anim('IdReload', , 15, AI.EPawn.AReloStPkNt);
			}
		}
		CurrentStep = 2;
		Jump('WaitReload');
	}
	else
		Jump('SwitchWait');

WaitReload:
	WaitForGoal(GOAL_Anim, , , 'IdReload');
	EWeapon(AI.EPawn.HandItem).ForceReload();
	bNeedReload = false;
	CurrentStep = 0;

	//if (bNeedPeekCover)
	//	GotoPatternState(TakeCover, 'PeekCover');

	if (bFinalApproach)
		Jump('Advance');

	if (bNeedToFire && AI.EnemyInfo[AI.iEnemy].bEnemySeen && AI.EnemyInfo[AI.iEnemy].bSureSeen)
		Jump('GoFire');
	else
	{
		//set one second wait before going back to peek
		if (PeekCorner.bBTW)
			Goal_Wait('IDPeekWait', 10, PeekMoveFlag, StateEvent.EventNormal, 1.0f, AI.EPawn.APeekIn, , 2);
		else
			Goal_Wait('IDPeekWait', 10, PeekMoveFlag, , 1.0f, AI.EPawn.APeekIn, , 2);

		Jump('AfterGoWait');
	}


PeekIn:
	//transition to go back to wait state
	ResetGoals(1);
	CurrentStep = 3;

	if (bPeekInFast)
		Goal_Anim('IdPeekIn', , 20, AI.EPawn.APeekTran, , , , true, , , , , , , , , , , , , 2.00f);
	else
		Goal_Anim('IdPeekIn', , 20, AI.EPawn.APeekTran, , , , true, , , , , , , , , , , , , 1.00f + (FRand() / 2.5f));

	//Goal_Anim('IdPeekIn', 20, AI.EPawn.APeekTran, , , , true);
	Jump('WaitPeekIn');

WaitPeekIn:
	WaitForGoal(GOAL_Anim, , , 'IDPeekIn');

	if (bSwitchBrainRequested)
	{
		Jump('GoWait');
	}

	//No more bullets
	if (NeedToReload())
	{
		Jump('ReloadNow');
	}

	//Ratio under 70%
	else if (EWeapon(AI.EPawn.HandItem).GetAmmoRatio() < 0.7f &&
			MinEnemiesDist(AI.EPawn.Location, NewEvent.iValue, true) > 400.0f)
	{
		Jump('ReloadNow');
	}

	else if (bNeedToFire)
		Jump('GoFire');
	else
	{
		Jump('GoWait');
	}

WaitPeekOut:
	WaitForGoal(GOAL_Anim, , , 'IDPeekOut');
	Jump('GoPeek');

GoPeek:
	CurrentStep = 1;
	PeekTime = 0.0f;
	AI.bFocusWithGun = true;

	if (PeekCorner.bBTW)
		AI.AimOriginalDir = -Vector(AI.EPawn.Rotation);
	else
		AI.AimOriginalDir = Vect(0, 0, 0);

	if (bCoverFireNeeded)
	{
		bCoverMode = true;
		GOAL_Shoot('IDShoot', 10, StateEvent.EventTarget, PeekMoveFlag, true, AI.EPawn.APeekOut, , , , true, true); //No tweening
	}
	else
		GOAL_Shoot('IDShoot', 10, StateEvent.EventTarget, PeekMoveFlag, true, AI.EPawn.APeekOut, 2.0f + (1.5f * FRand()), , , , true);  //No tweening

	Jump('WaitShoot');

WaitShoot:
	WaitForGoal(GOAL_Shoot, , , 'IDShoot');
	Jump('PeekIn');

OUT_OF_SIGHT:
	if (EnemyFaceBackNPC())
	{
		plog("Enemy is Facing Back & OUT_OF_SIGHT");
		bNPCSeeEnemyDuringPeeking = false;
		if (CurrentStep == 1)
			Jump('PeekIn');
	}
	Jump('SwitchWait');



GoWait:
	//Reset IDPeekWait if necessary
	ResetGoals(1, 'IDPeekWait');
	AI.bFocusWithGun = false;

	if (!PeekCorner.bBTW)
	{
		if (PeekHelper != None)
			StateEvent.EventNormal = PeekHelper.Location;
		else
			StateEvent.EventNormal = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

	}

	//check if we are about to go in state fire
	Goal_Wait('IDPeekWait', 10, PeekMoveFlag, StateEvent.EventNormal, 1.5f + (1.5f * FRand()), AI.EPawn.APeekIn, , 2);


AfterGoWait:
	CurrentStep = 0;
	AI.bFocusWithGun = false;
	TimeBeginWait = Level.TimeSeconds;
	bNeedPeekCover = false;
	bWaitGrenadeThrower = false;

	//final approach requested?
	if (bFinalApproach)
		Jump('Advance');

	if (VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EnemyInfo[AI.iEnemy].EPawn.Location) > 350.0f)
	{
		plog("The enemy is not standing anymore at lastKnownlocation...");

		if (AmIAloneInTeam())
		{
			if ((Level.TimeSeconds - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyTime) > 15.0f)
			{
				plog(" so go search");
				NewEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
				NewEvent.EventType = AI_NONE;
				CleanUpAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
			}
		}
		else
		{
			plog(" so trigger final approach");
			RequestFinalApproach(true);
			Jump('BeforeWaitBack');
		}
	}

	//TODO: Add parameter to corner can see point

	//Can we see LastKnownEnemyLocation & Is the Enemy standing there
	if (VSize(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation - AI.EnemyInfo[AI.iEnemy].EPawn.Location) > 35.0f &&
		!bNPCSeeEnemyDuringPeeking && CornerCanSeePoint(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true) &&
	   (ClosestDistanceFromLocation(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 500.0f))
	{
		PeekLookAt = 3.0f;

		plog("The Enemy is not standing at the LastKnownEnemyLocation.. Do Deduction");

		//Try to do deduction, choosing the nearest contour of lastknownEnemyLocation
		DoEnemyLocationDeduction();
	}


	//our corner is not valid for proper aiming
	if (bPeekFocusFailed && !bPeekFocusSecondTry)
	{
		bPeekFocusSecondTry = true;
		Jump('ChangeCover');
	}

	//check the NPC was seen during peeking OR for cover fire
	else if (bPrepareForCoverFire && bReadyToAdvance)
	{
		PrepareTeamForCoverFire(true);
		Jump('BeforeWaitBack');
	}
	else if (!CheckNPCIsInTarget() && CheckTeamTimeTargetView())
	{
		plog("One of my teammmate is pined by the player.. so I try to advance!");
		bTryToAdvance = true;
		ForcedToAdvance = true;
	}
	else if ((bNPCSeeEnemyDuringPeeking && bEnemyHit) || bPrepareForCoverFire || bCoverFireNeeded
			 || (PeekHelper != None) || AI.AIManager.GrenadeThrower != None)
	{

		bReadyToAdvance = false;

		if (AI.AIManager.GrenadeThrower != None)
		{
			plog("Stay there because of GrenadeThrower: " $ AI.AIManager.GrenadeThrower);
			bWaitGrenadeThrower = true;
		}
		else if (AmIBestNPCToAdvance() && bPrepareForCoverFire && bCoverFireNeeded && PeekHelper == None)
		{
			plog("I saw the enemy during peeking .. but I'm the best NPC to advance");
			SendBarkRequest(AI_BARK_ATT_TEAM_DEFEND);
			bTryToAdvance = true;
		}
		else
		{
			plog("GoWait- bNPCSeeEnemyDuringPeeking:" $ bNPCSeeEnemyDuringPeeking $ " bPrepareForCoverFire:" $ bPrepareForCoverFire $ " bCoverFireNeeded:" $ bCoverFireNeeded);
		}


		if (!bTryToAdvance)
		{
			if (bNeedReload)
				Jump('ReloadNow');
			else
				Jump('BeforeWaitBack');
		}

	}
	else
	{
		if (CheckNPCIsInTarget())
		{
			Jump('BeforeWaitBack');
		}
		else
			bTryToAdvance = true;
	}


	if (bTryToAdvance)
	{

		// - I am not the Best NPC to advance
		// - The Enemy just shot at me? & Is he relaoding?
		if (!CheckNPCIsInTarget() && !ForcedToAdvance &&
			(!AmIBestNPCToAdvance() || ((Level.TimeSeconds - LastShotMissed) < 10.0f && !CheckEnemyGunReloading())))
		{
			plog("I'm not the Best NPC to advance...");

			if (bNPCSeeEnemyDuringPeeking && !bEnemyHit &&
			  !(AI.EnemyInfo[AI.iEnemy].iChokeZone >= 0 && CurrentNPCChokeZone != AI.EnemyInfo[AI.iEnemy].iChokeZone))
			{
				plog("I saw Enemy during last peeking  but I am not able too shoot him... ");

				if (IsTeamReadyForFinalApproach())
				{
					plog(" Request final approach!");

					//Request final approach
					RequestFinalApproach();
				}
				else
				{
					plog(" So search for another cover!");

					bCheckingCover = true;
					CriticalCorner = PeekCorner.IdxA;
					TmpEvent = StateEvent;
					CheckNearestAttackCorner(AI.Enemy, AI.CurrentSubNavMesh, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB);

					bCheckingCover = false;

					if (PollResult)
					{
						TmpEvent.EventLocation = PollWorkDataCorner.vect;
						TmpEvent.EventNormal = PollWorkDataCorner.normal;
						TmpEvent.EventLocationB = PollWorkDataCorner.focus;
						TmpEvent.iValueB = PollWorkDataCorner.dir;
						TmpEvent.EventActor = None;

						TmpEvent.EventTarget = AI.Enemy;
						CoverLocation = TmpEvent.EventLocation; //reserve location
						PrepareTeamForCoverFire(true);
						bReadyToAdvance = true;
						bNoCoverAvailable = false;
						LastTimeCoverFound = Level.TimeSeconds;

						Jump('BeforeWaitBack');
					}
					else
					{
						LastTimeCoverFailed = Level.TimeSeconds;
					}
				}
			}
			else
			{
				if (TeamSeeEnemy())
				{
					//I don't see enemy but someone in the team does
					SendBarkRequest(AI_BARK_ATT_TEAM_SAMNOTVISIBLE);
				}
				else
				{
					if (!bPrepareForCoverFire && !bReadyToAdvance)
					{
						//It's not time to advance...
						SendBarkRequest(AI_BARK_ATT_TEAM_KILL);
					}
				}
			}

			if (bNeedReload)
				Jump('ReloadNow');
			else
				Jump('BeforeWaitBack');
		}
		else
		{
			//choke zone pressure
			if (AI.EnemyInfo[AI.iEnemy].EPawn.bIsPlayerPawn &&
				AI.EnemyInfo[AI.iEnemy].iChokeZone >= 0 &&
				AI.EnemyInfo[AI.iEnemy].iChokeZone != PeekCorner.iChokeID &&
				CurrentNPCChokeZone != AI.EnemyInfo[AI.iEnemy].iChokeZone &&
				AI.EnemyInfo[AI.iEnemy].LastTimeChokeZoneChanged > 0.0f &&
				(Level.TimeSeconds - AI.EnemyInfo[AI.iEnemy].LastTimeChokeZoneChanged) > 2.0f &&
				(Level.TimeSeconds - LastTimeChokePressure) > 0.5f)
			{

				Jump('ChokeCover');
			}


			PrepareTeamForCoverFire(false);
			bReadyToAdvance = false;

			if ((Level.TimeSeconds - LastShotMissed) < 10.0f)
			{
				plog("The Enemy is shooting at me.. so I stay there OR I am not the best NPC to advance");
				LastTimeCoverFailed = Level.TimeSeconds;
				Jump('BeforeWaitBack');
			}

			/////////////////////////////////////
			plog("Calling ShouldNPCAdvance...");
			TmpEvent = StateEvent;

			if (AI.EnemyInfo[AI.iEnemy].iChokeZone >= 0 && CurrentNPCChokeZone != AI.EnemyInfo[AI.iEnemy].iChokeZone)
				ShouldNPCAdvance(AI.Enemy, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB, AI.EnemyInfo[AI.iEnemy].iChokeZone);
			else
				ShouldNPCAdvance(AI.Enemy, TmpEvent.EventLocation, TmpEvent.EventNormal, TmpEvent.EventLocationB, TmpEvent.iValueB);


			TmpEvent.EventLocation = PollWorkDataCorner.vect;
			TmpEvent.EventNormal = PollWorkDataCorner.normal;
			TmpEvent.EventLocationB = PollWorkDataCorner.focus;
			TmpEvent.iValueB = PollWorkDataCorner.dir;
			TmpEvent.EventActor = None;
			//////////////////////////////////////


			if (PollResult && bFinalApproach && !IsTeamReadyForFinalApproach())
			{
				plog("I can do Final approach but the team is not ready for that.");
				Jump('BeforeWaitBack');
			}

			if (!PollResult && bCoopRejection)
			{
				plog("Coop rejection during ShouldNPCAdvance...");
				Jump('BeforeWaitBack');
			}


			////////////////////////////////////////////////////////////
			//I have a new cover
			if (PollResult)
			{
				plog("Cover found to advance...");

				TmpEvent.EventTarget = AI.Enemy;
				CoverLocation = TmpEvent.EventLocation; //reserve location
				PrepareTeamForCoverFire(true);
				bReadyToAdvance = true;
				bNoCoverAvailable = false;
				LastTimeCoverFound = Level.TimeSeconds;

				if (IsTeamReadyForCoverFire())
				{
					plog("The Team is ready so I advance.");
					Jump('Advance');
				}
				else
				{
					SendBarkRequest(AI_BARK_ATT_TEAM_STOPCOVERFIRE);
					Jump('BeforeWaitBack');
				}
			}

			////////////////////////////////////////////////////////////////////////////////////
			//No cover available to advance
			else
			{
				plog("NO cover found to advance...");

				bNoCoverAvailable = true;
				LastTimeCoverFailed = Level.TimeSeconds;
				StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

				//The team is not attacking... so go to search
				if (!IsTeamInAttackMode() && !AmIAloneInTeam())
				{
					plog("The team is not attacking... so go to search");
					NewEvent.EventType = AI_NONE;
					CleanUpAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
				}



				//The location is not too far from NavMesh?
				if (ClosestDistanceFromLocation(StateEvent.EventLocation) < 500.0f)
				{
					plog("The enemy is close from NavMesh...");

					if (AmIAloneInTeam())
					{
						if (IsTeamReadyForFinalApproach() &&
							!CornerCanSeePoint(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true, true))
						{
							if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 1000.0f, true))
							{
								plog("Try to reach alarm panel before looking for the player.");
								NewEvent.iValue = SEARCH_ENEMY;
								AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
							}

							NewEvent.EventType = AI_NONE;
							CleanUpAndGoToNextBehavior(Search, 'StartPostAttackSecondBranch', NewEvent);
						}
						else
						{
							plog("bNPCSeeEnemyDuringPeeking:" $ bNPCSeeEnemyDuringPeeking $ " bEnemyHit:" $ bEnemyHit);

							if (bNPCSeeEnemyDuringPeeking && !bEnemyHit)
							{
								plog("I saw Enemy during last peeking  but I am not able too shoot him... ");

								if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, true, true))
								{
									plog("AttackPoint found.");
									CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
								}
							}
							else
							{
								plog("Wait a little bit (14.0sec) before searching near lastlocation");
							}
						}
					}
					else
					{
						//Request final approach
						if (IsTeamReadyForFinalApproach())
							RequestFinalApproach();
						else
						{
							if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, true, true))
							{
								plog("AttackPoint found.");
								CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
							}
						}
					}
				}
				else
				{
					plog("The enemy is far from NavMesh...");

					if (AmIAloneInTeam())
					{
						//Alone == No final approach
						if (IsTeamReadyForFinalApproach() &&
							!CornerCanSeePoint(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, true, true))
						{
							//set look after
							bLookAfter = true;

							if (CheckAlarmSwitch(NewEvent.EventTarget, NewEvent.EventLocation, 1000.0f, true))
							{
								plog("Try to reach alarm panel before looking for the player.");
								NewEvent.iValue = SEARCH_ENEMY;
								AddAndGoToNextBehavior(ReachAlarmSwitch, 'Begin', NewEvent);
							}

							//do not relocate on same place
							if (VSize2D(GetRelocatePos(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) - AI.EPawn.Location) > 0.1f)
							{
								//Do a fire relocate at nearest point
								StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
								CleanUpAndGoToNextBehavior(TakeCover, 'FireRelocate', StateEvent);
							}
						}
						else
						{
							if (bNPCSeeEnemyDuringPeeking && !bEnemyHit)
							{
								plog("I saw Enemy during last peeking  but I am not able too shoot him... ");

								if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, true, true))
								{
									plog("AttackPoint found.");
									CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
								}
							}
							else
							{
								plog("Wait a little bit (14.0sec) before searching near lastlocation");
							}
						}
					}
					else
					{
						//Request final approach
						if (IsTeamReadyForFinalApproach())
							RequestFinalApproach();
						else
						{
							if (GetAttackPoint(StateEvent.EventTarget, StateEvent.EventLocation, true, true))
							{
								plog("AttackPoint found.");
								CleanUpAndGoToNextBehavior(TakeCover, 'GoAttackPoint', StateEvent);
							}
						}
					}
				}
			}
		}
	}


BeforeWaitBack:

	plog("Back-To-Wall: " $ PeekCorner.bBTW);
	bTmpPeekUp = PeekCorner.bPeekUp;

	//BTW case
	if (PeekCorner.bBTW)
	{
		Jump('WaitBack');
	}

	//peek crouch only
	if ((PeekCorner.BorderInfo & 32) == 1 || (PeekCorner.BorderInfo & 64) == 1)
	{
		Jump('SetCrouch');
	}

	//peekup
	else if (PeekCorner.bPeekUp)
	{
		Jump('SetPeekUp');
	}

	//normal crouch
	else if (PeekCorner.BorderInfo == 2)
	{
		if (FRand() > 0.5f)
			Jump('SetCrouch');
		else
			Jump('SetPeekUp');
	}

	//stand normal case
	else if ((PeekCorner.BorderInfo & 4) == 1)
	{
		if (FRand() > 0.5f)
			Jump('SetCrouch');
		else
			Jump('SetStand');
	}

	Jump('WaitBack');


SetCrouch:
	PeekMoveFlag = MOVE_CrouchWalk;
	AI.EPawn.UpdatePeekingAnimationSet(StateEvent.iValueB, true, false);
	plog("New peek moveflag: MOVE_CrouchWalk");
	Jump('AfterChange');

SetStand:
	PeekMoveFlag = MOVE_StandWalk;
	AI.EPawn.UpdatePeekingAnimationSet(StateEvent.iValueB, false, PeekCorner.bBTW);
	plog("New peek moveflag: MOVE_StandWalk");
	Jump('AfterChange');

SetPeekUp:
	bTmpPeekUp = true;
	PeekMoveFlag = MOVE_CrouchWalk;
	AI.EPawn.UpdatePeekingAnimationSet(2, true, false);
	plog("New peek moveflag: PeekUp");
	Jump('AfterChange');


AfterChange:
	if (AI.GetNPCCurrentMoveFlag() != PeekMoveFlag)
	{
		ResetGoals(1);
		Goal_Wait('IDPeekWait', 10, PeekMoveFlag, , 1.0f, AI.EPawn.APeekIn, , 2);
	}

	Jump('WaitBack');

WaitBack:
	WaitForGoal(GOAL_Wait);
	bPrepareToPeek = false;

	if (CheckForRadioCall())
		AddAndGoToNextBehavior('s_RadioCall', 'FromPeek', StateEvent);

	else if ((AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None) && bFinalApproach)
		Jump('GoWait');

	else if ((AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None) && bNoPeekOut)
		Jump('GoWait');

	if (bPrepareForCoverFire && !bCoverFireNeeded)
	{
		plog("I want to peek out but I have the order to stay cover.");
		Jump('GoWait');
	}

	if ((Level.TimeSeconds - LastShotMissed) < 3.0f && !CheckEnemyGunReloading())
	{
		plog("I dont peek immediatly because of LastShotMissed");
		Jump('GoWait');
	}

	if (AI.AIManager.GrenadeThrower != None || bWaitGrenadeThrower)
	{
		plog("Waiting for GrenadeThrower...");
		Jump('GoWait');
	}

	Jump('BeforePeekOut');

BeforePeekOut:

	if ((AI.AIManager.GetFinalApproachNPC(AI.Enemy) != None) && bFinalApproach)
		Jump('GoWait');

	//be sure the player is not aiming at us
	if (CheckNPCIsInTarget() && CheckNPCIsInLineOfFire() && GetEnemyAccuracy() < 0.5f)
	{
		bNPCSeeEnemyDuringPeeking = true;
		SendBarkRequest(AI_BARK_ATT_SOLO_INSULT);
		plog("I Have to stay cover because the player Aiming at me");
		Jump('GoWait');
	}
	else
	{
		//do not test corner validity if PeekHelper available
		if (PeekHelper == None && !CurrentCornerIsValid(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
		{
			plog("I want to peek but my corner is no longer valid...So go Fire!");
			Jump('GoFire');
		}
		else
		{
			Jump('PeekOut');
		}
	}

WaitRelocate:
	WaitForGoal(GOAL_Anim, , , 'IDReloc');
	CurrentStep = 0;
	Jump('WaitBack');

Advance:
	StateEvent = TmpEvent;

	//check if the NPC is going for the final approach
	if (bFinalApproach)
		CleanUpAndGoToNextBehavior(TakeCover, 'FinalApproach', StateEvent);
	else
	{
		if (VSize(StateEvent.EventLocation - AI.EPawn.Location) > 300.0f)
			SendBarkRequest(AI_BARK_ATT_TEAM_COVERFIRE);

		CleanUpAndGoToNextBehavior(TakeCover, 'PeekCover', StateEvent);
	}

AfterDive:
	ResetGoals(1);
	LastLookAtTime = Level.TimeSeconds + 2.0f;
	Goal_Wait('IDAfterWait', 22, MOVE_CrouchWalk, StateEvent.EventNormal, 1.0f);
	Jump('PrepareToPeek');

ContinueBehavior:
Begin:
	ResetGoals(1);
	LastLookAtTime = Level.TimeSeconds + 1.0f;
	bTmpPeekUp = PeekCorner.bPeekUp;

PrepareToPeek:
	bNeedPeekCover = false;
	bNeedToFire = false;
	bNPCSeeEnemyDuringPeeking = false;
	bPrepareToPeek = true;
	CurrentStep = 0;
	bSwitchBrainRequested = false;

	plog("Peek Dir: " $ StateEvent.iValueB);
	plog("Peek Border INfo: " $ PeekCorner.BorderInfo);

	if (PeekCorner.BorderInfo == 2 || PeekCorner.BorderInfo == 66)
	{
		PeekMoveFlag = MOVE_CrouchWalk;
		AI.EPawn.UpdatePeekingAnimationSet(StateEvent.iValueB, true, false);
	}
	else
	{
		PeekMoveFlag = MOVE_StandWalk;
		AI.EPawn.UpdatePeekingAnimationSet(StateEvent.iValueB, false, PeekCorner.bBTW);
	}

	if (!PeekCorner.bBTW)
	{
		if (PeekHelper != None)
			StateEvent.EventNormal = PeekHelper.Location;
		else
			StateEvent.EventNormal = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

	}

	//if someone in fire fight don't wait ... peek NOW
	if (IsTeamInDanger() && TestPeekingLocation() && PeekCorner.Door == None)
	{
		if (CheckNPCIsInLineOfFire(false))
		{
			plog("I'm in line of fire so I go fire...");
			Jump('GoFire');
		}

		Goal_Wait('IDPeekWait', 10, PeekMoveFlag, StateEvent.EventNormal, 0.50f, AI.EPawn.APeekIn, , 2);
		Jump('WaitBack');
	}
	else
	{
		if (!CanHandleChokeDoor(PeekCorner.Door))
		{
			//TODO: The NPC should try to advance or go in final approach
		}

		/*else
		{
			if (PeekCorner.Door.DoorType == DTY_Sliding)
			{
				Goal_Wait('IDWaitSlideOpen', 46, PeekMoveFlag, StateEvent.EventNormal, 1.0f, AI.EPawn.APeekIn, , 2);
			}
		}*/


		plog("*************************************************************  WAIT ********************************");
		Goal_Wait('IDPeekWait', 10, PeekMoveFlag, StateEvent.EventNormal, 1.0f, AI.EPawn.APeekIn, , 2);
		Jump('WaitBack');
	}

	if (CheckForRadioCall())
		AddAndGoToNextBehavior('s_RadioCall', 'FromPeek', StateEvent);

PeekOut:
	bNeedPeekCover = false;
	bNeedToFire = false;
	bNPCSeeEnemyDuringPeeking = false;
	bGunInGeometry = false;
	bCoverMode = false;
	bPeekFocusFailed = false;
	bEnemyHit = false;
	bWaitGrenadeThrower = false;
	CurrentStep = 4;
	bPeekInFast = false;

	if (!PeekCorner.bBTW)
		StateEvent.EventNormal = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

	if (!CanHandleChokeDoor(PeekCorner.Door))
	{
		//TODO: The NPC should try to advance or go in final approach
		plog("Door cannot be handled. CanHandleChokeDoor returned false");
		Jump('GoFire');
	}


	if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE &&
	   AI.EnemyInfo[AI.iEnemy].bLineTrace)
	{
		plog("I'm about to peek and I see the enemy (directly)... so I GoFire");
		Jump('GoFire');
	}

	else
	{
		if (PeekHelper != None)
			ComputePeekingFocus(StateEvent.EventLocationB, bTmpPeekUp, PeekHelper.Location);
		else
			ComputePeekingFocus(StateEvent.EventLocationB, bTmpPeekUp);

		if (StateEvent.EventLocationB != vect(0, 0, 0))
		{
			if (TestPeekingLocation())
			{
				//Throw frag?
				if (PeekHelper == None && ShouldIThrowFragGrenade(StateEvent.EventLocationB, true))
					AddAndGoToNextBehavior('s_ThrowFragGrenade', 'FromPeek', StateEvent);

				if (!PeekCorner.bBTW)
				{
					if (PeekHelper != None)
						StateEvent.EventNormal = PeekHelper.Location;
					else
						StateEvent.EventNormal = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

				}

				//Goal_Anim('IDPeekOut', 20, AI.EPawn.APeekTran, PeekMoveFlag, StateEvent.EventTarget, StateEvent.EventNormal);

				if (IsTeamInDanger())
					Goal_Anim('IDPeekOut', , 20, AI.EPawn.APeekTran, PeekMoveFlag, StateEvent.EventTarget, StateEvent.EventNormal, , , , , , , , , , , , , , 2.00f);
				else
					Goal_Anim('IDPeekOut', , 20, AI.EPawn.APeekTran, PeekMoveFlag, StateEvent.EventTarget, StateEvent.EventNormal, , , , , , , , , , , , , , 1.00f + (FRand() / 2.5f));

				Jump('WaitPeekOut');
			}
			else
			{
				plog("********** TestPeekingLocation failed... **************");
				bCoverFireNeeded = false; //cannot help anymore for cover fire.
				Jump('GoWait');
			}

		}
		else
		{
			plog("********** ComputePeekingFocus failed... **************");
			bPeekFocusFailed = true;
			bCoverFireNeeded = false; //cannot help anymore for cover fire.
			Jump('GoWait');
		}
	}
	Jump('GoWait');

HIT_ENEMY:
	bEnemyHit = true;
	Jump('SwitchWait');

}

//////////////////////////////////////////////////////////////////////////////////////////
//Throw frag grenade
//////////////////////////////////////////////////////////////////////////////////////////
state s_ThrowFragGrenade
{
	event SendThrownOject(Actor Obj)
	{
		plog("SendThrownOject: " $ Obj);
		CurrentStep = 1;
		StateEvent.EventActor = Obj;
	}

	function BeginState()
	{
		bInAttack = true;
		bInSearch = false;
		bWasAttacked = false;
	}

	function EndState()
	{
		AI.AIManager.GrenadeThrower = None;
	}

	function Tick(float DeltaSeconds)
	{
		local vector NewLoc;

		//follow organic
		if (DoOrganicFollow(NewLoc))
			AI.UpdateEnemyLocation(FollowTarget, false, true);

		//the grenade exists?
		if (CurrentStep == 1)
		{
			//Exploded?
			if (StateEvent.EventActor == None || StateEvent.EventActor.bDeleteMe)
			{
				EventJump('GoBackToWork');
				return;
			}

			if (VSize(AI.EPawn.Location - AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation) < 400.0f)
			{
				plog("Enemy is too close... go in fire!");
				CleanUpAndGoToNextBehavior(Fire, 'Begin', StateEvent);
				return;
			}

			//do not add goal when throwing object
			if (AI.GetNPCCurrentGoalID() == 'IDTransition')
			{
				return;
			}

			if (AI.GetNPCCurrentGoalID() == 'IDTimedShoot')
			{

				//update focus
				if (AI.EnemyInfo[AI.iEnemy].bLineTrace || AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
				{
					UpdateGoal('IDTimedShoot', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
				}

			}
			else
			{
				if (AI.EnemyInfo[AI.iEnemy].bLineTrace || AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
				{
					if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
						EventJump('GoTimedShoot');
					else
						EventJump('GoSprayTimedShoot');

					return;
				}
				else
				{
					//update focus
					if (!bFromPeek)
					{
						UpdateGoal('IDWaitNPCGrenade', , , AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation);
					}
				}
			}
		}
	}

SEE_ENEMY_SURPRISED:
	CleanUpAndGoToNextBehavior(Fire, 'Begin', StateEvent);
	Stop;

TAKE_DAMAGE:
	bWasAttacked = true;

HEAR_GUNFIRE:
SHOT_JUST_MISSED:
HEAR_RICOCHET:
HEAR_WHISTLE:
HEAR_HEAVY_FOOTSTEP:
HEAR_QUIET_FOOTSTEP:
HEAR_OTHER_ENEMY:
	SetOrganicFollow(NewEvent.EventTarget);
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);

	if (CurrentStep == 1)
	{
		//Are we currently shooting?
		if (AI.GetNPCCurrentGoalID() == 'IDTimedShoot')
		{
			if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE && bSprayFire)
			{
				Jump('GoTimedShoot');
			}

			else if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE && !bSprayFire)
			{
				if (AI.EnemyInfo[AI.iEnemy].bLineTrace || AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
				{
					Jump('GoSprayTimedShoot');
				}
			}
		}
		else
		{
			if (AI.EnemyInfo[AI.iEnemy].bLineTrace || AI.EnemyInfo[AI.iEnemy].bEnemyBonesSeen)
			{
				if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent > AI_SEE_ENEMY_INVISIBLE)
				{
					Jump('GoTimedShoot');
				}
				else
				{
					Jump('GoSprayTimedShoot');
				}
			}
		}
	}
	Jump('WaitExplosion');

WaitExplosion:
	//WaitForGoal(GOAL_ThrowGrenade, , 'GoBackToWork', 'ThrowBaby');
	WaitForGoal(GOAL_Wait, , , 'IDWaitNPCGrenade');

GoBackToWork:
	AI.AIManager.GrenadeThrower = None;

	if (bFromPeek && bWasAttacked)
		CleanUpAndGoToNextBehavior(Fire, 'Begin', StateEvent);
	else
		GoToNextBehavior();

GoSprayTimedShoot:
	if (NeedToReload())
		HackReload();

	if (CheckSpaceForSpray(AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation))
	{
		ResetGoals(1, 'IDTimedShoot');
		bSprayFire = true;
		bWasAttacked = true;
		AI.bFocusWithGun = true;
		GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iEnemy].EPawn, MOVE_StandJog, , AI.EPawn.ASprayFire, 2.0f + FRand(), , true);
	}

	Jump('WaitExplosion');

GoTimedShoot:
	if (NeedToReload())
		HackReload();

	ResetGoals(1, 'IDTimedShoot');
	bSprayFire = false;
	bWasAttacked = true;
	AI.bFocusWithGun = true;
	if (NPCIsCrouched())
		GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iEnemy].EPawn, MOVE_CrouchJog, , AI.EPawn.AWaitCrouchGU, 2.0f + FRand());
	else
		GOAL_Shoot('IDTimedShoot', 20, AI.EnemyInfo[AI.iEnemy].EPawn, MOVE_StandJog, , AI.EPawn.AWaitGU, 2.0f + FRand());
	Jump('WaitExplosion');

FromFire:
	bFromPeek = false;
	Goal_Wait('IDBeforeThrow', 46, , StateEvent.EventLocationB, 0.1f);

	if (NPCIsCrouched())
		GOAL_Throw('IDTransition', 45, "EchelonIngredient.EFragGrenade", AI.EPawn.AThroCrGUDn, StateEvent.EventLocationB, 0.6f, , true, true);
	else
		GOAL_Throw('IDTransition', 45, "EchelonIngredient.EFragGrenade", AI.EPawn.AThroStGUDn, StateEvent.EventLocationB, 0.6f, , true, true);

	Goal_Wait('IDWaitNPCGrenade', 19);

	Jump('Begin');

FromPeek:
	bFromPeek = true;
	GOAL_Throw('IDTransition', 45, "EchelonIngredient.EFragGrenade", AI.EPawn.APeekThrow,
		StateEvent.EventLocationB, 0.6f, , true,
		(StateEvent.iValueB == 0));

	Goal_Wait('IDWaitNPCGrenade', 19, PeekMoveFlag, StateEvent.EventNormal, , AI.EPawn.APeekIn, , 2);
	Jump('Begin');

ContinueBehavior:
Begin:
	StateEvent.EventActor = None;
	AI.AIManager.GrenadeThrower = AI.EPawn;
	AI.AIManager.LastTimeFragGrenadeThrown = Level.TimeSeconds;
	CurrentStep = 0;
	Jump('WaitExplosion');
}

//////////////////////////////////////////////////////////////////////////////////////////
//s_UsingMachinery
//////////////////////////////////////////////////////////////////////////////////////////
state s_UsingMachinery extends s_Default
{
	function NotifyAction()
	{
		//AI.EPawn.AttachToBone(AI.EPawn.Machinery, 'LMG');
		//LMG doesn't seem to exist
		AI.EPawn.AttachToBone(AI.EPawn.Machinery, 'WeaponBone');
		AI.EPawn.Machinery.SetRelativeLocation(Vect(0, 0, 0));
		AI.EPawn.Machinery.SetRelativeRotation(Rot(0, 0, 0));
	}

	function EndState()
	{
		AI.EPawn.CurrentWeapon.bHidden = false;
		AI.EPawn.DetachFromBone(AI.EPawn.Machinery);
		Goal_Anim('GoOutLMG', , 90, 'LMGStAlEd0', , , , , , , , false);
	}

	function bool TargetInMachineFOV()
	{
		return true;
	}

	function Tick(float DeltaTime)
	{
		//if (!TargetInMachineFOV())
		//GotoPatternState(NextStateName, NextJumpLabel);
	}

CHANGED_DEAD:
CHANGED_UNCONSCIOUS:
CHANGED_LIGHT_SWITCHED:
CHANGED_MALFUNCTIONING:
HEAR_DISFUNCTION:
CHANGED_DOOR_BROKEN:
CHANGED_DOOR_OPENING:
CHANGED_LIGHT_OUT:
CHANGED_BROKEN_OBJECT:
CHANGED_BROKEN_CAMERA:
CHANGED_FLYING_OBJECT:
CHANGED_WALLMINE:
HEAR_DOOR:
HEAR_OBJECT:
HEAR_BIG_SHATTER:
HEAR_SMALL_SHATTER:
HEAR_WHISPER:
HEAR_WHISTLE:
HEAR_QUIET_FOOTSTEP:
HEAR_HEAVY_FOOTSTEP:
SEE_ENEMY_BARELY:
SEE_ENEMY_SHADOW:
SEE_ENEMY_PARTIALLY:
SEE_ENEMY_MOSTLY:
HEAR_SCREAM:
HEAR_GUNFIRE:
ALARM:
HEAR_EXPLOSION:
SHOT_JUST_MISSED:
HEAR_RICOCHET:
CHANGED_GRENADE:
TAKE_DAMAGE:
SEE_ENEMY_ALERT:
SEE_ENEMY_SURPRISED:
BACKUP_ATTACK:
STRESSLEVEL_CHANGED:
	AI.Pawn.StopAllVoicesActor(true);
SwitchWait:
	Switch (CurrentStep)
	{
		case 0:
			Jump('WaitUse');
			break;
		case 1:
			Jump('WaitMove');
			break;
	}


MoveAndBegin:
	CurrentStep = 1;
	Goal_MoveTo('IDReachMachine', 20, AI.EPawn.DefendInfo.StaticPoint.Location, MOVE_StandJog);
	Jump('WaitMove');

WaitMove:
	WaitForGoal(GOAL_MoveTo, , , 'IDReachMachine');
	Jump('begin');

begin:
	CurrentStep = 0;
	AI.EPawn.CurrentWeapon.bHidden = true;
	NotifyAction();
	Goal_Anim('GoOnLMG', , 90, AI.ePawn.Machinery.animEnter, , , , , , , , false);
	WaitForGoal(GOAL_Anim, , , 'GoOnLMG');
	Goal_UseMachinery('UsingMachinery', 10, AI.Enemy);
}

state s_NPCGrabbed
{
	function BeginState()
	{
		bInAttack = true;
		bInSearch = false;
		CurrentStep = 0;
	}

	function Tick(float DeltaTime)
	{
		local bool bEnemyOnNavmesh;

		bEnemyOnNavmesh = AI.AmIOnMyNavMesh(false, true, StateEvent.EventTarget.Location);

		AI.UpdateEnemyLocation(StateEvent.EventTarget, false, true);

		if (!bEnemyOnNavmesh)
		{
			//If player not on Navmesh anymore give the player a second voice warning
			if (!StateEvent.bValue)
			{
				log("### ENEMY GRABBING NPC NOT ON NAV MESH, WILL SHOOT SOON ###");
				//Update time to give max another 5 (12-7=5) seconds
				if (fGenericPerStateTimer + 8.0f > Level.TimeSeconds)
					fGenericPerStateTimer = Level.TimeSeconds - 8.0f;
				SendBarkRequest(AI_BARK_ATT_SOLO_HOSTAGE);
				GOAL_Anim('SignWarning', , 20, AI.EPawn.ASignStGUXX);
				StateEvent.bValue = true;
			}
		}

		//After 10 seconds or if the player let go the grabbed NPC or if the player is facing back, fire at him.
		if (!bEnemyOnNavmesh && fGenericPerStateTimer + 12.0f < Level.TimeSeconds)
		{
			CleanUpAndGoToNextBehavior(Fire, 'Begin', StateEvent);
		}

		if (!CanNPCShoot())
		{
			if (CurrentStep != 2)
			{
				ResetGoals(1);
				Jump('MoveCloser');
			}
			else
				UpdateGoal('MoveCloser', MOVE_StandWalk, GetLeaderOffsetLocation(StateEvent.EventTarget), StateEvent.EventTarget.Location);
		}
		else
		{
			//After 8 seconds give the player a second voice warning
			if (!StateEvent.bValue && fGenericPerStateTimer + 8.0f < Level.TimeSeconds)
			{
				SendBarkRequest(AI_BARK_ATT_SOLO_HOSTAGE);
				GOAL_Anim('SignWarning', , 20, AI.EPawn.ASignStGUXX);
				StateEvent.bValue = true;
			}

			//After 10 seconds or if the player let go the grabbed NPC or if the player is facing back, fire at him.
			if (fGenericPerStateTimer + 12.0f < Level.TimeSeconds ||
						EPawn(StateEvent.EventTarget).Controller.GetStateName() != 's_Grab' ||
						(fGenericPerStateTimer + 2.0f < Level.TimeSeconds && (Normal(StateEvent.EventTarget.Location - AI.EPawn.Location) dot Normal(Vector(EPawn(StateEvent.EventTarget).Rotation))) > 0.0f))
			{
				CleanUpAndGoToNextBehavior(Fire, 'Begin', StateEvent);
			}
			else
			{
				if (CurrentStep == 1)
					UpdateGoal('NPCGrabbed', , , StateEvent.EventTarget.Location);
				else if (CurrentStep == 2)
				{
					if (VSize(AI.EPawn.Location - StateEvent.EventTarget.Location) < 400.0f)
					{
						ResetGoals(1);
						Jump('Stand');
					}
					else
					{
						UpdateGoal('MoveCloser', MOVE_StandWalkSearchStressed, GetLeaderOffsetLocation(StateEvent.EventTarget), StateEvent.EventTarget.Location);
					}
				}
			}
		}
	}

TAKE_DAMAGE:
HEAR_GUNFIRE:
SHOT_JUST_MISSED:
HEAR_RICOCHET:
HEAR_OBJECT:
	CleanUpAndGoToNextBehavior(Fire, 'Begin', NewEvent);

SwitchWait:
	Switch (CurrentStep)
	{
		case 1:Jump('WaitForWait'); break;
		case 2:Jump('WaitMoveCloser'); break;
		default:
			plog("CurrentStep invalid" $ CurrentStep $ "in state" $ GetStateName());
			Stop;
			break;
	}

MoveCloser:
	Goal_MoveTo('MoveCloser', 10, GetLeaderOffsetLocation(StateEvent.EventTarget), MOVE_StandWalkSearchStressed, StateEvent.EventTarget.Location);
	Jump('WaitMoveCloser');

WaitMoveCloser:
	CurrentStep = 2;
	AI.bFocusWithGun = true;
	WaitForGoal(GOAL_MoveTo, , , 'MoveCloser');
	Jump('Stand');

Stand:
	Goal_wait('NPCGrabbed', 10, , StateEvent.EventTarget.Location, 10.0f, AI.EPawn.AWaitGU, , , true);
	Jump('WaitForWait');

WaitForWait:
	CurrentStep = 1;
	WaitForGoal(GOAL_Wait, , , 'NPCGrabbed');
	Jump('MoveCloser');
	//CleanUpAndGoToNextBehavior(Fire, 'Begin', StateEvent);

Begin:
	CurrentStep = 1;
	ResetGoals(1);
	AI.SetEnemy(StateEvent.EventTarget);
	SendBarkRequest(AI_NPC_GRABBED);
	Reaction(StateEvent);
	fGenericPerStateTimer = Level.TimeSeconds;
	StateEvent.bValue = false;
	Goal_wait('NPCGrabbed', 10, , StateEvent.EventTarget.Location, 1.0f, AI.EPawn.AWaitGU, , , true);
	Jump('WaitForWait');
}

state s_CloseCombat extends s_Default
{
}

//Team Behavior
state s_CoverFire extends s_Default
{
}

defaultproperties
{
    fSearchTeam_TooCloseDist=120.0000000
    fSearchTeam_SlowDownDist=230.0000000
    fSearchTeam_FollowLeaderSpeed=280.0000000
    bIsCivilian=False
    bIsSoldier=True
    ReachAlarmSwitch="s_ReachAlarmSwitchB"
    Search="s_SearchB"
    TakeCover="s_TakeCoverB"
    StateNPCGrabbed="s_NPCGrabbed"
    Fire="s_Fire"
    CoverFire="s_CoverFire"
    PeekFire="s_PeekFire"
    Defend="s_Defend"
    CloseCombat="s_CloseCombat"
    AlarmCall="s_AlarmCall"
}