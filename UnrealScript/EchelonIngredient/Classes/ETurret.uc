class ETurret extends EBaseTurret
	native;

#exec OBJ LOAD FILE=..\Sounds\SCX_Turret.uax

enum eTurretEvent
{
	eTUREVT_On,
	eTUREVT_Off,
	eTUREVT_Engaged,
	eTUREVT_Malfunction,
};

struct native stTurretEventInfo
{
	var Material ScreenMat;
	var Material GlowMat;
	var Material LightMat;
};

// Console stuff
var	ETurretConsole				Console;
var array<stTurretEventInfo>	TurretMatInfos;
var int							ScreenMatIdx,
								GlowMatIdx,
								LightMatIdx;

function bool ExploseAtTheEnd()
{
	return true;
}

event SetDefaults()
{
	Super.SetDefaults();

	//if (SensorHeadMesh == None)
	SensorHeadMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.Turret.SCX_Turret_COLL", class'StaticMesh'));
//if (SensorBaseMesh == None)
	SensorBaseMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.Turret.SCX_TurretTripod_COLL", class'StaticMesh'));

	if (Mesh == None)
	{
		SetMesh(SkeletalMesh(DynamicLoadObject("Ingredients_skel.SCX_Turret_MK2", class'SkeletalMesh')));

		TurretMatInfos.Insert(0, 4);
		TurretMatInfos[0].ScreenMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretScreenC_ON", class'Material'));
		TurretMatInfos[0].GlowMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretGlow_ON", class'Material'));
		TurretMatInfos[0].LightMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretLight_ON", class'Material'));

		TurretMatInfos[1].ScreenMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretScreen_OFF", class'Material'));
		TurretMatInfos[1].GlowMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretGlow_OFF", class'Material'));
		TurretMatInfos[1].LightMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretLight_OFF", class'Material'));

		TurretMatInfos[2].ScreenMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretScreenC_Engage", class'Material'));
		TurretMatInfos[2].GlowMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretGlow_Engage", class'Material'));
		TurretMatInfos[2].LightMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretLight_Engage", class'Material'));

		TurretMatInfos[3].ScreenMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretScreen_MalFunc", class'Material'));
		TurretMatInfos[3].GlowMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretGlow_OFF", class'Material'));
		TurretMatInfos[3].LightMat = Material(DynamicLoadObject("Ingredients_Tex.SCX_TurretLight_OFF", class'Material'));

	}
}

cpptext
{
	virtual void EnteredState( const eSensorState &newState );
}

defaultproperties
{
    MuzzleOffset=(X=65.0000000,Y=0.0000000,Z=8.0000000)
    SoundBurstStart=Sound'SCX_Turret.Play_Sfx_Turret_Bur_1'
    SoundBurstEnd=Sound'SCX_Turret.StopNgo_Turret_Bur'
    VisionOffset=(X=-5.0000000,Y=0.0000000,Z=25.0000000)
    BodyBone="Root"
    Sound_Rot_Loop=Sound'SCX_Turret.Play_Sfx_Turret_Idle_1'
    Sound_Rot_End=Sound'SCX_Turret.Stop_Sfx_Turret_Idle_1'
    SoundZoom=Sound'SCX_Turret.Play_Sfx_Turret_Detect_1'
    SoundReverse=Sound'SCX_Turret.Play_Sfx_Turret_Switch_1'
    SoundDisable=Sound'SCX_Turret.Play_Sfx_turret_Off_1'
    bDamageable=True
    HitPoints=1875
    CollisionRadius=30.0000000
    CollisionHeight=120.0000000
}