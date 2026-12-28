class EKeyPad extends EDoorOpener
	native;

#exec OBJ LOAD FILE=..\StaticMeshes\Ingredients_obj.usx
#exec OBJ LOAD FILE=..\Sounds\SCX_Keypad.uax

const KP_ACCESS_SIZE	= 6;
const KP_KEYS			= 12;
const KP_KEYS_PER_ROW	= 3;
const KP_INVALID_BUTTON	= -1;

var	array<EKeyButton>	KeyButtons;			// All KeyPad buttons
var	array<EGameplayObject> MeshCode;
var		EGameplayObject	dDenied,
						dGranted;

var()	String			AccessCode;			// Code to open the door
var()	float			CodeIntensity[6];	// intensity Value for each inputed key
var()	float			FadeOutTimer;
var()	name			FadeOutJumpLabel;

var		ESwingingDoor	LinkedDoor;			// Linked door used in interaction
var		EGameplayObject	SecDockStation;		// keep a link to change material
var		bool			bButtonFaded;
var		bool			bRunTimer;
var		bool			bNoTimer;
var		bool			bLinkedOnFront;
var		bool			bShowDoorCode;
var		String			InputedCode;		// Player inputed code
var		int				SelectedButton;
var		float			FadeElapsedTime;

var		Material		selMaterial;

// High res stuff
var		EKeyPad			LinkedLowRes,		// Pointer to lowRes when this is an high res keypad
						LinkedHighRes;		// Pointer to high res when this is a low res
var		EGameplayObject	HighResDock;		// Pointer to highRes dock
var		StaticMesh		HighResMesh,		// High res model
						HighResDockMesh,	// High res dock model
						DeniedMesh,
						GrantedMesh;
var	array<StaticMesh>	LowResButtonMeshes, // Button meshes for low res
						HighResButtonMeshes, // Button meshes for high res
						HighResTextMeshes;	// Text meshes (high res only)

native(2080) final function GlowSelected();
native(2081) final function ClearLetterMesh();
native(2082) final function Reset();
native(2083) final function AccessGranted(optional Controller hacker);
native(2084) final function SwitchLight(bool active);
native(2085) final function ShowDoorCode(PlayerController epc);

function Trigger(Actor Other, Pawn EventInstigator, optional name EventID)
{
	if (EventID == 'EVENT_ShowCode')
		bShowDoorCode = true;
	else
		Super.Trigger(Other, EventInstigator, EventID);
}

auto state() s_Idle
{
	function BeginState()
	{
		//log(self @ "s_Idle" @ Interaction);
		// No special display if not player
		if (Interaction != None)
		{
			if (EPopObjectInteraction(Interaction).InteractionController != None &&
				EPopObjectInteraction(Interaction).InteractionController.bIsPlayer)
			{
				bRenderAtEndOfFrame = false;
				bSpecialLit = false;
				AmbientGlow = 0;
			}
		}
		SelectedButton = KP_INVALID_BUTTON;
		GlowSelected();
		Reset();
	}
}

state s_Use
{
	function BeginState()
	{
		//log(self @ "s_Use" @ Interaction);
		// No special display if not player
		if (EPopObjectInteraction(Interaction).InteractionController.bIsPlayer)
		{
			bRenderAtEndOfFrame = true;
			bSpecialLit = true;
			AmbientGlow = default.AmbientGlow;

			// Only when used by player to prevent switching to red if player
			// already opened it
			SwitchLight(false);
		}
		SelectedButton = 4;
		GlowSelected();
		Reset();
	}
}

state s_Access
{
	function BeginState()
	{
		ClearLetterMesh();
		if (EPopObjectInteraction(Interaction).InteractionController.bIsPlayer)
			SetTimer(1.5f, false);
		else
			Timer();
	}

	function EndState()
	{
		Reset();
		Interaction.PostInteract(EPopObjectInteraction(Interaction).InteractionController);
	}

	function Timer()
	{
		GotoState('s_Idle');
	}
}

state s_AccessGranted extends s_Access
{
	function BeginState()
	{
		// If player enters code before button fading
		if (EPopObjectInteraction(Interaction).InteractionController.bIsPlayer)
		{
			bRunTimer = false;
			bNoTimer = true;
		}

		dGranted.bHidden = false;
		AccessGranted();

		Super.BeginState();
	}
}

state s_AccessDenied extends s_Access
{
	function BeginState()
	{
		dDenied.bHidden = false;
		Super.BeginState();

		EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadNok', SLOT_SFX);
	}
}

state s_Malfunctioning
{
	function ReturnFromMalfunctionning()
	{
		GotoState('s_Idle');
	}
}

event PlayOkSound()
{
	EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadOk', SLOT_SFX);
}

event PlayButtonSound()
{
	switch (SelectedButton)
	{
		case 0:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_1', SLOT_SFX);
			break;
		case 1:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_2', SLOT_SFX);
			break;
		case 2:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_3', SLOT_SFX);
			break;
		case 3:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_4', SLOT_SFX);
			break;
		case 4:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_5', SLOT_SFX);
			break;
		case 5:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_6', SLOT_SFX);
			break;
		case 6:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_7', SLOT_SFX);
			break;
		case 7:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_8', SLOT_SFX);
			break;
		case 8:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_9', SLOT_SFX);
			break;
		case 9:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_10', SLOT_SFX);
			break;
		case 10:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_11', SLOT_SFX);
			break;
		case 11:
			EPopObjectInteraction(Interaction).InteractionController.Pawn.PlaySound(Sound'SCX_Keypad.Play_Sfx_KeypadButton_12', SLOT_SFX);
			break;
		default:
			break;
	}
}

event SetDefaults()
{
	if (StaticMesh == None || StaticMesh.Name == 'g_o')
	{
		SetStaticMesh(StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad", class'StaticMesh')));

		// Low res
		LowResButtonMeshes[0] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_1", class'StaticMesh'));
		LowResButtonMeshes[1] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_2", class'StaticMesh'));
		LowResButtonMeshes[2] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_3", class'StaticMesh'));
		LowResButtonMeshes[3] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_4", class'StaticMesh'));
		LowResButtonMeshes[4] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_5", class'StaticMesh'));
		LowResButtonMeshes[5] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_6", class'StaticMesh'));
		LowResButtonMeshes[6] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_7", class'StaticMesh'));
		LowResButtonMeshes[7] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_8", class'StaticMesh'));
		LowResButtonMeshes[8] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_9", class'StaticMesh'));
		LowResButtonMeshes[9] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_S", class'StaticMesh'));
		LowResButtonMeshes[10] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_0", class'StaticMesh'));
		LowResButtonMeshes[11] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_N", class'StaticMesh'));

		// High res
		HighResMesh = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_B", class'StaticMesh'));
		HighResDockMesh = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_Dock_Prm_B", class'StaticMesh'));

		HighResButtonMeshes[0] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_1_B", class'StaticMesh'));
		HighResButtonMeshes[1] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_2_B", class'StaticMesh'));
		HighResButtonMeshes[2] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_3_B", class'StaticMesh'));
		HighResButtonMeshes[3] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_4_B", class'StaticMesh'));
		HighResButtonMeshes[4] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_5_B", class'StaticMesh'));
		HighResButtonMeshes[5] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_6_B", class'StaticMesh'));
		HighResButtonMeshes[6] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_7_B", class'StaticMesh'));
		HighResButtonMeshes[7] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_8_B", class'StaticMesh'));
		HighResButtonMeshes[8] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_9_B", class'StaticMesh'));
		HighResButtonMeshes[9] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_S_B", class'StaticMesh'));
		HighResButtonMeshes[10] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_0_B", class'StaticMesh'));
		HighResButtonMeshes[11] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_N_B", class'StaticMesh'));

		// High res buttons
		HighResTextMeshes[0] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_1digit", class'StaticMesh'));
		HighResTextMeshes[1] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_2digit", class'StaticMesh'));
		HighResTextMeshes[2] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_3digit", class'StaticMesh'));
		HighResTextMeshes[3] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_4digit", class'StaticMesh'));
		HighResTextMeshes[4] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_5digit", class'StaticMesh'));
		HighResTextMeshes[5] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_6digit", class'StaticMesh'));
		HighResTextMeshes[6] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_7digit", class'StaticMesh'));
		HighResTextMeshes[7] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_8digit", class'StaticMesh'));
		HighResTextMeshes[8] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_9digit", class'StaticMesh'));
		HighResTextMeshes[9] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_Sdigit", class'StaticMesh'));
		HighResTextMeshes[10] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_0digit", class'StaticMesh'));
		HighResTextMeshes[11] = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_Ndigit", class'StaticMesh'));

		DeniedMesh = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_keypad_denied", class'StaticMesh'));
		GrantedMesh = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_keypad_granted", class'StaticMesh'));
	}

	if (selMaterial == None)
		selMaterial = Material(DynamicLoadObject("Ingredients_Tex.KeyPad.SCX_KeyPad_Select", class'Material'));
}


cpptext
{
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	virtual UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );

	void CreateButton( const FVector &offset, const FString &val );
	void CreateTextMesh();
	UBOOL ProcessAccessCode();
	void GlowSelected();
	void KeyPushed();
	void ClearLetterMesh();
	void Reset();
	void AccessGranted( AController *hacker, UBOOL bRecurse=true );
	void SwitchLight( const UBOOL &active );
	void ShowDoorCode( APlayerController *pc );
	void HighResFromLowRes( AEKeyPad *lowRes, class AEKeyPadInteraction *keypadInt );
	virtual void Hacked( const eGOMsgEvent &event, AEPlayerController *hacker );
	virtual void DoorClosed();
	virtual void AssignedTo( AEBaseDoor *door );
	virtual void CustomizeViewPosRot( FVector &relPos, FRotator &relRot );
    virtual UBOOL CollectTextures(TArray<UTexture*> &tex, const FZoneBits *_zonebits);
    virtual UBOOL CollectStaticMeshes(TArray<UStaticMesh*> &, const FZoneBits *_zonebits);
	virtual EValidToActorReturn ValidToActor(AActor* actor, INT currentStep=0, UBOOL bCheckLuminosity=true, INT* NextStep=NULL );
}

defaultproperties
{
    AccessCode="5"
    CodeIntensity(0)=1.000000
    CodeIntensity(1)=1.000000
    CodeIntensity(2)=1.000000
    CodeIntensity(3)=1.000000
    CodeIntensity(4)=1.000000
    CodeIntensity(5)=1.000000
    FadeOutTimer=15.000000
    bCheckSum=False
    eEEVAction=eEEVActions_DistanceHack
    eHackingLevel=HDIFF_1
    bEEVActive=True
    bElectricObject=True
    bIgnoreOCP=False
    CollisionRadius=4.000000
    CollisionHeight=4.000000
    HeatIntensity=0.800000
    InteractionClass=Class'EchelonIngredient.EKeyPadInteraction'
}
