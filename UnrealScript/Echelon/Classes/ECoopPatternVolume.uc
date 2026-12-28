class ECoopPatternVolume extends PhysicsVolume;

var(TriggerMode) enum _PatternVolumeTriggerMode
{
	AlwaysBoth,
	ByDistance,
} PatternVolumeTriggerMode;

var(PatternInfo) bool bTriggerOnce;
var(PatternInfo) Name PatternID;	//Id of the pattern to trigger
var(PatternInfo) Name JumpLabel;	//Label to jump to when the pattern is triggered
var				 bool bTriggered;
var(Constraints) float MaxDistance;	// used if trigger mode is byDistance

function PostBeginPlay()
{
	Super.PostBeginPlay();

	Priority = 4;
}

function Touch(actor Other)
{
	local Pawn P;
	local ECoopPlayerController EPC, peerEPC;
	local vector Delta;

	P = Pawn(Other);
	if (P == None)
		return;

	if (!P.bIsPlayerPawn)
		return;

	if (bTriggerOnce && bTriggered)
	{
		log("Already triggered");
		return;
	}

	EPC = ECoopPlayerController(P.Controller);

	if ((EPC != None) && (PatternID != '') && (JumpLabel != ''))
	{
		Level.SendPatternEvent(PatternID, JumpLabel, P.Controller);
		bTriggered = true;

		if (PatternVolumeTriggerMode == AlwaysBoth)
			Level.SendPatternEvent(PatternID, JumpLabel, EPC.GetPeerEPC());
		else if (PatternVolumeTriggerMode == ByDistance)
		{
			peerEPC = ECoopPlayerController(EPC.GetPeerEPC());
			Delta = EPC.Pawn.Location - peerEPC.Pawn.Location;
			Delta.Z = 0; // 2D
			if (VSize(Delta) < MaxDistance)
				Level.SendPatternEvent(PatternID, JumpLabel, peerEPC);
		}
	}
}

defaultproperties
{
    bTriggerOnce=True
    MaxDistance=1000.000000
    bStatic=False
    ColFlagPlayer=ECF_Detect
    ColFlagNPC=ECF_Detect
}
