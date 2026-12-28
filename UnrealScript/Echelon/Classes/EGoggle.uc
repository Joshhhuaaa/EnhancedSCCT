class EGoggle extends Actor
	native
	notplaceable;

#exec OBJ LOAD FILE=..\Sounds\FisherEquipement.uax

const REN_DynLight		= 5;
const REN_ThermalVision = 10;
const REN_NightVision	= 11;
const REN_EEVision		= 42;

const SWITCH_EEV		=  0;
const SWITCH_Night		= -1;
const SWITCH_Thermal	=  1;
const SWITCH_GoggleDown_NormalREN =  5;
const SWITCH_GoggleUp	=  10;

enum eGoggleMovement
{
	eGoggleMove_None,
	eGoggleMove_Down,
	eGoggleMove_Up,
};

enum eForceSwitch
{
	eForce_None,
	eForce_In,
	eForce_Out,
};

var EPlayerController	EPC;
var int					CurrentMode;	// Currently set mode
var int					TargetMode;		// Target mode. Gets set ONLY when goggles reach eyes
var int					BackupMode;		// When switching into HUD, keep old mode in backup
var eGoggleMovement		eMove;
var eForceSwitch		eSwitch;

//
// camera views
//
enum eCamAction
{
	CAM_InOut,
	CAM_Previous,
	CAM_Next,
};

var array<EGameplayObject>	LaunchedCameras;
var int						currentCamera;
var int						LastUsedCamera;
const						NO_SELECTED_CAM = -1;

native(1030) final function AddCam(EGameplayObject cam);
native(1031) final function RemoveCam(EGameplayObject cam);
native(1032) final function SwitchCam(eCamAction eAction);
native(1033) final function bool IsInCamMode();
native(1034) final function bool HasAvailableCam();

function bool GetCurrentCam(out EGamePlayObject CurrentCamObj)
{
	if (currentCamera != NO_SELECTED_CAM && currentCamera >= 0 && currentCamera < LaunchedCameras.Length)
	{
		CurrentCamObj = LaunchedCameras[currentCamera];
		return true;
	}
	return false;
}

function bool CanToggle()
{
	return !EPC.ePawn.IsAnimating(EPC.ePawn.OBJECT_OVERRIDE_CHANNEL);
}

// Called from PlayerController
// Wrapper for alias in User.ini
function bool SwitchMode(optional float i, optional eForceSwitch eFS)
{
	GogLog("SwitchMode CanToggle:" $ CanToggle() $ " force:" $ GetEnum(enum'eForceSwitch', eFS));

	// Make sure to allow force switch before
	if (eSwitch == eForce_None && eFS != eForce_None)
	{
		eSwitch = eFS;
		SwitchVisionMode(CurrentMode);
		return true;
	}

	// Prevent overlapping animation, wait for channel being available
	if (!CanToggle())
		return false;

	switch (i)
	{
		case SWITCH_EEV:
			SwitchVisionMode(REN_EEVision);
			break;

		case SWITCH_Night:
			SwitchVisionMode(REN_NightVision);
			break;

		case SWITCH_Thermal:
			SwitchVisionMode(REN_ThermalVision);
			break;

		case SWITCH_GoggleDown_NormalREN:
			SwitchVisionMode(REN_DynLight);
			break;

		case SWITCH_GoggleUp:
			ForceGoggleUp();
			break;
	}

	return true;
}

function float GetTargetSwitch()
{
	local float fTargetSwitch;
	fTargetSwitch = SWITCH_GoggleDown_NormalREN;

	switch (TargetMode)
	{
		case REN_EEVision:
			fTargetSwitch = SWITCH_EEV;
			break;

		case REN_NightVision:
			fTargetSwitch = SWITCH_Night;
			break;

		case REN_ThermalVision:
			fTargetSwitch = SWITCH_Thermal;
			break;

		default:
			if (GetStateName() == 'GoggleUp')
				fTargetSwitch = SWITCH_GoggleUp;
			else
				fTargetSwitch = SWITCH_GoggleDown_NormalREN;
			break;
	}

	return fTargetSwitch;
}

function SwitchVisionMode(int NewMode)
{
	GogLog("  SwitchVisionMode NewMode" @ NewMode);

	// Quick taping the same mode cancels it and makes you come back to DynLight mode
	if (CurrentMode != NewMode || eSwitch != eForce_None)
		TargetMode = NewMode;
	else
		TargetMode = REN_DynLight;

	// Make the actual switch
	switch (NewMode)
	{
		case SWITCH_Night:
			Level.AddTotals(GST_numNightVision, 1);
			break;

		case SWITCH_Thermal:
			Level.AddTotals(GST_numThermalVision, 1);
			break;
	}

	SwitchGoggle();
}

// When you want to force the goggle up
// Controller dying ...
function ForceGoggleUp()
{
	GogLog("ForceGoggleUp");
	// Nothing if already off
	if (CurrentMode == REN_DynLight && GetStateName() == 'GoggleUp')
	{
		// May have just began switch animation
		if (TargetMode != CurrentMode)
			EPC.ePawn.AnimBlendToAlpha(EPC.ePawn.OBJECT_OVERRIDE_CHANNEL, 0, 0.1);
		return;
	}

	// Force going up
	GotoState('GoggleUp');
	// Force dynamic light
	TargetMode = REN_DynLight;
	// Call to do the controller state change
	Activate();
}

// Basically for EEV in
// Will force goggle to go down, goggle animation will be really fast
// since CanSwitchGoggleManually - won't have time to see it going down with camera transition
// from walking to EEV
function ForceGoggleDown()
{
	GogLog("ForceGoggleDown");
	if (CurrentMode != REN_DynLight)
		return;

	// Force going down
	GotoState('GoggleDown');

	// Joshua - Clears the movement state to prevent the activation sound
	// from playing again when moving the goggles up
	eMove = eGoggleMove_None;
}

// Basically for EEV out
// Checks if the goggle need to be taken off since EEV allows goggle down in REN_DynLight
function SynchGoggleStatus()
{
	GogLog("SynchGoggleStatus");
	if (CurrentMode != REN_DynLight)
		return;

	GotoState('GoggleUp');
}

function Activate()
{
	GogLog("    Activating");
	// Set this new mode
	CurrentMode = TargetMode;
	EPC.SetCameraMode(EPC, CurrentMode);

	// Send activated msg
	if (eMove != eGoggleMove_Up && eSwitch == eForce_In)
	{
		GogLog("Goggle::NotifyGoggleActivated");
		EPC.NotifyGoggleActivated();
	}

	// Reset force
	eSwitch = eForce_None;
}

function GogLog(coerce string s)
{
	//log(s @ " EPC " $ EPC.Name $ "--- CurrentMode[" $ CurrentMode $ "] TargetMode[" $ TargetMode $ "] Move[" $ GetEnum(enum'eGoggleMovement', eMove) $ "] Force[" $ GetEnum(enum'eForceSwitch', eSwitch) $ "] State:" $ GetStateName());
}

function SwitchGoggle();
function Down();								// Animation has hand over the eyes
function Up();									// Animation has hand over the head
auto state GoggleUp
{
	function SwitchGoggle()
	{
		GogLog("  Goggle::UpState::Switchgoggle");

		//log("	*Play anim goggle down");
		if (EPC.CanSwitchGoggleManually())
		{
			EPC.ePawn.BlendAnimOverCurrent('Goglcraldn0', 0, 'B L Clavicle', , , EPC.ePawn.OBJECT_OVERRIDE_CHANNEL);
			EPC.ePawn.AnimBlendToAlpha(EPC.ePawn.OBJECT_OVERRIDE_CHANNEL, 1, 0.3);
		}
		else
		{
			EPC.ePawn.BlendAnimOverCurrent('Goglstaldn2', 0, 'B Head', /*rate*/, /*tween*/, EPC.ePawn.OBJECT_OVERRIDE_CHANNEL);
			EPC.ePawn.AnimBlendToAlpha(EPC.ePawn.OBJECT_OVERRIDE_CHANNEL, 1, 0.15);
		}
	}

	function Down()
	{
		GogLog("  Goggle::UpState::Down");
		Up();
	}

	function Up()
	{
		GogLog("  Goggle::UpState::Up");
		if (CurrentMode != TargetMode || eSwitch == eForce_In)
		{
			GogLog("	Goggle::UpState::Up to DownState");
			GotoState('GoggleDown');
		}
	}
}

state GoggleDown
{
	function BeginState()
	{
		local int speed;
		GogLog("  Goggle::DownState::BeginState");
		if (EPC.CanSwitchGoggleManually())
			speed = 4;
		else
			speed = 10;

		// move goggle bone down on the eyes
		EPC.ePawn.SetBoneRotation('BF NVGoggles', Rot(0, 0, -4000), , speed, , 0.01);

		// Set movement mode
		eMove = eGoggleMove_Down;

		// Send this msg to the playerController to ChangeView
		EPC.NotifyMenu(eMenuEvent_Goggles, 1);
	}

	function EndState()
	{
		local int speed;
		GogLog("  Goggle::DownState::EndState");
		if (EPC.CanSwitchGoggleManually())
			speed = 5;
		else
			speed = 30;

		// move goggles up on the head
		EPC.ePawn.SetBoneRotation('BF NVGoggles', Rot(0, 0, -4000), , , speed, 1);

		// Set movement mode
		eMove = eGoggleMove_Up;

		EPC.NotifyMenu(eMenuEvent_Goggles, 0);
	}

	function SwitchGoggle()
	{
		GogLog("  Goggle::DownState::Switchgoggle CanSwitch" @ EPC.CanSwitchGoggleUp());

		// Pull goggle up
		// OR do everything but keep them down for EEV
		if (TargetMode == REN_DynLight && EPC.CanSwitchGoggleUp())
		{
			GogLog("      Play anim goggle up");
			if (EPC.CanSwitchGoggleManually())
			{
				EPC.ePawn.BlendAnimOverCurrent('Goglcraldn0', 0, 'B L Clavicle', , , EPC.ePawn.OBJECT_OVERRIDE_CHANNEL, true);
				EPC.ePawn.AnimBlendToAlpha(EPC.ePawn.OBJECT_OVERRIDE_CHANNEL, 1, 0.3);
			}
			else
			{
				EPC.ePawn.BlendAnimOverCurrent('Goglstaldn2', 0, 'B Head', /*rate*/, /*tween*/, EPC.ePawn.OBJECT_OVERRIDE_CHANNEL, true);
				EPC.ePawn.AnimBlendToAlpha(EPC.ePawn.OBJECT_OVERRIDE_CHANNEL, 1, 0.15);
			}
		}
		// just switch between view
		else
		{
			GogLog("      just activate");
			// Joshua - Goggles are down with no vision mode on (forced down by the EEV),
			// so this is a goggle activate, not a switch
			if (CurrentMode == REN_DynLight)
				EPC.ePawn.PlaySound(Sound'FisherEquipement.Play_GoggleRun', SLOT_Interface);
			else
				EPC.ePawn.PlaySound(Sound'Interface.Play_FisherSwitchGoggle', SLOT_Interface);
			Activate();
		}
	}

	function Down()
	{
		GogLog("  Goggle::DownState::Down");

		// switch to new mode
		Activate();

		if (eMove != eGoggleMove_Down)
		{
			GogLog("      Goggle::DownState::Down To UPState");
			GotoState('GoggleUp');
		}
		else
		{
			eMove = eGoggleMove_None;

			EPC.ePawn.PlaySound(Sound'FisherEquipement.Play_GoggleRun', SLOT_Interface);
		}
	}

	function Up()
	{
		GogLog("  Goggle::DownState::Up");
		Down();
	}
}

cpptext
{
	virtual void PostBeginPlay();
}

defaultproperties
{
    CurrentMode=5
    bHidden=True
}