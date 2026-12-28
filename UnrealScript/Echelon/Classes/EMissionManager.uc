class EMissionManager extends Object
	config(Equipments)
	native;

var EPlayerController m_EPC;
// multiplayer
var const EGlobalMissionManager pGMM;

enum EAttachType
{
	EAttachType_None,
	EAttachType_Standard,
	EAttachType_Launcher,
	EAttachType_Sniper,
	EAttachType_Shotgun,
};

enum ELOADOUTTYPE
{
	ELOADOUTTYPE_DEFAULT,
	ELOADOUTTYPE_STEALTH,
	ELOADOUTTYPE_ASSAULT,
	ELOADOUTTYPE_HOST,             // Multiplayer
	ELOADOUTTYPE_CLIENT,           // Multiplayer
	ELOADOUTTYPE_HOST_ELITE,       // Multiplayer elite
	ELOADOUTTYPE_CLIENT_ELITE,     // Multiplayer elite
};

// Mission default Equipments
var config EAttachType StartupAttach;
var config int AttachForegrip;
var config int AttachLauncher;
var config int AttachSniper;
var config int AttachShotgun;
var config int AmmoClipSC20k;
var config int AmmoClip57;
var config int AmmoClipShotgun;
var config int AmmoClipSniper;
var config int StickyCamera;
var config int StickyShocker;
var config int GazGrenade;
var config int RingAirfoilRound;
var config int FragGrenade;
var config int FlashGrenade;
var config int SmokeGrenade;
var config int WallMine;


var int             m_iInventoryLimitation;
var string          m_szInventoryMapName;
var ELOADOUTTYPE    m_eLoadoutType;

// STATUS
enum EMissionStatus
{
	eMissionStatus_none,
	eMissionStatus_success,
	eMissionStatus_failed,
};

enum EMissionFailureReason
{
	eMissionFailureReason_none,
	eMissionFailureReason_General,
};

// STATS
struct native sMMStatAction
{
	var eMMStatAction	m_statActionType;
	var actor			ReferenceData;
};

var array<sMMStatAction>	MissionStats;
var array<int>				StatActionMalus;
var float prevMapTime; // only for SeoulOne
var bool					ZeroStats;

// OBJECTIVES
struct native sPSObjective
{
	var string				Package;
	var string				Section;
	var string				Key;
	var string				ID;
	var ePSObjectiveType	ObjectiveType;
	var ePSObjectiveRule	ObjectiveRule;
	var int					ObjectiveRatingPt;
	var float				TimeLimit;
	var ePSObjectiveStatus	ObjectiveStatus;
	var int					ObjectivePriority;
	var string				detailKey;
};

var array<sPSObjective>		Objectives;
var EMissionStatus			m_eMissionStatus;
var EMissionFailureReason	m_eMissionFailureReason;

// NOTES
struct native stNoteInfo
{
	var string				Note;
	var string				Package;
	var string				Section;
	var string				Key;
};

var array<stNoteInfo>		Notes;

var float					m_fCountdown;

// DATAS
enum EDOCUMENTTYPE
{
	EDOCTYPENONE,
	EDOCTYPEEMAIL,
	EDOCTYPESOUND,
	EDOCTYPEIMAGE,
};

struct native SDOCUMENT
{
	var EDocumentType       m_eDocType;     // Document type
	var Object              m_objContent;   // Document content
	var string				m_szLocation;   // Where document has been found?
	var string				m_szFrom;       // From who document has been transfered.
	var string				m_szFile;       // Document filename
};

var array<SDOCUMENT>		m_arrDocuments;

enum eSpecialEvent
{
	SPECIALEVENT_NONE,
	SPECIALEVENT_NOTEBOOK,
	SPECIALEVENT_GOAL,
	SPECIALEVENT_RECON
};

struct native eCOMMUNICATION
{
	var byte				m_eType;
	var byte				m_szSpecialEvent;
	var String				m_szMessage;
	var String				m_szSpecialMessage;
	var Sound				m_sndVoiceMessage;
	var Actor				m_pOwner;
	var Float				m_fDuration;
	var Float				m_fTimeElapsed;
};

var Array<eCOMMUNICATION>	m_arrCommunications;

var string                  m_szMessage;
var bool                    m_bObjectivesChanged;
var bool                    m_bNotesChanged;

native(1000) final function AddStats(eMMStatAction action, actor reference);
native(1001) final function SetupPlayer(EPlayerController Epc);
native(1002) final function ObjectiveAdd(string package, string section, string key, string ID, ePSObjectiveType type, int ratingpt, optional ePSObjectiveRule rule, optional float TimeLimit, optional int ObjectivePriority, optional string detailkey);
native(1003) final function ObjectiveRemove(byte id, ePSObjectiveStatus Status);
native(1004) final function RetrieveEquipmentSetup(string szMapName);
function give(EPawn pawn, int nb, string c, bool bLoading)
{
	local class<EInventoryItem> ItemClass;
	local int i;

	if (nb == 0)
		return;

	if (bLoading)
	{
		ItemClass = class<EInventoryItem>(DynamicLoadObject(c, class'Class'));
		if (ItemClass == None)
			Log("[EMISSIONMANAGER] Fail to LOADOBJECT: " @ c);
	}
	else
	{
		ItemClass = class<EInventoryItem>(FindObject(c, class'Class'));
		if (ItemClass == None)
			Log("[EMISSIONMANAGER] Fail to FINDOBJECT: " @ c);
	}

	for (i = 1; i <= nb; i++)
		pawn.DynInitialInventory[pawn.DynInitialInventory.length] = ItemClass;
}
event InitInventory(EPawn pawn,  bool bLoading)
{
	if (AttachLauncher != 0)
	{
		// Default
		if (pawn.Level.m_eMissionDifficulty != EMISSIONDIFFICULTY_ELITE) // Joshua - Solo Elite
			give(pawn, 1, "EchelonIngredient.EStickyCamera", bLoading);

		give(pawn, StickyCamera, "EchelonIngredient.EStickyCamera", bLoading);
		give(pawn, StickyShocker, "EchelonIngredient.EStickyShocker", bLoading);
		give(pawn, GazGrenade, "EchelonIngredient.EGazGrenade", bLoading);
		give(pawn, RingAirfoilRound, "EchelonIngredient.ERingAirfoilRound", bLoading);
	}
	give(pawn, FragGrenade, "EchelonIngredient.EFragGrenade", bLoading);
	give(pawn, FlashGrenade, "EchelonIngredient.EFlashGrenade", bLoading);
	give(pawn, SmokeGrenade, "EchelonIngredient.ESmokeGrenade", bLoading);
	give(pawn, Wallmine, "EchelonIngredient.EWallMine", bLoading);

	// TOCHANGE if the loadout is moved into PreGame
	if (pawn.Level.bMultiplayerMap)
		give(pawn, 1, "EchelonIngredient.EReviveSyringe", bLoading);
}
function PreFillInventory(EPawn pawn)
{
	// Overwite inventory mission name when needed
	if (m_szInventoryMapName == "")
		m_szInventoryMapName = (EchelonLevelInfo(m_EPC.Level)).GetCurrentMapName();

	// Overwrite default inventory with mission custom equipment
	RetrieveEquipmentSetup(m_szInventoryMapName);

	InitInventory(pawn, true);
}

cpptext
{
	UEMissionManager();

	void ObjectiveRemove( const FString &id, const ePSObjectiveStatus &Status );
	void ObjectiveAdd( const FString &package, const FString &section, const FString &key, const FString &id, const ePSObjectiveType &type, const INT &ratingpt, const ePSObjectiveRule &rule, const FLOAT &TimeLimit, const INT &ObjectivePriority, const FString &detailkey );

	void AddStats( eMMStatAction action, AActor *reference );
	INT GetStatsPerAction( eMMStatAction action ) const;
	INT GetMissionStats( int &totalObj, int &completedObj ) const;

	void AddNote( const FString &package, const FString &section, const FString &key );
	void AddNote( const FString &note );
	void AddDocument( EDOCUMENTTYPE eDocType, const UObject* pContent, const FString &from, const FString &file);

	void AddCommunication(AActor* pOwner, eTransmissionType eType, const TCHAR* szText, USound* pSound, eSpecialEvent eEvent,const TCHAR* szSpecialText);
	void* GetCommunication();
	void RemoveCommunication();

    FString GetMessage();
    void SetMessage(const FString& szMsg);
    void EmptyMessage();

    // Equipement
    void UseInventoryLimitation(int iLimit){m_iInventoryLimitation = iLimit;}
    //UBOOL ModifyEquipmentsAmmo(const FString& szOwnerName, int iQty);
   // UBOOL ModifyEquipmentsAttachment(const FString& szOwnerName, int iQty);
    //UBOOL ModifyEquipmentsItem(const FString& szItemName, int iQty);
    UBOOL ApplyCurrentEquipments();
    UBOOL ClearCurrentEquipments();
    UBOOL GiveEquipments(const FString& szMapName, ELOADOUTTYPE eType);
    UBOOL ReloadEquipments(const TCHAR* szType);
    UBOOL RetrieveEquipmentSetup(const FString& szMapName);
    UBOOL RetrieveEquipmentSetup(const FString& szMapName, ELOADOUTTYPE eType);
    void SetupPlayer( AEPlayerController* epc );
    UBOOL LoadEquipmentsSetup(const TCHAR* szFile = NULL);
}

defaultproperties
{
    m_iInventoryLimitation=-1
    StatActionMalus(0)=0
    StatActionMalus(1)=-1
    StatActionMalus(2)=-2
    StatActionMalus(3)=0
    StatActionMalus(4)=-5
    StatActionMalus(5)=-25
    StatActionMalus(6)=-5
    StatActionMalus(7)=-3
    StatActionMalus(8)=-5
}