class EAlarmPanel extends EAlarmPanelObject;

var		EGameplayObject	Handle, Glass;
var		bool			bGlassBroken;
var		float			Delay;

function PostBeginPlay()
{
/*
	Handle				= spawn(class'EGameplayObject', self);
	if (Handle == None)
		log("Problem with EAlarmPanel" @ self @ "spawning handle");
	Handle.SetStaticMesh(StaticMesh'EMeshIngredient.Object.AlarmHandle');

	Glass				= spawn(class'EGameplayObject', self);
	if (Glass == None)
		log("Problem with EAlarmPanel" @ self @ "spawning glass");
	Glass.SetStaticMesh(StaticMesh'EMeshIngredient.Object.AlarmGlass');
*/
	Super.postBeginPlay();
}

function Activate()
{
	if ((Glass != None) && (!bGlassBroken))
	{
		Glass.Destroy();
	}

	bGlassBroken = true;

	if (AIZone != None)
	{
		AIZone.StartAlarm(EAlarmInteraction(Interaction).InteractionController.Pawn, self.Location);
	}
	else
	{
		log("**** Problem: Alarm Panel " $ self $ " must be linked to an AI Zone. ****");
	}
}


function Touch(actor Other)
{
	local vector TargetVect;

	if ((Level.TimeSeconds - Delay) > 0.2f  && Other.bIsNPCPawn)
	{
		//be sure the zone is not already in alarm
		if (!AIZone.bZoneIsInAlarm)
		{
			Delay = Level.TimeSeconds;
			TargetVect = (Other.Location - Location);

			if ((TargetVect dot Vector(Rotation)) > 0.0f)
			{
				log("************************* NPC: " $ Other $ " Touched the panel. ****************************");
				EAIPawn(Other).AI.AlarmPanelTouched(self);
			}
		}
	}
}

defaultproperties
{
    bCheckSum=False
    bElectricObject=True
    bDamageable=False
    bUseSimpleCol=True
    StaticMesh=StaticMesh'Ingredients_obj.AlarmPanel.SCX_AlarmPanel'
    CollisionRadius=250.000000
    ColFlagPlayer=ECF_Detect
    ColFlagNPC=ECF_Detect
    ColFlagProj=ECF_None
    InteractionClass=Class'EchelonIngredient.EAlarmInteraction'
}
