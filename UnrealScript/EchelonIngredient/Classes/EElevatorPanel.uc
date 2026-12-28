class EElevatorPanel extends EGameplayObject
	native;

const ELV_KEYS_PER_ROW		= 2;
const ELV_INVALID_BUTTON	= -1;

enum eElevatorKeys
{
	ELVKEYS_ExUp,
	ELVKEYS_Up,
	ELVKEYS_Open,
	ELVKEYS_Down,
	ELVKEYS_ExDown,
};

struct native ElevatorFloor
{
	var()	int					FloorNumber;				// Floor # (display only)
	var()	int					ElevatorKeyNum;				// Elevator mover key
	var		Vector				SavedKeyPosition;			// Saved position for the elevator at current floor
	var()	array<EBaseDoor>	FloorElevatorDoors;			// Doors to open at current floor
	var()	EElevatorButton		FloorButton;				// Button to call the elevator on that floor
	var()	bool				UseBackDoors;
	var()	bool				FakeFloor;
	var()	Sound				FloorSound;
};

var()	Mover						Elevator;				// Elevator mover
var()	Array<EBaseDoor>			ElevatorDoors;			// Elevator Inside doors
var()	Array<EBaseDoor>			ElevatorDoorsBack;		// Elevator Inside doors
var()	array<ElevatorFloor>		Floors;					// All floors for the elevator
var()	array<EElevatorDisplay>		Displays;				// All display panel for elevator
var		int							PendingFloor;			// If a floor is chosen while Panel is locked.
var		int							SelectedFloor;			// Floors Index in array

var		array<EKeyButton>			KeyButtons;				// All Key buttons
var		array<EGameplayObject>		MeshCode,
									KeySelectors;
var		int							SelectedButton;
var		int							DoorEndEvents;
var		bool						bCanPushButton;			// Can push as soon as it's released
var		bool						bLocked;

var		Material					selMaterial;

// High res
var		EElevatorPanel				LinkedHighRes;
var		StaticMesh					HighResMesh;
var		array<StaticMesh>			LowResButtonMeshes,
									HighResButtonMeshes,
									HighResButtonSelMeshes;

// Numbering vars
var		float						TimeBetweenEachFloor;
var		float						StartTime;
var		float						fSelectorTimer;
var		int							PreviousFloor;			// Numberings
var		int							InterpolatingFloor;		// Current floor displayed while interpolating
var		float						OriginalMoveTime;		// Keep track of original movement

native(2060) final function RequestElevator(EElevatorButton button);
native(2061) final function SendElevator(int SentFloor, optional bool bAutomatic, optional bool fromOutside);
native(2062) final function DoorClosed();
native(2063) final function KeyPushed();
native(2064) final function GlowSelected();

//------------------------------------------------------------------------
// Description
//		When the elevator/doors finishes it's move
//------------------------------------------------------------------------
function EndEvent()
{
	DoorClosed();
}

// Support to go from Basement 9 to Floor 9
event UpdateDisplays(int FloorNumber)
{
	local StaticMesh NewDigit0, NewDigit1;
	local int i;
/*
	// Set B if under 0 else stay None
	if (FloorNumber < 0)
		NewDigit1 = StaticMesh'keypad_Bdigit';

	switch (Abs(FloorNumber))
	{
	case 0: NewDigit0 = StaticMesh'keypad_Gdigit'; break;
	case 1: NewDigit0 = StaticMesh'keypad_1digit'; break;
	case 2: NewDigit0 = StaticMesh'keypad_2digit'; break;
	case 3: NewDigit0 = StaticMesh'keypad_3digit'; break;
	case 4: NewDigit0 = StaticMesh'keypad_4digit'; break;
	case 5: NewDigit0 = StaticMesh'keypad_5digit'; break;
	case 6: NewDigit0 = StaticMesh'keypad_6digit'; break;
	case 7: NewDigit0 = StaticMesh'keypad_7digit'; break;
	case 8: NewDigit0 = StaticMesh'keypad_8digit'; break;
	case 9: NewDigit0 = StaticMesh'keypad_9digit'; break;
	}

	//Log("Updating displays to floor[" $ FloorNumber $ "] mesh[" $ NewDigit $ "]");

	for (i = 0; i < Displays.Length; i++)
		Displays[i].UpdateDisplays(NewDigit0, NewDigit1);

	// Change my mesh
	MeshCode[0].SetStaticMesh(NewDigit0);
	MeshCode[1].SetStaticMesh(NewDigit1);
*/
}

auto state s_Idle
{
	function BeginState()
	{
		//log(self @ "s_Idle" @ Interaction @ LinkedHighRes);
		// No special display if not player
		if (LinkedHighRes == None &&
			Interaction != None &&
			EElevatorInteraction(Interaction).InteractionController != None &&
			EElevatorInteraction(Interaction).InteractionController.bIsPlayer)
		{
			bRenderAtEndOfFrame = false;
			bSpecialLit = false;
			AmbientGlow = 0;
		}
		SelectedButton = ELV_INVALID_BUTTON;
		GlowSelected();
	}
}

state s_Use
{
	function BeginState()
	{
		//log(self @ "s_Use" @ Interaction @ LinkedHighRes);
		// No special display if not player
		if (LinkedHighRes == None &&
			Interaction != None &&
			EElevatorInteraction(Interaction).InteractionController != None &&
			EElevatorInteraction(Interaction).InteractionController.bIsPlayer)
		{
			bRenderAtEndOfFrame = true;
			bSpecialLit = true;
			AmbientGlow = default.AmbientGlow;
		}
		SelectedButton = 0;
		GlowSelected();
	}
}

event SetDefaults()
{
	if (StaticMesh == None || StaticMesh.Name == 'g_o')
	{
		SetStaticMesh(StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElev", class'StaticMesh')));

		LowResButtonMeshes[0] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElevPad_ExUp", class'StaticMesh'));
		LowResButtonMeshes[1] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElevPad_Up", class'StaticMesh'));
		LowResButtonMeshes[2] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElevPad_Open", class'StaticMesh'));
		LowResButtonMeshes[3] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElevPad_Down", class'StaticMesh'));
		LowResButtonMeshes[4] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElevPad_ExDown", class'StaticMesh'));
		// High res
		HighResMesh = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElev_B", class'StaticMesh'));
		HighResButtonMeshes[0] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElevPad_ExUp_B", class'StaticMesh'));
		HighResButtonMeshes[1] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElevPad_Up_B", class'StaticMesh'));
		HighResButtonMeshes[2] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElevPad_Open_B", class'StaticMesh'));
		HighResButtonMeshes[3] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElevPad_Down_B", class'StaticMesh'));
		HighResButtonMeshes[4] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElevPad_ExDown_B", class'StaticMesh'));
	}
	if (HighResButtonSelMeshes.Length == 0)
	{
		// Selection
		HighResButtonSelMeshes[0] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyliftSelect_ExUp_B", class'StaticMesh'));
		HighResButtonSelMeshes[1] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyliftSelect_Up_B", class'StaticMesh'));
		HighResButtonSelMeshes[2] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyliftSelect_Open_B", class'StaticMesh'));
		HighResButtonSelMeshes[3] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyliftSelect_Down_B", class'StaticMesh'));
		HighResButtonSelMeshes[4] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyliftSelect_ExDown_B", class'StaticMesh'));
	}
	if (selMaterial == None)
		selMaterial = Material(DynamicLoadObject("Ingredients_Tex.KeyLift.SCX_KeyLift_Select", class'Material'));
}

cpptext
{
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	virtual UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
	virtual void CheckForErrors();

	void InitAll();
	void CreateKey( const BYTE &val );
	void CreateTextMesh();
	void CreateSelectors();
	void CheckDoorEndEvents();
	void DoorClosed();
	void SendElevator( INT sentFloor, UBOOL automatic=false, UBOOL fromOutside=false );
	void KeyPushed();
	void GlowSelected();
	void UpdateSelectors( const UBOOL &bClearAll=false );
	void FadeSelector();
	void LinkHighRes( AEElevatorPanel *highRes );
	virtual void CustomizeViewPosRot( FVector &relPos, FRotator &relRot );
	virtual UBOOL CollectTextures(TArray<UTexture*> &tex, const FZoneBits *_zonebits = NULL);
    virtual UBOOL CollectStaticMeshes(TArray<UStaticMesh*> &, const FZoneBits *_zonebits);
}

defaultproperties
{
    bDamageable=False
    HeatIntensity=0.8000000
    InteractionClass=Class'EchelonIngredient.EElevatorInteraction'
}