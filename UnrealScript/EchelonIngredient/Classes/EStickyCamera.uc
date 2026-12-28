class EStickyCamera extends ESecondaryAmmo
		native;

#exec OBJ LOAD FILE=..\Sounds\FisherEquipement.uax
#exec OBJ LOAD FILE=..\Sounds\Interface.uax

var	Rotator				camera_rotation;
var EPlayerController	EPC;
var float				MaxDamping;

var(StickyCamera) float MinFov;
var(StickyCamera) float MaxFov;
var(StickyCamera) float ZoomSpeed;
var(StickyCamera) float ZoomSpeedMouseWheel;
var(StickyCamera) float Damping;

var	Emitter				Gaz;
var bool				bPendingIn;
var	bool				bUsedUp;
var bool				bControllable,			// True - Streaming has finished its job
						bUnaccessible;			// True - Shot on bDestroySticky or in offending volumes
var int					RenderingMode;
const					CameraAdjustment = 5;
var		bool			bExitCamera;

var float current_fov;


function Select(EInventory Inv)
{
	Super.Select(Inv);
	EPlayerController(Controller).ePawn.PlaySound(Sound'Interface.Play_FisherEquipStickyCam', SLOT_Interface);
}

function GiveView(bool bFromPlayer)
{
	//Log(self @ "GiveView");
	EPC.RemoveViewSharingInteraction();
	GotoState('');

	// Restore vision
	EPC.eFishEyeState = eFishEyeType_None;
	EPC.PopCamera(self);
	if (bUsedUp || bUnaccessible)
		EPC.Goggle.RemoveCam(self);

	// UnBlock the PlayerController
	// May not be yet in control if camera gets destroyed before getting in
	if (EPC.Base == self)
	{
		EPC.m_camera.GotoState('s_Following');
		EPC.SetRotation(EPC.backupRotation);
		EPC.SetBase(None);
		EPC.RestoreView(ePlayerView_Camera);
	}

	if (!bFromPlayer)
		return;

	Controller = None;
	EPC.UsePalm(false);
}

// False: Called from goggles when switching to another
function HudView(bool bIn)
{
	//log("HudView" @ bIn);
	GiveView(false);
}

// On contact from launcher
function AmmoContact(vector HitDirection, vector HitNormal, actor Hit)
{
	//log("AmmoContact");
	Super.AmmoContact(HitDirection, HitNormal, Hit);

	EPC = EPlayerController(Controller);
	EPC.Goggle.AddCam(self);
	bPendingIn = true;

	// Fix rotation on wall direction if direct shot
	SetRotation(Normalize(Rotator(HitNormal)));
	RenderingMode = REN_DynLight;
	current_fov	  = MaxFov;
	camera_rotation = rot(0, 0, 0);

	// When camera hits a surface, send into '' state.
	// Do this to prevent going back to s_Inventory and hidding camera
	GotoState('');
	bHidden = false;

	// Give pickup interaction
	Interaction   = Spawn(InteractionClass, self);
	EPC.UsePalm(true);
}
// Gets in camera mode (from goggles)
function BeginEvent()
{
	//log(self @ "BeginEvent()");
	// Block the PlayerController. Ends in s_camera EndState
	bExitCamera = false;
	EPC.backupRotation = EPC.Rotation;
	EPC.SetBase(self);
	EPC.SetRelativeLocation(CameraAdjustment * Vect(1, 0, 0));
	EPC.SetRelativeRotation(camera_rotation);
	EPC.m_camera.GoToState('s_Fixed');

	EPC.SetCameraMode(self, RenderingMode);
	EPC.SetCameraFOV(self, current_fov);
	EPC.eFishEyeState = eFishEyeType_Cam;
	EPC.ChangeView(ePlayerView_Camera);
	bPendingIn = false;

	GotoState('s_Camera');
}
// Gets voluntary out of camera mode (from goggles)
function EndEvent()
{
	//log(self @ "EndEvent");
	GiveView(true);
}

function bool NotifyPrePickup(Controller Instigator)
{
	// If destroyed while viewing, get out
	if (EPC.Base == self)
		EPC.Goggle.SwitchCam(CAM_InOut);

	// Remove cam from goggles array
	EPC.Goggle.RemoveCam(self);
	return true;
}

event float GetCurrentFOV()
{
	return current_fov;
}
event float GetMaxFOV()
{
	return MaxFov;
}

// When fixed on an object, if the object gets destroyed,
// will receive this event
function BaseChange()
{
	Super.BaseChange();
	if (Base != None)
		return;

	// Remove from list
	if (EPC != None && EPC.Base != self)
		EPC.Goggle.RemoveCam(self);
	TakeHit();
}

// As soon as it takes damage, destroy it
function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, vector HitNormal, Vector momentum, EDamageType DamageType, optional int PillTag)
{
	Super.TakeDamage(Damage, instigatedBy, HitLocation, HitNormal, Momentum, DamageType, PillTag);
	if (EPC != None && EPC.Base == self)
		ReleaseGaz(EPC.Rotation);
	else
		ReleaseGaz(Rotation);
}

function Destructed()
{
	// If destroyed while viewing, get out
	if (bPendingIn)
		EndEvent();
	else if (EPC.Base == self)
		EPC.Goggle.SwitchCam(CAM_InOut);

	// Release gaz on destroy
	ReleaseGaz(Rotation);

	// Remove from list
	if (EPC != None)
		EPC.Goggle.RemoveCam(self);

	Super.Destructed();
}

event ReleaseGaz(Rotator gazRotation)
{
	if (bUsedUp)
		return;
	bUsedUp = true;
	// Remove pickup interaction
	bPickable = false;
	ResetInteraction();

	// gaz
	Gaz = spawn(class'ECo2', self, , , gazRotation);

	// to get stats from stickycam smoke
	if (Gaz != None && EPC != None)
		ECo2(Gaz).InstigatorPawn = EPC.Pawn;

	PlaySound(Sound'FisherEquipement.Play_StickyCamGas', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f);
	AddSoundRequest(Sound'FisherEquipement.Stop_StickyCamGas', SLOT_SFX, 5.0f);
	MakeNoise(GetSoundRad(60.0f), AI_HEAR_GAZ, Location, self);
}

function LostChild(Actor Other)
{
	Super.LostChild(Other);
	if (Other == Gaz)
	{
		Gaz = None;
		DestroyObject();
	}
}

function bool CheckSwitchCams()
{
	// last
	if (EPC.bStrafeLeft != 0)
	{
		EPC.Goggle.SwitchCam(CAM_Previous);
		EPC.bStrafeLeft = 0;
		return true;
	}
	else if (EPC.bStrafeRight != 0)
	{
		EPC.Goggle.SwitchCam(CAM_Next);
		EPC.bStrafeRight = 0;
		return true;
	}
}

function DoExit()
{
	bExitCamera = true;
}

function bool CheckExit()
{
	if (EPC.bDuck != 0 || bExitCamera)
	{
		bExitCamera = false;
		EPC.SwitchCam();
		EPC.bDuck = 0;
		EPC.bDuckHold = 0;
		return true;
	}
}

state s_Camera
{
	function BeginState()
	{
		//log("BeginState s_Camera");
		EPC.mouseWheelFactorEnabled = false;
		EPC.bMustZoomIn = false;
		EPC.bMustZoomOut = false;
		if (Level.bMultiplayerMap)
		{
			EPC.EnableViewSharingInteraction();
		}
	}

	function EndState()
	{
		local ECoopPlayerController peerEPC;
		//log("[StickyCamera::s_Camera] EndState");

		EPC.mouseWheelFactorEnabled = true;
		bExitCamera = false;
		if (Level.bMultiplayerMap)
		{
			peerEPC = ECoopPlayerController(EPC.GetPeerEPC());
			peerEPC.ShareViewInteraction.bActive = false;
			peerEPC.Imanager.RemoveInteractionObj(peerEPC.ShareViewInteraction);
			if (peerEPC.GetStateName() == 's_coopViewSharing')
			{
				//log("[StickyCamera::s_Camera] EndState | Before calling Peer END");
				peerEPC.GotoState(, 'End');
			}
		}

		if (EPC.Pawn.IsPlaying(Sound'FisherEquipement.Play_StickyCamZoom'))
			EPC.Pawn.StopSound(Sound'FisherEquipement.Play_StickyCamZoom', 0.05f, FADE_POW_5);

		EPC.ePawn.PlaySound(Sound'Interface.Play_FisherEquipGoggle', SLOT_Interface);
	}

	// same as Normalize for a rotator but for an int only
	function int CenterToZero(int v)
	{
		v = v & 65535;
		if (v >= 32769)
			v -= 65536;
		return v;
	}

	function int GetIntInRange(int iStart, int iRange, int iCur)
	{
		local int iDelta;
		iDelta = CenterToZero(iCur - iStart);
		if (iDelta < 0)
			return CenterToZero(iStart + Max(-iRange, iDelta));
		else
			return CenterToZero(iStart + Min(iRange, iDelta));
	}

	function Tick(float DeltaTime)
	{
		local Rotator previous_rotation, delta_rotation, clamped_rotation;
		local float deltaMov;
		local float LastFOV;
		local ECoopPlayerController peerEPC;

		previous_rotation = camera_rotation;

		if (!bControllable)
			return;

		// Unavailble cam won't allow anything except getting out.
		if (bUnaccessible)
		{
			CheckSwitchCams();
			CheckExit();
			return;
		}

		//
		// Visions
		//
		// night
		if (EPC.bDPadLeft != 0)
		{
			if (RenderingMode != REN_NightVision)
			{
				if (RenderingMode != REN_ThermalVision)
					EPC.Pawn.PlaySound(Sound'FisherEquipement.Play_GoggleRun', SLOT_Interface);
				else
					EPC.ePawn.PlaySound(Sound'Interface.Play_FisherSwitchGoggle', SLOT_Interface);

				RenderingMode = REN_NightVision;
			}
			else
				RenderingMode = REN_DynLight;

			EPC.SetCameraMode(self, RenderingMode);
			EPC.bDPadLeft	= 0;
		}
		// thermal
		else if (EPC.bDPadRight != 0)
		{
			if (RenderingMode != REN_ThermalVision)
			{
				if (RenderingMode != REN_NightVision)
					EPC.Pawn.PlaySound(Sound'FisherEquipement.Play_GoggleRun', SLOT_Interface);
				else
					EPC.ePawn.PlaySound(Sound'Interface.Play_FisherSwitchGoggle', SLOT_Interface);

				RenderingMode = REN_ThermalVision;
			}
			else
				RenderingMode = REN_DynLight;

			EPC.SetCameraMode(self, RenderingMode);

			EPC.bDPadRight		= 0;
		}

		//
		// Switch cam
		//
		if (CheckSwitchCams())
			return;

		//
		// Diversion
		//
		if (EPC.bAltFire != 0)
		{
			EPC.Pawn.PlaySound(Sound'FisherEquipement.Play_Random_StickyCamNoise', SLOT_Interface, 0.0f, FADE_LINEAR, 60.0f);
			MakeNoise(GetSoundRad(60.0f), AI_HEAR_WHISTLE, Location, self);

			EPC.bAltFire = 0;
		}
		else if (EPC.Goggle.CanToggle())
		{
			if (EPC.bFire != 0 && !bUsedUp)			// Only if ready to get out
			{
				// Release gaz
				ReleaseGaz(EPC.Rotation);
				EPC.bFire = 0;
				return;
			}
			else if (CheckExit())
				return;
		}

		//
		// Zooms
		//
		if (EPC.aForward != 0 || EPC.bMustZoomIn || EPC.bMustZoomOut)
		{
			LastFOV = current_fov;

			if (EPC.aForward != 0)
			{
				current_fov -= DeltaTime * ZoomSpeed * EPC.aForward;
			}
			if (EPC.bMustZoomIn)
			{
				current_fov -= DeltaTime * ZoomSpeedMouseWheel;
				EPC.bMustZoomIn = false;
			}
			if (EPC.bMustZoomOut)
			{
				current_fov += DeltaTime * ZoomSpeedMouseWheel;
				EPC.bMustZoomOut = false;
			}

			current_fov = FClamp(current_fov, MinFov, MaxFov);
			// Modify vision fov
			EPC.SetCameraFOV(self, current_fov);

			if (current_fov != LastFOV)
			{
				if (!EPC.Pawn.IsPlaying(Sound'FisherEquipement.Play_StickyCamZoom'))
					EPC.Pawn.PlaySound(Sound'FisherEquipement.Play_StickyCamZoom', SLOT_Interface);
				EPC.RumbleVibrate(0.03f, 0.3, 0.0);
				if (FRand() > 0.5)
					EPC.m_camera.Hit(30, 30000, true);
				else
					EPC.m_camera.Hit(-30, 30000, true);
			}
			else
			{
				if (EPC.Pawn.IsPlaying(Sound'FisherEquipement.Play_StickyCamZoom'))
					EPC.Pawn.StopSound(Sound'FisherEquipement.Play_StickyCamZoom', 0.05f, FADE_POW_5);
			}
		}
		else
		{
			if (EPC.Pawn.IsPlaying(Sound'FisherEquipement.Play_StickyCamZoom'))
				EPC.Pawn.StopSound(Sound'FisherEquipement.Play_StickyCamZoom', 0.05f, FADE_POW_5);
		}

		// Calculate zoom factor
		MaxDamping = Damping * DeltaTime;
		MaxDamping /= (MaxFov) / current_fov;

		// Set camera rotation from player camera movement.
		// MaxDamping is set in sub-classes depending on camera type
		clamped_rotation		= camera_rotation;
		clamped_rotation.Yaw   += EPC.aTurn * MaxDamping;
		clamped_rotation.pitch -= EPC.aLookUp * MaxDamping;

		camera_rotation.yaw = GetIntInRange(0, 8191, clamped_rotation.yaw);
		camera_rotation.pitch = GetIntInRange(0, 8191, clamped_rotation.pitch);

		// Motor rumble
		delta_rotation = previous_rotation - camera_rotation;
		if (delta_rotation != Rot(0, 0, 0))
		{
			deltaMov = (FMax(Abs(delta_rotation.pitch), Abs(delta_rotation.yaw)) / MaxDamping);
			if (FRand() > 0.5)
				EPC.m_camera.Hit(60 * deltaMov, 20000, true);
			else
				EPC.m_camera.Hit(-60 * deltaMov, 20000, true);
			EPC.RumbleVibrate(0.07f, FClamp(deltaMov * 0.25 + 0.1, 0.0f, 0.25f), 0.0);
		}

		// control Camera
		EPC.m_camera.UpdateView(camera_rotation, true);

		//Update the remote player cam if in view sharing mode
		if (Level.bMultiplayerMap)
		{
			//If other player has entered the view sharing mode
			peerEPC = ECoopPlayerController(EPC.GetPeerEPC());
			if (peerEPC.GetStateName() == 's_coopViewSharing' && peerEPC.ViewSharingCam == self)
			{
				//log("[StickyCame::Tick] Updating player cam for " $ peerEPC.Name);
				peerEPC.SetCameraFOV(self, current_fov);
				peerEPC.m_camera.UpdateView(camera_rotation, true);
				peerEPC.SetCameraMode(self, RenderingMode);
			}
		}

		// if player is dead, stop processing
		if (EPC.Pawn.Health <= 0)
			EndEvent();
	}
}

cpptext
{
	virtual EValidToActorReturn ValidToActor(AActor* actor, INT currentStep=0, UBOOL bCheckLuminosity=true, INT* NextStep=NULL );
	virtual UBOOL AmmoContact( const FVector &hitDirection, const FVector &hitNormal, UBOOL bInvalidShot, AActor *hit );
	virtual void processHitWall(FVector HitNormal, AActor *HitActor);
}

defaultproperties
{
    MaxDamping=400.0000000
    MinFov=10.0000000
    MaxFov=90.0000000
    ZoomSpeed=30.0000000
    ZoomSpeedMouseWheel=105.0000000
    Damping=10000.0000000
    ItemName="StickyCamera"
    bShareable=True
    bElectricObject=True
    ChangeListWhenThrown=False
    bUseSimpleCol=True
    StaticMesh=StaticMesh'Ingredients_obj.Equipment_SAM.20mmCam_SAM'
    SoundRadiusSaturation=1000.0000000
    CollisionRadius=2.0000000
    CollisionHeight=2.0000000
    Mass=30.0000000
}