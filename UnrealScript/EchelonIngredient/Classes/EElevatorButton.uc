class EElevatorButton extends EGameplayObject
	native;

#exec OBJ LOAD FILE=..\StaticMeshes\Ingredients_obj.usx

var	EElevatorPanel	ControllerPanel;
var EKeyButton		Button;
var	Material		selMaterial;

function PostBeginPlay()
{
	Button = spawn(class'EKeyButton');
	Super.PostBeginPlay();
}


//------------------------------------------------------------------------
// Description
//		Called from Interaction when button is pushed
//------------------------------------------------------------------------
function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
{
	Super.Trigger(Other, EventInstigator, EventID);

	// light up the button
	//if (!ControllerPanel.bPowered && EventInstigator == EchelonGameInfo(Level.game).pPlayer.ePawn)
	//	EchelonGameInfo(Level.game).pPlayer.SendTransmissionMessage(Localize("Transmission", "ElevatorPower", "Localization\\HUD"), TR_NONE);

	Button.Push(false);
	if (ControllerPanel.HasPower())
		Button.Skins[0] = selMaterial;

	// call elevator on this floor
	ControllerPanel.RequestElevator(self);
}

//------------------------------------------------------------------------
// Description
//		Called from Panel when elevator is at current button floor
//------------------------------------------------------------------------
function UnTrigger(Actor Other, Pawn EventInstigator)
{
	Button.Skins[0] = None;
}

event SetDefaults()
{
	if (StaticMesh == None || StaticMesh.Name == 'g_o')
	{
		SetStaticMesh(StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyLift.SCX_KeyElev_Ext", class'StaticMesh')));
		selMaterial = Material(DynamicLoadObject("Ingredients_Tex.KeyLift.SCX_KeyLift_sel", class'Material'));
	}
	if (Button != None)
		Button.SetStaticMesh(StaticMesh'Ingredients_Obj.KeyLift.SCX_KeyElevPad_Ext_Call');
}

cpptext
{
	virtual UBOOL CollectTextures(TArray<UTexture*> &tex, const FZoneBits *_zonebits = NULL);
}

defaultproperties
{
    bDamageable=False
    InteractionClass=Class'EchelonIngredient.ECallElevatorInteraction'
}