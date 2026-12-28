//=============================================================================
// GameInfo.
//
// The GameInfo defines the game being played: the game rules, scoring, what actors
// are allowed to exist in this game type, and who may enter the game.  While the
// GameInfo class is the public interface, much of this functionality is delegated
// to several classes to allow easy modification of specific game components.  These
// classes include GameInfo.
// A GameInfo actor is instantiated when the level is initialized for gameplay (in
// C++ UGameEngine::LoadMap() ).  The class of this GameInfo actor is determined by
// (in order) either  if specified in the LevelInfo, or the
// DefaultGame entry in the game's .ini file (in the Engine.Engine section), unless
// its a network game in which case the DefaultServerGame entry is used.
//
//=============================================================================
class GameInfo extends Info
	config(SplinterCell3Settings)
	native;

//-----------------------------------------------------------------------------
// Variables.
var   string				  DefaultPlayerClassName;
var PlayerController		PlayerC;

var(Stealth) config 	float	VisFullyThreshold;
var(Stealth) config 	float	VisMostlyThreshold;
var(Stealth) config 	float	VisPartiallyThreshold;
var(Stealth) config 	float	VisBarelyThreshold;
var(Stealth) config 	float	VisSpeedGain;		// divide current player speed by this value and add to base light calculation
var(Stealth) config 	float	VisCrouchMul;			// crouching subtracts this amount from base light calculation

var			 config		bool	UseRumble;
var			 config		bool	NoBlood;
var			 config		bool	bNoRDReact;

// multiplayer
var						bool	bIsHost;
var array<PlayerController>		pPlayerList; //list of pPlayer

//-------------------------------------
// GameInfo components
var class<PlayerController> PlayerControllerClass;	// type of player controller to spawn for players logging in
var string PlayerControllerClassName;

//------------------------------------------------------------------------------
// Engine notifications.

function PreBeginPlay()
{
}

function bool SetPause(BOOL bPause, PlayerController P)
{
	local int i;
	if (bPause)
		Level.Pauser = P;
	else
	{
		for (i = 0; i < pPlayerList.Length; i++)
		{
			if (pPlayerList[i] != None)
				pPlayerList[i].ResetButtons();
		}
		Level.Pauser = None;
	}
	return true;
}

function bool GetPause()
{
	return Level.Pauser != none;
}

//------------------------------------------------------------------------------
// Player start functions

//
// Grab the next option from a string.
//
function bool GrabOption(out string Options, out string Result)
{
	if (Left(Options, 1) == "?")
	{
		// Get result.
		Result = Mid(Options, 1);
		if (InStr(Result, "?") >= 0)
			Result = Left(Result, InStr(Result, "?"));

		// Update options.
		Options = Mid(Options, 1);
		if (InStr(Options, "?") >= 0)
			Options = Mid(Options, InStr(Options, "?"));
		else
			Options = "";

		return true;
	}
	else return false;
}

//
// Break up a key=value pair into its key and value.
//
function GetKeyValue(string Pair, out string Key, out string Value)
{
	if (InStr(Pair, "=") >= 0)
	{
		Key   = Left(Pair, InStr(Pair, "="));
		Value = Mid(Pair, InStr(Pair, "=") + 1);
	}
	else
	{
		Key   = Pair;
		Value = "";
	}
}

//
// Log a player in.
// Fails login if you set the Error string.
// PreLogin is called before Login, but significant game time may pass before
// Login is called, especially if content is downloaded.
//
event PlayerController Login
(
	string Portal,
	string Options,
	out string Error
)
{
	local PlayerController NewPlayer;

	return newPlayer;
}

event Setup(int playerID, PlayerController newPlayer)
{
	log("GameInfo.Setup Error; shouldn't be called directly");
}


//
// Restart a player.
// Only called to restart dead player
//
function RestartPlayer(Controller aPlayer)
{
	local NavigationPoint StartSpot;

	/* re-use startspot */
	StartSpot = aPlayer.StartSpot;
	if (StartSpot == None)
	{
		log(" Player start not found!!!");
		return;
	}

	log("Try to restart dead player");
}

function string GetDefaultPlayerClassName(Controller C)
{
	return DefaultPlayerClassName;
}

/*function SetPlayerDefaults(Pawn PlayerPawn)
{
	PlayerPawn.JumpZ = PlayerPawn.Default.JumpZ;
	PlayerPawn.AirControl = PlayerPawn.Default.AirControl;
}*/

/*function NotifyKilled(Controller Killer, Controller Killed, Pawn KilledPawn)
{
	local Controller C;

	for (C = Level.ControllerList; C != None; C = C.nextController)
		C.NotifyKilled(Killer, Killed, KilledPawn);
}*/

/*function Killed(Controller Killer, Controller Killed, Pawn KilledPawn, EDamageType DamageType)
{
	local String Message, KillerWeapon, OtherWeapon;
	local name logtype;

	NotifyKilled(Killer, Killed, KilledPawn);
}*/

//-------------------------------------------------------------------------------------
// Level gameplay modification.

/* Send a player to a URL.
*/
function SendPlayer(PlayerController aPlayer, string URL)
{
	aPlayer.ClientTravel(URL, TRAVEL_Relative, true);
}

/* Play a teleporting special effect.
*/
function PlayTeleportEffect(actor Incoming, bool bOut, bool bSound)
{
	//Incoming.MakeNoise(1.0);
}

cpptext
{
    virtual AEVariable * GetGameVarObject() { return NULL; }
}

defaultproperties
{
    UseRumble=True
    PlayerControllerClassName="Engine.PlayerController"
}