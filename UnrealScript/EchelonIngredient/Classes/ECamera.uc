class ECamera extends EBaseCam;

function TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector HitNormal, vector Momentum, EDamageType DamageType, optional int PillTag)
{
	if (Damage == 2000 && DamageType == DM_None)
	{
		bDamageable = true;
		bDestroyWhenDestructed = true;
	}
	Super.TakeDamage(Damage, EventInstigator, Hitlocation, HitNormal, momentum, DamageType, PillTag);
}

event SetDefaults()
{
	Super.SetDefaults();
	if (Mesh == None)
		SetMesh(SkeletalMesh(DynamicLoadObject("Ingredients_Skel.SCX_WallCamera", class'SkeletalMesh')));
	//if (SensorHeadMesh == None)
	SensorHeadMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.Wall_Camera.SCX_WallCamera_CAM", class'StaticMesh'));
//if (SensorBaseMesh == None)
	SensorBaseMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.Wall_Camera.SCX_WallCamera_Dock", class'StaticMesh'));
}

defaultproperties
{
    VisionOffset=(X=10.0000000,Y=0.0000000,Z=8.0000000)
    HitPoints=300
    CollisionRadius=13.0000000
    CollisionHeight=15.0000000
}