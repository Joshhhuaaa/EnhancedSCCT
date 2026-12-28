//=============================================================================
// LevelInfo contains information about the current level. There should
// be one per level and it should be actor 0. UnrealEd creates each level's
// LevelInfo automatically so you should never have to place one
// manually.
//
// The ZoneInfo properties in the LevelInfo are used to define
// the properties of all zones which don't themselves have ZoneInfo.
//=============================================================================
class LevelInfo extends ZoneInfo
	hideCategories(DL, Weather, Wind)
	native;

// Textures.
#exec Texture Import File=Textures\WhiteSquareTexture.pcx NOCONSOLE
#exec Texture Import File=Textures\S_Vertex.tga Name=LargeVertex NOCONSOLE
#exec Texture Import File=Textures\sniper_alpha.dds Name=SniperAlpha Mips=Off

#exec Texture Import File=Textures\heat_and_attenuation_2dA.tga Mips=Off MASKED=1 UCLAMPMODE=CLAMP VCLAMPMODE=CLAMP

#exec Texture Import File=Textures\Omni_Atten_1D.tga Mips=Off UCLAMPMODE=BORDER VCLAMPMODE=BORDER BORDERCOLOR=4294967295
#exec Texture Import File=Textures\Omni_Atten_2D.dds Mips=Off UCLAMPMODE=BORDER VCLAMPMODE=BORDER BORDERCOLOR=4294967295

#exec Texture Import File=Textures\gr_target.dds Mips=On UCLAMPMODE=CLAMP VCLAMPMODE=CLAMP

var texture pProjTexture;
var texture pThrowTexture;

var texture pSniperAlphaTexture;

struct AudioSaveData
{
	var Array<Sound>	CurrentAmbients;
	var Array<Actor> AmbientPlayers;
	var EReverbType	CurrentReverb;
	var Array<Actor> ConvOwners;
	var Array<byte>	ConvTypes;
	var Array<int>	ConvPriorities;
	var Array<Actor> SndPlayers;
	var Array<Sound> SavedSounds;
};

var AudioSaveData AudioData;

// Only used to keep a reference on UMeshAnimation during savegame
var Array<MeshAnimation> UsedMeshAnimation;


var Array<MeshAnimation> PlayerAnims;

// Current time.
var           float	TimeSeconds;   // Time in seconds since level began play.
var transient int   Year;          // Year.
var transient int   Month;         // Month.
var transient int   Day;           // Day of month.
var transient int   DayOfWeek;     // Day of week.
var transient int   Hour;          // Hour.
var transient int   Minute;        // Minute.
var transient int   Second;        // Second.
var transient int   Millisecond;   // Millisecond.


enum EMISSIONDIFFICULTY
{
	EMISSIONDIFFICULTY_NONE,
	EMISSIONDIFFICULTY_EASY,
	EMISSIONDIFFICULTY_NORMAL,
	EMISSIONDIFFICULTY_HARD,
	EMISSIONDIFFICULTY_ELITE,       // Joshua - Solo Elite, Expert with a reduced loadout and no ammo
};
enum EMISSIONMODE
{
	EMISSIONMODE_NONE,
	EMISSIONMODE_STORY,            // Story game
	EMISSIONMODE_MISSION,          // Mission (free)
	EMISSIONMODE_SILENT,           // Silent assassin
};

var EMISSIONDIFFICULTY	m_eMissionDifficulty;
var EMISSIONMODE        m_eMissionMode;
var bool                m_bFriendlyFire;

//-----------------------------------------------------------------------------
// Text info about level.

var() localized string Title;
var()           string Author;		    // Who built it.
var() localized string LevelEnterText;  // Message to tell players when they enter.
var()           string LocalizedPkg;    // Package to look in for localizations.
var transient PlayerController Pauser;          // If paused, name of person pausing the game.
var				LevelSummary Summary;
var				string VisibleGroups;		    // List of the group names which were checked when the level was last saved
//-----------------------------------------------------------------------------
// Flags affecting the level.

enum eLevelSpecs
{
	LSPECS_NORMAL,
	LSPECS_TRAINING
};
var() eLevelSpecs  	 LevelSpecs;	 //if it's a training level, some actions won't be available, like CTE, knife use

var() bool           bLonePlayer;     // No multiplayer coordination, i.e. for entranceways.
var bool             bBegunPlay;      // Whether gameplay has begun.
var bool             bPlayersOnly;    // Only update players.
var bool			 bDropDetail;	  // frame rate is below DesiredFrameRate, so drop high detail actors
var bool			 bAggressiveLOD;  // frame rate is well below DesiredFrameRate, so make LOD more aggressive
var bool             bStartup;        // Starting gameplay.
var bool			bPlayCinematic; //Do we play the cinematic //UBI MODIF adesjardins (25 juillet 2003)
var(CamRock) bool	bCameraRocking; // when on a boat...
var(CamRock) float	speedPitch;
var(CamRock) float	speedYaw;
var(CamRock) float	speedRoll;
var(CamRock) float	strengthPitch;
var(CamRock) float	strengthYaw;
var(CamRock) float	strengthRoll;

var int				PlayCinematicNumber; //which cinematic we want to play //UBI MODIF adesjardins (31 juillet 2003)

//-----------------------------------------------------------------------------
// DL
var(LevelDL) editinline  Streamer streamer;

//-----------------------------------------------------------------------------
// Legend - used for saving the viewport camera positions
var() vector  CameraLocationDynamic;
var() vector  CameraLocationTop;
var() vector  CameraLocationFront;
var() vector  CameraLocationSide;
var() rotator CameraRotationDynamic;

//-----------------------------------------------------------------------------
// Miscellaneous information.
var() bool	IndependantSkyFog;
var() float Brightness;
var texture DefaultTexture;
var texture BrushDefaultTexture;

var texture FallBackTextures[24]; // number of EFallBackTex
struct native sSurfaceDecalInfo
{
	var ESurfaceType	surfType;
	var Texture		decalTexture;
};
struct native DecalTemplate
{
	var DecalTextureCollection	decalTextures;
	var float		TextureUScale;
	var float		TextureVScale;
};
var array<DecalTemplate>	DecalTemplates;// number of Template

var texture WhiteSquareTexture;
var texture LargeVertex;
var transient enum ELevelAction
{
	LEVACT_None,
	LEVACT_Loading,
	LEVACT_Saving,
	LEVACT_Connecting,
	LEVACT_Precaching
} LevelAction;

struct native sFishEyeInfo
{
	var Texture	feTexture;
	var Texture	feTextureXbox;
	var float feScale;
};
var array<sFishEyeInfo>		FishEyeInfos;

//-----------------------------------------------------------------------------
// Renderer Management.
var() bool bNeverPrecache;
var	array<ProceduralTexture>	visibleProceduralTextures;
//-----------------------------------------------------------------------------
// Networking.

var string ComputerName;  // Machine's name according to the OS.
var string EngineVersion; // Engine version.
var string MinNetVersion; // Min engine version that is net compatible.
var(Multiplayer)			bool					bMultiplayerMap;
var bool			 stepOneFrame;
var bool			 bForceZoneStreaming;

//-----------------------------------------------------------------------------
// Gameplay rules

var GameInfo Game;

var const PlayerStart PlayerStartList;
var const GlobalInteractionManager GIM;

//-----------------------------------------------------------------------------
// Navigation point and Pawn lists (chained using nextNavigationPoint and nextPawn).

var const notextexport NavigationPoint NavigationPointList;	/* TODO - remove */
var const Controller ControllerList;

var array<Actor> NavObstacles;
var array<NavMeshActor> NavMeshs;
var array<Object> AIObj;
var array<PhysicsVolume> Rooms;

var const NavigationPoint ValidAttackPoints[10];
var const NavigationPoint ValidCoverPoints[30];

var       NavigationPoint CurrentAttackPoint;
var		  Controller	  CurrentController;	//used for visibility purpose


var array<EInfoPoint> InfoPoints;

var() notextexport	array<int>	BoneMirrorsNPC;
var() notextexport	array<int>	BoneMirrorsPlayer;

var	notextexport	array<PhysicsVolume> waterVolumes; // filled at startup

//Cinematic
struct native sCinematic
{
	var() Name							ID;
	var() editinline array<ECinInfo>	Info;
};
var(Cin) editinline CinData array<sCinematic>	Cinematics;

//////////////////////////////////AI//////////////////////////////////////////
//Patterns
struct native PatternInfo
{
	var() name 			P_Id;					//Name Tag of the pattern
	var() class<Actor>	P_Class;				//Class of the pattern
	var() bool			bNoStop;				//The pattern will not be stopped because of extern events
	var   Actor 		ScriptedPattern;
};

//Patrol
struct native sPatrol
{
	var() Name							ID;
	var() bool							bCircular;
	var() editinline array<EPatrolInfo>	Info;
	var() bool		bWalkBackward;			// Move backward when Patrolling
	var() Name		WaitAnim;				// Anim to play replace AWait
	var() Name		WalkAnim;				// Anim to play when Patrolling
	var() float		WalkSpeed;				// Walk Anim speed cm/s
};
var(AI)(Patrol) editinline array<sPatrol>	Patrols;
var(AI)                    bool             bBaseAlertPropagates;

//Dynamic Events
struct native sDynLin
{
	var Actor	DynActor;
	var Vector	SourceLoc;
	var Vector	TargetLoc;
	var Rotator SourceRot;
	var	Rotator	TargetRot;
	var float	CurrentDelta;
	var float	TargetDelta;
};

var array<sDynLin>	DynLinear;
var array<sDynamicEvent> DynamicEvents;

var int		DynamicEventIdx;
var bool	bAddTriToEnable;
var bool	bAddTriToDisable;
var bool	bAddTriToSetJump;
var bool	bAddTriToSetCrouch;
var bool	bAddRemoveTriInfo;
var bool	bShowTriDynEvent;	//Show on the navmesh triangles affected by the current dynamic event

//AI Zones
var array<EAIZone>	EAIZones;
var EAIZone			CurrentSelectedEAIZone;
var int				CurrentAlertLevel;
var EInfoPoint		CurrentSelectedMemberGuardPoint;

var	array<EAIVolume>	SpecialSearchVolume;	//List of volume we want to check for Special Search
var array<EAIVolume>	SwitchLightVolume;

var bool	bAIEditingMode;




var bool	bAlarmSystemIsDisable;
//////////////////////////////////////////////////////////////////////////////

var() bool		DownloadedMap;
var() bool		bIsStartMenu;     // the map is the start menu

var const float	m_dT;
var EVariable	VarObject;
var Actor		ChangedActorsList;		// keep track of 'changed' actors within a map - AI will use this to notice dead bodies, broken machinery, etc.

var(SoundSpec) string	SoundMapName;		   //Name of the sound map associated to this level
var(SoundSpec) bool	UseDefaultSoundMap;	   //The default sound map as the same name as the level
var							Sound	FenceSound;

//////////////////////////////////////////////////////////////////////////
// Begin of Variable for Whether status changes.
//var transient byte LastWeatherStatus;
//var transient byte NextWeatherStatus;
//var transient byte NewWeatherStatus;
//var transient byte bWeatherPaused;
//var	transient byte bUseTransitionWeather;
//var transient byte bWillChangeWeather;
//var transient float WeatherPuasedTime;
//var	transient float LastWeatherStatusTime;
//var transient float NextWeatherStatusTime;
//var transient float NewWeatherProgressTime;
//var transient float keepTimeSeconds;
var(WeatherInfo) bool bForceMaterialState;
var(WeatherInfo) EMaterialState ForceMaterialState;
var(WeatherInfo) editinline Weather weather;
//////////////////////////////////////////////////////////////////////////

// Recorded shader state (boolean constants)
var array<int> BM_ShaderBools;

// Rendering tweakables
var(Graphics)(NightVision) transient Color NV_ColorTint;
var(Graphics)(NightVision) transient byte  NV_AutoGlowStart;
var(Graphics)(NightVision) transient Color NV_AutoGlowColor;
var(Graphics)(NightVision) transient Color NV_AmbientBoost;
var(Graphics)(NightVision) transient float NV_GlowBoost;
var(Graphics)(NightVision) transient Color NV_ColorBrightness;
var(Graphics)(NightVision) transient float NV_NoiseStrength;
var(Graphics)(NightVision) transient float NV_FogBrightnessFactor;

var(Graphics)(SM3Shadows) transient float SM3S_DepthRadius;
var(Graphics)(SM3Shadows) transient float SM3S_DiskRadius;
var(Graphics)(SM3Shadows) transient float SM3S_DiskDepthScale;
var(Graphics)(SM3Shadows) transient float SM3S_DiskDepthBias;
var(Graphics)(SM3Shadows) transient float SM3S_BlendDepthScale;
var(Graphics)(SM3Shadows) transient float SM3S_BlendDepthBias;
var(Graphics)(SM3Shadows) transient float SM3S_NoiseStrength;

var(Graphics)(HDR) transient float HDR_GlowStart;

var(Graphics)(Tonemapping) transient float TM_0_AdaptationTime;
var(Graphics)(Tonemapping) transient float TM_1_GlowStrength;
var(Graphics)(Tonemapping) transient byte  TM_2_GlowStart;
var(Graphics)(Tonemapping) transient float TM_3_DarkScale;
var(Graphics)(Tonemapping) transient float TM_4_NormalScale;
var(Graphics)(Tonemapping) transient float TM_5_BrightScale;
var(Graphics)(Tonemapping) transient float TM_6_DarkEnd;
var(Graphics)(Tonemapping) transient float TM_7_NormalStart;
var(Graphics)(Tonemapping) transient float TM_8_NormalEnd;
var(Graphics)(Tonemapping) transient float TM_9_BrightStart;
var(Graphics)(Tonemapping) transient float TM_A_BrightnessMax;
var(Graphics)(Tonemapping) transient float TM_B_BrightnessMin;
var(Graphics)(Tonemapping) transient float TM_C_InitialScale;

var(Graphics)(Tonemapping_NV) transient float TM_NV_0_AdaptationTime;
var(Graphics)(Tonemapping_NV) transient float TM_NV_1_GlowStrength;
var(Graphics)(Tonemapping_NV) transient byte  TM_NV_2_GlowStart;
var(Graphics)(Tonemapping_NV) transient float TM_NV_3_DarkScale;
var(Graphics)(Tonemapping_NV) transient float TM_NV_4_NormalScale;
var(Graphics)(Tonemapping_NV) transient float TM_NV_5_BrightScale;
var(Graphics)(Tonemapping_NV) transient float TM_NV_6_DarkEnd;
var(Graphics)(Tonemapping_NV) transient float TM_NV_7_NormalStart;
var(Graphics)(Tonemapping_NV) transient float TM_NV_8_NormalEnd;
var(Graphics)(Tonemapping_NV) transient float TM_NV_9_BrightStart;
var(Graphics)(Tonemapping_NV) transient float TM_NV_A_BrightnessMax;
var(Graphics)(Tonemapping_NV) transient float TM_NV_B_BrightnessMin;
var(Graphics)(Tonemapping_NV) transient float TM_NV_C_InitialScale;

var(Graphics)(ThermalVision) float fThermalFar;
var(Graphics)(ThermalVision) float fThermalNear;

var(Graphics)(EEV) SCX_eev_material EEV_Active;
var(Graphics)(EEV) SCX_eev_material EEV_Inactive;
var(Graphics)(EEV) SCX_eev_material EEV_Malfunctioning;
var(Graphics)(EEV) Color EEV_NoiseColor;
var(Graphics)(EEV) float EEV_DistortionStrength;
var(Graphics)(EEV) float EEV_DistortionTexScale;
var(Graphics)(EEV) float EEV_GlowWeights[4];

var(Graphics)(CharacterLighting) byte CL_Brightness;
var(Graphics)(CharacterLighting) byte CL_Hue;
var(Graphics)(CharacterLighting) byte CL_Saturation;
var(Graphics)(CharacterLighting) float CL_Radius;
var(Graphics)(CharacterLighting) float CL_Height;

var(Graphics)(Skybox) float SkyScale;

var(Graphics)(RegularVision) Color RV_NoiseColor;

// GameStats tools
native(1382) final function AddTotals(EGameStatType Type, float delta);

// AI
native(1383) final function NotifyNPCofNavMeshChanges(ENavMesh aNavMesh);
native(1541) final function SendPatternEvent(name PatternID, name JumpLabel, optional Controller PlayerControllerInstigator);
native(1384) final function TriggerDynamicEvent(name DynamicEventName, optional bool bOnDestroy);
native(1385) final function RumbleShake(float duration, float Strenth, float Buildup);
native(1386) final function RumbleVibrate(float duration, float Strenth, float Buildup);
native(1387) final function RemoveFromAllUsersAcknowledgeList(actor exChangedActor);

// multiplayer
native(2520) final function bool HeadsetPresent();

//-----------------------------------------------------------------------------
// Functions.

//
// Return the URL of this level on the local machine.
//
native function string GetLocalURL();

//
// Return the URL of this level, which may possibly
// exist on a remote machine.
//
native function string GetAddressURL();

//
// ensure the DefaultPhysicsVolume class is loaded.
//
function ThisIsNeverExecuted()
{
	local DefaultPhysicsVolume P;
	P = None;
}


//----------------------------------------[David Kalina - 3 Jul 2001]-----
//
// Description
//		Adds a changed actor to the ChangedActorsList.
//		Simple interface so any actor can add itself.
//		TODO:  Check for duplication?
//
// Input
//		changedActor :
//		type :
//
//------------------------------------------------------------------------
function AddChange(Actor changedActor, AIEventType Type)
{
	changedActor.ChangeType = Type;
	changedActor.AddChangedActor();
}


//---------------------------------------[David Kalina - 10 Oct 2001]-----
//
// Description
//		Remove an actor specified from the Changed Actors list.
//
//------------------------------------------------------------------------
function AddInfoPoint(EInfoPoint Info)
{
	InfoPoints[InfoPoints.Length] = Info;
}

function RemoveFromObstacleList(Actor A)
{
	local int i;

	for (i = 0; i < NavObstacles.Length; i++)
	{
		if (NavObstacles[i] == A)
		{
			NavObstacles.Remove(i, 1);
		}
	}
}

//---------------------------------------------------[Frederic Blais]-----
//
//
//------------------------------------------------------------------------
event PostBeginPlay()
{
	local string			ClassName, temp;
	local class<EVariable>	VarObjectClassName;
	local class<ELevelInfo>	ELevInfClassName;
	local int i;
	local PhysicsVolume PV;

	Super.PostBeginPlay();


	//check the level name
	temp = GetCurrentMapName();


	if (InStr(temp, ".") > 0)
	{
		temp = Left(temp, InStr(temp, "."));
	}

	if (UseDefaultSoundMap)
		SoundMapName = temp;

	ClassName = "EchelonPattern.V" $ temp;

	//load the the specific variable class
	VarObjectClassName = class<EVariable>(DynamicLoadObject(ClassName, class'Class'));

	// Joshua - Custom map support to have their own EchelonPattern_<MapName> package
	if (VarObjectClassName == None)
		VarObjectClassName = class<EVariable>(DynamicLoadObject("EchelonPattern_" $ temp $ ".V" $ temp, class'Class'));

	//log("Variable ClassName : " $ ClassName);

	//spawn variable class
	if (VarObjectClassName != None)
		VarObject = spawn(VarObjectClassName, self);
//	else
//		Log(self $ " Variable class for the level could not be spawned");

	// keep a list of all watervolumes
	foreach AllActors(class'PhysicsVolume', PV)
		if (PV.bWaterVolume)
			waterVolumes[waterVolumes.Length] = PV;
}

event AISetPlayerAsEnemy(PlayerController enemyController);

event PlayOneShot(Sound sound, Actor Act);
function PlayOnFourSpeakers(Sound S1, Sound S2, Sound S3, Sound S4);

function ZeroStats();

cpptext
{
	// Constructors.
	ALevelInfo();

	// AActor interface.
	void CheckForErrors();

	// Level functions
	void SetZone( UBOOL bTest, UBOOL bForceRefresh );
	void ComputeAttackPoint();
	void ComputeNPCVisibility();
	APhysicsVolume* GetDefaultPhysicsVolume();
	void RefillEAIZones();
	void SwitchToGenericNPC(AActor* OldNPC, AActor* NewNPC);

    void ForceMaterState();
	//void SetMaterialWeather(EWeatherMaterial NewWeatherStatus, float ChangedToNewStatusSeconds);
	//void UpdateRainStatus(void);
	void AddVisibleProceduralTexture(UProceduralTexture* Texture);

	void PostEditChange();
	void DeleteAIObj(UObject* Ref);

	virtual void VerifyOccData(){};

#ifndef RETAIL
	FBox& GetDecalBox() { static FBox DebugDecalBox; return DebugDecalBox; }
	FFrustum& GetDecalFrustum() { static FFrustum DebugDecalFrustum; return DebugDecalFrustum; }
#endif // RETAIL
	//AI
	virtual UBOOL	IsADynamicEventAffectedActor(AActor* Actor,FsAffectedActor** anAffectedActor);
	virtual void	RemoveSubNavMeshReferences(ANavMeshActor* NavMeshActor, FName SubNavMeshID);
	virtual UBOOL	IsMyAIZoneDisabled(APawn* NPC);
	virtual void	sendPatternEvent( FName &PatternID , FName &JumpLabel , AController* PlayerController=NULL){};
	virtual void	NotifyNPCofNavMeshChanges(class UENavMesh *aNavMesh){};
	virtual void	TriggerDynamicEvent(FName &DynamicEventName, UBOOL bOnDestroy=false);
	virtual void	GetPatternsArray(TArray<FPatternInfo> **pPatterns){};
	virtual UBOOL	GetPatternID(INT &PatternIdx, FName &PatternID){return false;};
	UBOOL			Tick( FLOAT DeltaTime, enum ELevelTick TickType );
	virtual void	PostLoad();
	void			RumbleShake(FLOAT duration, FLOAT Strength, FLOAT Buildup);
	void			RumbleVibrate(FLOAT duration, FLOAT Strength, FLOAT Buildup);
	virtual void	RemoveFromAllUsersAcknowledgeList(AActor* exChangedActor){};

#ifdef GAMESTATS
	void AddTotals(EGameStatType Type, FLOAT delta);
#endif
	virtual void AddPlayerStats(eMMStatAction action, AActor *reference){};

	virtual void GetPatternDebugInfo(FString& strPatternDebugInfo, INT iPatternIndex){};
	UC_INLINE const FDecalTemplate& GetDecalTemplate(DWORD Type) const { return DecalTemplates(Type); }

	// DL
	UBOOL UseStreaming()            { return (UseTextureStreaming() || UseStaticMeshStreaming()); }
	UBOOL UseTextureStreaming();
	UBOOL UseStaticMeshStreaming();
	virtual void DistantRumble(const FVector Loc, FLOAT MaxDist, FLOAT VibrateStrength, FLOAT ShakeStrength){}
	UBOOL HeadsetPresent();
}

defaultproperties
{
    pThrowTexture=Texture'Engine.gr_target'
    pSniperAlphaTexture=Texture'Engine.SniperAlpha'
    m_eMissionDifficulty=EMISSIONDIFFICULTY_EASY
    m_eMissionMode=EMISSIONMODE_MISSION
    m_bFriendlyFire=True
    Title="Untitled"
    VisibleGroups="None"
    speedPitch=0.100000
    speedYaw=0.200000
    speedRoll=0.300000
    strengthPitch=600.000000
    strengthYaw=700.000000
    strengthRoll=500.000000
    Brightness=1.000000
    DefaultTexture=Texture'Engine.DefaultTexture'
    WhiteSquareTexture=Texture'Engine.WhiteSquareTexture'
    LargeVertex=Texture'Engine.LargeVertex'
    BoneMirrorsNPC(1)=1
    BoneMirrorsNPC(2)=2
    BoneMirrorsNPC(3)=3
    BoneMirrorsNPC(4)=4
    BoneMirrorsNPC(5)=5
    BoneMirrorsNPC(6)=6
    BoneMirrorsNPC(7)=-1
    BoneMirrorsNPC(8)=-1
    BoneMirrorsNPC(9)=-1
    BoneMirrorsNPC(10)=-1
    BoneMirrorsNPC(11)=-1
    BoneMirrorsNPC(12)=-1
    BoneMirrorsNPC(13)=-1
    BoneMirrorsNPC(14)=-1
    BoneMirrorsNPC(15)=-1
    BoneMirrorsNPC(16)=-1
    BoneMirrorsNPC(17)=-1
    BoneMirrorsNPC(18)=-1
    BoneMirrorsNPC(19)=-1
    BoneMirrorsNPC(20)=-1
    BoneMirrorsNPC(21)=-1
    BoneMirrorsNPC(22)=36
    BoneMirrorsNPC(23)=37
    BoneMirrorsNPC(24)=38
    BoneMirrorsNPC(25)=39
    BoneMirrorsNPC(26)=40
    BoneMirrorsNPC(27)=41
    BoneMirrorsNPC(28)=42
    BoneMirrorsNPC(29)=43
    BoneMirrorsNPC(30)=44
    BoneMirrorsNPC(31)=45
    BoneMirrorsNPC(32)=46
    BoneMirrorsNPC(33)=47
    BoneMirrorsNPC(34)=-1
    BoneMirrorsNPC(35)=49
    BoneMirrorsNPC(36)=22
    BoneMirrorsNPC(37)=23
    BoneMirrorsNPC(38)=24
    BoneMirrorsNPC(39)=25
    BoneMirrorsNPC(40)=26
    BoneMirrorsNPC(41)=27
    BoneMirrorsNPC(42)=28
    BoneMirrorsNPC(43)=29
    BoneMirrorsNPC(44)=30
    BoneMirrorsNPC(45)=31
    BoneMirrorsNPC(46)=32
    BoneMirrorsNPC(47)=33
    BoneMirrorsNPC(48)=-1
    BoneMirrorsNPC(49)=35
    BoneMirrorsNPC(50)=51
    BoneMirrorsNPC(51)=50
    BoneMirrorsNPC(52)=53
    BoneMirrorsNPC(53)=52
    BoneMirrorsNPC(54)=55
    BoneMirrorsNPC(55)=54
    BoneMirrorsNPC(56)=60
    BoneMirrorsNPC(57)=61
    BoneMirrorsNPC(58)=62
    BoneMirrorsNPC(59)=63
    BoneMirrorsNPC(60)=56
    BoneMirrorsNPC(61)=57
    BoneMirrorsNPC(62)=58
    BoneMirrorsNPC(63)=59
    BoneMirrorsPlayer(1)=1
    BoneMirrorsPlayer(2)=2
    BoneMirrorsPlayer(3)=3
    BoneMirrorsPlayer(4)=4
    BoneMirrorsPlayer(5)=5
    BoneMirrorsPlayer(6)=6
    BoneMirrorsPlayer(7)=-1
    BoneMirrorsPlayer(8)=-1
    BoneMirrorsPlayer(9)=-1
    BoneMirrorsPlayer(10)=-1
    BoneMirrorsPlayer(11)=-1
    BoneMirrorsPlayer(12)=-1
    BoneMirrorsPlayer(13)=-1
    BoneMirrorsPlayer(14)=-1
    BoneMirrorsPlayer(15)=-1
    BoneMirrorsPlayer(16)=-1
    BoneMirrorsPlayer(17)=-1
    BoneMirrorsPlayer(18)=-1
    BoneMirrorsPlayer(19)=-1
    BoneMirrorsPlayer(20)=-1
    BoneMirrorsPlayer(21)=-1
    BoneMirrorsPlayer(22)=36
    BoneMirrorsPlayer(23)=37
    BoneMirrorsPlayer(24)=38
    BoneMirrorsPlayer(25)=39
    BoneMirrorsPlayer(26)=40
    BoneMirrorsPlayer(27)=41
    BoneMirrorsPlayer(28)=42
    BoneMirrorsPlayer(29)=43
    BoneMirrorsPlayer(30)=44
    BoneMirrorsPlayer(31)=45
    BoneMirrorsPlayer(32)=46
    BoneMirrorsPlayer(33)=47
    BoneMirrorsPlayer(34)=-1
    BoneMirrorsPlayer(35)=49
    BoneMirrorsPlayer(36)=22
    BoneMirrorsPlayer(37)=23
    BoneMirrorsPlayer(38)=24
    BoneMirrorsPlayer(39)=25
    BoneMirrorsPlayer(40)=26
    BoneMirrorsPlayer(41)=27
    BoneMirrorsPlayer(42)=28
    BoneMirrorsPlayer(43)=29
    BoneMirrorsPlayer(44)=30
    BoneMirrorsPlayer(45)=31
    BoneMirrorsPlayer(46)=32
    BoneMirrorsPlayer(47)=33
    BoneMirrorsPlayer(48)=-1
    BoneMirrorsPlayer(49)=35
    BoneMirrorsPlayer(50)=55
    BoneMirrorsPlayer(51)=56
    BoneMirrorsPlayer(52)=57
    BoneMirrorsPlayer(53)=58
    BoneMirrorsPlayer(54)=59
    BoneMirrorsPlayer(55)=50
    BoneMirrorsPlayer(56)=51
    BoneMirrorsPlayer(57)=52
    BoneMirrorsPlayer(58)=53
    BoneMirrorsPlayer(59)=54
    BoneMirrorsPlayer(60)=-1
    bBaseAlertPropagates=True
    DynamicEventIdx=-1
    CurrentAlertLevel=-1
    UseDefaultSoundMap=True
    fThermalFar=4000.000000
    fThermalNear=40.000000
    EEV_NoiseColor=(B=64,G=32)
    EEV_DistortionStrength=0.100000
    EEV_DistortionTexScale=4.000000
    EEV_GlowWeights(0)=0.500000
    EEV_GlowWeights(1)=1.000000
    EEV_GlowWeights(2)=1.000000
    EEV_GlowWeights(3)=0.500000
    CL_Brightness=25
    CL_Hue=160
    CL_Saturation=150
    CL_Radius=700.000000
    CL_Height=200.000000
    SkyScale=40.000000
    RV_NoiseColor=(B=15,G=15,R=15)
    bBSPGeometry=True
    bHiddenEd=True
    ColFlagPlayer=ECF_Block
    ColFlagHavok=ECF_Block
    ColFlagNPC=ECF_Block
    ColFlagProj=ECF_Block
    ColFlagCamera=ECF_Block
    ColFlagNPCShot=ECF_Block
    ColFlagNPCVision=ECF_Block
}
