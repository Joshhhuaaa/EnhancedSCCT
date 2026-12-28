class ELC04_MemorableChopper extends EGameplayObject;

enum eChopperEvent
{
	eChopEvent_Start,
	eChopEvent_Frame25,
	eChopEvent_Frame32,
	eChopEvent_Frame56,
};

enum ePawnState
{
	ePawnState_None,
	ePawnState_Bg,
	ePawnState_Mid,
	ePawnState_End,
};

struct stChopperPawnInfo
{
	var() EPawn			Pawn;
	var() ePawnState	State;
	var() name			AnimBegin;
	var() name			AnimMidNm, AnimMidAl;
	var() name			AnimEdNm, AnimEdAl;
};

var() stChopperPawnInfo	PilotInfo, TechInfo, SignalerInfo;
var() EGameplayObject	Chopper;
var() name				AnimChopperLanding;
var() eChopperEvent		eEvent;
var() bool				bAlerted;

var(ChopperEvent) name	FleePatternID, FleePatternLabel,
						LandPatternID, LandPatternLabel;

function PostBeginPlay()
{
	local MeshAnimation Anim;
	Anim = MeshAnimation(DynamicLoadObject("Npc.NPC_Lc04_Penthouse", class'MeshAnimation'));
	if (PilotInfo.Pawn != None)
	{
		PilotInfo.Pawn.LinkSkelAnim(Anim);
		PilotInfo.Pawn.bHidden = true;
	}
	if (TechInfo.Pawn != None)
	{
		TechInfo.Pawn.LinkSkelAnim(Anim);
		TechInfo.Pawn.bHidden = true;
	}
	if (SignalerInfo.Pawn != None)
		SignalerInfo.Pawn.LinkSkelAnim(Anim);

	// Unhide chopper
	SetHide(Chopper, true);

	PlayAnim(AnimChopperLanding);
	PauseAnim(0, true);
	SetAnimFrame(0, 0);

	Super.PostBeginPlay();
}

function SetHide(Actor obj, bool b)
{
	local int i;
	for (i = 0; i < obj.Attached.Length; i++)
	{
		if (obj.Attached[i].DrawType == DT_StaticMesh)
			obj.Attached[i].bHidden = b;
	}
	obj.bHidden = b;
}

function InitPawn(stChopperPawnInfo i, vector rel)
{
	//log("InitPawn" @ i.Pawn);
	if (i.Pawn == None)
		return;

	// Remove collision between pawns
	i.Pawn.ColFlagNpc = ECF_None;

	i.Pawn.PlayAnim(i.AnimBegin);
	i.Pawn.PauseAnim(i.Pawn.BASEMOVEMENTCHANNEL, true);
	i.Pawn.SetAnimFrame(i.Pawn.BASEMOVEMENTCHANNEL, 0);
	i.Pawn.BasicPhysics = PHYS_None;
	i.Pawn.SetPhysics(PHYS_None);

	i.Pawn.SetBase(Chopper);
	i.Pawn.SetRelativeLocation(rel);
	i.Pawn.SetRelativeRotation(rot(0, 0, 0));
}
function PlaySequence(out stChopperPawnInfo i)
{
	//log("PlaySequence" @ i.Pawn @ GetEnum(enum'ePawnState', i.State));
	if (i.Pawn == None || i.Pawn.bIsInert)
		return;
	switch (i.State)
	{
		case ePawnState_None:
			i.Pawn.PlayAnim(i.AnimBegin);
			i.State = ePawnState_Bg;
			break;

		case ePawnState_Bg:
			if (bAlerted)
				i.Pawn.PlayAnim(i.AnimMidAl);
			else
				i.Pawn.PlayAnim(i.AnimMidNm);
			i.State = ePawnState_Mid;
			break;

		case ePawnState_Mid:
			if (bAlerted)
				i.Pawn.PlayAnim(i.AnimEdAl);
			else
				i.Pawn.PlayAnim(i.AnimEdNm);
			i.Pawn.BasicPhysics = PHYS_RootMotion;
			i.Pawn.SetPhysics(PHYS_RootMotion);
			i.Pawn.SetBase(Chopper);
			i.State = ePawnState_End;
			break;

		case ePawnState_End:
			i.Pawn.ColFlagNpc = ECF_Block;
			i.Pawn.BasicPhysics = PHYS_Walking;
			i.Pawn.SetPhysics(PHYS_Walking);

			 // need to play something for RootMotion to disengage
			if (bAlerted)
				i.Pawn.PlayAnim('WaitCrPkFd1', 0.001, 0.1);
			else
				i.Pawn.PlayAnim('WaitStNmFd1', 0.001, 0.1);

			break;
	}
}

function ChopperSendEvent(name p, name l)
{
	if (p != '' && l != '')
		EchelonLevelInfo(Level).SendPatternEvent(p, l);
	p = '';
}

//
// Chopper animation notifies
//
function ChopperStart()
{
	//log("ChopperStart" @ bAlerted);
	eEvent = eChopEvent_Start;
	PlayAnim(AnimChopperLanding);
	if (bAlerted)
		ChopperSendEvent(FleePatternID, FleePatternLabel);
	SetPhysics(PHYS_RootMotion);

	// Unhide everything
	SetHide(Chopper, false);
	PilotInfo.Pawn.bHidden = false;
	TechInfo.Pawn.bHidden = false;

	PlaySequence(SignalerInfo);
}
function ChopperFrame25()
{
	//log("ChopperFrame25" @ bAlerted);
	eEvent = eChopEvent_Frame25;
	//if (bAlerted)
	//	ChopperSendEvent(FleePatternID, FleePatternLabel);
}
function ChopperFrame32()
{
	//log("ChopperFrame32" @ bAlerted);
	eEvent = eChopEvent_Frame32;
	PlaySequence(PilotInfo);
}
function ChopperFrame56()
{
	//log("ChopperFrame56" @ bAlerted);
	eEvent = eChopEvent_Frame56;
	PlaySequence(TechInfo);
}

// Called from EPawn::AnimEnd
function UnTrigger(Actor Other, Pawn EventInstigator)
{
	if (Other != Chopper)
		return;
	//log("UnTrigger on" @ EventInstigator);
	if (EventInstigator == PilotInfo.Pawn)
		PlaySequence(PilotInfo);
	else
		PlaySequence(TechInfo);
}

function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
{
	Super.Trigger(Other, EventInstigator, EventID);

	if (EventID == 'Toggle')
	{
		//log("Switching Alerted TRUE");
		bAlerted = true;
	}
	else if (EventID == 'Activate')
	{
		ChopperStart();
	}
}

function AnimEnd(int Channel)
{
//	log(self @ "AnimEnd" @ bAlerted);
	ChopperSendEvent(LandPatternID, LandPatternLabel);

	if (bAlerted)
		ChopperSendEvent(FleePatternID, FleePatternLabel);
	// Turn rotor off
}

function ReceiveMessage(EGameplayObject Sender, EGOMsgEvent Event)
{
	Super.ReceiveMessage(Sender, Event);

	if (Event == GOEV_TakeDamage && Sender == Chopper)
		bAlerted = true;

	//log("*** ReceiveMessage" @ Sender @ GetEnum(enum'EGOMsgEvent', Event) @ bAlerted);
}

auto state s_Start
{
	function BeginState()
	{
		InitPawn(PilotInfo, vect(76.083, -32.701, -43.43));
		InitPawn(TechInfo, vect(78.015, 36.404, -43.43));

		if (Chopper != None)
		{
			AttachToBone(Chopper, 'tagChopper');
			//log("Chopper" @ Chopper @ Chopper.base @ Chopper.relativeLocation @ Chopper.relativerotation);
		}
	}
}
/*
function tick(float d)
{
	log("Pilot" @ getenum(enum'ephysics', PilotInfo.Pawn.Physics) @ PilotInfo.Pawn.Base @ PilotInfo.Pawn.relativelocation);
}
*/

defaultproperties
{
    PilotInfo=(Pawn=None,State=ePawnState_None,AnimBegin="LC04SiNmNt1_Rob_Land_Bg",AnimMidNm="LC04SiNmNt1_Rob_Land_MidNm",AnimMidAl="LC04SiNmNt1_Rob_Land_MidAL",AnimEdNm="LC04SiNmNt1_Rob_Land_Ed",AnimEdAl="LC04SiNmNt1_Rob_Land_EdAL")
    TechInfo=(Pawn=None,State=ePawnState_None,AnimBegin="LC04SiNmNt1_Jason_Land_Bg",AnimMidNm="LC04SiNmNt1_Jason_Land_MidNm",AnimMidAl="LC04SiNmNt1_Jason_Land_MidAL",AnimEdNm="LC04SiNmNt1_Jason_Land_EdNm",AnimEdAl="LC04SiNmNt1_Jason_Land_EdAL")
    SignalerInfo=(Pawn=None,State=ePawnState_None,AnimBegin="LC04SiNmNt1_Michael_Signal",AnimMidNm="None",AnimMidAl="None",AnimEdNm="None",AnimEdAl="None")
    AnimChopperLanding="LC04_Chopper_Landing"
    DrawType=DT_Mesh
    Mesh=SkeletalMesh'Ingredients_skel.LC04_Chopper'
}
