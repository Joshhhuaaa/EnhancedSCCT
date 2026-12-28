class EEEV extends Object
	native;

#exec OBJ LOAD FILE=..\Sounds\SCX_FisherGadget.uax

const EEV_MAX_FOV = 4.0f;

var() EPlayerController			EPC;					// Player owning it
var() bool						bActive;				// True when in use
var() array<Actor>				ScannedObjects;			// Memory of already scanned objects
var() Actor						EEVTarget;				// Current target
var() bool						bScanned;				// True if current target has been scanned
var() int						iTargetFlag;			// Current target's flag (uses to draw appropriate icons)
var() eEEVActions				eCurrentAction;			// Current action
var() float						fElapsedScanTime;
var() float						fElapsedLaserTime;
var	  bool						bPrevInteraction;

// Laser Mic
var()(Mic) vector				LaserMicPosition;
var()(Mic) bool					LaserLocked;
var()(Mic) ELaserMicVolume		CurrVolume;

// Zoom & FOV
var()(Cam) Array<float>			FOVs;
var()(Cam) float				CurrentFOV;
var()(Cam) int					ZoomIdx;
var()(Cam) int					CameraModeEEV;

function Init(EPlayerController player)
{
	// Set us up
	EPC = player;
	bActive = true;
	ZoomIdx = 0;
	//CurrentFOV = EPC.FovAngle;
	CurrVolume = EchelonLevelInfo(EPC.Level).LaserMicVolume;

	EPC.EPawn.PlaySound(Sound'SCX_FisherGadget.Play_Sfx_EEV_Scan', SLOT_Interface);

	// Reset zoom
	EEVZoom(true);
}
function Desinit()
{
	// Switch to normal
	EPC.EPawn.PlaySound(Sound'SCX_FisherGadget.Stop_Sfx_EEV_Scan', SLOT_Interface);

	// Reset target
	EEVTarget = None;
	// Clear flag
	iTargetFlag = 0;
	bScanned = false;
	bPrevInteraction = false;
	// Clear action
	eCurrentAction = eEEVActions_None;

	bActive = false;
}

event PlayLockSound()
{
	EPC.EPawn.PlaySound(Sound'SCX_FisherGadget.Play_Sfx_EEV_Lock', SLOT_Interface);
}

function ResetAction()
{
	eCurrentAction = eEEVActions_None;
}

function bool EEVZoom(bool bReset, optional float delta)
{
	// Incremental
	if (bReset)
	{
		ZoomIdx = 0;
		CurrentFOV = FOVs[ZoomIdx];
	}
	/*else if (delta != 0)
	{
		CurrentFOV = EPC.FovAngle;
		CurrentFOV -= delta * 20;
		CurrentFOV = FClamp(CurrentFOV, EEV_MAX_FOV, EPC.DesiredFOV);
	}*/
	// Step
	else
	{
		ZoomIdx++;
		if (ZoomIdx > FOVs.Length - 1)
			ZoomIdx = 0;

		EPC.EPawn.PlaySound(Sound'SCX_FisherGadget.Play_Sfx_EEV_ZoomIn', SLOT_Interface);
		CurrentFOV = FOVs[ZoomIdx];
	}

	// modify vision fov
	Epc.SetCameraFOV(Epc, CurrentFOV);
	return true;
}

function bool EEVZoomIn()
{
	local int InitialZoom;
	InitialZoom = ZoomIdx;

	ZoomIdx++;
	if (ZoomIdx > FOVs.Length - 1)
		ZoomIdx = FOVs.Length - 1;

	if (InitialZoom != ZoomIdx)
	{
		EPC.EPawn.PlaySound(Sound'SCX_FisherGadget.Play_Sfx_EEV_ZoomIn', SLOT_Interface);
		CurrentFOV = FOVs[ZoomIdx];
		Epc.SetCameraFOV(Epc, CurrentFOV);
	}
	return true;
}

function bool EEVZoomOut()
{
	local int InitialZoom;
	InitialZoom = ZoomIdx;

	ZoomIdx--;
	if (ZoomIdx < 0)
		ZoomIdx = 0;

	if (InitialZoom != ZoomIdx)
	{
		EPC.EPawn.PlaySound(Sound'SCX_FisherGadget.Play_Sfx_EEV_ZoomIn', SLOT_Interface);
		CurrentFOV = FOVs[ZoomIdx];
		Epc.SetCameraFOV(Epc, CurrentFOV);
	}
	return true;
}

cpptext
{
	UBOOL RefreshTargetFlags();
	void ProcessAction( const eEEVActions &eAction );
	void Tick( const FLOAT &deltaTime );
}

defaultproperties
{
    FOVs(0)=75.0000000
    FOVs(1)=45.0000000
}