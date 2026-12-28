//=============================================================================
// EchelonGameInfo.
//
// default game info is normal single player
//
//=============================================================================
class EchelonGameInfo extends GameInfo
	config(SplinterCell3Settings)
	native;



var EchelonLevelInfo    ELevel;
var EPlayerController	pPlayer;
var EPlayerController	pRemotePlayer;
var EVariable		    VarObject;

var	int					NumVisChecks;					// number of visibility checks done in this frame

var() config int HUD_OFFSET_X;      // Offset from left and right side of the screen
var() config int HUD_OFFSET_Y;      // Offset from top and bottom side of the screen
var() config bool bDemoMode;        // Set this variable at true to set the menu in demo mode
var() config bool bNoGore;
var() config bool bNoSamLookAt;
var() config bool b_friendlyFire;   // hurt or not by another player
var() config string DemoMap;        // Map loaded for Demo
var() config string TrainingMap;    // Map loaded for Training
var() config bool m_bEnableFlashlightToAll;//Possible for all NPCs to use flashlight
var() config bool m_bAlwaysPlayHurtAnim;
var() config bool m_bRemoveSpecificAnims;

var			 bool bStartGame;       // true only the first time you go in main menu

//=============================================================================
// Variables used as constants

var()	config	float	m_minInterpolSpeed;
var() 	config	float	m_grabbingDelay;
var() 	config	float	m_blinkDelay;

// Input
var(Input) config	float	m_forwardGentle;
var(Input) config	float	m_forwardFull;
var(Input) config   float   m_moveBackwardThreshold;
var(Input) config	float	m_backwardGentle;
var(Input) config	float	m_backwardFull;
var(Input) config	float	m_rightGentle;
var(Input) config	float	m_rightFull;
var(Input) config	float	m_leftGentle;
var(Input) config	float	m_leftFull;
var(Input) config	float	m_minForce;
var(Input) config	float	m_gentleForce;
var(Input) config	float	m_fullForce;
var(Input) config	float	m_inAirAccel;
var(Input) config	float	m_onGroundAccel;
var(Input) config	float	m_RollSpeed;
var(Input) config	float	m_walkBias;

var(Input) config	float	m_PlayerJoggingThreshold;
var()	   config	float	m_JumpOutSpeed;

// GEO
var(Ledge) config	float	m_LGShimmySpeed;
var(Ledge) config	float	m_LGSpeedThreshold;
var(Ledge) config	float	m_LGMinLength;
var(Ledge) config	float	m_LGMaxGrabbingSpeed;
var(Ledge) config	float	m_LGMinGrabbingSpeed;
var(Ledge) config	float	m_LGMaxGrabbingAngle;
var(Ledge) config	float	m_LGMaxGrabbingDistance;

var(HOH) config	float	m_HOHForwardSpeed;
var(HOH) config	float	m_HOHMinLength;
var(HOH) config	float	m_HOHMaxGrabbingSpeed;
var(HOH) config	float	m_HOHMinGrabbingSpeed;
var(HOH) config	float	m_HOHMaxGrabbingDistance;
var(HOH) config	float	m_HOHFeetUpGap;
var(HOH) config	float	m_HOHFeetUpColHoriOffset;
var(HOH) config	float	m_HOHFeetUpColVertOffset;
var(HOH) config	float	m_HOHFeetUpMoveSpeed;
var(HOH) config	float	m_HOHFeetUpColHeight;

var(Ladder) config	float	m_NLUpwardSpeed;
var(Ladder) config	float	m_NLDownwardSpeed;
var(Ladder) config	float	m_NLStepSize;
var(Ladder) config	float	m_NLSlideDownMaxSpeed;
var(Ladder) config	float	m_NLSlideDownMinSpeed;
var(Ladder) config	float	m_NLSlideDownInertia;
var(Ladder) config	float	m_NLMaxGrabbingAngle;
var(Ladder) config	float	m_NLMaxGrabbingAngleTop;
var(Ladder) config	float	m_NLMaxGrabbingDistance;
var(Ladder) config	float	m_NLMaxGrabbingSpeed;
var(Ladder) config	float	m_NLMinGrabbingSpeed;

var(Pipe) config	float	m_PUpwardSpeed;
var(Pipe) config	float	m_PDownwardSpeed;
var(Pipe) config	float	m_PSlideDownMaxSpeed;
var(Pipe) config	float	m_PSlideDownMinSpeed;
var(Pipe) config	float	m_PSlideDownInertia;
var(Pipe) config	float	m_PMaxGrabbingAngle;
var(Pipe) config	float	m_PMaxGrabbingAngleTop;
var(Pipe) config	float	m_PMaxGrabbingDistance;
var(Pipe) config	float	m_PMaxGrabbingSpeed;
var(Pipe) config	float	m_PMinGrabbingSpeed;

var(ZipLine) config	float	m_ZLSlideDownMaxSpeed;
var(ZipLine) config	float	m_ZLSlideDownMinSpeed;
var(ZipLine) config	float	m_ZLSlideDownInertia;
var(ZipLine) config	float	m_ZLMaxGrabbingDistance;
var(ZipLine) config	float	m_ZLMaxGrabbingSpeed;
var(ZipLine) config	float	m_ZLMinGrabbingSpeed;

var(Fence) config	float	m_FMaxGrabbingSpeed;
var(Fence) config	float	m_FMinGrabbingSpeed;

var(DamageHeight) config float MinBeforeDamage;
var(DamageHeight) config float MaxBeforeDeath;
var(DamageHeight) config float NPCCushionDivider;

// multiplayer
var	bool	matchStarted;

//=============================================================================

//----------------------------------------[FSchelling - 15 June 2001]-----
function PostBeginPlay()
{
	local class<EVariable> VarObjectClassName;

	Super.PostBeginPlay();

	//load the the specific variable class
	VarObjectClassName = class<EVariable>(DynamicLoadObject("EchelonPattern.VGame", class'Class'));

	if (VarObjectClassName != None)
	{
		//spawn variable class
		VarObject = spawn(VarObjectClassName, self);

		//log("Variable class for the game spawned: " $ VarObject);
	}

	// set EchelonLevelInfo reference
	ELevel = EchelonLevelInfo(Level);

	if (ELevel == none)
		log("ECHELON LEVEL INFO COULD NOT BE SET");
	else
	{
		b_friendlyFire = ELevel.m_bFriendlyFire; // Game option
		log("FRIENDLYFIRE : " @ b_friendlyFire);
	}

}

//------------------------------------------------------------------------
//
// Description
//		Spawns and logs in the Player Controller.
//		Since this is an Echelon Game, we make sure the controller casts
//		to an EPlayerController and store it for easy access.
//
//------------------------------------------------------------------------
event PlayerController Login(string Portal,
							 string Options,
							 out string Error)
{
	local PlayerController NewPlayer;
	local bool localPlayer, camView, multi;
	local rotator flatRot;

	localPlayer = bool(ParseOption(Options, "Local"));
	multi	= bool(ParseOption(Options, "Multi"));
	camView = bool(ParseOption(Options, "USECAMPOS"));

	/* pPlayer, pRemotePlayer, playerC are
		now set during GameEngine initialization */
	if (!multi)
		PlayerControllerClassName = "Echelon.EPlayerController";
	else
		PlayerControllerClassName = "Echelon.ECoopPlayerController";

	SpawnNewPlayerController(Portal, Options, NewPlayer);

	if (EPlayerController(NewPlayer) == none)
		Log("Error creating EPlayerController");
	else
	{
		EPlayerController(NewPlayer).bRemote = !localPlayer;
	}

	if (camView)
	{
		NewPlayer.CheatManager.Ghost();
		NewPlayer.SetLocation(Level.CameraLocationDynamic);
		NewPlayer.Pawn.SetLocation(Level.CameraLocationDynamic);
		NewPlayer.SetRotation(Level.CameraRotationDynamic);
		flatRot.Yaw = Level.CameraRotationDynamic.Yaw;
		NewPlayer.Pawn.SetRotation(flatRot);
	}

	return NewPlayer;
}

//------------------------------------------------------------------------
//
// Description
//		PlayerController list and property setup
//
//------------------------------------------------------------------------
event Setup(int playerID, PlayerController newPlayer)
{
	/* Note. pPlayerList handled in UnGame.cpp
		following code --> legacy stuff only */

	switch (playerID)
	{

		case 0:
			log("EchelonGameInfo.Setup Local Player");
			pPlayer = EPlayerController(newPlayer);
			PlayerC = newPlayer;
			break;
		case 1:
			log("EchelonGameInfo.Setup Remote Player");
			pRemotePlayer = EPlayerController(newPlayer);
			break;
		default:
			log("EchelonGameInfo.Setup Error : Invalid playerID; More than 2 players!");
	}
}

//==========================================================================
//	From Engine.GameInfo
//==========================================================================

function SpawnNewPlayerController(string Portal, string Options, out PlayerController NewPlayerC)
{

	local NavigationPoint	StartSpot;
	local class<Pawn>		DesiredPawnClass;
	local string			InClass;
	local int				i;
	local int				teamID;
	local int				playerID;

	teamID	 = int(ParseOption(Options, "team"));
	playerID = int(ParseOption(Options, "PlayerID"));

	// Find a start spot.
	StartSpot = FindPlayerStart(None, playerID, Portal);

	if (StartSpot == None)
	{
		NewPlayerC = none;
	}
	//else
	//	Log("StartSpot found :" $ StartSpot.Location.X $ "," $ StartSpot.Location.Y $ "," $ StartSpot.Location.Z $ "");


	if (PlayerControllerClass == None)
		PlayerControllerClass = class<PlayerController>(DynamicLoadObject(PlayerControllerClassName, class'Class'));

	if (StartSpot.StartMesh != none)
		EchelonLevelInfo(Level).SamMesh = StartSpot.StartMesh;

	//normalize the rotation to avoid glitches in humanik
	NewPlayerC = spawn(PlayerControllerClass, , , StartSpot.Location, Normalize(StartSpot.Rotation));

	// Handle spawn failure.
	if (NewPlayerC == None)
	{
		log("Couldn't spawn player controller of class " $ PlayerControllerClass);
		NewPlayerC = None;;
	}

	NewPlayerC.StartSpot = StartSpot;

	InClass = ParseOption(Options, "Class");
	if (InClass != "")
	{
		DesiredPawnClass = class<Pawn>(DynamicLoadObject(InClass, class'Class'));
		if (DesiredPawnClass != None)
			NewPlayerC.PawnClass = DesiredPawnClass;
	}

	if (NewPlayerC.bRemote)
		NewPlayerC.Pawn.bRemote = true;

	// start match, or let player enter, immediately
	if (matchStarted == false)
	{
		StartMatch();
		matchStarted = true;
	}
	else
		RestartPlayer(NewPlayerC);	// Only restart this player, no call to StartMatch()

	if (StartSpot != None &&
		StartSpot.startCrouched &&
		NewPlayerC != None &&
		NewPlayerC.Pawn != None)
	{
		NewPlayerC.Pawn.bWantsToCrouch = true;
		NewPlayerC.Pawn.Crouch(false);
		EPawn(NewPlayerC.Pawn).ForceWaitingPose(PHYS_Walking, true, -1, -1, -1);
	}

	AddPlayerInZones(NewPlayerC.Pawn, StartSpot);

	//log("Match Started");
}

function NavigationPoint FindPlayerStart(Controller Player, optional byte playerID, optional string incomingName)
{
	local EchelonPlayerStart N, playerStart;

	// always pick StartSpot at start of match
	if ((Player != None) && (Player.StartSpot != None))
	{
		return Player.StartSpot;
	}

	playerStart = None;
	for (N = EchelonPlayerStart(Level.PlayerStartList); N != None; N = EchelonPlayerStart(N.NextNavigationPoint))
	{
		if (N.bInUse) continue;

		if (N.spotID == playerID)
		{
			playerStart = N;
			break;
		}
	}

	if (playerStart == None)
		log("Error - NO PLAYERSTART");
	else
	{
		playerStart.bInUse = true;
	}

	return playerStart;
}

//
// Restart a player.
//
function RestartPlayer(Controller aPlayer)
{
	local EchelonPlayerStart StartSpot;
	local bool foundStart;
	local int i;
	local class<Pawn> DefaultPlayerClass;

	StartSpot = EchelonPlayerStart(FindPlayerStart(aPlayer, 255));
	if (StartSpot == None)
		return;
	//else
	//	Log("StartSpot :" $ StartSpot.Location.X $ "," $ StartSpot.Location.Y $ "," $ StartSpot.Location.Z $ "");

	//normalize the rotation to avoid glitches in humanik
	if (aPlayer.PawnClass != None)
		aPlayer.Pawn = Spawn(aPlayer.PawnClass, , , StartSpot.Location, Normalize(StartSpot.Rotation));

	if (aPlayer.Pawn == None)
	{
		DefaultPlayerClass = class<Pawn>(DynamicLoadObject(GetDefaultPlayerClassName(aPlayer), class'Class'));
		//normalize the rotation to avoid glitches in humanik
		aPlayer.Pawn = Spawn(DefaultPlayerClass, , , StartSpot.Location, Normalize(StartSpot.Rotation));
	}
	if (aPlayer.Pawn == None)
	{
		log("Couldn't spawn player of type " $ aPlayer.PawnClass $ " at " $ StartSpot);
		aPlayer.GotoState('Dead');
		return;
	}

	// terrible patch... should never change!
	if (StartSpot.spotID == 2)
	{
		aPlayer.Pawn.Skins[0] = SCX_basic_material(DynamicLoadObject("Coop_Heros.COOP_Player2_Goggles", class'SCX_basic_material'));
		aPlayer.Pawn.Skins[1] = SCX_glow_material(DynamicLoadObject("Coop_Heros.COOP_Player2_BGlow", class'SCX_glow_material'));
		aPlayer.Pawn.Skins[2] = SCX_basic_material(DynamicLoadObject("Coop_Heros.COOP_Player2_Body", class'SCX_basic_material'));
		aPlayer.Pawn.Skins[3] = SCX_basic_material(DynamicLoadObject("Coop_Heros.COOP_Player2_Body", class'SCX_basic_material'));
		aPlayer.Pawn.Skins[4] = SCX_basic_material(DynamicLoadObject("Coop_Heros.COOP_Player2_Body", class'SCX_basic_material'));
		aPlayer.Pawn.Skins[5] = SCX_basic_material(DynamicLoadObject("Coop_Heros.COOP_Player2_Face", class'SCX_basic_material'));
		aPlayer.Pawn.Skins[6] = SCX_basic_material(DynamicLoadObject("Coop_Heros.COOP_Player2_Body", class'SCX_basic_material'));
		aPlayer.Pawn.Skins[7] = SCX_basic_material(DynamicLoadObject("Coop_Heros.COOP_Player2_Body", class'SCX_basic_material'));
		aPlayer.Pawn.Skins[8] = SCX_basic_material(DynamicLoadObject("Coop_Heros.COOP_Player2_Body", class'SCX_basic_material'));
		aPlayer.Pawn.Skins[9] = SCX_basic_material(DynamicLoadObject("Coop_Heros.COOP_Player2_eyes", class'SCX_basic_material'));
		aPlayer.Pawn.Skins[10] = SCX_glow_material(DynamicLoadObject("Coop_Heros.COOP_Player2_RGlow", class'SCX_glow_material'));
	}

	aPlayer.Possess(aPlayer.Pawn);
	aPlayer.PawnClass = aPlayer.Pawn.Class;

	PlayTeleportEffect(aPlayer, true, true);

	TriggerEvent(StartSpot.Event, StartSpot, aPlayer.Pawn);
}

/* StartMatch()
Start the game - inform all actors that the match is starting, and spawn player pawns
*/
function StartMatch()
{
	local Controller P;
	local Actor A;

	// start human players first
	for (P = Level.ControllerList; P != None; P = P.nextController)
		if (P.IsA('PlayerController') && (P.Pawn == None))
		{
			RestartPlayer(P);
		}

	// start AI players
	for (P = Level.ControllerList; P != None; P = P.nextController)
		if (P.bIsPlayer && !P.IsA('PlayerController'))
			RestartPlayer(P);
}

/* ParseOption()
 Find an option in the options string and return it.
*/
function string ParseOption(string Options, string InKey)
{
	local string Pair, Key, Value;
	while (GrabOption(Options, Pair))
	{
		GetKeyValue(Pair, Key, Value);
		if (Key ~= InKey)
			return Value;
	}
	return "";
}

function int GetIntOption(string Options, string ParseString, int CurrentValue)
{
	local string InOpt;

	InOpt = ParseOption(Options, ParseString);
	if (InOpt != "")
	{
		log(ParseString @ InOpt);
		return int(InOpt);
	}
	return CurrentValue;
}


//==========================================================================

native(2345) final function string GetStringBinding(EchelonEnums.eKEY_BIND Key);
native(2346) final function EchelonEnums.eKEY_BIND GetKeyBinding(string Key);
native(2347) final function AddPlayerInZones(Pawn Player, NavigationPoint StartPoint);

cpptext
{
	UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
    virtual AEVariable * GetGameVarObject() { return VarObject; }
	static eKEY_BIND GetKeyBinding(const TCHAR* Key);
	static FString GetStringBinding(eKEY_BIND Key);
}

defaultproperties
{
    bStartGame=True
    PlayerControllerClassName="Echelon.EPlayerController"
}