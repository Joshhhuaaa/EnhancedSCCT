//=============================================================================
// EPlayerController
//
// PlayerController specific for EchelonGameType
//=============================================================================
class ECoopPlayerController extends EPlayerController
	config(SplinterCell3Settings)
	native;

#exec OBJ LOAD FILE=..\Sounds\SCX_Mus_Common.uax
#exec OBJ LOAD FILE=..\Sounds\Coop_Agents_Dlg.uax

const 						VIEW_SHARING_NONE = 0;
const						VIEW_SHARING_OPTIC = 1;
const						VIEW_SHARING_CAMERA = 2;

var vector					m_tmpMultiVect;
var rotator					m_tmpMultiRot;
var ECoopShareViewInteraction ShareViewInteraction;
var ECoopScaleBase			DynScaleInteraction;
var ECoopHoistDyn			DynHoistInteraction;
var ECoopTomoeBase			DynTomoeInteraction;
var ECoopScaleBackFlip		DynBackFlipInteraction;
var ECoopInteractDispatch	InteractionDispatcher;
var ECoopSuccessVolume		SuccessVolume;
var ECoopAltCommSync		AltCommSyncInteraction;
var bool					bBarksIssued;
var bool					bLeftTriggerPressed;
var bool					m_bCoopActionAvailable;
var bool					bAltFirePressed;
var bool					bBalancing;
var bool					ActionAborted;
var bool					Initiator;
var bool					bInCoopTransition;
var bool					bLeftLimitReached;
var bool					bRightLimitReached;
var bool					bUpLimitReached;
var bool					bDownLimitReached;
var bool					bCoopActionKeyPressed;
var bool					bFromTargeting;
var bool					bPerformingSecondInteraction;
var bool					bViewSharing;
var bool					bCloseInteractionPending;
var bool					bRappelInitiatedFromTop;
var bool					bSecondaryInSlaveState;
var EInteractObject			SecondInteraction;
var bool					bAcceptHeadSetCmd;
var EGameplayObject			ViewSharingCam;
var int						ViewSharingMode;

// balancing tuning
var float					BalanceFactor;
var float					BalancingBlendTime;
var config vector			HangOverCameraOffset;
var config Rotator			HangOverCameraRotation;
var config int				HangOverCameraSpeed;
var config int				BoostAcceleration;

// override CanInteract to give priority to Coop Close Interaction (equipment sharing for instance)
function bool CanInteract()
{
	return !bCloseInteractionPending;
}

event ExitFromContextualAction();
event bool IsPossibleContextualAction()
{
	return false;
}

event bool IsValidContextualAction()
{
	if (InteractionDispatcher != None)
	{
		InteractionDispatcher.InteractionPlayerController = Self;
		return InteractionDispatcher.IsAvailable();
	}
	else
		return false;
}

native(1200) final function vector ComputePreferredLocation(vector direction);
native(2502) final function bool IsValidCoopInteract(eDynCoopMoves action, bool primary);
native(2503) final function eDynCoopMoves AvailableCoopInteract();
native(2504) final function SetClosestFoldPoint();
native(2507) final function GetClosestFoldPoint(Vector location, Rotator rotation, out Vector foldPoint);
native(2509) final function SetCenterFoldPoint();
native(2530) final function GetBestElevationLocation(out vector outLocation, out rotator outRotation, bool boost);

event EnableViewSharingInteraction()
{
	local ECoopPlayerController peerEPC;

	if (GetStateName() == 's_OpticCable' || GetStateName() == 's_Camera')
	{
		peerEPC = ECoopPlayerController(GetPeerEPC());
		if (peerEPC.ShareViewInteraction != None)
			peerEPC.ShareViewInteraction.bActive = true;
	}
}

event RemoveViewSharingInteraction()
{
	local ECoopPlayerController peerEPC;

	peerEPC = ECoopPlayerController(GetPeerEPC());
	//log("RemoveViewSharingInteraction to " $ peerEPC);
	if (peerEPC.ShareViewInteraction != None)
	{
		peerEPC.ShareViewInteraction.bActive = false;
		peerEPC.Imanager.RemoveInteractionObj(peerEPC.ShareViewInteraction);
	}
	if (peerEPC.GetStateName() == 's_coopViewSharing')
	{
		//log("RemoveViewSharingInteraction to " $ peerEPC $ " in view sharing state");
		// If we are sharing a sticky camera, remove it immediately before it gets destroyed
		if (peerEPC.ViewSharingMode == VIEW_SHARING_CAMERA)
			peerEPC.RemoveCameraView();
		peerEPC.GotoState(, 'End');
	}
}

function RemoveCameraView()
{
	//log("[ViewSharing::EndState] Ending Camera view sharing");
	if (ViewSharingCam != None)
	{
		//log("[ViewSharing::EndState] Camera found: " $ ViewSharingCam);
		PopCamera(ViewSharingCam);
		if (Base == ViewSharingCam)
		{
			SetBase(None);
		}
	}

	ViewSharingCam = None;
	SetRotation(backupRotation);
	m_camera.GoToState('s_Following');
}

function PostBeginPlay()
{
	Super.PostBeginPlay();

	if (shareInteraction == None)
		shareInteraction = spawn(class'ECoopShareEquipment', self, , Self.Location);

	if (reviveInteraction == None)
		reviveInteraction = spawn(class'ECoopRevive', self, , Self.Location);

	if ((ShareViewInteraction == None) && EchelonLevelInfo(Level).IsPlayingOnline())
		ShareViewInteraction = spawn(class'ECoopShareViewInteraction', self, , Self.Location);

	if (AltCommSyncInteraction == None)
		AltCommSyncInteraction = spawn(class'ECoopAltCommSync', self, , Self.Location);

	CanBeGameOver = true;
}

function CannotInitiateDynCoopAction()
{
	if (EchelonLevelInfo(Level).TrainingPatterns != None)
	{
		if (EchelonLevelInfo(Level).TrainingPatterns.FailToInitiateDynAction.PatternID != '')
		{
			Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.FailToInitiateDynAction.PatternID,
									EchelonLevelInfo(Level).TrainingPatterns.FailToInitiateDynAction.JumpLabel);
		}
	}

	m_LookatDesiredState = ELOOK_SayNO;
	//ePawn.PlaySound(Sound'FisherVoice.Play_Random_FisherHitGeometry', SLOT_SFX);
	RumbleVibrate(0.07, 0.75, 0.0);
}

function CoopAddTotals(EGameStatType type, float delta)
{
	if (!bRemote)
		Level.AddTotals(type, delta);
}

exec function CoopAction()
{
	// Joshua - Block co-op actions while input is disabled
	if (Level.Pauser != None || bStopInput)
		return;
	if (Level.bMultiplayerMap)	// available on multiplayer map only
	{
		PerformCoopAction();
	}
}

event AcquireObject(EInventoryItem item)
{
	item.NotifyPickUp(Self);
}

event bool PerformingCoopInteract(eDynCoopMoves action)
{
	switch (action)
	{
		case DynCoopScale: return (DynScaleInteraction != None);
		case DynCoopPlanchette: return (DynTomoeInteraction != None);
		case DynCoopHoist: return (DynHoistInteraction != None);
		case DynCoopBackFlip: return (DynBackFlipInteraction != None);
	}
}

event bool PerformingContextualInteract()
{
	return false;
}

function bool IsPathClear(vector Destination, bool skipDestinationCheck)
{
	local Actor HitActor;
	local vector HitLocation, HitNormal;

	if (!skipDestinationCheck && !EPawn.FastPointCheck(Destination, tmpVect(EPawn.CollisionRadius - 3.0f, EPawn.CollisionRadius - 3.0f, 50), ETT_AsPlayer, false))
	{
		log("Destination occupied");
		CannotInitiateDynCoopAction();
		return false;
	}

	if (EPawn.Trace(HitLocation, HitNormal, Destination, EPawn.Location, , , ETT_AsPlayer, false) != None)
	{
		log("Destination path not clear");
		CannotInitiateDynCoopAction();
		return false;
	}

	return true;
}

function float GetRotationSleepTime(rotator targetRot)
{
	local float l_temp;
	local float l_time;
//	log("target=" $ targetRot.Yaw $ " cam=" $ m_camera.m_EPC.rotation.Yaw);
	l_temp =	GetDegreeAngleYaw(targetRot.Yaw, m_camera.m_EPC.Rotation.Yaw);
//	log(" temp=" $ l_temp);
	//sleep 1.0 for every 170 degrees
	l_time = l_temp / 170.0;
//	log(" time= " $ l_time);
	return l_time;
}

function GetBestTomoeNageLocation(out vector outLocation, out rotator outRotation)
{
	local Vector traceStart, traceEnd, HitNormal, HitLocation, X, Y, Z;
	local actor HitActor;

	if ((SuccessVolume != None) && (SuccessVolume.CoopSuccessInteraction == TomoeNage))
	{
		log("Success Volume " $ successVolume.Location);
		outLocation = successVolume.Location;
		outLocation.Z = EPawn.Location.Z;
		outRotation = successVolume.Rotation;
	}
	else
	{
		log("No success Volume " $ ePawn.Location);
		outLocation = ePawn.Location;
		outRotation = ePawn.Rotation;
	}
}


event EndMission(bool bMissionComplete, int iFailureType)
{
	ResetAllRumble();
	Super.EndMission(bMissionComplete, iFailureType);
}

event EndMissionCoop(bool bMissionComplete, int iFailureType)
{
	local EPlayerController lEPC;
	local int i;
	local bool bMissionSuccess;

	StartFadeOut(4.0f);

	CoopAddTotals(GST_numCoopEndMission, 1);

	ResetAllRumble();

	// Mission completed only when the two players are alive
	bMissionSuccess = bMissionComplete;
	for (i = 0; i < Level.Game.pPlayerList.Length; i++)
	{
		bMissionSuccess = (bMissionSuccess && (EPlayerController(Level.Game.pPlayerList[i]).EPawn.Health >= 0.01));
	}

	for (i = 0; i < Level.Game.pPlayerList.Length; i++)
	{
		EPlayerController(Level.Game.pPlayerList[i]).EndMission(bMissionSuccess, iFailureType);
	}

	// Joshua - The host's end screen starts the success music, but the client's cuts it off.
	// Restart it once every player has ended, since switching to s_Success does nothing if it's already playing.
	if (EchelonLevelInfo(Level).MusicObj != None && EchelonLevelInfo(Level).MusicObj.IsInState('s_Success'))
	{
		EchelonLevelInfo(Level).MusicObj.GotoState('s_Empty');
		EchelonLevelInfo(Level).MusicObj.GotoState('s_Success');
	}
}

//this function will only check if the interaction is possible, and if so
//will branch in the s_playerwalking labels to create the interaction there
event bool PerformWalkCoopAction()
{
	local ECoopPlayerController PeerEPC;
	local ECoopInteractObject Interaction;
	local eDynCoopMoves Action;
	local Vector BestLocation;
	local Rotator BestRotation;
	local ECoopSuccessVolume ittSuccessVolume;
	local ECoopBlockingVolume ittBlockingVolume;

	CoopAddTotals(GST_numCoopButton, 1);

	// action to perform is based on the other player location
	PeerEPC = ECoopPlayerController(GetPeerEPC());

	if (PeerEPC == None) return false;

	if (bInGunTransition) return false;

	// look for BlockingVolumes
	ForEach EPawn.TouchingActors(class'ECoopBlockingVolume', ittBlockingVolume)
	{
		CannotInitiateDynCoopAction();
		return false;
	}

	// look for successVolumes; take the first one, can only be in one volume at a time
	SuccessVolume = None;
	ForEach EPawn.TouchingActors(class'ECoopSuccessVolume', ittSuccessVolume)
	{
		if (ittSuccessVolume.Encompasses(EPawn))
		{
			SuccessVolume = ittSuccessVolume;
			break;
		}
	}

	Action = AvailableCoopInteract();
//	log("Action = " $ Action);

	//		if (PeerEPC.PerformingContextualInteract())
	//		{
	//			CannotInitiateDynCoopAction();
	//			return false;
	//		}

	if (PeerEPC.PerformingCoopInteract(Action))
	{
		if (PeerEPC.bInTransition || !IsValidCoopInteract(Action, false))
		{
			if (!PeerEPC.EPawn.IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Mov_StillWai'))
			{
				PeerEPC.EPawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Mov_StillWai', SLOT_Ambient);
			}

			CannotInitiateDynCoopAction();
			return false;
		}

		GotoState('s_PlayerWalking', 'DoPeerCoopAction');
		return true;
	}
	else
	{
		if (!IsValidCoopInteract(Action, true))
		{
			CannotInitiateDynCoopAction();
			return false;
		}

		switch (action)
		{
			case DynCoopScale:
				// snap to wall if exist
				GetBestElevationLocation(BestLocation, BestRotation, false);
				if (IsPathClear(BestLocation, true))
					GotoState('s_PlayerWalking', 'DoCoopActionDynCoopScale');
				break;
			case DynCoopPlanchette:
				GetBestTomoeNageLocation(BestLocation, BestRotation);
				if (IsPathClear(BestLocation, false))
					GotoState('s_PlayerWalking', 'DoCoopActionCoopTomoeBase');
				break;
			case DynCoopBackFlip:
				GetBestElevationLocation(BestLocation, BestRotation, true);
				if (IsPathClear(BestLocation, false))
					GotoState('s_PlayerWalking', 'DoCoopActionCoopScaleBackFlip');
				break;
			case DynCoopHoist:
				return false;			// can't initiate a coop hoist in state walking
		}
		return true;
	}
}
// ----------------------------------------------------------------------
// state s_PlayerWalking
// ----------------------------------------------------------------------
state s_PlayerWalking
{
	function EndState()
	{
		Super.EndState();
		SetTimer(0.f, false);    // reset timer for this state
	}

	event PerformCoopAction()
	{
		PerformWalkCoopAction();
	}

	//this spawns the actual interaction since it can be also initiated done from s_firstPersontargeting
	function DoTheCoopAction()
	{
		local ECoopPlayerController PeerEPC;
		local ECoopInteractObject Interaction;
		local eDynCoopMoves Action;
		local Vector BestLocation;
		local Rotator BestRotation;
		local ECoopSuccessVolume ittSuccessVolume;
		local ECoopBlockingVolume ittBlockingVolume;

		PeerEPC = ECoopPlayerController(GetPeerEPC());
		if (PeerEPC == None) return;//should have been validated by the PerformWalkCoopAction
		if (bInGunTransition) return;//should have been validated by the PerformWalkCoopAction

		DiscardPickup();

		Action = AvailableCoopInteract();
//		log("DoAction = " $ Action);
		if (PeerEPC.PerformingCoopInteract(Action))
		{
			switch (action)
			{
				case DynCoopScale:
					PeerEPC.DynScaleInteraction.InitInteract(Self);
					break;
				case DynCoopPlanchette:
					PeerEPC.DynTomoeInteraction.InitInteract(Self);
					break;
				case DynCoopHoist:
					PeerEPC.DynHoistInteraction.InitInteract(Self);
					break;
				case DynCoopBackFlip:
					PeerEPC.DynBackFlipInteraction.InitInteract(Self);
					break;
			}
		}
		else
		{
			switch (action)
			{
				case DynCoopScale:
					// snap to wall if exist
					GetBestElevationLocation(BestLocation, BestRotation, false);
					if (IsPathClear(BestLocation, true))
					{
						DynScaleInteraction = spawn(class'ECoopScaleBase', Level, , BestLocation, BestRotation);
						Interaction = DynScaleInteraction;
					}
					break;
				case DynCoopPlanchette:
					GetBestTomoeNageLocation(BestLocation, BestRotation);
					if (IsPathClear(BestLocation, false))
					{
						DynTomoeInteraction  = spawn(class'ECoopTomoeBase', Level, , BestLocation, BestRotation);
						Interaction = DynTomoeInteraction;
					}
					break;
				case DynCoopBackFlip:
					GetBestElevationLocation(BestLocation, BestRotation, true);
					if (IsPathClear(BestLocation, false))
					{
						DynBackFlipInteraction = spawn(class'ECoopScaleBackFlip', Level, , BestLocation, BestRotation);
						Interaction = DynBackFlipInteraction;
					}
					break;
			}

			m_bCoopActionAvailable = true;

			if (Interaction == None)
				return;

			Interaction.InitInteract(self);
		}
	}

	function bool CanInteract() // override
	{
		return Global.CanInteract() && !bInGunTransition && !bInTransition;
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		if (IntObj.IsA('ECoopInteractDispatch'))	// return true only if current EPC is the owner
		{
			if (IntObj.Owner == Self)
				return true;
			else
				return false;
		}
		else
			return true;
	}

	function Timer()
	{
		AltCommSyncInteraction.HostInteraction.Synched = false;
		ECoopPlayerController(GetPeerEPC()).AltCommSyncInteraction.HostInteraction.Synched = false;
	}

FromSyncAction:
	if (bInTransition)
	{
		LOG("ERROR: This shouldn't be happening anymore. Each states finish his own stuff before coming back to PlayerWalking");
		//FinishAnim();           // finish any transitions from other states
		m_LPStartTime = 0.0;
	}
	bInTransition = false;
	SetTimer(2.f, false);
	Stop;
DoPeerCoopAction:
//	log("peercoopact");
	goto('DoCoopMove');
DoCoopActionDynCoopScale:
//	log("DynCoopScale");
	goto('DoCoopMove');
DoCoopActionCoopTomoeBase:
//	log("CoopTomoeBase");
	goto('DoCoopMove');
DoCoopActionCoopScaleBackFlip:
//	log("ScaleBackFlip");
	goto('DoCoopMove');
DoCoopMove:
	if (AnimatedGun != None)
	{
		//make it faster...
		epawn.SetAnimRate(epawn.ACTIONCHANNEL, 1.5f);
		FinishAnim(epawn.ACTIONCHANNEL); //Sam is sheathing his gun, let him finish first
	}
	DoTheCoopAction();
	Stop;

Abort:
	// get there by mistake... dummy proof
	GotoState(, 'begin');

}

// ----------------------------------------------------------------------
// state s_Grab
// ----------------------------------------------------------------------
state s_Grab
{

	function EndState()
	{
		Super.EndState();
		ePawn.SetPhysics(PHYS_Walking); //stayed stuck in phys_linear for some reason bug 46698
	}

	event GotoStateSafe(name State)
	{
		GotoState(, 'Falling');
	}

	function Timer()
	{
		if (AltCommSyncInteraction != None)
		{
			AltCommSyncInteraction.HostInteraction.Synched = false;
			ECoopPlayerController(GetPeerEPC()).AltCommSyncInteraction.HostInteraction.Synched = false;
		}

		if (m_AttackTarget != None && m_SMTemp > 0.0)
			m_AttackTarget.TakeDamage(2000, ePawn, m_AttackTarget.Location, ePawn.Velocity, ePawn.Velocity, DM_None, EPawn.P_Head);
	}

	function ReturnToState()
	{
//		log("ReturnToState''''''''''''''''''''''''''''''");
		bNoLedgePush = true;
		m_SMInTrans = true;
		if (GrabThruActor != None)
			GrabThruActor.ColFlagNPC = ECF_None;
		if (GrabThruActor2 != None)
			GrabThruActor2.ColFlagNPC = ECF_None;
		m_didSpecialTrans = true;
		ePawn.SetPhysics(PHYS_Walking);
		DiscardPickup();
		if (bStripped == false)
			bDrawKnife = true;	//no knife when stripped !
		ePawn.SwitchAnims();
		DoDrawK();

		m_AttackTarget.FinishGrabbing(ePawn);
		m_AttackTarget.bCollides = true;
		m_SMInTrans = false;
		bInTransition = false;
		bNoLedgePush = false;
	}

ForceScan:
	ReturnToState();
	ePawn.LoopAnimOnly(ePawn.ABlendGrab.m_backward, , 0.05, true);
	m_AttackTarget.LoopAnimOnly(m_AttackTarget.ABlendGrab.m_backward, , 0.05, true);
	GotoState(, 'RetinalScan');
	Stop;

FromSyncAction:
	ReturnToState();
	// Animate pawns towards InteractLocation
	AltCommSyncInteraction.HostInteraction.SetInteractLocation(EPawn);
	ePawn.LoopAnimOnly(ePawn.ABlendGrab.m_backward, , 0.05, true);
	m_AttackTarget.LoopAnimOnly(m_AttackTarget.ABlendGrab.m_backward, , 0.05, true);
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(200.0, true);
	ePawn.SetPhysics(PHYS_Walking);
	m_SMTemp = 0.0;
	SetTimer(2.0f, false);

	Stop;
}

// ----------------------------------------------------------------------
// state s_Ledge
// ----------------------------------------------------------------------
state s_Ledge
{
	event PerformCoopAction()
	{
		local ECoopPlayerController PeerEPC;
		local vector HitLocation, HitNormal;
		local actor HitActor;
		local float distanceZ;

		PeerEPC = ECoopPlayerController(GetPeerEPC());

		if (bInTransition || bInGunTransition)
			return;

		// make sure the other player is not interacting
		if (PeerEPC.PerformingCoopInteract(DynCoopScale) || PeerEPC.PerformingCoopInteract(DynCoopPlanchette)
			|| PeerEPC.PerformingCoopInteract(DynCoopBackFlip))
		{
			log("Other player is waiting after you for another action");
			CannotInitiateDynCoopAction();
			return;
		}

		HitActor = ePawn.Trace(HitLocation, HitNormal, ePawn.ToWorld(vect(0, 0, -400)), ePawn.Location, , , ETT_AsPlayer, true);
		distanceZ = EPawn.Location.Z - HitLocation.Z;
		log("Z distance from " $ HitActor $ " :" $ distanceZ);
		if (distanceZ < 264 || distanceZ > 270)
		{
			CannotInitiateDynCoopAction();
			return;
		}

		// make sure enough space at destination
		if (!EPawn.FastPointCheck(EPawn.ToWorld(vect(70, 0, 180)), tmpVect(EPawn.CollisionRadius, EPawn.CollisionRadius, 55), ETT_AsPlayer, false))
		{
			log("Not enough room for a Crouched Cylinder at destination (look for special slope case)");
			if (!EPawn.FastPointCheck(EPawn.ToWorld(vect(70, 0, 190)), tmpVect(EPawn.CollisionRadius, EPawn.CollisionRadius, 45), ETT_AsPlayer, false))
			{
				log("Slope exception test failed");
				CannotInitiateDynCoopAction();
				return;
			}
		}

		DiscardPickup();

		// action to perform is based on the other player location and state
		if ((PeerEPC.GetStateName() != GetStateName()) && (PeerEPC.EPawn.Location.Z < EPawn.Location.Z))
			GotoState(, 'LookDown');
		else
			CannotInitiateDynCoopAction();
	}

	function BeginState()
	{
		Super.BeginState();

		m_bCoopActionAvailable = false;
	}

	function SpawnInteraction()
	{
		CoopAddTotals(GST_numCoopButton, 1);
		m_bCoopActionAvailable = true;
		DynHoistInteraction = spawn(class'ECoopHoistDyn', Level, , ePawn.Location, ePawn.Rotation);
		DynHoistInteraction.InitInteract(self);
	}

LookDown:
	bInTransition = true;
	ePawn.PlayAnim('CoopDyHsStBgXX0P', , 0.2, ePawn.BLENDMOVEMENTCHANNEL);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
								1 /*alpha*/,
								0 /*time*/);
	FinishAnim(ePawn.BLENDMOVEMENTCHANNEL);
	ePawn.LoopAnim('CoopDyHsStNtXX0P', , 0.2, ePawn.BLENDMOVEMENTCHANNEL);
	SpawnInteraction();
	bInTransition = false;
	Stop;

}

// ----------------------------------------------------------------------
// state s_GrabbingHandOverHandHoist
// ----------------------------------------------------------------------
state s_GrabbingHandOverHandHoist extends s_GrabbingHandOverHand
{
	function BeginState()
	{
		bInTransition = false;
		ePawn.UnCrouch(false);
		ePawn.bWantsToCrouch = false;
		ePawn.SetHandOverHandZones();
		m_camera.SetMode(ECM_HOH);
	}

	function EndState()
	{
		m_LastHOHTime = Level.TimeSeconds;
		m_camera.StopFixeTarget();
	}

	function PlayerMove(float DeltaTime)
	{
	}

	event bool HandOverHand(vector locationEnd, rotator orientationEnd)
	{
		//log("s_GrabbingHandOverHandHoist; HandOverHand");
		if (!bInTransition)
		{
			GoToState('s_HandOverHand', 'FromCoopHoist');
			return true;
		}
		else
			return false;
	}

FromCoop:
	//log("s_GrabbingHandOverHandHoist");
	Stop;
}

// ----------------------------------------------------------------------
// state s_HandOverHand
// ----------------------------------------------------------------------
state s_HandOverHand
{
	event PerformCoopAction()
	{
		local ECoopPlayerController PeerEPC;
		local vector HitLocation, HitNormal;
		local actor HitActor;
		local float distanceZ;

		if (bInTransition || bInGunTransition)
			return;

		// action to perform is based on the other player location and state
		PeerEPC = ECoopPlayerController(GetPeerEPC());

		// make sure the other player is not interacting
		if (PeerEPC.PerformingCoopInteract(DynCoopScale) || PeerEPC.PerformingCoopInteract(DynCoopPlanchette)
			|| PeerEPC.PerformingCoopInteract(DynCoopBackFlip))
		{
			log("Other player is waiting after you for another action");
			CannotInitiateDynCoopAction();
			return;
		}

		HitActor = ePawn.Trace(HitLocation, HitNormal, ePawn.ToWorld(vect(0, 0, -400)), ePawn.Location, , , ETT_AsPlayer, true);
		distanceZ = EPawn.Location.Z - HitLocation.Z;
		log("Z distance from " $ HitActor $ " :" $ distanceZ);
		if (distanceZ < 250 || distanceZ > 258)
		{
			CannotInitiateDynCoopAction();
			return;
		}

		DiscardPickup();

		if ((PeerEPC.GetStateName() != GetStateName()) && (PeerEPC.EPawn.Location.Z < EPawn.Location.Z))
			GotoState(, 'LookDown');
	}

	function BeginState()
	{
		Super.BeginState();

		m_bCoopActionAvailable = false;
	}

	function SpawnInteraction()
	{
		CoopAddTotals(GST_numCoopButton, 1);
		m_bCoopActionAvailable = true;
		DynHoistInteraction = spawn(class'ECoopHoistDyn', Level, , ePawn.Location, ePawn.Rotation);
		DynHoistInteraction.InitInteract(self);
	}

	function CheckForLookAtInterest()
	{
		local float l_distanceToNPC;
		local int flags;

		flags = INTEREST_FLAGS_INCLUDEDEADBODIES;				//may look at dead bodies
		flags = flags | INTEREST_FLAGS_INCLUDEUNCONSCIOUSBODIES;//may look at unconscious bodies
		flags = flags | INTEREST_FLAGS_USEMAXRADIUS;			//will not detect for npc outside this radius
		flags = flags | INTEREST_FLAGS_DETECTWALLS;				//will not return npc if there is a wall between Sam and NPC
		flags = flags | INTEREST_FLAGS_INCLUDEOTHERPLAYERS;					// look other players
		m_LookInterestObject = CheckNearestNPCDist(l_distanceToNPC, flags, m_CTE_MaxDistToLookAt, 90);
	}

FromCoopHoist:
	Stop;

LookDown:
	bInTransition = true;
	ePawn.PlayAnim('CoopDyHsStBgXX0PipP', , 0.2, ePawn.BLENDMOVEMENTCHANNEL);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
								1 /*alpha*/,
								0 /*time*/);
	FinishAnim(ePawn.BLENDMOVEMENTCHANNEL);
	ePawn.LoopAnim('CoopDyHsStNtXX0PipP', , 0.2, ePawn.BLENDMOVEMENTCHANNEL);
	SpawnInteraction();
	bInTransition = false;
	Stop;
}

// ----------------------------------------------------------------------
// Use this for any situation where Player should use Palm
// ----------------------------------------------------------------------
state s_CameraTeamShoulder extends s_Camera
{
	function BeginState()
	{
		bSecondaryInSlaveState = true;
		Super.BeginState();
	}

	function EndState()
	{
		bSecondaryInSlaveState = false;
		Super.EndState();
		epawn.AnimBlendToAlpha(EPawn.TRANSITIONCHANNEL, 0 /*alpha*/, 0.2 /*time*/);
	}

	function PlayCamAnim(INT in_mode)
	{
		if (in_mode == 0)
			ePawn.BlendAnimOverCurrent('PalmStNtBg0', 1, ePawn.UpperBodyBoneName, /*rate*/, /*tween*/, epawn.TRANSITIONCHANNEL);
		if (in_mode == 1)
			ePawn.BlendAnimOverCurrent('PalmCrAlNt0', 1, ePawn.UpperBodyBoneName, /*rate*/, /*tween*/0.4, epawn.TRANSITIONCHANNEL);
		if (in_mode == 2)
			ePawn.BlendAnimOverCurrent('PalmStAlNt0', 1, ePawn.UpperBodyBoneName, /*rate*/, /*tween*/0.1, epawn.TRANSITIONCHANNEL);
	}

	function name GetCamReturnState()
	{
		bInTransition = false;	//needs this to redraw weapon
		return 's_TeamShouldersTargeting';
	}

	function bool CanInteract()
	{
		return false;
	}
}

// ----------------------------------------------------------------------
//  Overrides EPlayerController states
// ----------------------------------------------------------------------

state s_Vent
{
	event GotoStateSafe(name State)
	{
	}
}

state s_OpticCable
{
	function ProcessPauseMenu()
	{
		if (GetPeerEPC().GetStateName() != 's_coopViewSharing' && GetPeerEPC().GetStateName() != 's_coopViewSharingOut')
			Global.ProcessPauseMenu();
	}

	event GotoStateSafe(name State)
	{
		OpticCable.GotoState('');
		if (Interaction != None)
			Interaction.PostInteract(Self);
		bDuckHold = 0;
		ReturnFromInteraction();
	}

	function ProcessHeadSet(float i)
	{
		local ECoopPlayerController PeerEPC;
		PeerEPC = ECoopPlayerController(GetPeerEPC());

		if (!bInTransition)
		{
			//LPS: Send switch headset command to peer too.
			if (PeerEPC.GetStateName() == 's_coopViewSharing')
			{
				PeerEPC.bAcceptHeadSetCmd = true;
				PeerEPC.ProcessHeadSet(i);
			}
			Global.ProcessHeadSet(i);
		}
	}

	//LPS: Function not used in PC view sharing. Call RemoveViewSharingInteraction instead
	//function OpticEndForCoop()
	//{
	//	local ECoopPlayerController peerEPC;

	//	peerEPC = ECoopPlayerController(GetPeerEPC());
	//	peerEPC.ShareViewInteraction.bActive = false;
	//	peerEPC.Imanager.RemoveInteractionObj(peerEPC.ShareViewInteraction);
	//	if (peerEPC.GetStateName() == 's_coopViewSharing')
	//		peerEPC.GotoState(, 'End');
	//}

	//LPS: Function not used in PC view sharing. Call EnableViewSharingInteraction instead
	//function NotifyViewSharing()
	//{
	//	local ECoopPlayerController peerEPC;
	//  peerEPC = ECoopPlayerController(GetPeerEPC());
	//	if (peerEPC.ShareViewInteraction != None)
	//		peerEPC.ShareViewInteraction.bActive = true;
	//}
}

state s_Computer
{
	event GotoStateSafe(name State)
	{
		if (Interaction != None)
			Interaction.PostInteract(Self);
	}
}

state s_BreakLock
{
	function MoveToDestinationFailed()
	{
		GotoState(, 'Abort');
	}
}

state s_OpenDoor
{
	event GotoStateSafe(name State)
	{
		if (Interaction != None)
			Interaction.PostInteract(Self);
	}
}

state s_Carry
{
	event GotoStateSafe(name State)
	{
		if (Interaction != None)
			Interaction.PostInteract(Self);
		GoToState(, 'QuickDrop');
	}
}

state s_Camera
{
	function ProcessPauseMenu()
	{
		if (GetPeerEPC().GetStateName() != 's_coopViewSharing' && GetPeerEPC().GetStateName() != 's_coopViewSharingOut')
			Global.ProcessPauseMenu();
	}

	event GotoStateSafe(name State)
	{
		if (Goggle.IsInCamMode())
			Goggle.SwitchCam(CAM_InOut);
		if (Interaction != None)
			Interaction.PostInteract(Self);
		GotoState(, 'End');
	}
}

state s_DetonateObject
{
	event GotoStateSafe(name State)
	{
		if (Interaction != None)
			Interaction.Interact(Self);
		GoToState(State);
	}
}

state s_SideToWall
{
	function BeginState()
	{
		ShareViewInteraction.bActive = false;
		IManager.RemoveInteractionObj(ShareViewInteraction);
		Super.BeginState();
	}

	function EndState()
	{
		local PlayerController peerEPC;

		peerEPC = GetPeerEPC();
		if ((peerEPC.GetStateName() == 's_Camera') || (peerEPC.GetStateName() == 's_OpticCable'))
			ShareViewInteraction.bActive = true;
		Super.EndState();
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		if (IntObj.IsA('ECoopShareViewInteraction'))
			return false;
		else
			Super.CanAddInteract(IntObj);
	}
}

// ----------------------------------------------------------------------
// s_coopViewSharing
// ----------------------------------------------------------------------
state s_coopViewSharing extends s_InteractWithObject
{
	Ignores ProcessPauseMenu, ProcessSwitchCam, CanSwitchGoggleUp;

	function BeginState()
	{
		local ECoopPlayerController peerEPC;
		peerEPC = ECoopPlayerController(GetPeerEPC());

		if (EchelonLevelInfo(Level).TrainingPatterns != None)
		{
			if (EchelonLevelInfo(Level).TrainingPatterns.AcceptViewSharing.PatternID != '')
			{
				Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.AcceptViewSharing.PatternID,
										EchelonLevelInfo(Level).TrainingPatterns.AcceptViewSharing.JumpLabel);
			}
		}

		// Keep backup of current camera properties
		backupRotation = Rotation;

		//Force the goggles down, then switch to the target's vision mode
		//Doing it in one operation will not work.
		Goggle.ForceGoggleDown();

		// Don't switch the target if they are the same or it will pop back up.
		if (Goggle.GetTargetSwitch() != peerEPC.Goggle.GetTargetSwitch())
			Goggle.SwitchMode(peerEPC.Goggle.GetTargetSwitch());

		if (peerEPC.GetStateName() == 's_OpticCable')
		{
			ViewSharingMode = VIEW_SHARING_OPTIC;
			ChangeView(ePlayerView_OpticCable);
			eFishEyeState = eFishEyeType_Optic;

			// Camera location/rotation
			m_camera.GoToState('s_Fixed');
			SetLocation(PeerEPC.Location);
			SetRotation(PeerEPC.Rotation);
		}
		else if (peerEPC.GetStateName() == 's_Camera')
		{
			if (!peerEPC.Goggle.GetCurrentCam(ViewSharingCam))
			{
				log("####CoopViewSharing ERROR### - No cams available in peer player");
				GotoState(, 'End');
				return;
			}

			ViewSharingMode = VIEW_SHARING_CAMERA;

			if (ViewSharingCam != None)
			{
				SetBase(ViewSharingCam);
				SetRelativeLocation(5 * Vect(1, 0, 0));
				SetRelativeRotation(peerEPC.RelativeRotation);
				m_camera.GoToState('s_Fixed');

				SetCameraMode(ViewSharingCam, peerEPC.GetCameraMode(ViewSharingCam));
				SetCameraFOV(ViewSharingCam, peerEPC.GetCameraFOV(ViewSharingCam));
			}

			ChangeView(ePlayerView_Camera);
			eFishEyeState = eFishEyeType_Cam;
		}

		Super.BeginState();
	}

	function NotifyGoggleActivated()
	{
		//Ignore commands to prevent getting out of the view sharing
	}

	function EndState()
	{
		local ECoopPlayerController peerEPC;
		log("[ECoopPlayerController::s_coopViewSharing] EndState");

		peerEPC = ECoopPlayerController(GetPeerEPC());
		//if (bInTransition && ((peerEPC.GetStateName() == 's_Camera') || (peerEPC.GetStateName() == 's_OpticCable')))
		if (bInTransition && (ViewSharingMode != VIEW_SHARING_NONE))
			Level.bForceZoneStreaming = false;	// do not restore view right away
		else
		{
			Level.bForceZoneStreaming = false;	// do not restore view right away
			GotoState('s_coopViewSharingOut');
		}

		//if (peerEPC.GetStateName() == 's_OpticCable')
		if (ViewSharingMode == VIEW_SHARING_OPTIC)
		{
			SetRotation(backupRotation);
			m_camera.GoToState('s_Following');
			RestoreView(ePlayerView_OpticCable);
		}
		//else if (peerEPC.GetStateName() == 's_Camera')
		else if (ViewSharingMode == VIEW_SHARING_CAMERA)
		{
			// Make sure we are removing the camera view
			if (ViewSharingCam != None)
				RemoveCameraView();
			else
			{
				SetRotation(backupRotation);
				m_camera.GoToState('s_Following');
			}

			RestoreView(ePlayerView_Camera);
		}

		ViewSharingMode = VIEW_SHARING_NONE;

		eFishEyeState = eFishEyeType_None;
		Goggle.ForceGoggleUp();

		bInTransition = false;
		bViewSharing = false;
		Super.EndState();
	}

	event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		Super.KeyEvent(Key, Action, Delta, iKey);

		if (Action == IST_Press)
		{
			if (Key == "Duck" || Key == "Fire" || (Level.Pauser == None && Key == "PauseMenu"))
			{
				return EscapeView();
			}
		}
	}

	//LPS: Hack to accept switch headset commands from the remote player only
	function ProcessHeadSet(float i)
	{
		if (bInTransition)
			return;
		if (bAcceptHeadSetCmd)
		{
			bAcceptHeadSetCmd = false;
			Global.ProcessHeadSet(i);
		}
	}

	event bool EscapeView()
	{
		bInTransition = true;
		GotoState(, 'End');
		return true;
	}

	function PlayerTick(float deltaTime)
	{
		local ECoopPlayerController PeerEPC;
		Super.PlayerTick(DeltaTime);

		PeerEPC = ECoopPlayerController(GetPeerEPC());

		//Replicate players view settings for the optic cable
		//For the camera view sharing, the sticky cam itself will set the PeerEPC view modifications.
		if (PeerEPC.GetStateName() == 's_OpticCable')
		{
			SetRotation(PeerEPC.Rotation);
		}
	}

Begin:
	//LPS: View sharing init is made in the begin state of the interaction
	//EPlayerController(GetPeerEPC()).SendLandWarriorView();
	Stop;

End:
	GotoState(JumpLabel);	// get back to previous state
}

state s_coopViewSharingOut extends s_InteractWithObject
{
	function BeginState()
	{
		SetTimer(0.25f, true);
	}

	function EndState()
	{
		SetTimer(0.f, false);
	}

	function Timer()
	{
		local EPlayerController peerEPC;

		peerEPC = EPlayerController(GetPeerEPC());
		if (!IsStreaming() && !peerEPC.IsStreaming())
		{
			//LPS: View sharing uninit is made in the end state of the interaction
			//peerEPC.ClearLandWarriorView();  // aborted by the other player, exit
			GotoState(JumpLabel);	// get back to previous state
		}
		else
			log("s_coopViewSharingOut, still streaming");
	}
}

// ----------------------------------------------------------------------
// s_coopSyncAction
// ----------------------------------------------------------------------
state s_coopSyncAction
{
	function EndState()
	{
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

		if (SecondInteraction != None)
		{
			SecondInteraction.PostInteract(Self);
			SecondInteraction = None;		// do not move into ECoopAltCommSync.PostInteract()
		}
		JumpLabelPrivate = '';
		Super.EndState();
	}

	function bool CanInteract()
	{
		return Global.CanInteract();		/* to be able to add Abort in the interaction list */
	}

	function PlayerMove(float DeltaTime)
	{
		// If npc dies while being grabbed
		// but not when being pushed
		if (m_AttackTarget != None && m_AttackTarget.GetStateName() != 's_Grabbed' && (!(bInTransition && bNoLedgePush) || m_GECanGoForward))
		{
			GoToState(, 'ReleaseDead');
			bInTransition = true;
			m_AttackTarget = None;
			return;
		}
	}

Begin:
	//make sure Sam still have his knife when he is in grab mode
	if (JumpLabel == 'FromGrab')
	{
		if (bStripped == false)
		{
			bDrawKnife = true;	//no knife when stripped !
			DoDrawK();
		}
	}
	Stop;

ReleaseDead:
	SecondInteraction.PostInteract(Self);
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

RetinalScan:
	GotoState('s_Grab', 'ForceScan');
	Stop;
Abort:
	SecondInteraction.PostInteract(Self);
	SecondInteraction = None;
	GoToState(JumpLabelPrivate, 'FromSyncAction');
	Stop;
}

// ----------------------------------------------------------------------
// GCS Antidote
// ----------------------------------------------------------------------
state s_GCSAntidote extends s_InteractWithObject
{
	function NotifyPickup()
	{
		AttachObject(EGameplayObject(Interaction.Owner), '', 0, 0);
	}
begin:
	EPawn.ApplyPhysicVolumeDamage = false;
	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
		MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
	else
		MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);

	Interaction.Interact(self);

	ePawn.PlayAnimOnly('MedKStAlNs0');
	FinishAnim();

	bInTransition = false;
	GoToState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_bugPhone
// ----------------------------------------------------------------------
state s_bugPhone extends s_InteractWithObject
{
	function BeginState()
	{
		Super.BeginState();
	}

	function PlayerMove(float DeltaTime)
	{
		//avoid going in relax
		epawn.ResetRelax();
	}

Begin:
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
		MoveToDestination(300.0, true, ePawn.AWalkCrouch);
	else
		MoveToDestination(300.0, true, ePawn.AWalk);

	ePawn.BlendAnimOverCurrent('minestalbg0', 1, ePawn.UpperBodyBoneName, , 0.1);
	FinishAnim(ePawn.ACTIONCHANNEL);
	ePawn.PlayAnim('minestalnt0', , 0.1, ePawn.ACTIONCHANNEL);
	ePawn.AnimBlendParams(ePawn.ACTIONCHANNEL, 1.0, , , ePawn.UpperBodyBoneName);
	FinishAnim(ePawn.ACTIONCHANNEL);
	ePawn.PlayAnim('minestaled0', , 0.1, ePawn.ACTIONCHANNEL);
	ePawn.AnimBlendParams(ePawn.ACTIONCHANNEL, 1.0, , , ePawn.UpperBodyBoneName);
	FinishAnim(ePawn.ACTIONCHANNEL);
	Interaction.Interact(self);

	bInTransition = false;
	GoToState('s_PlayerWalking');

}


// ----------------------------------------------------------------------
// one player jump over another one
// ----------------------------------------------------------------------
state s_otherPlayerOnTop
{
	Ignores GotoStateSafe;

	function BeginState()
	{
		CoopAddTotals(GST_numCoopLandOn, 1);
		log("s_otherPlayerOnTop");
	}

	function EndState()
	{
		EPawn.ColFlagPlayer = ECF_Block;
		bInTransition = false;
	}

begin:
	bInTransition = true;
	EPawn.ColFlagPlayer = ECF_None;
	EPawn.SetPhysics(PHYS_Walking);
	EPawn.TakeDamage(EPawn.Health / 2.0, GetPeerEPC().Pawn, EPawn.Location, vect(0, 0, 0), vect(0, 0, 0), DM_None, EPawn.P_Head);
	EPawn.bWantsToCrouch = true;
	EPawn.Crouch(false);
	EPawn.ForceWaitingPose(PHYS_None, true, -1, , -1);
	ePawn.PlayAnimOnly('CaryCrAlQk0');
	FinishAnim();

end:
	GoToState('s_PlayerWalking');

}

state s_otherPlayerBelow
{
	Ignores GotoStateSafe;

	function BeginState()
	{
		CoopAddTotals(GST_numCoopLandOn, 1);
		log("BeginState, s_otherPlayerBelow");
	}

	function EndState()
	{
		ePawn.ColFlagPlayer = ECF_Block;
		GetPeerEPC().Pawn.ColFlagPlayer = ECF_Block;	// dummy proof, leave it there
		bInTransition = false;
		log("EndState, s_otherPlayerBelow");
	}

	function bool DoTerminateAnimation()
	{
		local name AnimName;

		AnimName = ePawn.GetAnimName();
		if (AnimName == 'LandStAkDn0' || AnimName == 'LandStAkSd0')
			return true;
		else
			return false;

	}

begin:
	bInTransition = true;
	EPawn.ColFlagPlayer = ECF_None;

	ePawn.m_orientationStart	= ePawn.Rotation;
	ePawn.m_orientationEnd		= ePawn.Rotation;
	ePawn.m_locationStart		= ePawn.Location;
	ePawn.m_locationEnd			= ComputePreferredLocation(m_tmpDirection);

	KillPawnSpeed();
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(600.0f, true);
	ePawn.SetPhysics(PHYS_Falling);

	if (DoTerminateAnimation())
	{
		FinishAnim();
		//EPawn.bWantsToCrouch = true;
		//EPawn.Crouch(false);
		//EPawn.ForceWaitingPose(PHYS_None, true, -1, , -1);
	}
	else
	{
		GoToState('s_PlayerJumping');
		Stop;
	}

end:
	GoToState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// revive
// ----------------------------------------------------------------------
state s_coopRevive extends s_InteractWithObject
{
	Ignores NotifyAction;	// make sure Interact() is not called while Interaction != NULL

	function bool CanInteract()
	{
		return false;
	}

	function EndState()
	{
		ePawn.SetCollision(true);
		ePawn.ColFlagPlayer = ECF_Block;
		if (Interaction != None)
			Interaction.PostInteract(self);
	}

	function SetEndLocation(Pawn InteractPawn)
	{
		local vector X, Y, Z;

		GetAxes(InteractPawn.Rotation, X, Y, Z);

		InteractPawn.m_locationStart = InteractPawn.Location;
		InteractPawn.m_locationEnd = InteractPawn.m_locationStart - (InteractPawn.CollisionRadius * X);

		InteractPawn.m_orientationStart = InteractPawn.Rotation;
		InteractPawn.m_orientationEnd = InteractPawn.Rotation;
	}

	function bool IsFaceDown(EPawn pawn)
	{
		local coords boneInfo;

		boneInfo = pawn.GetBoneCoords('B Pelvis');

		if (boneInfo.YAxis.Z > 0)
		{
			log("Dead body face down");
			return true;
		}
		else
		{
			log("Dead body face up");
			return false;
		}
	}

	function bool IsSitted(EPawn pawn)
	{
		local coords pelvisInfo, spineInfo;

		pelvisInfo = pawn.GetBoneCoords('B Pelvis');
		spineInfo = pawn.GetBoneCoords('B Spine2');

		if (Abs(spineInfo.Origin.Z - pelvisInfo.Origin.Z) > 5)
		{
			log("Dead body sitted");
			return true;
		}
		else
		{
			log("Dead body not sitted " $ Abs(spineInfo.Origin.Z - pelvisInfo.Origin.Z));
			return false;
		}

	}

	event GotoStateSafe(name State)
	{
	}

begin:
	CoopAddTotals(GST_numCoopRevive, 1);
	if (ECoopRevive(Interaction).IsMaster)
	{
		/* move to revive location */
		bInTransition = true;
		Interaction.SetInteractLocation(ePawn);
		ePawn.SetPhysics(PHYS_Walking);		// no more translation for gameplay needs, only rotate toward

		if (!ePawn.bIsCrouched)
		{
			ePawn.bWantsToCrouch = true;
			ePawn.Crouch(false);
			ePawn.ForceWaitingPose(PHYS_None, true, -1, , -1);
		}
		MoveToDestination(300.0, false);

		// look if enough room at current location
		m_tmpDirection = GetPeerEPC().Pawn.Location;
		m_tmpDirection.Z = EPawn.Location.Z;
		if (!GetPeerEPC().Pawn.FastPointCheck(m_tmpDirection + vect(0, 0, 5), ePawn.GetExtent(), ETT_AsPlayer, true))
		{
			log("not enough room at actual location");
			m_tmpDirection = ePawn.Location;	// worst case : respawn at this location
		}

		// take syringe, now set by notify
		GetPeerEPC().GotoState('s_Limbo');
		ePawn.PlayAnimOnly(ECoopInteractObject(Interaction).UsedAnimation, , 0.2);
		Sleep(ePawn.GetAnimTime(ECoopInteractObject(Interaction).UsedAnimation) * 0.615);		// frame 16
		RumbleShake(0.5, 0.5, 0.2);
		GetPeerEPC().GotoState('s_coopRevive');
		FinishAnim();

		// process item/inventory stuff
		ECoopRevive(Interaction).Interact(self);

		/* relax crouch */
		ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1); //force the player to be snapped in his relaxed pose, first frame

		/* step back */
		//ePawn.SetPhysics(PHYS_Linear);
		ePawn.SetCollision(false);
		//SetEndLocation(ePawn);
		//MoveToDestination(300.0, false);
		//ePawn.SetPhysics(PHYS_Walking);
		bInTransition = false;
		GoToState('s_PlayerWalking');
	}
	else
	{
		// Take me off list
		RemoveChangedActor();

		m_camera.StopFixeTarget();
		m_camera.StopFixeLocation();
		EPawn.StopAnimating();

		// TODO - halfturn based on another reference bone
		EPawn.FromHavokToAnim(GetPeerEPC().Pawn.Location);

		bInTransition = true;
		// which wake up anim to play
		if (IsFaceDown(EPawn))
		{
			EPawn.PlayAnimOnly('CoopWakeFtAlUp0S', , 0.3);
		}
		else
		{
			if (IsSitted(EPawn))
				EPawn.PlayAnimOnly('CoopWakeSiAlUp0S', , 0.3);
			else
				EPawn.PlayAnimOnly('CoopWakeBkAlUp0S', , 0.3);
		}

		if (Level.m_eMissionDifficulty == EMISSIONDIFFICULTY_EASY)
		{
			ePawn.Health = 225;
		}
		else if (Level.m_eMissionDifficulty == EMISSIONDIFFICULTY_HARD)
		{
			ePawn.Health = 75;
		}
		else
		{
			ePawn.Health = 150;
		}

		ePawn.HeatIntensity = 1.0;
		ePawn.SetCollision(true);
		ePawn.ColFlagPlayer = ECF_Block;
		ePawn.SetPhysics(PHYS_Walking);
		ePawn.SwitchAnims();
		iGameOverMsg = -1;
		ePawn.GotoState('DefaultState');
		RumbleShake(0.5, 0.5, 0.2);
		FinishAnim();

		if (ePawn.GetAnimName() == 'CoopWakeFtAlUp0S')
		{
			ePawn.SetRotation(ePawn.Rotation + rot(0, 32768, 0));
			epawn.ResetRootBone();
		}
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
		/* relax crouch */
		ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1); //force the player to be snapped in his relaxed pose, first frame

		//reset the flags that may have been stuck on dying
		bInGunTransition = false;
		bInTransition = false;
		bInProMove = false;
		AnimatedGun = None;

		GotoState('s_PlayerWalking');
	}
	stop;

abort:
	bInTransition = false;
	GoToState('s_PlayerWalking');

}

// ----------------------------------------------------------------------
// share equipment; close interaction
// ----------------------------------------------------------------------
state s_coopShareEquipment extends s_InteractWithObject
{
	Ignores NotifyAction, NotifyLanded, NotifyHitWall, MoveToDestinationFailed;

	function EndState()
	{
		if (Interaction != None)
			Interaction.PostInteract(self);
	}

	event bool CanPerformCloseInteraction()
	{
		return false;
	}

	function bool CanInteract()
	{
		return false;
	}

	function bool CanAccessQuick()
	{
		return false;
	}

	function NoMoreFloor()
	{
		log("No More Floor");
		GotoState(, 'Abort');
	}

begin:
	CoopAddTotals(GST_numCoopShare, 1);
	bInTransition = true;

	if (Interaction != None)
	{
		if (!ePawn.bIsCrouched && ECoopInteractObject(Interaction).PeerPC.Pawn.bIsCrouched)
		{
			ePawn.bWantsToCrouch = true;
			ePawn.Crouch(false);
			ECoopInteractObject(Interaction).SetupAnim();  /* refresh */
		}

		Interaction.SetInteractLocation(ePawn);
		ePawn.SetPhysics(PHYS_Linear);
		if (ePawn.bIsCrouched)
			MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
		else
			MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);
		bWalkingBehaviour = true;
		ePawn.PlayAnimOnly(ECoopInteractObject(Interaction).UsedAnimation);
		ECoopShareEquipment(Interaction).Interact(self);
		FinishAnim();
	}
abort:
	bInTransition = false;
	GoToState('s_PlayerWalking');
}


// ----------------------------------------------------------------------
// Coop base state
// ----------------------------------------------------------------------
state s_InteractWithObject
{
	function bool CanAddInteract(EInteractObject IntObj)
	{
		if (IntObj.IsA('ECoopShareEquipment'))
			return false;
		else
			return Super.CanAddInteract(IntObj);
	}
}

state s_CoopInteract extends s_InteractWithObject
{
	Ignores SetPawnToWaitPose;

	function PlayerMove(float DeltaTime)
	{
		if (Interaction == None && !bInTransition)
			GoToState(, 'abort');
	}

	function bool CanInteract()
	{
		return Global.CanInteract();		/* to be able to add Abort in the interaction list */
	}

	function BeginState()
	{
		ActionAborted = false;
		if (!bFromTargeting)
		{
			if (Initiator)
			{
				ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Can');
				ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Suc');
				ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Mov_Wai', SLOT_Ambient);
			}

			Super.BeginState(); //won't do the SetPawnToWaitPose...
			//remove feetik when in coop interact
			epawn.ResetHumanIKVars(1);
			SetFeetIK(false);
		}

		bFromTargeting = false;
	}

	function EndState()
	{
		ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Wai');
		if (Initiator)
		{
			if (ActionAborted)
				ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Mov_Can', SLOT_Ambient);
			else
				ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Mov_Suc', SLOT_Ambient);
		}
		Initiator = false;
		m_bCoopActionAvailable = false;
		bInTransition = false;
		WaitingCoopInteract = false;
		ePawn.ColFlagPlayer = ECF_Block;
	}

	event GotoStateSafe(name State)
	{
		Interaction.PostInteract(self);

		GotoState(State);
	}

	function MoveToDestinationFailed()
	{
		GoToState(, 'abort');
	}

}

// ----------------------------------------------------------------------
// state s_ScaleDown
// ----------------------------------------------------------------------
state s_ScaleDown extends  s_CoopInteract
{
	event PerformCoopAction()
	{
		local EPlayerController peerEPC;

		if (!WaitingCoopInteract && !bInTransition && !bInGunTransition)
		{
			peerEPC = EPlayerController(GetPeerEPC());
			if (peerEPC.GetStateName() == 's_ScaleOver' && peerEPC.bInTransition)
				return;

			DiscardPickup();

			m_bCoopActionAvailable = false;
			GotoState(, 'abort');
		}
	}

	function SetEndLocation(Pawn InteractPawn)
	{
		local vector X, Y, Z;
		local vector EndLocation;
		local rotator EndRotation;

		GetAxes(InteractPawn.Rotation, X, Y, Z);

		EndLocation = InteractPawn.Location +  51.96 * X - 8.0f * Y;
		EndRotation = InteractPawn.Rotation;
		EndRotation.Yaw -= ((180.0 / 360.0) * 65535);

		ePawn.SetLocation(EndLocation);
		ePawn.SetRotation(EndRotation);
	}

	function BeginState()
	{
		Initiator = true;
		Super.BeginState();
	}

	function EndState()
	{
		if (SuccessVolume != None)
		{
			if (ActionAborted)
			{
				if (SuccessVolume.ActionAborted.PatternID != '')
					Level.SendPatternEvent(SuccessVolume.ActionAborted.PatternID, SuccessVolume.ActionAborted.JumpLabel);
			}
			else
			{
				if (SuccessVolume.ActionCompleted.PatternID != '')
					Level.SendPatternEvent(SuccessVolume.ActionCompleted.PatternID, SuccessVolume.ActionCompleted.JumpLabel);
			}
		}
		else if (EchelonLevelInfo(Level).TrainingPatterns != None)
		{
			if (ActionAborted)
			{
				if (EchelonLevelInfo(Level).TrainingPatterns.ShortScaleAborted.PatternID != '')
				{
					Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.ShortScaleAborted.PatternID,
											EchelonLevelInfo(Level).TrainingPatterns.ShortScaleAborted.JumpLabel);
				}
			}
			else
			{
				if (EchelonLevelInfo(Level).TrainingPatterns.ShortScaleCompleted.PatternID != '')
				{
					Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.ShortScaleCompleted.PatternID,
											EchelonLevelInfo(Level).TrainingPatterns.ShortScaleCompleted.JumpLabel);
				}
			}
		}
		Super.EndState();
		if (DynScaleInteraction != None)
		{
			DynScaleInteraction.Destroy();
			DynScaleInteraction = None;
		}
	}

	function NoMoreFloor()
	{
		log("No More Floor");
		Interaction.PostInteract(self);
		bInTransition = false;
		GoToState('s_PlayerJumping');
	}

begin:
	bInTransition = true;
	if (SuccessVolume != None)
	{
		if (SuccessVolume.ActionInitiated.PatternID != '')
			Level.SendPatternEvent(SuccessVolume.ActionInitiated.PatternID, SuccessVolume.ActionInitiated.JumpLabel);
	}
	else if (EchelonLevelInfo(Level).TrainingPatterns != None)
	{
		if (EchelonLevelInfo(Level).TrainingPatterns.ShortScaleInitiated.PatternID != '')
		{
			Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.ShortScaleInitiated.PatternID,
									EchelonLevelInfo(Level).TrainingPatterns.ShortScaleInitiated.JumpLabel);
		}
	}
	CoopAddTotals(GST_numCoopInitScale, 1);
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);

	if (ePawn.bIsCrouched)
		MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
	else
	{
		MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
	}

	ePawn.PlayAnimOnly('CoopCrAlHpBgP');
	FinishAnim();
	ePawn.LoopAnimOnly('CoopCrAlHpNtP', , 0.2);
	bInTransition = false;
	Stop;

end:
	bInTransition = true;
	Sleep(0.2);
	m_camera.SetFixeTarget(ePawn.ToWorld(vect(51.96, -8, 0.0)), 200);
	ePawn.PlayAnimOnly('CoopCrAlHpEdP');
	RumbleVibrate(0.1, 0.5, 0.2);
	FinishAnim();
	ePawn.PlayAnimOnly('CoopCrAlHpEdLdgP');
	RumbleVibrate(0.5, 0.5, 0.2);
	FinishAnim();
	SetEndLocation(ePawn);

	ePawn.bWantsToCrouch = true;
	ePawn.Crouch(false);
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	//ePawn.PlayWait(0, 0, true);
	m_camera.StopFixeTarget();
	bInTransition = false;
	Interaction.PostInteract(self);
	GoToState('s_PlayerWalking');
	Stop;

abort:
	bInTransition = true;
	ActionAborted = true;
	ePawn.PlayAnimOnly('CoopCrAlHpBgP', , , true);
	FinishAnim();
	Interaction.PostInteract(self);
	/* relax crouch */
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
	bInTransition = false;
	GoToState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_ScaleOver
// ----------------------------------------------------------------------
state s_ScaleOver extends s_CoopInteract
{
	Ignores NotifyHitWall, PerformCoopAction;

	function bool CanInteract()
	{
		return false;
	}

	function SetEndLocation()
	{
		local vector X, Y, Z;
		local int deltaZ;
		local vector location;
		local rotator rotation;

		/* teleport 3 meter, than set the velocity in Z */
		GetAxes(Interaction.Rotation, X, Y, Z);
		location = Interaction.Location;
		location -= ePawn.CollisionRadius * 0.5 * X;

		deltaZ = 300 - ePawn.m_ledgeGrabArmsZone.Z - ePawn.StandHeight;
		if (ePawn.bIsCrouched)
			deltaZ -= (ePawn.StandHeight - ePawn.CrouchHeight); /* fill crouched gap */

		location.Z += deltaZ;
		rotation = Rotator(X);
		rotation.Yaw += (65535 / 2.0f);

		ePawn.SetLocation(location);	/* teleport */
		ePawn.SetRotation(rotation);
	}

	function SetEndLocation2()
	{
		local vector X, Y, Z;
		local vector location;
		local int deltaZ;
		local rotator rotation;

		GetAxes(Interaction.Rotation, X, Y, Z);
		location = Interaction.Location;
		location += ePawn.CollisionRadius * 0.05 * X;

		deltaZ = 300 - ePawn.m_ledgeGrabArmsZone.Z - ePawn.StandHeight;
		if (ePawn.bIsCrouched)
			deltaZ -= (ePawn.StandHeight - ePawn.CrouchHeight); /* fill crouched gap */

		location.Z += deltaZ;
		rotation = Rotator(X);
		rotation.Yaw += (65535 / 2.0f);

		ePawn.SetLocation(location);
		ePawn.SetRotation(rotation);
	}

	function MoveToDestinationFailed()
	{
		GetPeerEPC().GotoState(, 'abort');
		GoToState('s_PlayerWalking');
	}

begin:
	CoopAddTotals(GST_numCoopCompletScale, 1);
	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ECoopInteractObject(Interaction).DisableColision();

	if (ePawn.bIsCrouched)
		MoveToDestination(120, true, EPawn.ABaseCrAnim.m_Walk);
	else
		MoveToDestination(120, true, EPawn.ABaseStAnim.m_Walk);

	ePawn.ColFlagPlayer = ECF_Block;

	ECoopInteractObject(Interaction).PeerPC.GoToState(, 'End'); /* advertise primary player */
	ePawn.PlayAnimOnly('CoopBtwAlHpEdS', , 0.2);
	RumbleVibrate(0.1, 0.5, 0.2);
	FinishAnim();

	bInTransition = false;

	ePawn.SpecialAnim = 'CoopBtwAlHpEdS2';
	SetEndLocation2();
	ePawn.Velocity = tmpVect(0, 0, BoostAcceleration);
	ePawn.SetPhysics(PHYS_Falling);

	Interaction.PostInteract(self);
	RumbleShake(0.5, 0.5, 0.2);
	GoToState('s_PlayerJumping');
}

// ----------------------------------------------------------------------
// state s_ScaleDownFlip
// ----------------------------------------------------------------------
state s_ScaleDownFlip extends  s_CoopInteract
{
	event PerformCoopAction()
	{
		local EPlayerController peerEPC;

		if (!WaitingCoopInteract && !bInTransition && !bInGunTransition)
		{
			peerEPC = EPlayerController(GetPeerEPC());
			if (peerEPC.GetStateName() == 's_ScaleOverFlip' && peerEPC.bInTransition)
				return;

			DiscardPickup();

			GotoState(, 'abort');
		}
	}

	function SetEndLocation(Pawn InteractPawn)
	{
		local vector X, Y, Z;
		local vector EndLocation;
		local rotator EndRotation;

		GetAxes(InteractPawn.Rotation, X, Y, Z);

		EndLocation = InteractPawn.Location +  51.96 * X - 8.009 * Y;
		EndRotation = InteractPawn.Rotation;
		EndRotation.Yaw -= ((180.0 / 360.0) * 65535);

		ePawn.SetLocation(EndLocation);
		ePawn.SetRotation(EndRotation);
	}

	function BeginState()
	{
		Initiator = true;
		Super.BeginState();
	}

	function EndState()
	{
		if (SuccessVolume != None)
		{
			if (ActionAborted)
			{
				if (SuccessVolume.ActionAborted.PatternID != '')
					Level.SendPatternEvent(SuccessVolume.ActionAborted.PatternID, SuccessVolume.ActionAborted.JumpLabel);
			}
			else
			{
				if (SuccessVolume.ActionCompleted.PatternID != '')
					Level.SendPatternEvent(SuccessVolume.ActionCompleted.PatternID, SuccessVolume.ActionCompleted.JumpLabel);
			}
		}
		else if (EchelonLevelInfo(Level).TrainingPatterns != None)
		{
			if (ActionAborted)
			{
				if (EchelonLevelInfo(Level).TrainingPatterns.JumpOverAborted.PatternID != '')
				{
					Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.JumpOverAborted.PatternID,
											EchelonLevelInfo(Level).TrainingPatterns.JumpOverAborted.JumpLabel);
				}
			}
			else
			{
				if (EchelonLevelInfo(Level).TrainingPatterns.JumpOverCompleted.PatternID != '')
				{
					Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.JumpOverCompleted.PatternID,
											EchelonLevelInfo(Level).TrainingPatterns.JumpOverCompleted.JumpLabel);
				}
			}
		}

		if (bInTransition)
			ePawn.ForceWaitingPose(PHYS_Walking, true, -1, 0.2, 0.4);

		Super.EndState();
		if (DynBackFlipInteraction != None)
		{
			DynBackFlipInteraction.Destroy();
			DynBackFlipInteraction = None;
		}

		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
		bInTransition = false;
		m_camera.StopFixeTarget();
	}

	function NoMoreFloor()
	{
		log("No More Floor");
		Interaction.PostInteract(self);
		bInTransition = false;
		GoToState('s_PlayerJumping');
	}

begin:
	bInTransition = true;
	if (SuccessVolume != None)
	{
		if (SuccessVolume.ActionInitiated.PatternID != '')
			Level.SendPatternEvent(SuccessVolume.ActionInitiated.PatternID, SuccessVolume.ActionInitiated.JumpLabel);
	}
	else if (EchelonLevelInfo(Level).TrainingPatterns != None)
	{
		if (EchelonLevelInfo(Level).TrainingPatterns.JumpOverInitiated.PatternID != '')
		{
			Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.JumpOverInitiated.PatternID,
									EchelonLevelInfo(Level).TrainingPatterns.JumpOverInitiated.JumpLabel);
		}
	}

	CoopAddTotals(GST_numCoopInitFlip, 1);
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);

	if (ePawn.bIsCrouched)
		MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
	else
		MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);

	ePawn.PlayAnimOnly('CoopCrAlHpBgP');
	FinishAnim();
	ePawn.LoopAnimOnly('CoopCrAlHpNtP');
	bInTransition = false;
	Stop;

end:
	bInTransition = true;
	Sleep(0.2);

	ePawn.PlayAnimOnly('CoopCrAlHpEdP');
	RumbleVibrate(0.1, 0.5, 0.2);
	FinishAnim();
	if (ECoopPlayerController(GetPeerEPC()).bInCoopTransition)
	{
		m_camera.SetFixeTarget(ePawn.ToWorld(vect(51.96, -8, 0.0)), 200);
		ePawn.PlayAnimOnly('CoopCrAlHpEdLdgP');
		RumbleVibrate(0.5, 0.5, 0.2);
		FinishAnim();
		SetEndLocation(ePawn);
		m_camera.StopFixeTarget();
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
		ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	}
	else
	{
		ePawn.ForceWaitingPose(PHYS_Walking, true, -1, 0.2, 0.4);
	}

	//Interaction.PostInteract(self);
	bInTransition = false;
	GoToState('s_PlayerWalking');
	Stop;

abort:

	bInTransition = true;
	ActionAborted = true;
	ePawn.PlayAnimOnly('CoopCrAlHpBgP', , , true);
	FinishAnim();
	Interaction.PostInteract(self);
	/* relax crouch */
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
	bInTransition = false;
	GoToState('s_PlayerWalking');

}

// ----------------------------------------------------------------------
// state s_ScaleOverFlip
// ----------------------------------------------------------------------
state s_ScaleOverFlip extends s_CoopInteract
{
	Ignores NotifyHitWall, PerformCoopAction;

	function EndState()
	{
		m_camera.StopFixeTarget();
		Super.EndState();
	}

	function bool CanInteract()
	{
		return false;
	}

	function SetEndRotation2()
	{
		local vector X, Y, Z;
		local rotator lRotation;
		GetAxes(Interaction.Rotation, X, Y, Z);
		lRotation = Rotator(X);
		lRotation.Yaw += (65535 / 2.0f);
		ePawn.SetRotation(lRotation);
	}

	function SetEndLocation3()
	{
		local vector lLocation;

		lLocation = ePawn.ToWorld(vect(40, -5, -63));
		ePawn.SetLocation(lLocation);
	}

	function PlayerMove(float DeltaTime)
	{
		local name CurrentAnimSeq;
		local float CurrentRate, NumFrames, CurrentFrame;

		ePawn.GetAnimParams(0, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrames);
		if ((CurrentAnimSeq == 'CoopBtwAlHpEdS') && (CurrentFrame > 0.75) && (CurrentFrame < 0.80))
		{
			if (!EPawn.FastPointCheck(ePawn.ToWorld(vect(39.926, 0, 179)), tmpvect(EPawn.CollisionRadius,
										EPawn.CollisionRadius, EPawn.StandHeight), ETT_AsPlayer, true))
			{
				GotoState(, 'NormalJump');
			}
		}
	}

	function bool QuietLand()
	{
		local vector HitLocation, HitNormal;
		local Actor HitActor;
		local Float Gap;

		HitActor = EPawn.Trace(HitLocation,
									HitNormal,
									EPawn.ToWorld(vect(0, 0, -300)),
									EPawn.Location,
									tmpVect(EPawn.CollisionRadius, EPawn.CollisionRadius, EPawn.CrouchHeight), , ETT_AsPlayer, false);

		Gap = EPawn.Location.Z - HitLocation.Z;
		log(HitActor $ " " $ Gap);

		return (Gap > 91.5f && Gap < 94.0);

	}

	function MoveToDestinationFailed()
	{
		GetPeerEPC().GotoState(, 'abort');
		GoToState(, 'abort');
	}

	event bool NotifyLanded(vector HitNormal, actor Wall)
	{
		if (bInTransition)
		{
			log("Landed during the root motion animation");
			EPawn.SetLocation(EPawn.ToWorld(vect(0, 0, 50)));
			Interaction.PostInteract(self);
			bInTransition = false;
			EPawn.ResetRootBone();
			EPawn.ForceWaitingPose(PHYS_None, false);
			EPawn.PlayWait(0.0);
			EPawn.PrePivot = vect(0, 0, 0);
			EPawn.bWantsToCrouch = true;
			EPawn.Crouch(false);
			GoToState('s_PlayerWalking');
		}

		return true;
	}

begin:
	CoopAddTotals(GST_numCoopCompletFlip, 1);
	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ECoopInteractObject(Interaction).DisableColision();

	if (ePawn.bIsCrouched)
	{
		MoveToDestination(120, true, EPawn.ABaseCrAnim.m_Walk);
		ePawn.bWantsToCrouch = false;
		ePawn.UnCrouch(false);
	}
	else
	{
		MoveToDestination(120, true, EPawn.ABaseStAnim.m_Walk);
	}

	ePawn.ColFlagPlayer = ECF_Block;

	KillPawnSpeed();
	m_camera.SetFixeTarget(ePawn.ToWorld(vect(20, 0, 100)), 200);
	ECoopInteractObject(Interaction).PeerPC.GoToState(, 'End'); /* advertise primary player */
	ePawn.PlayAnimOnly('CoopBtwAlHpEdS', , 0.2);
	FinishAnim();
	m_camera.StopFixeTarget();

	// back flip
	if (SuccessVolume != None)
		ePawn.SetCollisionSize(ePawn.Default.CrouchRadius, ePawn.Default.CrouchHeight);

	if (EPawn.FastPointCheck(ePawn.ToWorld(vect(39.926, 0, 179)),
								tmpvect(EPawn.CollisionRadius, EPawn.CollisionRadius, EPawn.StandHeight), ETT_AsPlayer, true))
	{
		bInCoopTransition = true;
		ePawn.SetLocation(ePawn.ToWorld(vect(39.926, 0, 179)));
		SetEndRotation2();
		m_camera.SetFixeTarget(ePawn.ToWorld(vect(20, 0, 79)), 200);
		ePawn.PlayAnimOnly('CoopBckFlpToFalS');
		ePawn.SetPhysics(PHYS_RootMotion);
		FinishAnim();
		epawn.ResetRootBone();
		ePawn.ForceWaitingPose(PHYS_None, false);
		ePawn.PlayWait(0.0);

		if (QuietLand())
		{
			log("Quiet Landing");
			ePawn.PlayAnimOnly('CoopBckFlpToNts');
			m_camera.SetFixeTarget(ePawn.ToWorld(vect(40, -5, -63)), 300);
			RumbleShake(0.5, 0.5, 0.2);
			FinishAnim();
			Interaction.PostInteract(self);
			SetEndLocation3();
			m_camera.StopFixeTarget();
			EPawn.PrePivot = vect(0, 0, 0);
			ePawn.bWantsToCrouch = true;
			ePawn.Crouch(false);
			ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
			bInTransition = false;
			bInCoopTransition = false;
			GoToState('s_PlayerWalking');
		}
		else
		{
			log("Jumping to land");
			Interaction.PostInteract(self);
			bInTransition = false;
			ePawn.Acceleration = vect(0, 0, -1100);
			ePawn.Velocity = vect(0, 0, -1100);
			bInCoopTransition = false;
			GoToState('s_PlayerJumping');
		}
	}
	else
	{
		GotoState(, 'BumpRoof');
	}

	Stop;

BumpRoof:
	bInTransition = false;
	Interaction.PostInteract(self);
	EPawn.TakeDamage(EPawn.Health / 6.0, EPawn, EPawn.Location, vect(0, 0, 0), vect(0, 0, 0), DM_None, EPawn.P_Head);
	ePawn.bWantsToCrouch = true;
	ePawn.Crouch(false);
	ePawn.Acceleration = vect(0, 0, 200);
	ePawn.Velocity = vect(0, 0, 200);
	m_camera.StopFixeTarget();
	GoToState('s_PlayerJumping');

NormalJump:
	bInTransition = false;
	Interaction.PostInteract(self);
	m_camera.StopFixeTarget();
	EPawn.TakeDamage(EPawn.Health / 6.0, EPawn, EPawn.Location, vect(0, 0, 0), vect(0, 0, 0), DM_None, EPawn.P_Head);
	ePawn.Acceleration = vect(0, 0, 980);
	ePawn.Velocity = vect(0, 0, 980);
	GoToState('s_PlayerJumping');

abort:
	// TODO : alt-com
	Interaction.PostInteract(self);
	bInTransition = false;
	GoToState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_CoopHoistDynLedge	; First part of Dynamic Coop Hoist
// ----------------------------------------------------------------------
state s_CoopHoistDynLedge extends s_CoopInteract
{
	function BeginState()
	{
		Initiator = true;
		Super.BeginState();
	}

	function EndState()
	{
		Super.EndState();
	}

	event PerformCoopAction()
	{
		local EPlayerController peerEPC;

		if (!WaitingCoopInteract)
		{
			peerEPC = EPlayerController(GetPeerEPC());
			if (peerEPC.GetStateName() == 's_CoopHoistDynClimb' && peerEPC.bInTransition)
				return;

			DiscardPickup();

			GotoState(, 'abort');
		}
	}

	function PlayerMove(float DeltaTime)
	{
	}

begin:
	CoopAddTotals(GST_numCoopInitHoist, 1);
	bInTransition = false;
	Stop;

end:
	ePawn.PlayAnimOnly('CoopDynHstBP');
	FinishAnim();
	GoToState('s_Ledge');
	Stop;

abort:
	ActionAborted = true;
	bInTransition = true;
	m_bCoopActionAvailable = false;
	DynHoistInteraction.Destroy();
	DynHoistInteraction = None;
	ePawn.PlayAnimOnly('CoopDyHsStBgXX0P', , , true);
	FinishAnim();
	bInTransition = false;
	GoToState('s_Ledge');

}

// ----------------------------------------------------------------------
// state s_CoopHoistDynClimb	; Second part of Dynamic Coop Hoist
// ----------------------------------------------------------------------
state s_CoopHoistDynClimb extends s_CoopInteract
{
	function EndState()
	{
		local ECoopPlayerController epc;

		Super.EndState();
		Interaction.PostInteract(self);

		epc = ECoopPlayerController(GetPeerEPC());
		epc.DynHoistInteraction.Destroy();
		epc.DynHoistInteraction = None;

	}

	function MoveToDestinationFailed()
	{
		GetPeerEPC().GotoState(, 'abort');
		GotoState(, 'Abort');
	}

begin:
	CoopAddTotals(GST_numCoopCompletHoist, 1);
	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ECoopInteractObject(Interaction).DisableColision();

	// always start crouch
	if (!ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
	}

	MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
	m_tmpMultiVect = ePawn.ToWorld(vect(70.0, 0.0, 384.2));	// best end location

	ECoopInteractObject(Interaction).PeerPC.GoToState(, 'End'); /* advertise primary player */
	ePawn.PlayAnimOnly('CoopDynHstBS');
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	ePawn.ForceWaitingPose(PHYS_None);
	ePawn.SetPhysics(PHYS_Walking);

end:
	ePawn.SetLocation(m_tmpMultiVect);
	ePawn.PlayWait(0, 0, true);
	/* relax crouch */
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
	bInTransition = false;
	GoToState('s_PlayerWalking');
	Stop;

abort:
	GoToState('s_PlayerWalking');
}

/****************************************************************************
BEGIN Dynamic Hoist H pipe
****************************************************************************/

// ----------------------------------------------------------------------
// state s_CoopHoistDynHPipe	; First part of Dynamic Coop Hoist
// ----------------------------------------------------------------------
state s_CoopHoistDynHPipe extends s_CoopInteract
{
	function BeginState()
	{
		Initiator = true;
		Super.BeginState();
	}

	function EndState()
	{
		Super.EndState();
	}

	event PerformCoopAction()
	{
		local EPlayerController peerEPC;

		if (!WaitingCoopInteract)
		{
			peerEPC = EPlayerController(GetPeerEPC());
			if (peerEPC.GetStateName() == 's_CoopHoistDynHPipeClimb' && peerEPC.bInTransition)
				return;

			DiscardPickup();

			GotoState(, 'abort');
		}
	}

	function PawnLookAt()
	{
		ManagePawnLookAt(LOOKAT_HandOverHandHoist);
	}

	function PlayerMove(float DeltaTime)
	{
		if (bInTransition)
			return;

		CheckForLookAtInterest();
		PawnLookAt();
	}

	function CheckForLookAtInterest()
	{
		local float l_distanceToNPC;
		local int flags;

		flags = INTEREST_FLAGS_DETECTWALLS;									//will not return npc if there is a wall between Sam and NPC
		flags = flags | INTEREST_FLAGS_INCLUDEOTHERPLAYERS;					// look other players
		m_LookInterestObject = CheckNearestNPCDist(l_distanceToNPC, flags, m_CTE_MaxDistToLookAt, 90);
	}

begin:
	bInTransition = false;
	CoopAddTotals(GST_numCoopInitHoist, 1);
	Stop;

end:
	bInTransition = true;
	ePawn.LoopAnimOnly('CoopDynHstPipBP');
	FinishAnim();
	bInTransition = false;
	GoToState('s_HandOverHand');
	Stop;

abort:
	ActionAborted = true;
	bInTransition = true;
	m_bCoopActionAvailable = false;
	DynHoistInteraction.Destroy();
	DynHoistInteraction = None;
	ePawn.PlayAnimOnly('CoopDyHsStBgXX0PipP', , , true);
	FinishAnim();
	bInTransition = false;
	GoToState('s_HandOverHand');
}

// ----------------------------------------------------------------------
// state s_CoopHoistDynHPipeClimb	; Second part of Dynamic Coop Hoist
// ----------------------------------------------------------------------
state s_CoopHoistDynHPipeClimb extends s_CoopInteract
{
	function EndState()
	{
		local ECoopPlayerController epc;

		Super.EndState();
		Interaction.PostInteract(self);

		epc = ECoopPlayerController(GetPeerEPC());
		epc.DynHoistInteraction.Destroy();
		epc.DynHoistInteraction = None;

	}

	function MoveToDestinationFailed()
	{
		GetPeerEPC().GotoState(, 'abort');
		GotoState(, 'Abort');
	}

begin:
	log("s_CoopHoistDynHPipeClimb");
	CoopAddTotals(GST_numCoopCompletHoist, 1);
	bInTransition = true;
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ECoopInteractObject(Interaction).DisableColision();

	if (ePawn.bIsCrouched)
		MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
	else
		MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);

	ECoopInteractObject(Interaction).PeerPC.GoToState(, 'End'); /* advertise primary player */
	ePawn.PlayAnimOnly('CoopDynHstPipBS');
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	ePawn.ForceWaitingPose(PHYS_None);
	ePawn.SetPhysics(PHYS_Linear);
	bInTransition = false;

end:
	m_LPStartTime = 0.0;
	m_EnterDir = GetPushingDir();
	aForward = 0.0;
	aStrafe = 0.0;
	DiscardPickup();
	ForceGunAway();
	GoToState('s_GrabbingHandOverHandHoist', 'FromCoop');
	Stop;

abort:
	GoToState('s_PlayerWalking');
}
/****************************************************************************
END Dynamic Hoist H pipe
****************************************************************************/


/****************************************************************************
BEGIN Tomoe Nage
****************************************************************************/
// state s_CoopTomoeP	; First part of Tomoe Coop Hoist
state s_CoopTomoeP extends s_CoopInteract
{
	event PerformCoopAction()
	{
		local EPlayerController peerEPC;

		if (!WaitingCoopInteract && !bInTransition && !bInGunTransition)
		{
			peerEPC = EPlayerController(GetPeerEPC());
			if (peerEPC.GetStateName() == 's_CoopTomoeS' && peerEPC.bInTransition)
				return;

			m_bCoopActionAvailable = false;
			DynTomoeInteraction.Destroy();
			DynTomoeInteraction = None;		// not collected/destroyed right away in release

			DiscardPickup();

			GotoState(, 'abort');
		}
	}

	function BeginState()
	{
		Initiator = true;
		Super.BeginState();
	}

	function EndState()
	{
		if (SuccessVolume != None)
		{
			if (ActionAborted)
			{
				if (SuccessVolume.ActionAborted.PatternID != '')
					Level.SendPatternEvent(SuccessVolume.ActionAborted.PatternID, SuccessVolume.ActionAborted.JumpLabel);
			}
			else
			{
				if (SuccessVolume.ActionCompleted.PatternID != '')
					Level.SendPatternEvent(SuccessVolume.ActionCompleted.PatternID, SuccessVolume.ActionCompleted.JumpLabel);
			}
		}
		else if (EchelonLevelInfo(Level).TrainingPatterns != None)
		{
			if (ActionAborted)
			{
				if (EchelonLevelInfo(Level).TrainingPatterns.TomoeNageAborted.PatternID != '')
				{
					Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.TomoeNageAborted.PatternID,
											EchelonLevelInfo(Level).TrainingPatterns.TomoeNageAborted.JumpLabel);
				}
			}
			else
			{
				if (EchelonLevelInfo(Level).TrainingPatterns.TomoeNageCompleted.PatternID != '')
				{
					Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.TomoeNageCompleted.PatternID,
											EchelonLevelInfo(Level).TrainingPatterns.TomoeNageCompleted.JumpLabel);
				}
			}
		}

		m_camera.StopFixeRotation();
		Super.EndState();
	}

	function SwitchCameraMode()
	{
		m_camera.SetMode(ECM_TomoeNage);
	}

	function ReduceCameraSpeed(out float turnMul)
	{
		turnMul = m_turnMul;
	}

	function PlayerMove(float DeltaTime)
	{
		local float pushingForce;

		if (bInTransition)
			return;

		pushingForce = GetPushingForce();

		if (aTurn != 0)
		{
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
			ePawn.LoopAnim('CoopDynPJapBNtTrnP', , 0.2, epawn.BASEMOVEMENTCHANNEL, aTurn > 0, true);
		}
		else
		{
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
			ePawn.PauseAnim(epawn.BASEMOVEMENTCHANNEL, true);
		}

	}


begin:
	if (SuccessVolume != None)
	{
		if (SuccessVolume.ActionInitiated.PatternID != '')
			Level.SendPatternEvent(SuccessVolume.ActionInitiated.PatternID, SuccessVolume.ActionInitiated.JumpLabel);
	}
	else if (EchelonLevelInfo(Level).TrainingPatterns != None)
	{
		if (EchelonLevelInfo(Level).TrainingPatterns.TomoeNageInitiated.PatternID != '')
		{
			Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.TomoeNageInitiated.PatternID,
									EchelonLevelInfo(Level).TrainingPatterns.TomoeNageInitiated.JumpLabel);
		}
	}

	m_useTarget = true;
	Interaction.SetInteractLocation(ePawn);

	if (ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = false;
		ePawn.UnCrouch(false);
	}
	ePawn.SetPhysics(PHYS_Linear);
	MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);

	CoopAddTotals(GST_numCoopInitTomoe, 1);
	bInTransition = true;
	m_camera.SetFixeRotation(EPawn.Rotation + rot(0, 32768, 0));
	ePawn.PlayAnimOnly('CoopDynPJapBP');
	Sleep(GetRotationSleepTime(EPawn.Rotation + rot(0, 32768, 0)));//use a dot instead of 1.5 BIB
//	log("done rot");
	FinishAnim();
	ePawn.LoopAnimOnly('CoopDynPJapBNtP');
	m_camera.StopFixeRotation();
	SwitchCameraMode();
	ChangeView(ePlayerView_TomoeNage);
	bInTransition = false;
	Stop;

end:
	bInTransition = true;
	m_camera.SetMode(ECM_Walking);
	RestoreView(ePlayerView_TomoeNage);
	m_useTarget = false;
	ePawn.PlayAnimOnly('CoopDynPJapEP');
	RumbleVibrate(0.5, 0.5, 0.2);
	FinishAnim();
	ePawn.bWantsToCrouch = true;
	ePawn.Crouch(false);
	ePawn.ForceWaitingPose(PHYS_Linear, true, -1, -1, -1);
	GoToState('s_PlayerWalking');
	Stop;

abort:
	bInTransition = true;
	ActionAborted = true;
	RestoreView(ePlayerView_TomoeNage);
	m_useTarget = false;
	ePawn.PlayAnimOnly('CoopDynPJapBP', , , true, bInTransition);
	FinishAnim();

	GoToState('s_PlayerWalking');

}

// state s_CoopTomoeS	; Second part of Tomoe Coop Hoist
state s_CoopTomoeS extends s_CoopInteract
{
	function EndState()
	{
		local ECoopPlayerController epc;

		Super.EndState();

		Interaction.PostInteract(self);

		epc = ECoopPlayerController(GetPeerEPC());
		epc.DynTomoeInteraction.Destroy();
		epc.DynTomoeInteraction = None;

		EPawn.bIgnorePawnsCollision = true;
	}

	function PlayerMove(float DelaTime)
	{
		local vector HitLocation, HitNormal, impulsedir;
		local EPawn NearEPawn;
		local name CurrentAnimSeq;
		local float CurrentRate, NumFrames, CurrentFrame;

		ePawn.GetAnimParams(0, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrames);
		if (CurrentFrame > 0.90)
		{
			if (CurrentAnimSeq == 'CoopDynPJapES')
			{
				ePawn.SetCollisionSize(ePawn.StandRadius, ePawn.StandHeight);
			}
		}

		NearEPawn = EPawn(EPawn.Trace(HitLocation,
									HitNormal,
									EPawn.ToWorld(vect(50, 0, 0)),
									EPawn.Location,
									tmpVect(EPawn.CollisionRadius, EPawn.CollisionRadius, EPawn.CrouchHeight), , ETT_AsPlayer, false));

		if (NearEPawn != None &&
			NearEPawn.bIsNPCPawn)
		{
			RumbleShake(0.5, 0.5, 0.2);
			m_AttackTarget = NearEPawn;
			impulsedir = Vector(EPawn.Rotation);
			impulsedir.z = 0.3f; //give it a bit up !
			impulsedir = Normal(impulsedir);
			impulsedir *= 8000;
			epawn.PlaySound(Sound'SCX_FisherFoleyFinal.Play_Fol_LandStAkDn0', SLOT_SFX);
			m_AttackTarget.PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Bul_Hit', SLOT_SFX);
			m_AttackTarget.TakeDamage(2000, EPawn, vect(0, 0, 0), HitNormal, impulsedir, DM_Crush);
		}

	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		local name CurrentAnimSeq;
		local float CurrentRate, NumFrames, CurrentFrame;

		if (bInCoopTransition)
			return true;

		ePawn.GetAnimParams(0, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrames);
		if (CurrentFrame > 0.65)
		{
			PlayFinishAnim(0.2 - (CurrentFrame * 0.2));
			RumbleShake(0.5, 0.5, 0.2);
			GoToState('s_CoopTomoeSHit');
		}
		return true;
	}

	function PlayFinishAnim(float tween)
	{
		ePawn.PlayAnimOnly('CoopDynPJapES2', , tween);
	}

	function MoveToDestinationFailed()
	{
		GoToState(, 'abort');
	}

begin:
	bInTransition = true;
	bInCoopTransition = true;
	CoopAddTotals(GST_numCoopCompletTomoe, 1);
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	ECoopInteractObject(Interaction).DisableColision();

	if (ePawn.bIsCrouched)
	{
		MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
		ePawn.bWantsToCrouch = false;
		ePawn.UnCrouch(false);
	}
	else
		MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);

	ECoopInteractObject(Interaction).PeerPC.GoToState(, 'End'); /* advertise primary player */

	EPawn.bIgnorePawnsCollision = false;
	ePawn.PlayAnimOnly('CoopDynPJapES');
	bInCoopTransition = false;
	RumbleVibrate(0.2, 0.5, 0.2);
	ePawn.SetPhysics(PHYS_RootMotion);
	ePawn.SetCollisionSize(ePawn.Default.CrouchRadius, 35.0);
	FinishAnim();
	RumbleShake(0.5, 0.5, 0.2);
	bInCoopTransition = true;
	PlayFinishAnim(0.0);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	ePawn.SetPhysics(PHYS_Walking);

	if (!ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
	}

	/* relax crouch */
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
end:
	bInTransition = false;
	bInCoopTransition = false;
	GoToState('s_PlayerWalking');
	Stop;

abort:
	ECoopInteractObject(Interaction).PeerPC.GoToState(, 'abort'); /* advertise primary player */
	GoToState('s_PlayerWalking');
}

state s_CoopTomoeSHit
{
	Ignores NotifyHitWall;

	function PlayerMove(float DelaTime)
	{
		ePawn.Move(ToWorldDir(vect(0, 0, -5.0)));
	}

begin:
	CoopAddTotals(GST_numCoopHitWallTomoe, 1);
	ePawn.SetCollisionSize(ePawn.Default.StandRadius, ePawn.Default.StandHeight);
	ePawn.PrePivot = vect(0, 0, 0);
	ePawn.bWantsToCrouch = false;
	ePawn.UnCrouch(false);

	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	ePawn.SetPhysics(PHYS_Walking);
	ePawn.PlayWait(0, 0, true);
	/* relax crouch */
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
	GoToState('s_PlayerWalking');
}

/****************************************************************************
END Tomoe Nage
****************************************************************************/

/***************************************************************************
BEGIN Hacking with Rope
***************************************************************************/
state s_CoopHackRopePrimary extends s_CoopInteract
{
	Ignores PerformCoopAction;

	event GotoStateSafe(name State)
	{
		// died while interacting...
		GetPeerEPC().GoToState('s_PlayerWalking');

		GotoState(State);
	}

	event bool PerformingContextualInteract()
	{
		return true;
	}

	function bool IsPossibleContextualAction()
	{
		local ECoopPlayerController peerEPC;
		peerEPC = ECoopPlayerController(GetPeerEPC());

		return !bInCoopTransition && !peerEPC.bInCoopTransition && peerEPC.GetStateName() != 's_CoopHackRopeSecondary';
	}

	function BeginState()
	{
		m_camera.SetMode(ECM_Walking);
		Initiator = true;
		bInTransition = true;
		bInProMove = false;
		SecondInteraction = None;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
		RappelRopeMode = Rope_DualHacking;
		Super.BeginState();
	}

	function EndState()
	{
		bBarksIssued = false;

		if (ActionAborted)
		{
			if (InteractionDispatcher != None)
				InteractionDispatcher.ShutdownInteraction();

			if (InteractionDispatcher != None && InteractionDispatcher.CoopVolume.ActionAborted.PatternID != '')
			{
				Level.SendPatternEvent(InteractionDispatcher.CoopVolume.ActionAborted.PatternID,
					InteractionDispatcher.CoopVolume.ActionAborted.JumpLabel);
			}
		}

		ePawn.bIsStealth = false;
		SetTimer(0.f, false);
		m_camera.m_extraOffsetZ = 0.0f;
		m_camera.StopFixeTarget();
		m_camera.StopFixeRotation();
		bInProMove = false;

		if (bInGunTransition)
		{
			epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
										0 /*alpha*/,
										BalancingBlendTime /*time*/);
			return;
		}

		bUpLimitReached = false;
		bDownLimitReached = false;
		bPerformingSecondInteraction = false;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_COOP_HANGOVER, epawn.BITOP_CLEAR);
		Super.EndState();

		if (SecondInteraction != None)
		{
			SecondInteraction.PostInteract(self);
			SecondInteraction = None;

			Goggle.SynchGoggleStatus();
			NotifyMenu(eMenuEvent_Computer, 0, 0);
		}

		RapelRopeType = 0;
	}

	function bool CanInteract()
	{
		if (bInProMove)
		{
			return (m_AttackTarget != None);
		}

		return Global.CanInteract() && !bInCoopTransition && !bPerformingSecondInteraction && !bAltFirePressed;
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		// No interaction available while interacting
		if (bInTransition || !Goggle.CanToggle())
			return false;

		if (IntObj.IsA('ENpcZoneInteraction') && !bInProMove)
			return false;

		if (IntObj.IsA('ECoopInteractDispatch'))
		{ // special case... CanAddInteract its own dispatcher only
			if (IntObj == InteractionDispatcher)
				return true;
			else
				return false;
		}
		else
		{
			return true;
		}
	}

	function SetFallLocation()
	{
		local vector X, Y, Z, newLocation;
		local rotator rotation;

		GetAxes(Interaction.Rotation, X, Y, Z);
		newLocation = Interaction.Location;
		newLocation.Z -= 209.074;
		newLocation -= 43.252 * X;
		rotation = Rotator(X);

		ePawn.SetLocation(newLocation);
		ePawn.SetRotation(rotation);
	}

	function SetGetOutLocation()
	{
		local vector X, Y, Z, newLocation;
		local rotator rotation;

		GetAxes(Interaction.Rotation, X, Y, Z);
		newLocation = Interaction.Location;
		rotation = Rotator(X);

		ePawn.SetLocation(newLocation);
		ePawn.SetRotation(rotation);
	}

	event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		local ECoopPlayerController peerEPC;
		peerEPC = ECoopPlayerController(GetPeerEPC());

		//LPS: Integrate watch: Why is this called here now ? Could cause problems with the Hacking interface mouse events
		//Super.KeyEvent(Key, Action, Delta, iKey);

		//LPS: If paused, send to super and don't process the rest
		if (Level.Pauser != None)
			return Super.KeyEvent(Key, Action, Delta, iKey);

		if (bInProMove)
			return false;

		if (Action == IST_Press)
		{
			if (Key == "AltFire")
			{
				if (!bInTransition && !peerEPC.bInTransition && !bPerformingSecondInteraction && (SecondInteraction == None))
				{
					if (EPawn.FastPointCheck(EPawn.ToWorld(tmpvect(-2 * EPawn.CollisionRadius, 0, 0)),
												tmpvect(EPawn.CollisionRadius, EPawn.CollisionRadius, EPawn.CollisionHeight), ETT_AsPlayer, false))
					{
						bAltFirePressed = true;
						GotoState(, 'hideStart');
						bInTransition = true;
						return true;
					}
				}
			}

			if (Key == "SwitchHand")	// AltComm
			{
				if (IsOnline() && !Level.HeadsetPresent())
					bLeftTriggerPressed = true;
				return true;
			}
		}
		else if ((Action == IST_Release))
		{
			if (Key == "AltFire")
			{
				if (!bAltFirePressed)	// do nothing
					return false;

				if (!bInTransition)
					GotoState(, 'hideStop');
				else if (!bPerformingSecondInteraction)
					GotoState(, 'hideAbort');
			}

			if (Key == "SwitchHand")	// AltComm
			{
				if (IsOnline() && !Level.HeadsetPresent())
				{
					ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Up');
					ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Dow');
					ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Mov_Stp', SLOT_Ambient);
					bLeftTriggerPressed = false;
					bBarksIssued = false;
				}
				return true;
			}

		}

		if (SecondInteraction != None && Level.Pauser == None)
		{
			return SecondInteraction.KeyEvent(Key, Action, Delta, iKey);
		}
		else
			return false;
	}

	function ProcessFire()
	{
		if (!bInTransition && bInProMove)
		{
			bInTransition = true;
			GotoState(, 'GetAway');
		}
	}

	function bool CheckUnder()
	{
		local vector Start, End, HitLocation, HitNormal;
		local EPawn NearEPawn;

		Start = ePawn.ToWorld(vect(20, 0, 0));
		End = Start - vect(0, 0, 100);
		NearEPawn = EPawn(ePawn.Trace(HitLocation, HitNormal, End, Start, vect(20.0, 20.0, 1.0), , ETT_AsPlayer));
		if (NearEPawn != None &&
			NearEPawn.bIsNPCPawn)
		{
			m_AttackTarget = NearEPawn;
			return true;
		}
		else
		{
			if (m_AttackTarget != None)
				m_AttackTarget.Interaction.UnTouch(ePawn);
			m_AttackTarget = None;
			return false;
		}
	}

	function PlayerTick(float deltaTime)
	{
		Super.PlayerTick(DeltaTime);

		if (bLeftTriggerPressed) // Alt-comm
		{
			if (!bBarksIssued)
			{
				if (aForward >= 0.5f)
				{
					if (!ePawn.IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Mov_Up'))
					{
						ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Dow');
						ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Mov_Up', SLOT_Ambient);
					}
				}
				else if (aForward <= -0.5f)
				{
					if (!ePawn.IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Mov_Dow'))
					{
						ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Up');
						ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Mov_Dow', SLOT_Ambient);
					}
				}
				bBarksIssued = true;
			}
			else
			{
				if (aForward > -0.5f && aForward < 0.5)
					bBarksIssued = false;

				else
				{
					if (ePawn.IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Mov_Up') && (aForward < 0))
						bBarksIssued = false;

					if (ePawn.IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Mov_Dow') && (aForward > 0))
						bBarksIssued = false;
				}
			}
		}
	}

	function PlayerMove(float DeltaTime)
	{
		local vector testPos, testExtent;
		local float delta;
		local ECoopPlayerController peerEPC;
		local vector flatMove;
		local vector Start, End, HitLocation, HitNormal;
		local EAIPawn hitActor;

		if (m_SMInTrans &&
			(m_AttackTarget != None))
		{
			flatMove = ePawn.Location - m_AttackTarget.Location;
			flatMove.Z = 0.0;
			if (VSize(flatMove) > 1.0)
				m_AttackTarget.Move(Normal(flatMove) * (60.0 * DeltaTime));
			m_AttackTarget.RotateTowardsRotator(ePawn.Rotation, 40000.0, 0.5);
		}

		if (bInTransition)
			return;

		// detect pro-move occasion and spot collisions
		if (bInProMove)
			bDownLimitReached = false;
		Start = ePawn.ToWorld(vect(0, 0, -59));
		End = ePawn.ToWorld(vect(0, 0, -112));
		hitActor = EAIPawn(ePawn.Trace(HitLocation, HitNormal, End, Start, vect(35.0, 35.0, 1.0), , ETT_AsPlayer));
		if (hitActor != None)
		{
			if (!bInProMove && !bAltFirePressed && hitActor.Controller.GetStateName() != 's_Chair')
			{
				GotoState(, 'GetClose');
			}
			else
			{
				End = ePawn.ToWorld(vect(0, 0, -62));
				if ((ePawn.Trace(HitLocation, HitNormal, End, Start, vect(35.0, 35.0, 1.0), , ETT_AsPlayer)) != None)
				{
					ePawn.acceleration = vect(0, 0, 0);
					ePawn.SetLocation(ePawn.ToWorld(vect(0, 0, 1)));
					bDownLimitReached = true;
					peerEPC.GotoState(, 'pauseLimit');
					return;
				}
			}
		}
		else
		{
			if (bInProMove)
				GotoState(, 'GetAwayAuto');
			if (m_AttackTarget != None)
			{
				m_AttackTarget.Interaction.UnTouch(ePawn);
				m_AttackTarget = None;
			}
		}

		if (bInProMove)
		{
			if (m_AttackTarget != None)
				m_AttackTarget.Interaction.Touch(ePawn);
			else if (CheckUnder())
				m_AttackTarget.Interaction.Touch(ePawn);

			return;
		}

		peerEPC = ECoopPlayerController(GetPeerEPC());

		if (peerEPC.GetStateName() != 's_CoopHackRopeSecondary')
			return;

		if (!bAltFirePressed && peerEPC.bBalancing)
			epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
										peerEPC.BalanceFactor /*alpha*/,
										BalancingBlendTime /*time*/);

		delta = peerEPC.EPawn.Location.Z - ePawn.Location.Z;
		if (Abs(delta) < 209)	// upper max
		{
			if (!bUpLimitReached)
			{
				ePawn.acceleration = vect(0, 0, 0);
				bUpLimitReached = true;
				peerEPC.GotoState(, 'pauseLimit');
			}
		}
		else if (Abs(delta) > ECoopHackRope(Interaction).fLength) // lower max
		{
			if (!bDownLimitReached)
			{
				ePawn.acceleration = vect(0, 0, 0);
				bDownLimitReached = true;
				peerEPC.GotoState(, 'pauseLimit');
			}
		}
		else if (!bInProMove)
		{
			bUpLimitReached = false;
			bDownLimitReached = false;
		}
	}

	event bool NotifyLanded(vector HitNormal, actor Wall)
	{
		if (Abs(Interaction.Location.Z - ePawn.Location.Z) > 209)
		{
			bInGunTransition = false;
			GetPeerEPC().GotoState(, 'abort');
			GoToState('s_PlayerWalking');
		}
		return true;
	}

	function bool CanAccessQuick()
	{
		return false;
	}

	function MoveToDestinationFailed()
	{
		log("s_CoopHackRopePrimary, Move to destination failed");
		bInTransition = false;
		ePawn.ForceWaitingPose(PHYS_None, true, -1, , -1);
		GoToState('s_PlayerWalking');
	}

	function ExitFromContextualAction()
	{
		bInGunTransition = false;
		GotoState(, 'ExitFromContextualAction');
	}

	function ProcessScope()
	{
		if (bInTransition || HandGun == None ||	bAltFirePressed || bInProMove)
			return;

		// check if we are aborting at top...
		if (GetPeerEPC().GetStateName() != 's_CoopHackRopeSecondary')
			return;

		if (EPawn.FastPointCheck(EPawn.ToWorld(tmpvect(-2 * EPawn.CollisionRadius, 0, 0)),
									tmpvect(EPawn.CollisionRadius, EPawn.CollisionRadius, EPawn.CollisionHeight), ETT_AsPlayer, false))
		{
			epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
										0 /*alpha*/,
										0 /*time*/);
			bInGunTransition = true;
			GetPeerEPC().GotoState(, 'pauseAction');
			GotoState('s_CoopHangedTargeting');
		}
	}

	function Timer()
	{
		ePawn.bIsStealth = false;
	}

	function NotifyGoggleActivated()
	{
		if (SecondInteraction != None)
			SecondInteraction.KeyEvent("Change", IST_Press, 1);
	}

	event QuitComputer()
	{
		GotoState(, 'ComputerEnd');
	}

begin:
	if (InteractionDispatcher != None && InteractionDispatcher.CoopVolume.ActionInitiated.PatternID != '')
		Level.SendPatternEvent(InteractionDispatcher.CoopVolume.ActionInitiated.PatternID, InteractionDispatcher.CoopVolume.ActionInitiated.JumpLabel);

	bInTransition = true;
	bInCoopTransition = true;
	CoopAddTotals(GST_numCoopInitHangOver, 1);
	Interaction.SetInteractLocation(ePawn);
	ECoopInteractObject(Interaction).DisableColision();
	if (!ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
	}
	ePawn.ForceWaitingPose(PHYS_Linear, true, -1, , -1); //force the player to be snapped in his relaxed pose, first frame and change the physic as well
	MoveToDestination(600, true, EPawn.ABaseCrAnim.m_Walk); //this will play the walk over everything for the duration of the move
	ePawn.PlayAnimOnly('CoopHckPcRpeBP', , 0.2);	//than we play this anim only on the channel
	FinishAnim();
	ePawn.LoopAnimOnly('CoopHckPcRpeBNtP');
	bInCoopTransition = false;
	ePawn.ColFlagPlayer = ECF_Block;
	Stop;

AttachAndDrop:
	bInTransition = true;
	ECoopPlayerController(GetPeerEPC()).bBalancing = false;
	RapelRopeType = 2;
	ePawn.SetPhysics(PHYS_Linear);
	m_camera.SetFixeRotation(Interaction.Rotation + rot(0, 4551, 0));
	m_camera.SetFixeTarget(ePawn.ToWorld(vect(-45, 0, 0)), 300);
	ePawn.PlayAnimOnly('CoopHckPcRpeEP');
	Sleep(ePawn.GetAnimTime('CoopHckPcRpeEP') * 0.75);
	m_camera.SetFixeTarget(ePawn.ToWorld(vect(-45, 0, -209)), 300);
	FinishAnim();
	SetFallLocation();
	m_camera.StopFixeTarget();
	m_camera.StopFixeRotation();
	ePawn.LoopAnim('CoopHckPcRpeENtP');
	m_camera.m_extraOffsetZ = -100.0;
	RapelRopeType = 1;
	ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_COOP_HANGOVER, epawn.BITOP_OREQUAL);
	ePawn.LoopAnim('CoopHckPcRpeENtP', , 0.2f);
	ePawn.LoopAnim('CoopHcPcSuUBXX0P', , 0.2f, ePawn.BLENDMOVEMENTCHANNEL);
	ECoopPlayerController(GetPeerEPC()).bBalancing = true;
	bInTransition = false;
	Stop;

ComputerEnd:
	NotifyMenu(eMenuEvent_Computer, 0, 0);
	Goggle.SynchGoggleStatus();
ComputerStop:
KeypadStop:
	//log("[KeypadStop] " @ self);
	NotifyMenu(eMenuEvent_KeyPad, 0);
bugPhoneStop:
	bPerformingSecondInteraction = false;
	if (SecondInteraction != None)
	{
		SecondInteraction.PostInteract(Self);
		SecondInteraction = None;
	}

	m_camera.m_extraOffsetZ = -100.0;
	RapelRopeType = 1;
	ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_COOP_HANGOVER, epawn.BITOP_OREQUAL);
	ePawn.LoopAnim('CoopHckPcRpeENtP', , 0.2f);
	ePawn.LoopAnim('CoopHcPcSuUBXX0P', , 0.2f, ePawn.BLENDMOVEMENTCHANNEL);
	ECoopPlayerController(GetPeerEPC()).bBalancing = true;
	bInTransition = false;
	Stop;

ComputerUse:
	bInTransition = true;
	bDownLimitReached = true;
	bPerformingSecondInteraction = true;
	GetPeerEPC().GotoState(, 'pauseAction');
	Goggle.SwitchMode(, eForce_In);
	if (bInProMove)
		ePawn.LoopAnimOnly('CoopHckPcRpeCylP', , 0.3);
	SecondInteraction.Interact(self);
	Stop;
ComputerStart:
	bInTransition = true;
	bDownLimitReached = true;
	bPerformingSecondInteraction = true;
	GetPeerEPC().GotoState(, 'pauseAction');
	SecondInteraction.Interact(self);
	if (bInProMove)
	{
		ePawn.PlayAnimOnly('CoopHckPcRpeCylP');
		FinishAnim();
	}
	GotoState(, 'ComputerStop');
	Stop;
KeypadStart:
	//log("[KeypadStart] " @ self);
	bInTransition = true;
	bDownLimitReached = true;
	bPerformingSecondInteraction = true;
	GetPeerEPC().GotoState(, 'pauseAction');
	ePawn.LoopAnimOnly('CoopHkKpStNtXX0P');
	NotifyMenu(eMenuEvent_KeyPad, 1);
	Stop;
bugPhone:
	bInTransition = true;
	bDownLimitReached = true;
	bPerformingSecondInteraction = true;
	GetPeerEPC().GotoState(, 'pauseAction');
	ePawn.PlayAnimOnly('CoopHkPhStNtXX0P');
	FinishAnim();
	SecondInteraction.Interact(Self);
	SecondInteraction.PostInteract(Self);
	SecondInteraction = None;
	bInTransition = false;
	bPerformingSecondInteraction = false;
	Stop;

hideStart:
	bInTransition = true;
	ePawn.PlayAnimOnly('CoopHckPcRpeENtToHidP');
	FinishAnim();
	bInTransition = false;
	Stop;
hideAbort:
	bInTransition = true;
	ePawn.PlayAnimOnly('CoopHckPcRpeENtToHidP', , , true, true);
	FinishAnim();
	bAltFirePressed = false;
	bInTransition = false;
	Stop;
hideStop:
	bPerformingSecondInteraction = true;
	bInTransition = true;
	ePawn.PlayAnimOnly('CoopHckPcRpeHidToENtP');
	FinishAnim();
	bAltFirePressed = false;
	bInTransition = false;
	if (SecondInteraction == None)
		bPerformingSecondInteraction = false;
	Stop;

GetClose:
	ePawn.PlayAnimOnly('CoopHcPcSuBgXX0P_Pm', /*1.5*/, 0.1);
	bInProMove = true;
	ePawn.bIsStealth = true;
	FinishAnim();
	ePawn.PauseAnim(0, true);
	ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
	Stop;

GetAway:
	KillPawnSpeed();
GetAwayAuto:
	bInTransition = true;
	if (m_AttackTarget != None)
		m_AttackTarget.Interaction.UnTouch(ePawn);
	ePawn.PlayAnimOnly('CoopHcPcSuBgXX0P_Pm', /*1.5*/, 0.1, true);
	ePawn.PauseAnim(0, false);
	Sleep(ePawn.GetAnimTime('CoopHcPcSuBgXX0P_Pm') * 0.5);
	bInProMove = false;
	ePawn.bIsStealth = true;
	FinishAnim();
	ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
	bInTransition = false;
	Stop;

Grab:
	bInTransition = true;
	KillPawnSpeed();
	ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
	m_AttackTarget.Interaction.UnTouch(ePawn);
	m_AttackTarget.Controller.GoTostate('s_Grabbed');
	m_AttackTarget.SetTimer(1.5, false); // set timer longer than normal grab
	m_AttackTarget.Velocity = vect(0, 0, 0);
	m_AttackTarget.Acceleration = vect(0, 0, 0);

	m_GEgoingUp = ((Vector(m_AttackTarget.Rotation) dot Vector(ePawn.Rotation + rot(0, 32768, 0))) < 0.0); // facing?
	if (!m_GEgoingUp)
	{
		m_AttackTarget.SetRotation(m_AttackTarget.Rotation + rot(0, 32768, 0));
		m_AttackTarget.ResetRootBone();
	}

	RumbleVibrate(3.5, 0.2, 0.0);
	ePawn.PlayAnimOnly('CoopHcPcSuGbXX0P_Pm', /*, 0.2*/);
	if (!m_GEgoingUp)
		m_AttackTarget.PlayAnimOnly('ProMNpGrFr0');
	else
		m_AttackTarget.PlayAnimOnly('ProMNpGrBk0');

	m_SMInTrans = true;
	Sleep(ePawn.GetAnimTime('CoopHcPcSuGbXX0P_Pm') * 0.4);
	m_AttackTarget.DropAllItems(); // at mid anim
	FinishAnim();
	m_AttackTarget.SetRotation(ePawn.Rotation);
	m_SMInTrans = false;
	m_AttackTarget.Velocity = vect(0, 0, 0);
	m_AttackTarget.Acceleration = vect(0, 0, 0);

	ePawn.PlayAnimOnly('CoopHcPcSuEdXX0P_Pm');
	m_AttackTarget.PlayAnimOnly('ProMNpAlKo0');
	RumbleShake(0.2, 1.0, 0.0);
	FinishAnim();
	m_AttackTarget.BodyFallType = BF_Speed;
	m_AttackTarget.TakeDamage(m_AttackTarget.Health / 2, ePawn, vect(0, 0, 0), vect(0, 0, 0), vect(0, 0, -100), DM_Knock, m_AttackTarget.P_Head);

	// get out
	bInProMove = false;
	m_camera.m_extraOffsetZ = 0.0;
	bInTransition = false;
	Stop;

getout:
	ActionAborted = false;
	bInTransition = true;
	RapelRopeType = 2;
	ECoopInteractObject(Interaction).DisableColision();
	m_camera.m_extraOffsetZ = 0.0f;
	Sleep(0.2);
	m_camera.SetFixeRotation(Interaction.Rotation + rot(0, 4551, 0));
	m_camera.SetFixeTarget(ePawn.ToWorld(vect(-45, 0, 0)), 300);
	ePawn.PlayAnimOnly('CoopHckPcRpeNtToCrP');
	Sleep(ePawn.GetAnimTime('CoopHckPcRpeNtToCrP') * 0.5);
	m_camera.SetFixeTarget(ePawn.ToWorld(vect(-45, 0, 109)), 300);
	FinishAnim();
	SetGetOutLocation();
	m_camera.StopFixeTarget();
	m_camera.StopFixeRotation();
	epawn.ResetRootBone();

end:
	bInTransition = false;

	/* relax crouch */
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);

	GoToState('s_PlayerWalking');
	Stop;

abort:
	bInTransition = false;
	bInCoopTransition = true;
	ActionAborted = true;

	/* relax crouch */
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);

	ePawn.PlayAnimOnly('CoopHckPcRpeBP', , , true, bInTransition);
	FinishAnim();
	bInCoopTransition = false;
	GoToState('s_PlayerWalking');

ExitFromContextualAction:
	RapelRopeType = 0;
	bInGunTransition = false;
	GetPeerEPC().GotoState(, 'End');
	bInTransition = false;
	GoToState('s_PlayerWalking');
	Stop;
}

state s_CoopHackRopeSecondary extends s_CoopInteract
{
	Ignores ProcessFire, PerformCoopAction;

	function BeginState()
	{
		//log("[s_CoopHackRopeSecondary] Begin " @ self);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
		Super.BeginState();
	}

	function EndState()
	{
		///log("[s_CoopHackRopeSecondary] End " @ self);
		RumbleVibrate(1000.0, 0.05, -2.0);
		RumbleShake(0.25, 0.85, 0.0);
		bCoopActionKeyPressed = false;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		m_camera.StopFixeRotation();
		m_camera.StopFixeTarget();

		if (InteractionDispatcher != None)
			InteractionDispatcher.ShutdownInteraction();

		Super.EndState();
	}

	function PlayerMove(float DelaTime)
	{
		SetCenterFoldPoint();

		if (Interaction == None)
		{
			ActionAborted = true;
			bInTransition = false;
			GoToState('s_PlayerWalking');
			return;
		}

		if (bInTransition)
			return;

		if (bCoopActionKeyPressed)
			return;

		if (bBalancing)
		{
			epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
										1.0f - BalanceFactor /*alpha*/,
										BalancingBlendTime /*time*/);
		}
	}

	function SetHoistLocation()
	{
		local vector X, Y, Z, newLocation;
		local rotator rotation;

		GetAxes(Interaction.Rotation, X, Y, Z);
		newLocation = Interaction.Location;
		newLocation += 49.466 * X;
		newLocation += 8.225 * Y;
		rotation = Rotator(X);
		rotation.Yaw += (65535 / 2.0f);

		ePawn.SetLocation(newLocation);
		ePawn.SetRotation(rotation);
	}

	function SetGetOutLocation()
	{
		local vector X, Y, Z, newLocation;
		local rotator rotation;

		GetAxes(Interaction.Rotation, X, Y, Z);
		newLocation = Interaction.Location;
		newLocation += (3 * X * ePawn.CollisionRadius);
		rotation = Rotator(X);
		rotation.Yaw += (65535 / 2.0f);

		ePawn.SetLocation(newLocation);
		ePawn.SetRotation(rotation);
	}

	function bool CanInteract()
	{
		local ECoopPlayerController peerEPC;

		peerEPC = ECoopPlayerController(GetPeerEPC());

		if (bInTransition || bCoopActionKeyPressed || peerEPC.bInTransition || peerEPC.bInProMove || peerEPC.bAltFirePressed
							|| (peerEPC.GetStateName() != 's_CoopHackRopePrimary'))
		{
			return false;
		}

		if (abs(EPawn.Location.Z - peerEPC.Pawn.Location.Z) < 210)
			return true;

	}

	event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		local ECoopPlayerController peerEPC;
		returnValue = Super.KeyEvent(Key, Action, Delta, iKey);

		// LPS: If paused, send to super and don't process the rest
		if (Level.Pauser != None)
			return returnValue;

		peerEPC = ECoopPlayerController(GetPeerEPC());

		if (Action == IST_Press)
		{
			if (peerEPC.GetStateName() != 's_CoopHackRopePrimary')
				return false;

			if (peerEPC.bInTransition || peerEPC.bAltFirePressed || bInTransition || peerEPC.bPerformingSecondInteraction)
				return false;

			if (Key == "Fire" || Key == "MoveForward")
			{
				log("bUpLimitReached " $ peerEPC.bUpLimitReached);
				if (!peerEPC.bInTransition && !peerEPC.bUpLimitReached)
				{
					RumbleVibrate(1000.0, 0.05, 0.10);
					bCoopActionKeyPressed = true;
					GotoState(, 'moveUp');
					return true;
				}
			}
			else if (Key == "AltFire" || Key == "MoveBackward")
			{
				log("bDownLimitReached " $ peerEPC.bDownLimitReached);
				if (!peerEPC.bInTransition && !peerEPC.bDownLimitReached)
				{
					RumbleVibrate(1000.0, 0.05, 0.10);
					bCoopActionKeyPressed = true;
					GotoState(, 'moveDown');
					return true;
				}
			}
		}
		else if ((Action == IST_Release))
		{
			if (bInTransition)//avoid doing this if we're animating (fixes bug 33380)
				return false;

			if (bCoopActionKeyPressed && (Key == "Fire") || (Key == "AltFire") || (Key == "MoveBackward") || (Key == "MoveForward"))
			{
				bCoopActionKeyPressed = false;
				GotoState(, 'pauseAction');
			}

			return true;
		}

		return false;
	}

	function MovePeer(byte operation)
	{
		local EPlayerController peerEPC;
		local vector peerAcc;

		peerEPC = EPlayerController(GetPeerEPC());

		switch (operation)
		{
			case 0: // stop
				peerAcc = vect(0, 0, 0);
				break;
			case 1: // up
				peerAcc = vect(0, 0, 30);
				break;
			case 2: // down
				peerAcc = vect(0, 0, -40);
				break;
		}
		peerEPC.ePawn.Acceleration = peerAcc;
	}

	function ExitFromContextualAction()
	{
		EPlayerController(GetPeerEPC()).RapelRopeType = 0;
		GotoState(, 'End');
	}

	function MoveToDestinationFailed()
	{
		log("s_CoopHackRopeSecondary, Move to destination failed");
		bInTransition = false;
		ePawn.ForceWaitingPose(PHYS_None, true, -1, , -1);
		GoToState('s_PlayerWalking');
	}

	function bool IsCycling()
	{
		local name CurrentAnimSeq;
		local float CurrentFrame, CurrentRate, NumFrames;

		ePawn.GetAnimParams(0, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrames);

		if (CurrentAnimSeq == 'CoopHckPcRpeCylShkS')
			return true;
		else
			return false;
	}

	function PrepareGetOut()
	{
		bInTransition = true;
		EPlayerController(GetPeerEPC()).bInTransition = true;
	}

begin:
	if (InteractionDispatcher != None && InteractionDispatcher.CoopVolume.ActionCompleted.PatternID != '')
	{
		Level.SendPatternEvent(InteractionDispatcher.CoopVolume.ActionCompleted.PatternID,
			InteractionDispatcher.CoopVolume.ActionCompleted.JumpLabel);
	}

	if (GetPeerEPC().GetStateName() == 's_CoopHackRopePrimary')
	{
		bBalancing = false;
		CoopAddTotals(GST_numCoopCompletHangOver, 1);
		bInTransition = true;
		bInCoopTransition = true;
		Interaction.Interact(GetPeerEPC());
		Interaction.SetInteractLocation(ePawn);
		ECoopInteractObject(Interaction).DisableColision();
		if (!ePawn.bIsCrouched)
		{
			ePawn.bWantsToCrouch = true;
			ePawn.Crouch(false);
		}
		ePawn.SetPhysics(PHYS_Linear);
		MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
		while (ECoopPlayerController(GetPeerEPC()).bInCoopTransition)
			Sleep(0.15);
		GetPeerEPC().GoToState(, 'AttachAndDrop'); /* advertise primary player */
		m_camera.SetFixeRotation(Interaction.Rotation - HangOverCameraRotation);
		m_camera.SetFixeTarget(ePawn.ToWorld(HangOverCameraOffset), HangOverCameraSpeed);
		ePawn.PlayAnimOnly('CoopHckPcRpeES');
		ePawn.SetPhysics(PHYS_RootMotion);
		FinishAnim();
		ePawn.ForceWaitingPose(PHYS_None);
		ePawn.SetPhysics(PHYS_Linear);
		ePawn.LoopAnimOnly('CoopHckPcRpeCylShkS', , 0.2);
		ePawn.LoopAnim('CoopHckPcRpeENtS', 1.0f, 0.2, ePawn.BLENDMOVEMENTCHANNEL);
		epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL, 1.0/*alpha*/, 0.0 /*time*/);
		bInCoopTransition = false;
		bInTransition = false;
	}
	else
	{
		ActionAborted = true;
		GoToState('s_PlayerWalking');
	}
	Stop;

pauseAction:
	RumbleVibrate(1000.0, 0.05, -2.0);
	RumbleShake(0.25, 0.85, 0.0);
	bBalancing = true;
	MovePeer(0);
	FinishAnim(ePawn.BASEMOVEMENTCHANNEL);		// finish rope animation
	ePawn.LoopAnim('CoopHckPcRpeCylShkS', , 0.4);
	bInTransition = false;
	Stop;

pauseLimit:
	RumbleVibrate(1000.0, 0.05, -2.0);
	RumbleShake(0.25, 0.85, 0.0);
	bBalancing = true;
	MovePeer(0);
	ePawn.LoopAnim('CoopHckPcRpeENtS', , 0.4, ePawn.BLENDMOVEMENTCHANNEL);
	if (!IsCycling())
		ePawn.LoopAnim('CoopHckPcRpeCylShkS', , 0.4);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL, 1.0f - BalanceFactor/*alpha*/, 0.0 /*time*/);
	bInTransition = false;
	Stop;

moveDown:
	bBalancing = false;
	//log("Distance : " $ Abs(EPawn.Location.Z - GetPeerEPC().ePawn.Location.Z));
	if (Abs(EPawn.Location.Z - GetPeerEPC().Pawn.Location.Z) >= (ECoopHackRope(Interaction).fLength - 1))
	{
		RumbleShake(0.25, 0.85, 0.0);
		ECoopPlayerController(GetPeerEPC()).bDownLimitReached = true;
		log("low limit reached");
		GotoState(, 'pauseLimit');
	}
	else
	{
		MovePeer(2);
		ePawn.LoopAnimOnly('CoopHckPcRpeCylS', 1.25, 0.4, true, /*true*/);
	}
	Stop;

moveUp:
	bBalancing = false;
	if (Abs(EPawn.Location.Z - GetPeerEPC().Pawn.Location.Z) > 210)
	{
		MovePeer(1);
		ePawn.LoopAnimOnly('CoopHckPcRpeCylS', , 0.4, , /*true*/);
	}
	else
	{
		RumbleShake(0.25, 0.85, 0.0);
		ECoopPlayerController(GetPeerEPC()).bUpLimitReached = true;
		log("top limit reached");
		ePawn.LoopAnimOnly('CoopHckPcRpeENtS', , 0.4, , true);
	}
	Stop;

getout:
	bBalancing = false;
	bInTransition = true;
	ECoopInteractObject(Interaction).PeerPC.GotoState('s_CoopHackRopePrimary', 'getout');
	m_camera.SetFixeRotation(Interaction.Rotation + rot(0, 4551, 0));
	m_camera.SetFixeTarget(ePawn.ToWorld(vect(45, 0, 0)), HangOverCameraSpeed);
	ePawn.PlayAnimOnly('CoopHckPcRpeNtToCrS', , 0.4);
	ePawn.SetPhysics(PHYS_RootMotion);
	FinishAnim();
	m_camera.StopFixeTarget();
	m_camera.StopFixeRotation();

end:
	/* relax crouch */
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);

	bInTransition = false;
	GoToState('s_PlayerWalking');
	Stop;

abort:
	ActionAborted = false;
	ECoopInteractObject(Interaction).PeerPC.GoToState(, 'abort'); /* advertise primary player */
	GoToState('s_PlayerWalking');
}

state s_CoopHangedTargeting extends s_FirstPersonTargeting
{
	Ignores CanSwitchGoggleManually, NotifySwitchItem;

	function ProcessSwitchHandness(optional bool forceIt)
	{
	}

	function ReduceCameraSpeed(out float turnMul)
	{
		turnMul = m_turnMul;
	}

	function BeginState()
	{
		bSecondaryInSlaveState = true;
		m_camera.m_extraOffsetZ = -80.0;
		bInTransition = true;
		ePawn.MovementRatio = 0;
		ePawn.SoundWalkingRatio = 0;
		m_useTarget = true;
	}

	function EndState()
	{
		bSecondaryInSlaveState = false;
		m_camera.m_extraOffsetZ = 0.0;
		m_useTarget = false;
	}

	function ProcessScope()
	{
		if (!bInTransition)
		{
			GoToState(, 'PutGunBackUpsideDown');
		}
	}

	function bool CanInteract()
	{
		return false;
	}

	function bool CanAccessQuick()
	{
		return false;
	}

	function SwitchCameraMode()
	{
		m_camera.SetMode(ECM_HangOver);
	}

	function PlayerMove(float DeltaTime)
	{
		if (bInTransition)
			return;

		ePawn.LoopAnim('CoopHcPcSuNtXX1P', , 0.2, ePawn.BLENDMOVEMENTCHANNEL);

		if (!bInGunTransition)
		{
			ePawn.AimAt(AAHOH, -Vector(Rotation), Vector(ePawn.Rotation), -90, 90, -90, 90);
		}
	}

	function NotifyFiring()
	{
		RumbleVibrate(0.07, 0.75, 0.0);
		ePawn.BlendAnimOverCurrent('piphprspfr1', 1, ePawn.RClavicleBoneName);
	}

	function ExitFromContextualAction()
	{
		RapelRopeType = 0;
		bUpLimitReached = false;
		bDownLimitReached = false;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_COOP_HANGOVER, epawn.BITOP_CLEAR);

		Interaction.PostInteract(self);
		Interaction = None;
		if (InteractionDispatcher != None)
			InteractionDispatcher.ShutdownInteraction();

		RestoreView(ePlayerView_Targeting);
		SheathWeapon('CoopHcPcSuBgXX1P', , true);
		bInTransition = false;

		GotoState('s_PlayerJumping');

		Super.EndState();
	}

Begin:
	ePawn.LoopAnim('CoopHcPcSuNtXX1P', , 0.2, ePawn.BLENDMOVEMENTCHANNEL);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
								1 /*alpha*/,
								0.2 /*time*/);

	DrawWeapon('CoopHcPcSuBgXX1P', true, true);
	FinishAnim(EPawn.ACTIONCHANNEL);
	bPeeking = false;
	SwitchCameraMode();
	ChangeView(ePlayerView_Targeting);
	bIntransition = false;
	JumpLabelPrivate = '';
	Stop;

PutGunBackUpsideDown:
	bInTransition = true;
	RestoreView(ePlayerView_Targeting);
	SheathWeapon('CoopHcPcSuBgXX1P', , true);
	FinishAnim(EPawn.ACTIONCHANNEL);
	bInTransition = false;
	bFromTargeting = true;
	GoToState('s_CoopHackRopePrimary', 'ComputerStop');
	Stop;

}


/****************************************************************************
END Hacking with Rope
****************************************************************************/

/***************************************************************************
BEGIN Dual Rappelling
***************************************************************************/
state s_CoopRplBtmInit extends s_CoopInteract
{
	Ignores ProcessFire;

	function BeginState()
	{
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
		Initiator = true;
		RappelRopeMode = Rope_DualRappelling;
		Super.BeginState();
	}

	function EndState()
	{
		bCoopActionKeyPressed = false;
		bRappelInitiatedFromTop = false;
		if (ActionAborted)
		{
			if (InteractionDispatcher != None && InteractionDispatcher.CoopVolume.ActionAborted.PatternID != '')
			{
				Level.SendPatternEvent(InteractionDispatcher.CoopVolume.ActionAborted.PatternID,
					InteractionDispatcher.CoopVolume.ActionAborted.JumpLabel);
			}
		}

		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);

		Interaction.PostInteract(self);
		Interaction = None;
		if (InteractionDispatcher != None)
			InteractionDispatcher.ShutdownInteraction();
		Super.EndState();
		SetTimer(0.f, false);
		bRightLimitReached = false;
		bLeftLimitReached = false;
		bInCoopTransition = false;
	}

	event bool PerformingContextualInteract()
	{
		return true;
	}

	function bool IsPossibleContextualAction()
	{
		local ECoopPlayerController peerEPC;
		peerEPC = ECoopPlayerController(GetPeerEPC());

		return !bInCoopTransition && !peerEPC.bInCoopTransition && (peerEPC.GetStateName() != 's_DualRappelling');
	}

	function ExitFromContextualAction()
	{
		if (!bInCoopTransition)
		{
			GotoState(, 'End');
		}
	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		GotoState(, 'StopMoving');
		RumbleVibrate(0.07, 0.75, 0.0);
		return true;
	}

	event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		local PlayerController peerEPC;

		returnValue = Super.KeyEvent(Key, Action, Delta, iKey);

		//LPS: If paused, send to super and return immediately.
		if (Level.Pauser != None)
			return returnValue;

		if (bInTransition)
			return false;

		peerEPC = GetPeerEPC();
		if (peerEPC.Interaction == None || peerEPC.GetStateName() != 's_DualRappelling'/*!GetPeerEPC().Interaction.IsA('ECoopRplBtmFinish')*/)
			return false;

		if (Action == IST_Press)
		{
			// Go LEFT
			if (Key == "AltFire" || Key == "StrafeLeft")
			{
				if (EPlayerController(peerEPC).bInTransition == false)
				{
					if (!EPawn.FastPointCheck(EPawn.ToWorld(tmpvect(0, -10, 0)), EPawn.GetExtent(), ETT_AsPlayer, false))
					{
						RumbleVibrate(1000.0, 0.05, -2.0);
						RumbleShake(0.25, 0.85, 0.0);
						bLeftLimitReached = true;
						return false;
					}

					if (!bLeftLimitReached && (ePawn.Acceleration.Y >= 0))
					{
						RumbleVibrate(1000.0, 0.05, 0.10);
						bCoopActionKeyPressed = true;
						GotoState(, 'LeftStart');
						return true;
					}
				}
			}

			// Go RIGHT
			if (Key == "Fire" || Key == "StrafeRight")
			{
				if (EPlayerController(peerEPC).bInTransition == false)
				{
					if (!EPawn.FastPointCheck(EPawn.ToWorld(tmpvect(0, 10, 0)), EPawn.GetExtent(), ETT_AsPlayer, false))
					{
						RumbleVibrate(1000.0, 0.05, -2.0);
						RumbleShake(0.25, 0.85, 0.0);
						bRightLimitReached = true;
						return false;
					}

					if (!bRightLimitReached && (ePawn.Acceleration.Y <= 0))
					{
						RumbleVibrate(1000.0, 0.05, 0.10);
						bCoopActionKeyPressed = true;
						GotoState(, 'RightStart');
						return true;
					}
				}
			}

		}
		else if ((Action == IST_Release))
		{
			if (bCoopActionKeyPressed)
			{
				if (Key == "AltFire" || Key == "StrafeLeft")
				{
					if (!bLeftLimitReached)
					{
						GotoState(, 'StopMoving');
						return true;
					}
				}

				if (Key == "Fire" || Key == "StrafeRight")
				{
					if (!bRightLimitReached)
					{
						GotoState(, 'StopMoving');
						return true;
					}
				}
			}
		}

		return false;
	}

	function SetRappAcceleration(int command)
	{
		local vector lNewAcc, lNewAccDir;
		local EPlayerController lPeerEPC;

		lNewAcc = vect(0, 0, 0);		//default

		switch (command)
		{
			case 1:	// left
				lNewAcc = vect(0, -40, 0);
				break;
			case 2:	// right
				lNewAcc = vect(0, 40, 0);
				break;
			case 3: // stop
				break;
		}

		// local player
		ePawn.Acceleration = ePawn.ToWorldDir(lNewAcc);

		// peer
		lPeerEPC = EPlayerController(GetPeerEPC());
		lNewAccDir = lPeerEPC.ePawn.ToWorldDir(-lNewAcc);
		lNewAccDir.Z = lPeerEPC.ePawn.Acceleration.Z;
		lPeerEPC.ePawn.Acceleration = lNewAccDir;

	}

	function PlayerMove(float DeltaTime)
	{
		local vector lDirection;
		local float lDistance;
		local vector crossVect;
		local EPlayerController lPeerEPC;

		lPeerEPC = EPlayerController(GetPeerEPC());

		if (Interaction == None)
		{
			bInTransition = true;
			GotoState(, 'abort');
			return;
		}

		if (bInTransition)
			return;

		lDirection = Interaction.Location - EPawn.Location;
		lDirection.Z = 0;
		lDistance = VSize(lDirection) + Abs(DeltaTime * EPawn.Acceleration.Y);
		crossVect = (Vector(Interaction.Rotation)) cross (EPawn.Location - Interaction.Location);

		if (lPeerEPC.GetStateName() == 's_DualRappelling')
		{
			if (bBalancing)
			{
				epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
											1.0f - BalanceFactor /*alpha*/,
											BalancingBlendTime /*time*/);

			}

			if (crossVect.Z < 0)	// left
			{
				if (!bLeftLimitReached && lDistance >= ECoopRplBtmInit(Interaction).fLeft)
				{
					bLeftLimitReached = true;
					log("Left limit reached");
					ePawn.SetLocation(ePawn.ToWorld(vect(0, 5, 0)));
					lPeerEPC.ePawn.SetLocation(lPeerEPC.ePawn.ToWorld(vect(0, -5, 0)));
					GotoState(, 'StopMoving');
				}
			}
			else
			{
				if (!bRightLimitReached && lDistance >= ECoopRplBtmInit(Interaction).fRight)
				{
					bRightLimitReached = true;
					log("Right limit reached");
					ePawn.SetLocation(ePawn.ToWorld(vect(0, -5, 0)));
					lPeerEPC.ePawn.SetLocation(lPeerEPC.ePawn.ToWorld(vect(0, 5, 0)));
					GotoState(, 'StopMoving');
				}
			}

		}
		SetClosestFoldPoint();

	}

	function bool CanInteract()
	{
		local ECoopPlayerController peerEPC;

		peerEPC = ECoopPlayerController(GetPeerEPC());
		if ((peerEPC.GetStateName() == 's_CoopRplBtmFinish' && (peerEPC.bInTransition || peerEPC.bInCoopTransition))
			|| peerEPC.bSecondaryInSlaveState)
		{
			return false;
		}
		else
		{
			return Global.CanInteract() && !bInTransition && !bInCoopTransition;
		}
	}

	function bool IsPeerAtSameLevel()
	{
		return (Abs(VSize(Pawn.Location - GetPeerEPC().Pawn.Location)) < 400.0f);
	}

begin:
	if (InteractionDispatcher != None && InteractionDispatcher.CoopVolume.ActionInitiated.PatternID != '')
		Level.SendPatternEvent(InteractionDispatcher.CoopVolume.ActionInitiated.PatternID, InteractionDispatcher.CoopVolume.ActionInitiated.JumpLabel);
	bInTransition = true;
	bInCoopTransition = true;
	bBalancing = false;
	CoopAddTotals(GST_numCoopInitDualRappel, 1);
	Interaction.SetInteractLocation(ePawn);
	ePawn.SetPhysics(PHYS_Linear);
	if (ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = false;
		ePawn.UnCrouch(false);
	}
	MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);
	RapelRope = ECoopRplBtmInit(Interaction).Rope;
	if (!IsPeerAtSameLevel())
	{
		bRappelInitiatedFromTop = false;
		ePawn.PlayAnimOnly('CoopDulRapBP');
		Sleep(0.65 * ePawn.GetAnimTime('CoopDulRapBP'));
		bResetRopeTarget = true;
		RapelRopeType = 4;	// throw the rope!
		FinishAnim();
	}
	else
		bRappelInitiatedFromTop = true;

	bInCoopTransition = false;
	bInTransition = false;
	ePawn.LoopAnimOnly('CoopDulRapBNtP', , 0.2);
	Stop;

LeftStart:
	bLeftTriggerPressed = false;	// flag used for another purpose ;-)
	bBalancing = false;
	GetPeerEPC().GotoState(, 'MoveRight');
	SetRappAcceleration(1);
	ePawn.LoopAnim('CoopDulRapEWlkLt', 1.0f, 0.0, ePawn.BLENDMOVEMENTCHANNEL);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
								1.0f /*alpha*/,
								0.1 /*time*/);
	bRightLimitReached = false;
	Stop;

RightStart:
	bLeftTriggerPressed = false;
	bBalancing = false;
	GetPeerEPC().GotoState(, 'MoveLeft');
	SetRappAcceleration(2);
	ePawn.LoopAnim('CoopDulRapEWlkRt', 1.0f, 0.0, ePawn.BLENDMOVEMENTCHANNEL);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
								1.0f /*alpha*/,
								0.1 /*time*/);
	bLeftLimitReached = false;
	Stop;

StopMoving:
	GetPeerEPC().GotoState(, 'MoveStop');
	ePawn.LoopAnim('CoopDulRapCylShkP', , 0.2);
	ePawn.LoopAnim('CoopDulRapENtP', 1.0f, 0.2, ePawn.BLENDMOVEMENTCHANNEL);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL, 1.0/*alpha*/, 0.0 /*time*/);
StopFromPeerHit:
	RumbleVibrate(1000.0, 0.05, -2.0);
	RumbleShake(0.25, 0.85, 0.0);
StopFromPeer:
	bBalancing = true;
	bInTransition = false;
	SetRappAcceleration(3);
	Stop;

Hoist:
	Interaction.Interact(Self);	// remove ABORT interaction from the list
	bBalancing = true;
	bInTransition = true;
	Interaction.Interact(self);
	ePawn.PlayAnimOnly('CoopDulRapEP');
	FinishAnim();
	bInTransition = false;
	ePawn.LoopAnim('CoopDulRapCylShkP', , 0.2);
	ePawn.LoopAnim('CoopDulRapENtP', 1.0f, 0.2, ePawn.BLENDMOVEMENTCHANNEL);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL, 1.0/*alpha*/, 0.0 /*time*/);
	while (EPlayerController(GetPeerEPC()).bInTransition)
		Sleep(0.01);
	Stop;

HoistTeammateOut:
	bInTransition = true;
	ePawn.PlayAnimOnly('CoopDulRapPullUpBP', , 0.2);
	FinishAnim();
	ePawn.bWantsToCrouch = true;
	ePawn.Crouch(false);
	bInTransition = false;
	Stop;

abort:
	ActionAborted = true;
	bInCoopTransition = true;
	bInTransition = true;
	if (!bRappelInitiatedFromTop)
	{
		ePawn.PlayAnimOnly('CoopDuRpStEdXX0P_Abort', , 0.2);
		bResetRopeTarget = true;
		RapelRopeType = 5;	// rewind rope!
		FinishAnim();
		ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
	}
	else
	{
		ePawn.ForceWaitingPose(PHYS_Walking, true, -1, 0.2, 0.4);
	}

	bInTransition = false;
	GoToState('s_PlayerWalking');
	Stop;

PeerAtBottom:
	bInCoopTransition = true;
	bInTransition = true;
	ePawn.PlayAnimOnly('CoopDuRpStEdXX0P_Abort', , 0.2);
	bResetRopeTarget = true;
	RapelRopeType = 5;	// rewind rope!
	FinishAnim();
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
	bInTransition = false;
	GoToState('s_PlayerWalking');
	Stop;

End:
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
	bInTransition = false;
	GoToState('s_PlayerWalking');
	Stop;
}

state s_CoopRplBtmFinish extends s_CoopInteract
{
	Ignores ProcessFire;

	function EndState()
	{
		local EPlayerController epc;

		Super.EndState();
	}

	function GracefullShutdown()
	{
		EPlayerController(GetPeerEPC()).RapelRopeType = 0;
		if (InteractionDispatcher != None)
			InteractionDispatcher.ShutdownInteraction();
	}

	function PlayerMove(float DeltaTime)
	{
		if ((Interaction == None) || (GetPeerEPC().GetStateName() != 's_CoopRplBtmInit'))
		{
			GracefullShutdown();
			GoToState('s_PlayerWalking');
		}
	}

	function MoveToDestinationFailed()
	{
		log("Can't reach destination :" $ EPawn.Location $ "; target: " $ EPawn.m_locationEnd);
		bInTransition = true;
		GracefullShutdown();
		GoToState(, 'abort');
	}

	function bool CanInteract()
	{
		return false;
	}

begin:
	if (InteractionDispatcher != None && InteractionDispatcher.CoopVolume.ActionCompleted.PatternID != '')
	{
		Level.SendPatternEvent(InteractionDispatcher.CoopVolume.ActionCompleted.PatternID,
			InteractionDispatcher.CoopVolume.ActionCompleted.JumpLabel);
	}

	if (Interaction != None)
	{
		CoopAddTotals(GST_numCoopCompletDualRappel, 1);
		bInTransition = true;
		Interaction.SetInteractLocation(ePawn);
		ePawn.SetPhysics(PHYS_Linear);
		if (ePawn.bIsCrouched)
			MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
		else
			MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);
		EPlayerController(GetPeerEPC()).RapelRopeType = 1;
		GetPeerEPC().GoToState(, 'Hoist'); /* advertise primary player */
		if (Abs(EPawn.Location.Z - GetPeerEPC().Pawn.Location.Z) < 400)
		{
			GoToState('s_DualRappelling', 'FromTop');
		}
		else
		{
			ePawn.PlayAnimOnly('RaplStBtBg0');
			FinishAnim();
		}
		GoToState('s_DualRappelling', 'Begin');
	}
	else
		GoToState('s_PlayerWalking');
	Stop;
end:
	GoToState('s_DualRappelling', 'Begin');
	Stop;

abortAlone:
	GoToState('s_PlayerWalking');
	Stop;

abort:
	GetPeerEPC().GoToState(, 'abort'); /* advertise primary player */
	bInTransition = false;
	GoToState('s_PlayerWalking');
}

// ----------------------------------------------------------------------
// state s_DualRappelling
// ----------------------------------------------------------------------
state s_DualRappelling extends s_Rappelling
{
	function BeginState()
	{
		bSecondaryInSlaveState = true;
		Super.BeginState();
	}

	function EndState()
	{
		bBarksIssued = false;
		bSecondaryInSlaveState = false;
		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
		if (!bInGunTransition)
		{
			Interaction.PostInteract(self);
			if (InteractionDispatcher != None)
				InteractionDispatcher.ShutdownInteraction();

			Super.EndState();
			bInCoopTransition = false;
			EPlayerController(GetPeerEPC()).RapelRopeType = 0;
		}
	}

	function ExitFromContextualAction()
	{
		bInGunTransition = false;
		EPlayerController(GetPeerEPC()).RapelRopeType = 0;
		GoToState('s_PlayerJumping');
	}

	function bool CanInteract()
	{
		return false;
	}

	event GotoStateSafe(name State)
	{
		// died while interacting...
		GetPeerEPC().GoToState(, 'abort');

		GotoState(State);
	}

	event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
	{
		returnValue = Super.KeyEvent(Key, Action, Delta, iKey);

		//If paused, send to super and stop processing.
		if (Level.Pauser != None)
			return returnValue;

		if (Action == IST_Press)
		{
			if (Key == "SwitchHand")	// AltComm
			{
				if (IsOnline() && !Level.HeadsetPresent())
					bLeftTriggerPressed = true;
				return true;
			}
		}
		else if (Action == IST_Release)
		{
			if (Key == "SwitchHand")	// AltComm
			{
				if (IsOnline() && !Level.HeadsetPresent())
				{
					ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Rig');
					ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Lef');
					ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Mov_Stp', SLOT_Ambient);
					bLeftTriggerPressed = false;
					bBarksIssued = false;
				}
				return true;
			}
		}

		return returnValue;
	}

	function PlayerTick(float deltaTime)
	{
		Super.PlayerTick(DeltaTime);

		if (bLeftTriggerPressed) // Alt-comm
		{
			if (!bBarksIssued)
			{
				if (aStrafe >= 0.5f)
				{
					if (!ePawn.IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Mov_Rig'))
					{
						ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Lef');
						ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Mov_Rig', SLOT_Ambient);
					}
				}
				else if (aStrafe <= -0.5f)
				{
					if (!ePawn.IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Mov_Lef'))
					{
						ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Rig');
						ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Mov_Lef', SLOT_Ambient);
					}
				}
				bBarksIssued = true;
			}
			else
			{
				if (aStrafe > -0.5 && aStrafe < 0.5)
					bBarksIssued = false;
				else
				{
					if (ePawn.IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Mov_Rig') && (aStrafe < 0))
						bBarksIssued = false;

					if (ePawn.IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Mov_Lef') && (aStrafe > 0))
						bBarksIssued = false;
				}
			}
		}
	}

	function PlayerMove(float DeltaTime)
	{
		local vector localSpeed;
		local float tweenTime, targetSpeed;
		local bool playDown;
		local EPlayerController peerEPC;

		peerEPC = EPlayerController(GetPeerEPC());

		PawnLookAt();

		if ((Interaction == None) || (peerEPC.GetStateName() != 's_CoopRplBtmInit'))
		{
			GoToState('s_PlayerJumping');
			return;
		}

		if (bIntransition || bInGunTransition)
			return;

		ePawn.SetPhysics(PHYS_Linear);
		targetSpeed = 75.0f;

		if (aForward > eGame.m_forwardGentle)
		{
			// coop specific
			if (!peerEPC.bInTransition)
			{
				peerEPC.GotoState(, 'StopFromPeer');
				peerEPC.bInTransition = true; //set by StopFromPeerNoMove
			}

			// Check to see if under ledge
			if (!IsUnderLedge())
			{
				// Play OverTheEdge anim
				ePawn.Acceleration = Vect(0, 0, 0);
				GotoState(, 'OverEdge');
				return;
			}

			// make sure there is no obstacle up
			if (EPawn.FastPointCheck(EPawn.ToWorld(tmpvect(0, 0, 20)), EPawn.GetExtent(), ETT_AsPlayer, false))
				EPawn.Acceleration.Z = DampFloat(ePawn.Acceleration.Z, targetSpeed, (STWDAMPING * targetSpeed), Level.m_dT);
			else
			{
				RumbleVibrate(0.07, 0.5, 0.0);
				EPawn.Acceleration.Z = 0.0f;
			}
		}
		else if (aForward < eGame.m_backwardGentle)
		{
			// coop specific
			if (!peerEPC.bInTransition)
			{
				peerEPC.GotoState(, 'StopFromPeer');
				peerEPC.bInTransition = true; //set by StopFromPeerNoMove
			}

			ePawn.Acceleration.Z = DampFloat(ePawn.Acceleration.Z, -targetSpeed, (STWDAMPING * targetSpeed), Level.m_dT);
		}
		else
		{
			ePawn.Acceleration.Z = 0;
			if (peerEPC.bInTransition)
				peerEPC.bInTransition = false; //set by StopFromPeerNoMove

		}

		localSpeed = ePawn.ToLocalDir(ePawn.Velocity);

		if (Abs(localSpeed.Z) > 0.1 && (Abs(aForward) > eGame.m_forwardGentle))
			m_SMTemp = DampFloat(m_SMTemp, 1.5, STWDAMPING * 2.0, Level.m_dT);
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

		ePawn.SetAnimRate(0, m_SMTemp);
	}

	event bool NotifyLanded(vector HitNormal, actor Wall)
	{
		// look if it is a real floor or small obstacle
		local EPlayerController peerEPC;

		peerEPC = EPlayerController(GetPeerEPC());

		if (EPawn.FastPointCheck(EPawn.ToWorld(tmpvect(-2 * EPawn.CollisionRadius, 0, -15)), tmpvect(1, 1, EPawn.CollisionHeight), ETT_AsPlayer, false))
		{
			RumbleVibrate(0.07, 0.75, 0.0);
			return true;
		}

		bIntransition = true; //avoids getting in playermove when doing the outbottom this current frame
		peerEPC.GotoState(, 'PeerAtBottom');
		bInCoopTransition = true;
		GoToState(, 'OutBottom');
		return true;
	}

	event bool NotifyHitWall(vector HitNormal, actor Wall)
	{
		local PlayerController peerEPC;
		peerEPC = GetPeerEPC();
		peerEPC.GotoState(, 'StopFromPeerHit');
		RumbleVibrate(0.07, 0.75, 0.0);
		return true;
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		return false;

		// TODO - allow grab from side window
		//if (IntObj.class.name == 'EWindowInteraction')
		//	return true;
	}

	function ProcessScope()
	{
		if (ePawn.HandItem != None || bInTransition || bInGunTransition || ActiveGun == None)
			return;
		bInGunTransition = true;
		GotoState('s_DualRappellingTargeting');
	}

	function bool IsUnderLedge()
	{
		local vector CylinderHighPoint;
		CylinderHighPoint = ePawn.ToWorld(ePawn.CollisionHeight * Vect(0, 0, 1));
		return CylinderHighPoint.z < m_HoistStOffset.Z;
	}

FromTop:
	bInTransition = true;
	bInCoopTransition = true;
	// Move pawn in good spot to play anim
	if (ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = false;
		ePawn.UnCrouch(false);
	}
	ePawn.SetPhysics(PHYS_Linear);
	bWalkingBehaviour = false;

	EPlayerController(GetPeerEPC()).RapelRopeType = 3;

	// go down
	ePawn.m_locationEnd = ePawn.ToWorld(Vect(-72.9f, 0.0, -180.f));
	m_camera.SetFixeTarget(ePawn.m_locationEnd, VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime('raplstalbg0'));
	ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelInstall', SLOT_SFX, 0.25f, 40.0f, false);
	ePawn.MakeNoise(200.0f, AI_HEAR_QUIET_FOOTSTEP, ePawn.Location, ePawn);

	ePawn.PlayAnimOnly('raplstalbg0');
	FinishAnim();
	ePawn.SetLocation(ePawn.m_locationEnd);
	ePawn.ForceWaitingPose(PHYS_None);
	m_camera.StopFixeTarget();
	EPlayerController(GetPeerEPC()).RapelRopeType = 1;
	ePawn.LoopAnimOnly(ePawn.ARappelWait);
	CoopAddTotals(GST_numRappel, 1);

	ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelSecure', SLOT_SFX, 0.25f);
	FinishAnim(EPawn.ACTIONCHANNEL);
	bInCoopTransition = false;
	bIntransition = false;
	Stop;

OverEdge:
	bInTransition = true;
	EPlayerController(GetPeerEPC()).RapelRopeType = 3;
	ePawn.m_locationEnd = ePawn.ToWorld(Vect(72.9f, 0.0, 180.f));
	m_camera.SetFixeTarget(ePawn.m_locationEnd, VSize(ePawn.m_locationEnd - ePawn.Location) / ePawn.GetAnimTime('CoopDulRapPullUpBS'));

	GetPeerEPC().GotoState(, 'HoistTeammateOut');	// give it a hand
	Sleep(0.2);
	ePawn.PlayAnimOnly('CoopDulRapPullUpBS');
	FinishAnim();
	ePawn.SetLocation(ePawn.m_locationEnd);
	if (!ePawn.bIsCrouched)
	{
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
	}
	ePawn.PlayWait(0, 0, true);
	epawn.ResetRootBone();
	m_camera.StopFixeTarget();

	/* relax crouch */
	ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);

	bInTransition = false;
	EPlayerController(GetPeerEPC()).RapelRopeType = 0;
	RapelRewindUp = true;
	GetPeerEPC().GotoState(, 'end');
	GotoState('s_PlayerWalking');
	Stop;

MoveLeft:
	bInTransition = true;
	ePawn.LoopAnimOnly('CoopRaplNmWlkLt0');
	Stop;

MoveRight:
	bInTransition = true;
	ePawn.LoopAnimOnly('CoopRaplNmWlkRt0');
	Stop;

MoveStop:
	bInTransition = false;
	ePawn.LoopAnimOnly('raplstaldn0', , 0.1);
	Stop;

MoveUp:
	ePawn.LoopAnimOnly('raplstaldn0', , 0.1, true, true);
	Stop;

MoveDown:
	ePawn.LoopAnimOnly('raplstaldn0', , 0.1, , true);
	Stop;
}

// ----------------------------------------------------------------------
// state s_DualRappellingTargeting
// ----------------------------------------------------------------------
state s_DualRappellingTargeting extends s_RappellingTargeting
{
	function BeginState()
	{
		bSecondaryInSlaveState = true;
		Super.BeginState();
	}

	function EndState()
	{
		bSecondaryInSlaveState = false;
		Super.EndState();
	}

	function ExitFromContextualAction()
	{
		Interaction.PostInteract(self);
		if (InteractionDispatcher != None)
			InteractionDispatcher.ShutdownInteraction();

		EPlayerController(GetPeerEPC()).RapelRopeType = 0;
		ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelSecure', SLOT_SFX, 1.0f);
		ePawn.LoopAnimOnly('raplstalnt0', , 0.2);
		m_camera.SetMode(ECM_Walking);
		GoToState('s_PlayerJumping');
	}

	event NotifyAction()
	{
		EPlayerController(GetPeerEPC()).RapelRopeType = 2;
	}

BeginSniping:
	Level.AddTotals(GST_numRappelSniping, 1);
	GotoState('s_DualRappellingSniping');
	Stop;

PutGunBack:
	EPlayerController(GetPeerEPC()).RapelRopeType = 1; //was 2, must be 1: bugfix 40570
	ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelSecure', SLOT_SFX, 1.0f);
	ePawn.LoopAnimOnly('raplstalnt0', , 0.2);
	GotoState('s_DualRappelling', 'FromTargeting');

BeginUsingPalm:
	Stop;

WindowBrokeUnderMyFeet:
	Stop;

Begin:
	// will not happen from Sniper mode
	if (!bInTransition)
	{
		Level.AddTotals(GST_numRappelTargeting, 1);
		EPlayerController(GetPeerEPC()).RapelRopeType = 1;
		ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelSecure', SLOT_SFX, 0.25f);
		FinishAnim(EPawn.ACTIONCHANNEL);
	}
	else
	{
		EPlayerController(GetPeerEPC()).RapelRopeType = 2;
	}
	SwitchCameraMode();
	ChangeView(ePlayerView_Targeting);
	bIntransition = false;
}

// ----------------------------------------------------------------------
// state s_DualRappellingSniping
// ----------------------------------------------------------------------
state s_DualRappellingSniping extends s_RappellingSniping
{
	function BeginState()
	{
		bSecondaryInSlaveState = true;
		Super.BeginState();
		EPlayerController(GetPeerEPC()).RapelRopeType = 2;
	}

	function EndState()
	{
		bSecondaryInSlaveState = false;
		Super.EndState();
	}

	function ExitFromContextualAction()
	{
		Interaction.PostInteract(self);
		if (InteractionDispatcher != None)
			InteractionDispatcher.ShutdownInteraction();

		EPlayerController(GetPeerEPC()).RapelRopeType = 0;
		ePawn.AddSoundRequest(Sound'FisherFoley.Play_RappelSecure', SLOT_SFX, 1.0f);
		ePawn.LoopAnimOnly('raplstalnt0', , 0.2);
		m_camera.SetMode(ECM_Walking);
		GoToState('s_PlayerJumping');
	}

BackToFirstPerson:
	GotoState('s_DualRappellingTargeting', JumpLabelPrivate);

}

/***************************************************************************
END Dual Rappelling
***************************************************************************/

/***************************************************************************
BEGIN Teammate shoulders
***************************************************************************/
state s_CoopTeamShouldersPrimary extends s_CoopInteract
{
	Ignores ProcessFire, PerformCoopAction;

	event GotoStateSafe(name State)
	{
		local EPlayerController peerEPC;

		peerEPC = EPlayerController(GetPeerEPC());
		// died while interacting...
		if (peerEPC.GetStateName() != 's_CoopTeamShouldersSecondary' && peerEPC.GetStateName() != 's_TeamShouldersTargeting'
				&& peerEPC.GetStateName() != 's_TeamShouldersSniping')
		{
			GotoState(State);
		}
	}

	function BeginState()
	{
		Initiator = true;
		Super.BeginState();
	}

	function EndState()
	{
		if (ActionAborted)
		{
			if (InteractionDispatcher != None && InteractionDispatcher.CoopVolume.ActionAborted.PatternID != '')
			{
				Level.SendPatternEvent(InteractionDispatcher.CoopVolume.ActionAborted.PatternID,
					InteractionDispatcher.CoopVolume.ActionAborted.JumpLabel);
			}
		}
		else
		{
			if (InteractionDispatcher != None && InteractionDispatcher.CoopVolume.ActionCompleted.PatternID != '')
			{
				Level.SendPatternEvent(InteractionDispatcher.CoopVolume.ActionCompleted.PatternID,
					InteractionDispatcher.CoopVolume.ActionCompleted.JumpLabel);
			}
		}

		if (InteractionDispatcher != None)
			InteractionDispatcher.ShutdownInteraction();
		SetTimer(0.f, false);
		bInCoopTransition = false;
		Super.EndState();
	}

	event bool PerformingContextualInteract()
	{
		return true;
	}

	function bool IsPossibleContextualAction()
	{
		local ECoopPlayerController peerEPC;
		peerEPC = ECoopPlayerController(GetPeerEPC());

		return !bInCoopTransition && !peerEPC.bInCoopTransition && (peerEPC.GetStateName() != 's_CoopTeamShouldersSecondary');
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		if (IntObj.IsA('ECoopInteractDispatch'))
		{ // special case... CanAddInteract its own dispatcher only
			if (IntObj == InteractionDispatcher)
				return true;
			else
				return false;
		}
		else if (IntObj.IsA('ECoopExitInteraction'))
			return true;
		else
			return false;
	}

	function bool CanInteract()
	{
		local ECoopPlayerController peerEPC;

		if (Global.CanInteract())
		{
			peerEPC = ECoopPlayerController(GetPeerEPC());
			if (peerEPC.bSecondaryInSlaveState)
				return false;

			if (peerEPC.GetStateName() == 's_CoopTeamShouldersSecondary' && (peerEPC.bInTransition || peerEPC.bInCoopTransition))
				return false;
			else
				return !WaitingCoopInteract && !bInTransition;
		}
		else
			return false;
	}

	function PlayerMove(float DelaTime)
	{
		if (Interaction == None)
		{
			bInTransition = false;
			ePawn.ForceWaitingPose(PHYS_None, true, -1, , -1);
			GoToState('s_PlayerWalking');
		}

		if (bBalancing)
		{
			epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
										1.0f - BalanceFactor /*alpha*/,
										BalancingBlendTime /*time*/);
		}
	}

	function PerformProperAbort()
	{
		local PlayerController peerEPC;

		bInCoopTransition = true;
		peerEPC = GetPeerEPC();
		if (peerEPC.GetStateName() != 's_CoopTeamShouldersSecondary')	// ABORT before the action is completed
		{
			bInTransition = true;
			ActionAborted = true;
			bBalancing = false;
			ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
			ePawn.PlayAnimOnly('CoopStShCrBgXX0P', , , true);
		}
		else
		{
			ActionAborted = false;
			bInTransition = false;
			peerEPC.GotoState(, 'getout');	// ABORT while action has started
		}
	}

	function ExitFromContextualAction()
	{
		GotoState(, 'End');
	}

	function MoveToDestinationFailed()
	{
		log("s_CoopTeamShouldersPrimary, Move to destination failed");
		bInTransition = false;
		ePawn.ForceWaitingPose(PHYS_None, true, -1, , -1);
		GoToState('s_PlayerWalking');
	}

begin:
	if (InteractionDispatcher != None && InteractionDispatcher.CoopVolume.ActionInitiated.PatternID != '')
		Level.SendPatternEvent(InteractionDispatcher.CoopVolume.ActionInitiated.PatternID, InteractionDispatcher.CoopVolume.ActionInitiated.JumpLabel);

	bBalancing = false;
	CoopAddTotals(GST_numCoopInitTeamShoulder, 1);
	bInTransition = true;
	bInCoopTransition = true;
	Interaction.SetInteractLocation(ePawn);

	ePawn.SetPhysics(PHYS_Linear);
	ECoopInteractObject(Interaction).DisableColision();
	if (ePawn.bIsCrouched)
		MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
	else
	{
		MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
	}

	ePawn.PlayAnimOnly('CoopStShCrBgXX0P');
	FinishAnim();
	ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_OREQUAL);
	ePawn.LoopAnimOnly('CoopStShCrBgNt0P');
	bInTransition = false;
	bInCoopTransition = false;
	ePawn.ColFlagPlayer = ECF_Block;
	Stop;

ClimbPeer:
	bInCoopTransition = false;
	bInTransition = true;
	ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_BREATH, epawn.BITOP_CLEAR);
	ePawn.bWantsToCrouch = false;
	ePawn.UnCrouch(false);
	ePawn.PlayAnimOnly('CoopStShCrEdXX0P');
	FinishAnim();
	WaitingCoopInteract = false;

pause:
	bBalancing = true;
	ePawn.LoopAnim('CoopStShCrEdNt0ShkP', , 0.2);
	ePawn.LoopAnim('CoopStShCrEdNt0P', 1.0f, 0.2, ePawn.BLENDMOVEMENTCHANNEL);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL, 1.0/*alpha*/, 0.0 /*time*/);
	bInTransition = false;
	Stop;

getout:
	bBalancing = false;
	bInTransition = true;
	/* relax crouch */
	ePawn.bWantsToCrouch = true;
	ePawn.Crouch(false);
	ePawn.PlayAnimOnly('CoopStShCrEdXX0P', , , true);
	FinishAnim();
	ePawn.PlayAnimOnly('CoopStShCrBgXX0P', , , true);
	FinishAnim();
end:
	bInTransition = false;
	ePawn.ForceWaitingPose(PHYS_None, true, -1, , -1);
	GoToState('s_PlayerWalking');
	Stop;

abort:
	PerformProperAbort();
	if (bInTransition)
	{
		FinishAnim();
		/* relax crouch */
		ePawn.bWantsToCrouch = true;
		ePawn.Crouch(false);
		ePawn.ForceWaitingPose(PHYS_Walking, true, -1, , -1);
		GoToState('s_PlayerWalking');
	}
	Stop;
}

state s_CoopTeamShouldersSecondary extends s_CoopInteract
{
	Ignores ProcessFire, PerformCoopAction;

	function BeginState()
	{
		m_camera.SetMode(ECM_Walking);
		ECoopInteractObject(Interaction).DisableColision();
		Super.BeginState();
	}
	function EndState()
	{
		bInCoopTransition = false;
		m_camera.StopFixeTarget();

		if (!bInGunTransition)
		{
			if (InteractionDispatcher != None)
				InteractionDispatcher.ShutdownInteraction();
			ActionAborted = false;
			Super.EndState();
		}

		AdjustHandItem();	//place charge changes the hand position

	}

	function PlayerMove(float DelaTime)
	{
		local ECoopPlayerController peerEPC;

		if (Interaction == None)
			GotoState(, 'End');

		peerEPC = ECoopPlayerController(GetPeerEPC());
		if (peerEPC.bBalancing)
		{
			epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
										1.0f - peerEPC.BalanceFactor /*alpha*/,
										BalancingBlendTime /*time*/);
		}
	}

	function bool CanAddInteract(EInteractObject IntObj)
	{
		if (IntObj.IsA('EShoulderChargeInteraction'))
			return true;
		else if (IntObj.IsA('ECoopExitInteraction'))
			return true;
		else
			return false;
	}

	function bool CanInteract()
	{
		local ECoopPlayerController peerEPC;

		peerEPC = ECoopPlayerController(GetPeerEPC());
		if (peerEPC.GetStateName() == 's_CoopTeamShouldersPrimary' && (peerEPC.bInTransition || peerEPC.bInCoopTransition))
			return false;
		else
			return (!bInTransition && !bInCoopTransition);
	}

	function NotifyAction()
	{
		// Unhide item in hand from animation
		ePawn.HandItem.bHidden = !bInTransition;
	}

	function vector GetEndLocation1()
	{
		local vector X, Y, Z, newLocation;

		GetAxes(Interaction.Rotation, X, Y, Z);
		newLocation = Interaction.Location;
		newLocation += Y * 2.265;
		newLocation += X * 1.137;
		newLocation.Z += 147.857;

		return newLocation;
	}

	function SetEndLocation1()
	{
		local rotator rotation;

		ePawn.SetLocation(GetEndLocation1());
		ePawn.SetRotation(Interaction.Rotation);
	}

	function SetEndLocation2()
	{
		local vector X, Y, Z, newLocation;
		local EPlayerController peerEPC;

		peerEPC = EPlayerController(GetPeerEPC());
		GetAxes(peerEPC.EPawn.Rotation, X, Y, Z);
		newLocation = peerEPC.ePawn.Location;
		newLocation -= X * EPawn.CollisionRadius * 2.0;

		ePawn.SetLocation(newLocation);
	}

	function MoveToDestinationFailed()
	{
		log("s_CoopTeamShouldersSecondary, Move to destination failed");
		GotoState(, 'End');
	}

	function bool CanAccessQuick()
	{
		return !bInTransition && !bInGunTransition;
	}

	function ProcessScope()
	{
		if (ePawn.HandItem != None || bInTransition || bInCoopTransition || bInGunTransition || ActiveGun == None)
			return;
		bInGunTransition = true;
		GotoState('s_TeamShouldersTargeting');
	}

	function ExitFromContextualAction()
	{
		GotoState(, 'End');
	}

	function GetOut()
	{
		local ECoopPlayerController peerEPC;

		peerEPC = ECoopPlayerController(GetPeerEPC());

		peerEPC.bBalancing = false;
		peerEPC.GotoState(, 'getout');
	}

begin:
	if (GetPeerEPC().GetStateName() == 's_CoopTeamShouldersPrimary')
	{
		bInTransition = true;
		bInCoopTransition = true;
		CoopAddTotals(GST_numCoopCompletTeamShoulder, 1);
		Interaction.SetInteractLocation(ePawn);
		ePawn.SetPhysics(PHYS_Linear);
		if (ePawn.bIsCrouched)
		{
			MoveToDestination(300, true, EPawn.ABaseCrAnim.m_Walk);
			ePawn.bWantsToCrouch = false;
			ePawn.UnCrouch(false);
		}
		else
			MoveToDestination(300, true, EPawn.ABaseStAnim.m_Walk);

//		while (ECoopPlayerController(GetPeerEPC()).bInCoopTransition)
//			Sleep(0.15);
		ECoopInteractObject(Interaction).PeerPC.GoToState(, 'ClimbPeer'); /* advertise primary player */
		m_camera.SetFixeTarget(GetEndLocation1(), 100);
		ePawn.PlayAnimOnly('CoopStShStEdXX0S');
		FinishAnim();
		SetEndLocation1();
		epawn.ResetRootBone();
		m_camera.StopFixeTarget();
		bInCoopTransition = false;
	}
	else
	{
		ePawn.SetPhysics(PHYS_Walking);
		GoToState('s_PlayerWalking');
		Stop;
	}
pause:
	ePawn.LoopAnim('CoopStShCrEdNt0ShkS', , 0.2);
	ePawn.LoopAnim('CoopStShStEdNt0S', 1.0f, , ePawn.BLENDMOVEMENTCHANNEL);
	epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL, 1.0/*alpha*/, 0.0 /*time*/);
	bInTransition = false;
	Stop;

placeCharge:
	bInTransition = true;
	// Should begin to test whether or not there's a valid surface
	ePawn.HandItem.GotoState('s_PawnPlacement');
	// Begin
	ePawn.PlayAnim('CoopStShStEdNt0S');
	ePawn.BlendAnimOverCurrent('minestalbg0', 1, ePawn.UpperBodyBoneName, , 0.1);
	FinishAnim(ePawn.ACTIONCHANNEL);
	ePawn.HandItem.GotoState('s_PawnPlacement', 'QuickCheck');
	// Loop
	ePawn.PlayAnim('minestalnt0', , 0.1, ePawn.ACTIONCHANNEL);
	ePawn.AnimBlendParams(ePawn.ACTIONCHANNEL, 1.0, , , ePawn.UpperBodyBoneName);
	FinishAnim(ePawn.ACTIONCHANNEL);
	ePawn.HandItem.GotoState('s_PawnPlacement', 'PlaceOnWall');
	// End
	ePawn.PlayAnim('minestaled0', , 0.1, ePawn.ACTIONCHANNEL);
	ePawn.AnimBlendParams(ePawn.ACTIONCHANNEL, 1.0, , , ePawn.UpperBodyBoneName);
	FinishAnim(ePawn.ACTIONCHANNEL);

	SecondInteraction.PostInteract(self);
	SecondInteraction = None;

	SelectWeapon(false, false);
	AdjustHandItem();	//place charge changes the hand position
	GotoState(, 'pause');
	Stop;

FromTargeting:
	bInTransition = false;
	GotoState(, 'pause');
	Stop;

getout:
	bInTransition = true;
	bInCoopTransition = true;
	if (GetPeerEPC().GetStateName() == 's_CoopTeamShouldersPrimary')
	{
		GetOut();
		SetEndLocation2();
		ePawn.PlayAnimOnly('CoopStShStEdXX0S', , , true, , , true);
		FinishAnim();
	}
end:
	bInTransition = false;
	bInCoopTransition = false;
	ePawn.SetPhysics(PHYS_Walking);
	GoToState('s_PlayerWalking');
	Stop;

abort:
	ActionAborted = false;
	bInTransition = false;
	GoToState(, 'getout'); /* from abort contextual menu */
}

// ----------------------------------------------------------------------
// state s_TeamShouldersTargeting
// ----------------------------------------------------------------------
state s_TeamShouldersTargeting
{
	function BeginState()
	{
		AdjustHandItem();	//place charge changes the hand position
		bSecondaryInSlaveState = true;
		m_useTarget = true;
		ePawn.MovementRatio = 0;
		ePawn.SoundWalkingRatio = 0;
		ePawn.Acceleration = Vect(0, 0, 0);

		if (ActiveGun.IsA('ETwoHandedWeapon'))
			ePawn.WeaponStance = 2;
		else
			ePawn.WeaponStance = 1;

		if (!bInTransition)
			DrawWeapon();
	}

	function EndState()
	{
		bSecondaryInSlaveState = false;
		m_useTarget = false;

		RestoreView(ePlayerView_Targeting);

		if (!bInTransition)
			SheathWeapon();
	}

	function ProcessScope()
	{
		if (!bInTransition && !bInGunTransition)
			GoToState(, 'PutGunBack');
	}

	function ProcessHeadSet(float i)
	{
		if (bInTransition)
			return;
		Global.ProcessHeadSet(i);
	}

	function UsePalm(bool bUse)
	{
		if (bUse)
		{
//			log(" " $ bInTransition $ " " $ bInGunTransition);
			if (!bInTransition)// && !bInGunTransition)
				GotoState(, 'BeginUsingPalm');
		}
		else
		{
			OnGroundScope();
		}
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
			bInTransition = true; // prevent the SheathWeapon
			prevLeftHand = bLeftHandness;
			GotoState(, 'BeginSniping');
			if (prevLeftHand)
			{
				ePawn.MirrorAnim(true);
				bLeftHandness = true;
			}
		}
	}

	function SwitchCameraMode()
	{
		m_camera.SetMode(ECM_TeamShoulder);
	}

	function PlayerMove(float DeltaTime)
	{
		local ECoopPlayerController peerEPC;

		if (bIntransition)
			return;

		peerEPC = ECoopPlayerController(GetPeerEPC());
		if (peerEPC.bBalancing)
		{
			epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
										1.0f - peerEPC.BalanceFactor /*alpha*/,
										BalancingBlendTime /*time*/);
		}

		// Make body follow targeting angle
		ePawn.AimAt(AAFULL, Vector(Rotation), Vector(ePawn.Rotation), -90, 90, -90, 90);
	}

	function name StateWaitLoopingAnim()
	{
		if (ePawn.WeaponStance == 1)
			return 'CoopStShCrEdNt1GuS';	// one hand
		else
			return 'CoopStShCrEdNt2GuS';	// two hand
	}

	function name StateShakeLoopingAnim()
	{
		if (ePawn.WeaponStance == 1)
			return 'CoopStShCrEdNt1ShkGuS';	// one hand
		else
			return 'CoopStShCrEdNt2ShkGuS';	// two hand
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


	function bool CanSwitchToHandItem(EInventoryItem Item)
	{
		return Item.IsA('ESecondaryAmmo');
	}

	function bool CanAccessQuick()
	{
		return (ePawn.FullInventory.GetSelectedItem() == MainGun || ePawn.FullInventory.GetSelectedItem() == HandGun) &&
								!bInTransition && !bInGunTransition;
	}

	function NotifyFiring()
	{
		if (ePawn.WeaponStance == 1)
		{
			RumbleVibrate(0.07, 0.75, 0.0);
			ePawn.BlendAnimOverCurrent('WaitStSpFr1', 1, ePawn.UpperBodyBoneName, , , , , 0.025f);
		}
		else
			Global.NotifyFiring();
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

	function ExitFromContextualAction()
	{
		GotoState('s_CoopTeamShouldersSecondary', 'abort');
	}

	function bool CanInteract()
	{
		return false;
	}

BeginSniping:
	Level.AddTotals(GST_numRappelSniping, 1);
	GotoState('s_TeamShouldersSniping');
	Stop;

PutGunBack:
	ePawn.LoopAnimOnly('CoopStShStEdNt0S', , 0.2);
	bFromTargeting = true;
	GotoState('s_CoopTeamShouldersSecondary', 'FromTargeting');

BeginUsingPalm:
//	log("BeginUsingPalm");
	bInTransition = true;
	GotoState('s_CameraTeamShoulder', 'RecoilAndHolster');
	Stop;

WindowBrokeUnderMyFeet:
	Stop;

Begin:
	// will not happen from Sniper mode
	if (!bInTransition)
		FinishAnim(EPawn.ACTIONCHANNEL);

	ePawn.LoopAnim(StateShakeLoopingAnim(), , 0.2);
	ePawn.LoopAnim(StateWaitLoopingAnim(), 1.0f, , ePawn.BLENDMOVEMENTCHANNEL);

	SwitchCameraMode();
	ChangeView(ePlayerView_Targeting);
	bIntransition = false;
	Stop;

SwitchWeapon:
	// start the draw anim with tween, at 0.5 to prevent having the hands one the rope
	FinishAnim(EPawn.ACTIONCHANNEL);
	DrawWeapon('', , , 0.1);
	epawn.AnimBlendToAlpha(EPawn.ACTIONCHANNEL, 1/*alpha*/,	0/*time*/);
	bIgnoreSwitchAnims = false;
	FinishAnim(EPawn.ACTIONCHANNEL);
	ePawn.LoopAnim(StateShakeLoopingAnim(), , 0.2);
	ePawn.LoopAnim(StateWaitLoopingAnim(), 1.0f, , ePawn.BLENDMOVEMENTCHANNEL);
	m_useTarget	= true;
	bInTransition = false;
	Stop;

}

// ----------------------------------------------------------------------
// state s_TeamShouldersSniping
// ----------------------------------------------------------------------
state s_TeamShouldersSniping extends s_PlayerSniping
{
//	Ignores SwitchCameraMode;

	function BeginState()
	{
		AdjustHandItem();	//place charge changes the hand position
		bSecondaryInSlaveState = true;
		JumpLabelPrivate = '';
		//cannot use noise motion, moves the feet as well
//		ePawn.iNoiseMotion = epawn.BitOp(ePawn.iNoiseMotion, ePawn.NOISEMOTION_MAINGUNUP, epawn.BITOP_OREQUAL);
//		epawn.m_MainGunupNoiseTarget = 1.0f;
	}

	function EndState()
	{
		bSecondaryInSlaveState = false;
		Super.EndState();
//		epawn.m_MainGunupNoiseTarget = 0.0f;
	}
	function float GetSniperPosVar()
	{
		return 0.7;
	}

	function ProcessScope()
	{
		if (bInTransition || bInGunTransition)
			return;
		JumpLabelPrivate = 'PutGunBack';
		GotoState(, 'BackToFirstPerson');
	}

	function SwitchCameraMode()
	{
		//called from begin: in s_playersniping
		//log("going to ECM_TeamShoulderSniping");
		m_camera.SetMode(ECM_TeamShoulderSniping);
	}

	function ProcessZoomToggle()
	{
		if (!bInGunTransition &&	// No drawing or sheating gun
			JumpLabelPrivate == '')// Scope wasn't just pushed
		{
			bInTransition = true;
			GotoState(, 'BackToFirstPerson');
		}
	}

	// Reload in Sniper mode stuff
	function NotifyReloading()
	{
		// call s_PlayerSniping::NotifyReloading()
		Super.NotifyReloading();
		m_camera.SetMode(ECM_RapelFP);
	}

	function PlayerMove(float DeltaTime)
	{
		local ECoopPlayerController peerEPC;

		peerEPC = ECoopPlayerController(GetPeerEPC());
		if (peerEPC.bBalancing)
		{
			epawn.AnimBlendToAlpha(EPawn.BLENDMOVEMENTCHANNEL,
										1.0f - peerEPC.BalanceFactor /*alpha*/,
										BalancingBlendTime /*time*/);
		}

		// Prevents glitch when coming back in targeting mode
		ePawn.AimAt(AAFULL, Vector(Rotation), Vector(ePawn.Rotation), -90, 90, -90, 90);
	}

	function ExitFromContextualAction()
	{
		GotoState('s_CoopTeamShouldersSecondary', 'abort');
	}

	function bool CanInteract()
	{
		return false;
	}

BackToFirstPerson:
	GotoState('s_TeamShouldersTargeting', JumpLabelPrivate);
	Stop;
}

/****************************************************************************
END Teammate shoulders
****************************************************************************/


// ----------------------------------------------------------------------
// state s_KeyPadInteract
// ----------------------------------------------------------------------
state s_KeyPadInteractHanged extends s_KeyPadInteract
{
	function BeginState()
	{
		log("Hanged KeyPad Begin; should not be used");
	}
}


state s_Dead
{
	Ignores GotoStateSafe, Fire, ProcessOpsat, ProcessHeadset, ProcessQuickInventory, ReturnFromInteraction, OnGroundScope, UsePalm;

	function EndState()
	{
		// do not explicitly stop revive music
		ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Rev_30s');
		if (bInTransition)
		{
			ePawn.PlaySound(Sound'SCX_Mus_Common.Stop_Revive', SLOT_Music);
			if (EchelonLevelInfo(Level).MusicObj != None && EchelonLevelInfo(Level).MusicObj.IsInState('s_Revive'))
			{
				EchelonLevelInfo(Level).MusicObj.GotoState('Idle');
			}
			bInTransition = false;
		}
		SetTimer(0.f, false);
		ePawn.ColflagNPC = ECF_Block;
	}

	function BeginState()
	{
		local ECoopPlayerController lEPC;

		//log("[s_Dead - BeginState] " $ self);
		NotifyMenu(eMenuEvent_Opsat, 0, 1); //rest

		// Remove Sam's vision
		Goggle.ForceGoggleUp();

		// View restore
		RestoreView(m_eActiveView);
		ChangeView(ePlayerView_Normal);

		//Make sure gun sound is stopped
		if (ActiveGun != None)
			if (Pawn.IsPlaying(ActiveGun.FireAutomaticSound))
				Pawn.PlaySound(ActiveGun.FireAutomaticEndSound, SLOT_SFXNoOcc);

		if (CanBeGameOver)
		{
			//log("[s_Dead - BeginState] CanBeGameOver");
			lEPC = ECoopPlayerController(GetPeerEPC());

			if (lEPC.bViewSharing)
			{
				//log("[s_Dead - BeginState] EPC " $ lEPC $ " IS View Sharing");
				RemoveViewSharingInteraction();
			}

			if (lEPC.ShareViewInteraction != None)
			{
				lEPC.ShareViewInteraction.bActive = false;
				lEPC.Imanager.RemoveInteractionObj(lEPC.ShareViewInteraction);
			}

			// exit teammate from contextual action if needed
			if (lEPC.InteractionDispatcher != None)
			{
				//log("[s_Dead - BeginState] EPC " $ lEPC $ " ExitFromContextualAction");
				lEPC.ExitFromContextualAction();
			}

			//Send AI Changed Actor
			Level.AddChange(self, AI_CHANGED_ENEMY_DEAD);

			if ((EchelonLevelInfo(Level).TrainingPatterns != None) && (EchelonLevelInfo(Level).TrainingPatterns.PlayerDied.PatternID != ''))
				Level.SendPatternEvent(EchelonLevelInfo(Level).TrainingPatterns.PlayerDied.PatternID,
										EchelonLevelInfo(Level).TrainingPatterns.PlayerDied.JumpLabel);

			// peer died, no revive opportunity
			if (lEPC.EPawn.Health >= 0.01 && ((EPawn.FullInventory.GetItemByClass('EReviveSyringe') != None) || (lEPC.EPawn.FullInventory.GetItemByClass('EReviveSyringe') != None)))
			{
				// Overwrite the mission failed like in single player
				if (MISSION.m_eMissionStatus != eMissionStatus_none)
				{
					EndMissionCoop(false, 0);
				}
				else
				{
					bInTransition = true;

					if (EchelonLevelInfo(Level).MusicObj != None)
					{
						EchelonLevelInfo(Level).MusicObj.GotoState('s_Revive');
					}

					ePawn.PlaySound(Sound'SCX_Mus_Common.Play_Revive', SLOT_Music);
					ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Rev_30s', SLOT_Ambient);

					ECoopRevive(lEPC.reviveInteraction).bReviveTimerRunning = true;
					SetTimer(18, false);
				}
			}
			else
			{
				lEPC.ePawn.PlaySound(Sound'SCX_Mus_Common.Stop_Revive', SLOT_Music);
				EndMissionCoop(false, 0);
				lEPC.GotoState('s_Limbo');		// secure peer
			}

			//Make sure gun sound is stopped
			if (ActiveGun != None)
				if (Pawn.IsPlaying(ActiveGun.FireAutomaticSound))
					Pawn.PlaySound(ActiveGun.FireAutomaticEndSound, SLOT_SFXNoOcc);
		}
		ePawn.ColflagNPC = ECF_None;
	}

	function Timer()
	{
		bInTransition = false;
		GotoState('s_DeadLast');
		return;
	}

	function ProcessPauseMenu()
	{
		Level.AddTotals(GST_numFullInv, 1);
		NotifyMenu(eMenuEvent_Pause);
	}

begin:

	//reset hand objects
	//ForceGunAway();
	//don't drop objects in coop, reattache them all
	if (MainGun != None)
		AttachObject(MainGun, MainGun.AttachAwayTag, -1, 0);
	if (HandGun != None)
		AttachObject(HandGun, HandGun.AttachAwayTag, -1, 0);
	if (Knife != None)
		AttachObject(Knife, 'tagKnifeAway', -1, 0);

	DiscardPickup();
	epawn.DropDummyAttachItems();  //if using something from medkit

	Stop;

}

state s_DeadLast
{
	Ignores Fire, ProcessPauseMenu, ProcessOpsat, ProcessHeadset, ProcessQuickInventory, ReturnFromInteraction, OnGroundScope, UsePalm; // OnGroundScope

	function BeginState()
	{
		SetTimer(10, false);
		ePawn.PlaySoundWithMouthNoise(Sound'Coop_Agents_Dlg.Play_Com_Rev_10s', SLOT_Ambient);
		ePawn.ColflagNPC = ECF_None;
	}

	function EndState()
	{
		SetTimer(0.f, false);
		if (EchelonLevelInfo(Level).MusicObj != None && EchelonLevelInfo(Level).MusicObj.IsInState('s_Revive'))
		{
			EchelonLevelInfo(Level).MusicObj.GotoState('Idle');
		}
		ePawn.PlaySound(Sound'SCX_Mus_Common.Stop_Revive', SLOT_Music);
		ePawn.StopSound(Sound'Coop_Agents_Dlg.Play_Com_Rev_10s');
		ePawn.ColflagNPC = ECF_Block;
	}

	function Timer()
	{
		if (EchelonLevelInfo(Level).MusicObj != None && EchelonLevelInfo(Level).MusicObj.IsInState('s_Revive'))
		{
			EchelonLevelInfo(Level).MusicObj.GotoState('Idle');
		}
		ePawn.PlaySound(Sound'SCX_Mus_Common.Stop_Revive', SLOT_Music);
		ECoopRevive(GetPeerEPC().reviveInteraction).bReviveTimerRunning = false;
		EndMissionCoop(false, 0);
		GotoState('s_Limbo');
	}

}

state s_Limbo
{
	Ignores Fire, ProcessHeadSet, ReturnFromInteraction, OnGroundScope, UsePalm;

	function BeginState()
	{
		KillPawnSpeed();
	}
}

state s_Unconscious
{
	function BeginState()
	{
		EPawn.Health = 0.01;		// workaround!
	}

Begin:
	GotoState('s_Dead');
}

cpptext
{
	UBOOL IsValidCoopInteract(eDynCoopMoves action, UBOOL primary);
	UBOOL IsCoopActionAvailable();
	UBOOL IsCoopActionPossible();
	void  GetBestElevationLocation(FVector *location, FRotator *rotation, UBOOL boost);
	void  CalculatedDestination(FVector HitLocation, FVector HitNormal, FVector *location, FRotator *rotation);
}

defaultproperties
{
    BalanceFactor=0.5000000
    BalancingBlendTime=0.2000000
    HangOverCameraOffset=(X=120.0000000,Y=0.0000000,Z=0.0000000)
    HangOverCameraRotation=(Pitch=11832,Yaw=0,Roll=0)
    HangOverCameraSpeed=200
    BoostAcceleration=625
}