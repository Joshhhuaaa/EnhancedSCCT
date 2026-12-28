class ESpeakerSystem extends Actor
	placeable
	SoundActor;

var() Array<Sound> SoundEventList;
var() Array<Actor> SpeakerList;
var() float		   LaunchInterval;
var() Sound        SpecialSoundEvent;
var() Sound        InterruptSoundEvent;
var   float		   CycleTime;
var   int		   LastSoundPlayed;
var   Pawn		   LocalPawn;
var   bool		   Disabled;

function PostBeginPlay()
{
	local int j;

	CycleTime = Level.TimeSeconds;
	bIgnoreStasis = true;
	Disabled = false;

	for (j = 0; j < SpeakerList.Length; j++)
	{
		if (EGameplayObject(SpeakerList[j]) != None)
		{
			EGameplayObject(SpeakerList[j]).SpeakerSystemMember = true;
			EGameplayObject(SpeakerList[j]).SpeakerSystemDisabled = false;
		}
	}
}

function PlayEventOnActiveSpeakers(Sound SndEvent)
{
	local int i, j;
	local bool ShouldPlay;
	local EGameplayObject GO;

	for (i = 0; i < SpeakerList.Length; i++)
	{
		ShouldPlay = false;

		for (j = 0; j < SpeakerList[i].m_ListOfZoneInfo.Length; j++)
		{
			if (LocalPawn.Region.Zone == SpeakerList[i].m_ListOfZoneInfo[j])
			{
				ShouldPlay = true;
				break;
			}
		}

		GO = EGameplayObject(SpeakerList[i]);
		if (GO != None)
		{
			if (GO.HitPoints <= 0 || GO.SpeakerSystemDisabled)
			{
				ShouldPlay = false;
			}
		}

		if (ShouldPlay)
		{
			SpeakerList[i].PlaySound(SndEvent, SLOT_SFX);
		}
	}
}

function Tick(float Delta)
{
	local int Draw;

	Super.Tick(Delta);

	if (Disabled)
		return;

	if (LocalPawn == None)
		LocalPawn = EchelonGameInfo(Level.Game).pPlayer.Pawn;

	if ((Level.TimeSeconds - CycleTime) >= LaunchInterval && SoundEventList.Length > 0)
	{
		//Pick a valid event
		Draw = RandRange(0, SoundEventList.Length - 1);

		while (Draw == LastSoundPlayed)
		{
			Draw = RandRange(0, SoundEventList.Length - 1);
		}

		LastSoundPlayed = Draw;

		PlayEventOnActiveSpeakers(SoundEventList[Draw]);

		CycleTime = Level.TimeSeconds;
	}
}

function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
{
	local int i;

	Super.Trigger(Other, EventInstigator, EventID);

	if (EventID == 'Deactivate')
	{
		Disabled = true;
	}
	else if (EventID == 'Activate')
	{
		Disabled = false;
	}
	else
	{
		//Stop all other events
		for (i = 0; i < SpeakerList.Length; i++)
		{
			SpeakerList[i].StopAllSoundsActor(false);
		}

		PlayEventOnActiveSpeakers(InterruptSoundEvent);
		PlayEventOnActiveSpeakers(SpecialSoundEvent);

		CycleTime = Level.TimeSeconds + GetSoundDuration(SpecialSoundEvent);
	}
}

defaultproperties
{
    bHidden=True
    bIgnoreStasis=True
}