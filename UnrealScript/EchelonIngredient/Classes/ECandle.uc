class ECandle extends EGameplayObjectLight;

var Emitter flame;
var Emitter smoke;
var vector	FlameOffset, SmokeOffset;
var pawn	mEventInstigator;
var bool	bUseMeshChange;

var Emitter			zippoFlame;
var EDynamicLight	zippoLight;

function SwitchFlame(bool bLit)
{
	//log("SwitchFlame" @ bLit @ mEventInstigator);
	if (bLit)
	{
		if (flame == None)
		{
			//log("SPAWN flame");
			flame = spawn(class'XEM_CandleFlame');
			flame.SetBase(self);
			flame.SetRelativeLocation(FlameOffset);
		}
		if (smoke != None)
			smoke.Kill();
		smoke = None;
	}
	else if (!bLit)
	{
		if (smoke == None)
		{
			//log("SPAWN smoke");
			smoke = spawn(class'XEM_CandleSmoke');
			smoke.SetBase(self);
			smoke.SetRelativeLocation(SmokeOffset);
		}
		if (flame != None)
		{
			flame.Trigger(None, None);
			flame = None;
		}
	}
}

auto state() s_On
{
	function BeginState()
	{
		Super.BeginState();
		SwitchFlame(true);

		// spawn interaction
		if (Interaction == None)
			Interaction = Spawn(InteractionClass, self);

		// Turn lights off
		TurnOn(AI_CHANGED_LIGHT_SWITCHED, mEventInstigator);
	}
	function EndState()
	{
		Super.EndState();
		SwitchFlame(false);

		// Turn lights off
		TurnOff(AI_CANDLE_OUT, mEventInstigator);

		// Remove interaction
		ResetInteraction();
	}
	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
		mEventInstigator = EventInstigator;
		GotoState('s_Blown', 'FromOn');
	}
}

function AiLitHisZippo(Pawn p)
{
	zippoFlame = spawn(class'XEM_CandleFlame');
	zippoFlame.Emitters[0].CoordinateSystem = PTCS_Relative;
	zippoFlame.Emitters[1].CoordinateSystem = PTCS_Relative;
	p.AttachToBone(zippoFlame, 'Tag_ZippoFlame');

	zippoLight = spawn(class'EDynamicLight');
	zippoLight.DiffuseRadius = 700.000000;
	zippoLight.SpecularRadius = 700.000000;
	zippoLight.LightEffect = LE_EPP_Omni;
	zippoLight.LightBrightness = 96;
	zippoLight.LightHue = 28;
	zippoLight.LightSaturation = 120;
	zippoLight.LightSpecularHue = 23;
	zippoLight.LightSpecularSaturation = 150;
	zippoLight.MaxDistance = 700.000000;
	zippoLight.bForceLightInclusion = true;
	//zippoLight.bHidden = false;
	p.AttachToBone(zippoLight, 'Tag_ZippoLight');
}
// Coming Candle when lit or AI when aborted
function EndEvent()
{
	//log("Candle endEvent" @ zippoFlame @ zippoLight);
	if (zippoFlame != None)
	{
		zippoFlame.Trigger(None, None);
		zippoFlame = None;
	}
	if (zippoLight != None)
	{
		zippoLight.Destroy();
		zippoLight = None;
	}
}


state() s_Blown
{
	function BeginState()
	{
		Super.BeginState();
		SwitchFlame(false);

		// Turn lights off
		TurnOff(AI_CANDLE_OUT, mEventInstigator);

		// Remove interaction
		ResetInteraction();
	}
	function EndState()
	{
		Super.EndState();
		if (bUseMeshChange)
			Skins.Remove(0, Skins.Length);
	}

	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		// E3_Patch
		if (EventID == 'AI_Zippo')
		{
			AiLitHisZippo(EventInstigator);
			return;
		}
		EndEvent();
		Super.Trigger(Other, EventInstigator, EventID);
		mEventInstigator = EventInstigator;
		GotoState('s_On');
	}
FromOn:
	Sleep(5);
Begin:
	if (bUseMeshChange)
		Skins[0] = SCX_basic_material'Gameobjects_Tex.Candle.Candle_Base_off';
}

defaultproperties
{
    FlameOffset=(X=0.0000000,Y=0.0000000,Z=12.0000000)
    SmokeOffset=(X=0.0000000,Y=0.0000000,Z=5.0000000)
    bUseMeshChange=True
    bElectricObject=False
    bShatterable=False
    Begin Object Class=ActionComponent Name=ActionComponent5
        Anim="ZippStNmLt2"
        OffsetLoc=(X=40.000000,Y=0.000000,Z=0.000000)
        Rot=(X=-1.000000,Y=0.000000,Z=0.000000)
        NbTriggerLeft=-1
    End Object
    ActionComponent=ActionComponent'EchelonIngredient.ActionComponent5'
    bUsePhysic=True
    InitialState="s_On"
    StaticMesh=StaticMesh'Gameobjects_Obj.Candle.Candle_on'
    InteractionClass=Class'EchelonIngredient.ECandleInteraction'
    Begin Object Class=EHkRigidBody Name=EHkRigidBodyCandle
        hkFriction=0.700000
        hkRestitution=0.200000
        hkLinearDamping=0.200000
        hkAngularDamping=5.000000
        hkShapeType=HST_Pill
        hkShapeAxis=HRB_AxisZ
        hkShapeSize=(X=0.000000,Y=3.000000,Z=10.000000)
    End Object
    HavokData=EHkRigidBody'EchelonIngredient.EHkRigidBodyCandle'
}