class EDetonator extends EGameplayObject
	native;

#exec OBJ LOAD FILE=..\Sounds\Coop_GCS_SFX.uax

enum eDetonatorParts
{
	eDETONATOR_Base,
	eDETONATOR_Laser,
	eDETONATOR_SolidWire1,
	eDETONATOR_SolidWire2,
	eDETONATOR_SolidWire3,
	eDETONATOR_SolidWire4,
	eDETONATOR_CutWire1,
	eDETONATOR_CutWire2,
	eDETONATOR_CutWire3,
	eDETONATOR_CutWire4,
	eDETONATOR_Digit0,
	eDETONATOR_Digit1,
	eDETONATOR_Digit2,
	eDETONATOR_Digit3,
	eDETONATOR_Digit4,
	eDETONATOR_Digit5,
	eDETONATOR_Digit6,
	eDETONATOR_Digit7,
	eDETONATOR_Digit8,
	eDETONATOR_Digit9,
	eDETONATOR_DigitColumn,
};

enum eDetonatorDigits
{
	eDIGIT_MinDecimal,
	eDIGIT_MinUnit,
	eDIGIT_Column,
	eDIGIT_SecDecimal,
	eDIGIT_SecUnit,
};

enum eDetonatorState
{
	DETSTATE_Emitting,
	DETSTATE_Pause,
	DETSTATE_Defused,
	DETSTATE_Detonated,
};

var()	float					fWireActiveTime,	// Active wire time
								fWirePauseTime,		// Pause between active wire time
								fDetonateTimer,		// Countdown to explosion after first cut
								fCutTimer,			// Pending cute timer
								fCutAllowedDelay,	// Elapsed time allowed between player cutting
								fElapsedTime;		// Internal countdown
var()	EDetonator				LinkedDetonator;	// Master controls everything
var()	EIRSensor				LinkedSensor;		// Linked IRsensor
var()(AI) name					DetonatePatternID,	// When active detonator explodes
								DetonateJumpLabel;

var		array<EGameplayObject>	Wires;
var		array<EGameplayObject>	Digits;
var		int						iChosenWire,		// Randomly selected wire (internal)
								iSelectedWire,		// Player selected wire
								iCutWire,
								iLastSecond;
var		bool					bPendingCut,
								bCountdownStarted;
var		eDetonatorState			eState;
var		Material				selMaterial,		// Wire selected material
								redLaserMaterial;	// To replace default laser mesh material
var		EPlayerController		Defuser;

var		Sound					CutWireSound,
								BeepSecSound,
								BeepLastSound;

// High res stuff
var		bool					bHighRes;
var		EGameplayObject			HighResLaser;
var		EDetonator				LinkedHighRes,
								LinkedLowRes;
var		array<StaticMesh>		HighResMeshes;

const NUM_WIRES					= 4;
const UNSELECTED_WIRE			= -1;

state s_Use
{
}

auto state s_Idle
{
	function BeginState()
	{
		Super.BeginState();
		SetTimer(1.0f, true);
	}

	function EndState()
	{
		Super.EndState();
		SetTimer(0.0f, false);
	}

	function Timer()
	{
		if (!bHighRes)
			PlaySound(Sound'Coop_GCS_SFX.Play_Sfx_C04_BombBip', SLOT_SFX);
	}
}

native(2800) final function Detonate();

function ReceiveMessage(EGameplayObject Sender, EGOMsgEvent Event)
{
	if (Sender == LinkedSensor && Event == GOEV_Detection)
		Detonate();

	// Try to pass msg to owner
	Super.ReceiveMessage(Sender, Event);
}

event SetDefaults()
{
	if (StaticMesh == None || StaticMesh.Name == 'g_o')
	{
		SetStaticMesh(StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_detonator_low_GCS", class'StaticMesh')));

		HighResMeshes[0] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_detonator_NYC_GCS", class'StaticMesh'));
		HighResMeshes[1] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_laser_high_GCS", class'StaticMesh'));
		HighResMeshes[2] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_solid_wire_01_GCS", class'StaticMesh'));
		HighResMeshes[3] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_solid_wire_02_GCS", class'StaticMesh'));
		HighResMeshes[4] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_solid_wire_03_GCS", class'StaticMesh'));
		HighResMeshes[5] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_solid_wire_04_GCS", class'StaticMesh'));
		HighResMeshes[6] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_cut_wire_01_GCS", class'StaticMesh'));
		HighResMeshes[7] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_cut_wire_02_GCS", class'StaticMesh'));
		HighResMeshes[8] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_cut_wire_03_GCS", class'StaticMesh'));
		HighResMeshes[9] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_cut_wire_04_GCS", class'StaticMesh'));
		HighResMeshes[10] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_digit_00_GCS", class'StaticMesh'));
		HighResMeshes[11] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_digit_01_GCS", class'StaticMesh'));
		HighResMeshes[12] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_digit_02_GCS", class'StaticMesh'));
		HighResMeshes[13] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_digit_03_GCS", class'StaticMesh'));
		HighResMeshes[14] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_digit_04_GCS", class'StaticMesh'));
		HighResMeshes[15] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_digit_05_GCS", class'StaticMesh'));
		HighResMeshes[16] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_digit_06_GCS", class'StaticMesh'));
		HighResMeshes[17] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_digit_07_GCS", class'StaticMesh'));
		HighResMeshes[18] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_digit_08_GCS", class'StaticMesh'));
		HighResMeshes[19] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_digit_09_GCS", class'StaticMesh'));
		HighResMeshes[20] = StaticMesh(DynamicLoadObject("IngredientsCoop_Obj.GCS_Detonator.detnr_LCD_column_GCS", class'StaticMesh'));

		redLaserMaterial = Material(DynamicLoadObject("Ingredients_tex.LaserSensor.LaserBeam_red", class'Material'));
	}
	//if (selMaterial == None)
	selMaterial = Material(DynamicLoadObject("IngredientsCoop_Tex.GCS_Detonator.detnr_Selected_GL_NYC", class'Material'));
}


cpptext
{
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	virtual UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
	virtual void CheckForErrors();
	virtual void RefreshAllParts();
	virtual void Destructed();
	virtual UPrimitive* ShouldBeTraceBy(AActor *SourceActor, DWORD TraceFlags,UBOOL &bProjHit);

	void InitAll();
	void CreateDigits();
	void UpdateDigits();
	void UpdatePart( AEGameplayObject** part, const BYTE &val );
	UBOOL IsCutWire( const INT &idx ) const;
	void SelectWire( const UBOOL &bNext );
	void PickRandomWire();
	void RefreshWires();
	void UpdateWireEffects();
	void CutWire();
	void Detonate();
	void StartCountdown();
	void StopCountdown();
	void PendingCut();
	void LinkHighRes( AEDetonator *highRes );
	virtual void CustomizeViewPosRot( FVector &relPos, FRotator &relRot );
	virtual UBOOL CollectTextures(TArray<UTexture*> &tex, const FZoneBits *_zonebits);
	virtual UBOOL CollectStaticMeshes(TArray<UStaticMesh*> &, const FZoneBits *_zonebits);
}

defaultproperties
{
    fWireActiveTime=7.0000000
    fWirePauseTime=2.0000000
    fDetonateTimer=30.0000000
    fCutAllowedDelay=1.5000000
    iCutWire=-1
    CutWireSound=Sound'Coop_GCS_SFX.Play_Bomb_CutW'
    BeepSecSound=Sound'Coop_GCS_SFX.Play_Bomb_BipSec'
    BeepLastSound=Sound'Coop_GCS_SFX.Play_Bomb_BipFinExplo'
    bElectricObject=True
    bDestroyWhenDestructed=False
    HeatIntensity=0.2000000
    InteractionClass=Class'EchelonIngredient.EDetonatorInteraction'
}