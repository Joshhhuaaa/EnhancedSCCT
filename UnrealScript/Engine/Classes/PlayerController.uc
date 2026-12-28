//=============================================================================
// PlayerController
//
// PlayerControllers are used by human players to control pawns.
//
// This is a built-in Unreal class and it shouldn't be modified.
// CHANGENOTE: All Changes since v739 in this class are related to the Weapon code update, except
// for the change in Possess().
//=============================================================================
class PlayerController extends Controller
	config(user)
	native;

// Player info.
var const player Player;

// Player control flags
var bool		bPressedJump;
var bool		bCheatFlying;	// instantly stop in flying mode
var bool		bSavingGameBad;
var bool		bLoadingGameBad;
var transient bool bStopRenderWorld;
var bool		bViewBlurred;
var bool		bStopInput;
var bool		bOverrideStopInput; //[jjtaoko]
var bool		bBlockInput;
var bool        m_bForceRumble;
var bool		bUseCursor;
var bool		bDisableCheat;

// multiplayer
var bool WaitingCoopInteract;
var bool bWideScreen;
var int  netWarmUP;

var input float
	aMouseX, aMouseY,
	aBakForward, aBakStrafe,
	aForward, aStrafe, aTurn, aLookUp, aAltFire, aFire;

// Cursor positions for ingame cursor objects mapped to the viewport resolution.
// Is located in player controller since it is replicated across the network
// These are calculated only when bUseCursor is true
var transient float fViewportMouseX, fViewportMouseY;

// Viewport Resolution size of the player
var transient float fViewportResX, fViewportResY;

// World and camera location of the viewport cursor coordinates.
// These are calculated only when bUseCursor is true
var transient vector ViewportWorldLoc, ViewportCameraLoc;

// ***********************************************************************************************
// * BEGIN UBI MODIF
// ***********************************************************************************************
var float mouseWheelSpeedFactor; //dgenest 12-05-2004
var bool mouseWheelFactorEnabled;
var bool mouseWheelFactorModifiable;

var int translateMagmaKeys;

var input byte bStrafe;

var EInteractionManager		IManager;
var ECoopInteractObject	    shareInteraction;
var ECoopInteractObject	    reviveInteraction;
// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************

// Camera info.
var int ShowFlags;
var int Misc1, Misc2, Misc3, Misc5, Misc6;
var float Misc4;
var const int RendMap;
var bool bEnableSpecular;
var bool bPassFlowOptimization;
var bool bEnableEnvMapping;
var bool bEnableNoise;
var bool bEnableSoftDisplayFilter;
var bool bEnableLighting;
var float        OrthoZoom;     // Orthogonal/map view zoom factor.
var const actor ViewTarget;

var float MaskingLevel;
var float NonMaskingLevel;
var float HeadSetNoise;

var		Sound				BarkTriggerAlarm;		//Player's reaction we he triggers an alarm
var		Sound				BarkMissShot;

var(Camera) globalconfig float DesiredFOV;
var(Camera) globalconfig float DefaultFOV;

var eFishEyeType eFishEyeState;

var float _flashBangDuration;       // for renderer use only -- use startFlashBangEffect() to start the flash bang effect!
var float _flashBangElapsed;      // for renderer use only -- use startFlashBangEffect() to start the flash bang effect!
var float _flashBangWhitenessScale; // for renderer use only -- use startFlashBangEffect() to start the flash bang effect!
var bool _flashBangPauseOccured; // for renderer use only -- use startFlashBangEffect() to start the flash bang effect!
var int _flashBangLastCycle; // for renderer use only -- use startFlashBangEffect() to start the flash bang effect!
var float _flashBangBGFactor; // for renderer use only -- use startFlashBangEffect() to start the flash bang effect!
var float _flashBagnWhiteFactor; // for renderer use only -- use startFlashBangEffect() to start the flash bang effect!

var HUD	myHUD;	// heads up display info
var transient int iErrorMsg;

var bool bSniping;

// in 3d mini map
var bool bForceFoggingFromCameraPos;

// In-game Cinematic //
var bool						bCinActor;

// Components ( inner classes )
var CheatManager			CheatManager;	// Object within playercontroller that manages "cheat" commands
var class<CheatManager>		CheatClass;		// class of my CheatManager
var transient PlayerInput	PlayerInput;	// Object within playercontroller that manages player input.
var class<PlayerInput>		InputClass;		// class of my PlayerInput

var bool					bWasPaused;

// LPS: Flags indicating if the player wants to enter/exit the view sharing.
// LPS: Currently not used or implemented
var bool					bWantsEnterViewSharing;
var bool					bWantsExitViewSharing;

event EnterViewSharing();
event ExitViewSharing();

// ***********************************************************************************************
// * BEGIN UBI MODIF
// * ATurcotte (MTL) (13 juin 2001)
// * Purpose : Process Key
// ***********************************************************************************************
event bool CanSaveGame();
event bool CanLoadGame();
event bool CanInteract();


event bool GameFlowSetPause(bool bPause)
{
	// If unpausing game and it was already paused before, let it unpause itself
	// Pause menu fix
	if (bPause)
		bWasPaused = IsGamePaused();

	PauseGame(bPause);
	return bWasPaused;
}

event bool PauseGame(bool bPause, optional bool bPauseAllSounds);
event bool IsGamePaused();

function ResetButtons()
{
	bDuck = 0;
	bDuckHold = 0;
	bFire = 0;
	bAltFire = 0;
}

event PlayerGiven();
event bool KeyEvent(string Key, EInputAction Action, FLOAT Delta, optional int iKey)
{
	if (myHUD != None)
		return myHUD.KeyEvent(Key, Action, Delta);
	return false;
}

event bool CanAddInteract(EInteractObject IntObj)
{
	return false;
}

// multiplayer
event bool CanPerformCloseInteraction()
{
	return false;
}

event EndMissionCoop(bool bMissionComplete, int iFailureType)
{
	return;
}

function UpdateCameraRotation(actor ViewActor);	// handle in EPlayerController

// ***********************************************************************************************
// * END UBI MODIF
// * ATurcotte (MTL) (13 juin 2001)
// ***********************************************************************************************

native function string ConsoleCommand(string Command);
native final function LevelInfo GetEntryLevel();
native(544) final function ResetKeyboard();
native final function SetViewTarget(Actor NewViewTarget);
native event ClientTravel(string URL, ETravelType TravelType, bool bItems);
native(546) final function UpdateURL(string NewOption, string NewValue, bool bSaveDefault);
native final function string GetDefaultURL(string Option);
// Execute a console command in the context of this player, then forward to Actor.ConsoleCommand.
native function CopyToClipboard(string Text);
native function string PasteFromClipboard();

// multiplayer
native(2501) final function PlayerController GetPeerEPC();

/*-----------------------------------------------------------------------------
 Function:      GotoStateSafe

 Description:   To be able to switch state in c++
-----------------------------------------------------------------------------*/
event GotoStateSafe(name State)
{
	GotoState(State);
}

event PostBeginPlay()
{
	Super.PostBeginPlay();
	DesiredFOV = DefaultFOV;
	SetViewTarget(self);  // MUST have a view target!
	if (!bDisableCheat)
	{
		CheatManager = new CheatClass;
	}
	else
	{
		CheatManager = none;
	}
	iErrorMsg = 0;
}

/* InitInputSystem()
Spawn the appropriate class of PlayerInput
Only called for playercontrollers that belong to local players
*/
event InitInputSystem()
{
	PlayerInput = new InputClass;
}

// Possess a pawn
function Possess(Pawn aPawn)
{
	SetRotation(aPawn.Rotation);
	aPawn.PossessedBy(self);
	Pawn = aPawn;
	Pawn.bStasis = false;
	Restart();
}

// unpossessed a pawn (not because pawn was killed)
function UnPossess()
{
	if (Pawn != None)
	{
		SetLocation(Pawn.Location);
		Pawn.UnPossessed();
		if (Viewtarget == Pawn)
			SetViewTarget(self);
	}
	Pawn = None;
}

event Destroyed()
{
	/*if (Pawn != None)
	{
		Pawn.Health = 0;
		Pawn.Died(self, DM_None, Pawn.Location);
	}*/
	Super.Destroyed();
	if (myHud != None)
		myHud.Destroy();
}


// ------------------------------------------------------------------------
// Zooming/FOV change functions

/*function FixFOV()
{
//	FOVAngle = Default.DefaultFOV;
//	DesiredFOV = Default.DefaultFOV;
//	DefaultFOV = Default.DefaultFOV;
}*/

/*function SetFOV(float NewFOV)
{
//	DesiredFOV = NewFOV;
//	FOVAngle = NewFOV;
}*/

/*function ResetFOV()
{
//	DesiredFOV = DefaultFOV;
//	FOVAngle = DefaultFOV;
}*/

/*exec function FOV(float F)
{
//	DefaultFOV = FClamp(F, 1, 170);
//	DesiredFOV = DefaultFOV;
//	SaveConfig();
}*/

/*function HandleWalking()
{
	if (Pawn != None)
		Pawn.SetWalking((bRun != 0) || (bDuck != 0));
}*/

//function SetFOVAngle(float newFOV)
//{
//	FOVAngle = newFOV;
//}

function damageAttitudeTo(pawn Other, float Damage, EDamageType DamageType, optional int PillTag) //UBI MODIF - Additional parameter
{
	if ((Other != None) && (Other != Pawn) && (Damage > 0))
		Enemy = Other;
}

/*exec function RestartLevel()
{
	ClientTravel("?restart", TRAVEL_Relative, false);
}*/

/*exec function LocalTravel(string URL)
{
	ClientTravel(URL, TRAVEL_Relative, true);
}*/

event bool SetPause(BOOL bPause)
{
	return Level.Game.SetPause(bPause, self);
}

exec function Pause()
{
	SetPause(Level.Pauser == None);
}

/*exec function Suicide()
{
	Pawn.KilledBy(None);
}*/

function Restart()
{
	Enemy = None;
	EnterStartState();
	SetViewTarget(Pawn);
	ClientRestart();
}

function EnterStartState();

function ClientRestart()
{
	if (Pawn == None)
	{
		GotoState('WaitingForPawn');
		return;
	}
	Pawn.ClientRestart();
	SetViewTarget(Pawn);
	EnterStartState();
}

event PlayerTick(float DeltaTime)
{
	PlayerInput.PlayerInput(DeltaTime);

	UpdateCameraRotation(ViewTarget);

	PlayerMove(DeltaTime);

	if (CheatManager != none && CheatManager.bInVisitorMode)
		CheatManager.UpdateVisitorMode(DeltaTime);
}

function PlayerMove(float DeltaTime);

event PlayerCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation);

native(547) final function StopRenderWorld(bool b);

// ***********************************************************************************************
// * BEGIN UBI MODIF
// ***********************************************************************************************
/*event PlayerCalcEye(out vector EyeLocation, out rotator EyeRotation)
{
	local vector X, Y, Z;
	EyeRotation = Pawn.GetViewRotation();
	GetAxes(EyeRotation, X, Y, Z);
	EyeLocation = Pawn.Location;
	EyeLocation.Z += Pawn.CollisionHeight * 0.8;
	EyeLocation += X * Pawn.CollisionRadius / 2;
}*/
// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************

defaultproperties
{
    mouseWheelSpeedFactor=1.000000
    mouseWheelFactorEnabled=True
    mouseWheelFactorModifiable=True
    bPassFlowOptimization=True
    bEnableEnvMapping=True
    bEnableLighting=True
    OrthoZoom=40000.000000
    DesiredFOV=75.000000
    DefaultFOV=75.000000
    eFishEyeState=eFishEyeType_None
    _flashBangDuration=15.000000
    _flashBangElapsed=-1.000000
    _flashBangWhitenessScale=1.000000
    CheatClass=Class'Engine.CheatManager'
    InputClass=Class'Engine.PlayerInput'
    FovAngle=85.000000
    bIsPlayer=True
    bTravel=True
    bIgnoreStasis=True
}
