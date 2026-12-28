class EMusic extends Actor
		native
		placeable
		SoundActor;

#exec OBJ LOAD FILE=..\Sounds\SCX_Mus_Common.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_SamOrganic.uax

const EXPLOA_NBPARTS = 14;
const FIGHT_NBPARTS = 8;

struct native MusicElement
{
	var() bool EndOfPart;
	var() Sound StopEvent;
	var() Sound PlayEvent;
	var() Sound EndOfPartEvent;
};

var bool CanChangeState;

var Array<EAIPawn> CurrentNPCs;

//DifferentTimers
var(Music)(Timers) float BufferFightTimer;
var(Music)(Timers) float BufferStressTimer;
var(Music)(Timers) float BufferStressHighTimer;
var(Music)(Timers) float BufferExploTimer;
var(Music)(Timers) float BufferAIZoneTimer;

//Sound events for music system
var(Music)(Themes) Sound Start_Explo;
var(Music)(Themes) Sound Start_Stress;
var(Music)(Themes) Sound Start_StressHigh;
var(Music)(Themes) Sound Start_Fight;

var(Music)(Themes) MusicElement Explo_Fight;
var(Music)(Themes) MusicElement Explo_Stress;
var(Music)(Themes) MusicElement Explo_StressHigh;

var(Music)(Themes) MusicElement Stress_Explo;
var(Music)(Themes) MusicElement Stress_StressHigh;
var(Music)(Themes) MusicElement Stress_Fight;

var(Music)(Themes) MusicElement StressHigh_Stress;
var(Music)(Themes) MusicElement StressHigh_Fight;

var(Music)(Themes) MusicElement Fight_Explo;
var(Music)(Themes) MusicElement Fight_StressHigh;

var(Music)(Themes) Sound Stop_Explo;		//Event used to stop Explo music - Layer 1
var(Music)(Themes) MusicElement Stop_Stress;		//Event used to stop Sress music - Layer 1
var(Music)(Themes) MusicElement Stop_StressHigh;	//Event used to stop Sress music - Layer 2
var(Music)(Themes) MusicElement Stop_Fight;		//Event used to stop Fight music - Layer 1

var(Music)(Themes_Alternate) Sound		  Start_Explo_Alt;
var(Music)(Themes_Alternate) MusicElement Explo_Fight_Alt;
var(Music)(Themes_Alternate) MusicElement Explo_Stress_Alt;
var(Music)(Themes_Alternate) MusicElement Explo_StressHigh_Alt;
var(Music)(Themes_Alternate) MusicElement Stress_Explo_Alt;
var(Music)(Themes_Alternate) MusicElement Fight_Explo_Alt;
var(Music)(Themes_Alternate) Sound		  Stop_Explo_Alt;

var(Music)(Punchs) Sound P_Fight;
var(Music)(Punchs) Sound P_Stress;

var Sound FisherFightMusic;
var Sound StopFisherFightMusic;

var bool ExploOn, StressOn, StressHighOn, FightOn, LowVolume, FailurePlayed;
var bool ExploDelayOn, HoldValue, FisherFight, StressOrMore, FisherFightLaunched;
var float CurrFade;
var float Delay, StartTime, LastStressedDist;
var ESoundFadeType CurrFadeType;
var Actor Current;
var Actor Next;
var Actor IdleTransiter;
var Array<Actor> StressedNPCs;

native(1667) final function bool IsNPCRelevantForMe(EAIPawn Pawn);

cpptext
{
	PROTECTABLE_FUNCTION virtual void PostBeginPlay();
}

function PostBeginPlay()
{
	log("---------------------- Object EMusic was spawned ------------------------------");
	Current = self;
	Next = Level;
	IdleTransiter = Level.Game;
	FailurePlayed = false;
}

function PlaySafeSound()
{
	if (!Level.bMultiplayerMap)
		EchelonGameInfo(Level.Game).pPlayer.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Relieved', SLOT_Barks);
}

function PlayMusic(MusicElement CurrMusic, bool bFight, bool ToIdle)
{
	local Actor Tmp;

	if (CurrMusic.EndOfPart)
	{
		//log("Playing EndOfPart" $ CurrMusic.EndOfPartEvent);
		Current.PlaySound(CurrMusic.EndOfPartEvent, SLOT_Music, 0.0, FADE_LINEAR, GetStartPart(bFight), true);
	}
	else
	{
		//log("Playing StopNGo");
		//log("Stop:" $ CurrMusic.StopEvent);
		Current.PlaySound(CurrMusic.StopEvent, SLOT_Music);
		if (ToIdle)
		{
			//log("Go Idle:" $ CurrMusic.PlayEvent);
			IdleTransiter.PlaySound(CurrMusic.PlayEvent, SLOT_Music, 0.0, FADE_LINEAR, GetStartPart(bFight), true);
		}
		else
		{
			//log("Go Normal:" $ CurrMusic.PlayEvent);
			Next.StopAllSoundsActor(false);
			Next.PlaySound(CurrMusic.PlayEvent, SLOT_Music, 0.0, FADE_LINEAR, GetStartPart(bFight), true);
		}

		Tmp = Next;
		Next = Current;
		Current = Tmp;
	}
}

function SwitchExplo()
{
	Start_Explo = Start_Explo_Alt;
	Explo_Fight = Explo_Fight_Alt;
	Explo_Stress = Explo_Stress_Alt;
	Explo_StressHigh = Explo_StressHigh_Alt;
	Stress_Explo = Stress_Explo_Alt;
	Fight_Explo = Fight_Explo_Alt;
	Stop_Explo = Stop_Explo_Alt;
}

function StartMusic(Sound CurrMusic)
{
	local Actor Tmp;

	Current.StopAllSoundsActor(false);
	Next.StopAllSoundsActor(false);
	if (CurrMusic == Start_Explo)
		Next.PlaySound(CurrMusic, SLOT_Music, CurrFade, CurrFadeType, GetStartPart(false), true);
	else
		Next.PlaySound(CurrMusic, SLOT_Music, 0.0f, FADE_LINEAR, GetStartPart(false), true);

	Tmp = Next;
	Next = Current;
	Current = Tmp;
}

function int GetStartPart(bool bFight)
{
	local int Part;

	if (bFight)
		Part = FIGHT_NBPARTS * LocalFRand();
	else
		Part = EXPLOA_NBPARTS * LocalFRand();

	if (Part > 0)
		Part -= 1;

	return Part;
}

function SetExplorationMode(bool bOn, float Fade, ESoundFadeType Type, float _Delay)
{
	if (_Delay == 0.0f)
	{
		ExploOn = bOn;

		if (ExploOn == false && ExploDelayOn == true)
		{
			ExploDelayOn = false;
		}
	}
	else
	{
		HoldValue = bOn;
		ExploDelayOn = true;
		Delay = _Delay;
		StartTime = Level.TimeSeconds;
	}

	CurrFade = Fade;
	CurrFadeType = Type;
}

function SetFlags(bool Str, bool StrHigh, bool Fight, bool Fisher, bool Switch)
{
	StressOn = Str;
	StressHighOn = StrHigh;
	FightOn = Fight;
	FisherFight = Fisher;

	if (Switch)
		SwitchExplo();
}

function Tick(float DeltaTime)
{
	if (ExploDelayOn)
	{
		if (Level.TimeSeconds > (StartTime + Delay))
		{
			ExploOn = HoldValue;
			ExploDelayOn = false;
		}
	}

	if (IdleTransiter == None)
		IdleTransiter = Level.Game;

	StressedNPCs.Remove(0, StressedNPCs.Length);
}

function CheckIsStressedIsNear()
{
	local float Dist;

	Dist = GetStressedDistance();

	if (Dist < 1000.0f && Dist > 0.0f)
		CheckForConversationInterruption(true);
}

function float GetStressedDistance()
{
	local vector SamPos;
	local int i;
	local float CurrDist;

	LastStressedDist = 10000.0f;

	SamPos = EchelonGameInfo(Level.Game).pPlayer.Pawn.Location;

	for (i = 0; i < StressedNPCs.Length; i++)
	{
		CurrDist = VSize(StressedNPCs[i].Location - SamPos);

		if (CurrDist < LastStressedDist)
		{
			LastStressedDist = CurrDist;
		}
	}

	return LastStressedDist;
}

function float GetClosestDistance()
{
	local vector SamPos;
	local int i;
	local float CurrDist;
	local float FinalDist;

	FinalDist = 10000000.0f;

	SamPos = EchelonGameInfo(Level.Game).pPlayer.Pawn.Location;

	for (i = 0; i < CurrentNPCs.Length; i++)
	{
		CurrDist = VSize(CurrentNPCs[i].Location - SamPos);

		if (CurrDist < FinalDist)
		{
			FinalDist = CurrDist;
		}
	}

	return FinalDist;
}

event LowerVolume()
{
	LowVolume = true;
}

event RestoreVolume()
{
	Current.ChangeSoundVolume(0.0f, 2.0f, FADE_POW_5);
	Next.ChangeSoundVolume(0.0f, 2.0f, FADE_POW_5);
	LowVolume = false;
}

auto state Idle
{
	function BeginState()
	{
		log(" --------- EMusic in Idle state --------- ");
		StressOrMore = false;
		LastStressedDist = 10000.0f;
		CheckForConversationContinuation();
	}

	function Tick(float DeltaTime)
	{
		local int i;
		local bool bStressA, bStressB, bFight;

		Global.Tick(DeltaTime);

		if (ExploOn)
		{
			StartMusic(Start_Explo);
			CurrFade = 0.0f;
			CurrFadeType = FADE_LINEAR;
			GotoState('s_ExploA');
		}
		else
		{
			//Scan NPC list to see if we must change state
			for (i = 0; i < CurrentNPCs.Length; i++)
			{
				if (CurrentNPCs[i] != None && CurrentNPCs[i].AI != None && CurrentNPCs[i].AI.Pattern != None && CurrentNPCs[i].Health > 0 && CurrentNPCs[i].bIsInert == false)
				{
					if (IsNPCRelevantForMe(CurrentNPCs[i]))
					{
						if (FightOn && bFight == false && CurrentNPCs[i].AI.Pattern.bInAttack) // NPC goes in fight mode
						{
							bFight = true;
						}
						else if (StressHighOn && bStressB == false && CurrentNPCs[i].AI.Pattern.bInSearch && CurrentNPCs[i].AI.Pattern.IsStressed()) // NPC Stress level goes beyond Alert Threshold
						{
							bStressB = true;
						}
						else if (StressOn && bStressA == false && CurrentNPCs[i].AI.Pattern.bInSearch && !CurrentNPCs[i].AI.Pattern.IsStressed()) // NPC Stress level goes beyond Curious Threshold
						{
							bStressA = true;
						}
					}
				}
			}

			if (bFight)
			{
				if (FisherFight)
				{
					StartMusic(FisherFightMusic);
					FisherFightLaunched = true;
				}
				else
				{
					StartMusic(Start_Fight);
					EchelonGameInfo(Level.Game).pPlayer.PlaySound(P_Fight, SLOT_Music);
				}
				GotoState('s_FightA');
			}
			else if (bStressB)
			{
				StartMusic(Start_StressHigh);
				EchelonGameInfo(Level.Game).pPlayer.PlaySound(P_Stress, SLOT_Music);
				GotoState('s_StressB');
			}
			else if (bStressA)
			{
				StartMusic(Start_Stress);
				EchelonGameInfo(Level.Game).pPlayer.PlaySound(P_Stress, SLOT_Music);
				GotoState('s_StressA');
			}
		}
	}
}

state s_ExploA
{
	function BeginState()
	{
		log(" --------- EMusic in ExploA state --------- ");
		SetTimer(BufferExploTimer, false);
		CanChangeState = false;
		StressOrMore = false;
		LastStressedDist = 10000.0f;
		CheckForConversationContinuation();

		if (LowVolume)
			LowerVolume();
	}

	function EndState()
	{
		RestoreVolume();
		SetTimer(0.f, false);
	}

	event LowerVolume()
	{
		Global.LowerVolume();
		Current.ChangeSoundVolume(-6.0f, 2.0f, FADE_POW_5);
		Next.ChangeSoundVolume(-6.0f, 2.0f, FADE_POW_5);
	}

	function Tick(float DeltaTime)
	{
		//Scan NPC list to see if we must change state
		local int i;
		local bool bStressA, bStressB, bFight;

		Global.Tick(DeltaTime);

		if (ExploOn == false)
		{
			Current.PlaySound(Stop_Explo, SLOT_Music);
			GotoState('Idle');
		}
		else
		{
			for (i = 0; i < CurrentNPCs.Length; i++)
			{
				if (CurrentNPCs[i].AI != None && CurrentNPCs[i].AI.Pattern != None && CurrentNPCs[i].Health > 0 && CurrentNPCs[i].bIsInert == false)
				{
					if (IsNPCRelevantForMe(CurrentNPCs[i]))
					{
						if (FightOn && bFight == false && CurrentNPCs[i].AI.Pattern.bInAttack) // NPC goes in fight mode
						{
							bFight = true;
						}
						else if (StressHighOn && bStressB == false && CurrentNPCs[i].AI.Pattern.bInSearch && CurrentNPCs[i].AI.Pattern.IsStressed()) // NPC Stress level goes beyond Alert Threshold
						{
							bStressB = true;
						}
						else if (StressOn && bStressA == false && CurrentNPCs[i].AI.Pattern.bInSearch && !CurrentNPCs[i].AI.Pattern.IsStressed()) // NPC Stress level goes beyond Curious Threshold
						{
							bStressA = true;
						}
					}
				}
			}

			if (bFight)
			{
				if (FisherFight)
				{
					Current.PlaySound(FisherFightMusic, SLOT_Music);
					FisherFightLaunched = true;
				}
				else
				{
					PlayMusic(Explo_Fight, true, false);
					EchelonGameInfo(Level.Game).pPlayer.PlaySound(P_Fight, SLOT_Music);
				}
				GotoState('s_FightA');
			}
			else if (bStressB)
			{
				PlayMusic(Explo_StressHigh, false, false);
				EchelonGameInfo(Level.Game).pPlayer.PlaySound(P_Stress, SLOT_Music);
				GotoState('s_StressB');
			}
			else if (bStressA)
			{
				PlayMusic(Explo_Stress, false, false);
				EchelonGameInfo(Level.Game).pPlayer.PlaySound(P_Stress, SLOT_Music);
				GotoState('s_StressA');
			}
		}
	}

	function Timer()
	{
		ExploOn = false;
		Current.PlaySound(Stop_Explo, SLOT_Music);
		GotoState('Idle');
	}
}

state s_StressA
{
	function BeginState()
	{
		log(" --------- EMusic in StressA state --------- ");
		SetTimer(BufferStressTimer, false);
		CanChangeState = false;
		StressOrMore = true;

		if (LowVolume)
			LowerVolume();
	}

	function EndState()
	{
		RestoreVolume();
		SetTimer(0.f, false);
	}

	event LowerVolume()
	{
		Global.LowerVolume();
		Current.ChangeSoundVolume(-6.0f, 2.0f, FADE_POW_5);
		Next.ChangeSoundVolume(-6.0f, 2.0f, FADE_POW_5);
	}

	function Tick(float DeltaTime)
	{
		//Scan NPC list to see if we must change state
		local int i;
		local bool bStressA, bStressB, bFight;

		Global.Tick(DeltaTime);

		for (i = 0; i < CurrentNPCs.Length; i++)
		{
			if (CurrentNPCs[i].AI != None && CurrentNPCs[i].AI.Pattern != None && CurrentNPCs[i].Health > 0 && CurrentNPCs[i].bIsInert == false)
			{
				if (IsNPCRelevantForMe(CurrentNPCs[i]))
				{
					if (FightOn && bFight == false && CurrentNPCs[i].AI.Pattern.bInAttack) // NPC goes in fight mode
					{
						bFight = true;
					}
					else if (StressHighOn && bStressB == false && CurrentNPCs[i].AI.Pattern.bInSearch && CurrentNPCs[i].AI.Pattern.IsStressed()) // NPC Stress level goes beyond Alert Threshold
					{
						bStressB = true;
					}
					else if (StressOn && bStressA == false && CurrentNPCs[i].AI.Pattern.bInSearch && !CurrentNPCs[i].AI.Pattern.IsStressed()) // NPC Stress level goes beyond Curious Threshold
					{
						bStressA = true;
					}

					if (CurrentNPCs[i].AI.Pattern.bInSearch)
					{
						StressedNPCs.Insert(0, 1);
						StressedNPCs[0] = CurrentNPCs[i];
					}
				}
			}
		}

		CheckIsStressedIsNear();

		if (bFight)
		{
			if (FisherFight)
			{
				Current.PlaySound(FisherFightMusic, SLOT_Music);
				FisherFightLaunched = true;
			}
			else
			{
				PlayMusic(Stress_Fight, true, false);
				EchelonGameInfo(Level.Game).pPlayer.PlaySound(P_Fight, SLOT_Music);
			}
			GotoState('s_FightA');
		}
		else if (bStressB)
		{
			PlayMusic(Stress_StressHigh, false, false);
			GotoState('s_StressB');
		}
		else if (!bStressA && CanChangeState)
		{
			PlaySafeSound();

			if (ExploOn == false)
			{
				PlayMusic(Stop_Stress, false, true);
				GotoState('Idle');
			}
			else
			{
				PlayMusic(Stress_Explo, false, false);
				GotoState('s_ExploA');
			}
		}
	}

	function Timer()
	{
		CanChangeState = true;
	}
}

state s_StressB
{
	function BeginState()
	{
		log(" --------- EMusic in StressB state --------- ");
		SetTimer(BufferStressHighTimer, false);
		CanChangeState = false;
		StressOrMore = true;

		if (LowVolume)
			LowerVolume();
	}

	function EndState()
	{
		RestoreVolume();
		SetTimer(0.f, false);
	}

	event LowerVolume()
	{
		Global.LowerVolume();
		Current.ChangeSoundVolume(-6.0f, 2.0f, FADE_POW_5);
		Next.ChangeSoundVolume(-6.0f, 2.0f, FADE_POW_5);
	}

	function Tick(float DeltaTime)
	{
		//Scan NPC list to see if we must change state
		local int i;
		local bool bStressA, bStressB, bFight;

		Global.Tick(DeltaTime);

		for (i = 0; i < CurrentNPCs.Length; i++)
		{
			if (CurrentNPCs[i].AI != None && CurrentNPCs[i].AI.Pattern != None && CurrentNPCs[i].Health > 0 && CurrentNPCs[i].bIsInert == false)
			{
				if (IsNPCRelevantForMe(CurrentNPCs[i]))
				{
					if (FightOn && bFight == false && CurrentNPCs[i].AI.Pattern.bInAttack) // NPC goes in fight mode
					{
						bFight = true;
					}
					else if (StressHighOn && bStressB == false && CurrentNPCs[i].AI.Pattern.bInSearch && CurrentNPCs[i].AI.Pattern.IsStressed()) // NPC Stress level goes beyond Alert Threshold
					{
						bStressB = true;
					}
					else if (StressOn && bStressA == false && CurrentNPCs[i].AI.Pattern.bInSearch && !CurrentNPCs[i].AI.Pattern.IsStressed()) // NPC Stress level goes beyond Curious Threshold
					{
						bStressA = true;
					}

					if (CurrentNPCs[i].AI.Pattern.bInSearch)
					{
						StressedNPCs.Insert(0, 1);
						StressedNPCs[0] = CurrentNPCs[i];
					}
				}
			}
		}

		CheckIsStressedIsNear();

		if (bFight)
		{
			if (FisherFight)
			{
				Current.PlaySound(FisherFightMusic, SLOT_Music);
				FisherFightLaunched = true;
			}
			else
			{
				PlayMusic(StressHigh_Fight, true, false);
				EchelonGameInfo(Level.Game).pPlayer.PlaySound(P_Fight, SLOT_Music);
			}
			GotoState('s_FightA');
		}
		else if (bStressA && !bStressB && CanChangeState)
		{
			PlayMusic(StressHigh_Stress, false, false);
			GotoState('s_StressA');
		}
		else if (!bStressA && !bStressB && CanChangeState)
		{
			if (ExploOn == false)
			{
				PlaySafeSound();
				PlayMusic(Stop_StressHigh, false, true);
				GotoState('Idle');
			}
			else
			{
				PlayMusic(StressHigh_Stress, false, false);
				GotoState('s_StressA');
			}
		}
	}

	function Timer()
	{
		CanChangeState = true;
	}
}

state s_FightA
{
	function BeginState()
	{
		log(" --------- EMusic in FightA state --------- ");
		SetTimer(BufferFightTimer, false);
		CanChangeState = false;
		StressOrMore = true;
		LastStressedDist = 10000.0f;
		CheckForConversationInterruption(false);

		if (LowVolume)
			LowerVolume();
	}

	function EndState()
	{
		RestoreVolume();
		SetTimer(0.f, false);
	}

	event LowerVolume()
	{
		Global.LowerVolume();
		Current.ChangeSoundVolume(-6.0f, 2.0f, FADE_POW_5);
		Next.ChangeSoundVolume(-6.0f, 2.0f, FADE_POW_5);
	}

	function Tick(float DeltaTime)
	{
		//Scan NPC list to see if we must change state
		local int i;
		local bool bStressB, bFight;

		Global.Tick(DeltaTime);

		if (!CanChangeState && FightOn)
			return;

		for (i = 0; i < CurrentNPCs.Length; i++)
		{
			if (CurrentNPCs[i].AI != None && CurrentNPCs[i].AI.Pattern != None && CurrentNPCs[i].Health > 0 && CurrentNPCs[i].bIsInert == false)
			{
				if (IsNPCRelevantForMe(CurrentNPCs[i]))
				{
					if (FightOn && bFight == false && CurrentNPCs[i].AI.Pattern.bInAttack) // NPC goes in fight mode
					{
						bFight = true;
					}
					else if (StressHighOn && bStressB == false && CurrentNPCs[i].AI.Pattern.bInSearch && CurrentNPCs[i].AI.Pattern.IsStressed()) // NPC Stress level goes beyond Alert Threshold
					{
						bStressB = true;
					}
				}
			}
		}

		if (bStressB == true && bFight == false)
		{
			if (FisherFightLaunched)
			{
				Current.PlaySound(StopFisherFightMusic, SLOT_Music);
				FisherFightLaunched = false;
			}

			PlayMusic(Fight_StressHigh, false, false);
			GotoState('s_StressB');
		}
		else if (bFight == false)
		{
			PlaySafeSound();

			if (FisherFightLaunched)
			{
				Current.PlaySound(StopFisherFightMusic, SLOT_Music);
				FisherFightLaunched = false;
			}

			if (ExploOn == false)
			{
				PlayMusic(Stop_Fight, false, true);
				GotoState('Idle');
			}
			else
			{
				PlayMusic(Fight_Explo, false, false);
				GotoState('s_ExploA');
			}
		}
	}

	function Timer()
	{
		CanChangeState = true;
	}
}

state s_DeadSam
{
	function BeginState()
	{
		log(" --------- EMusic in s_DeadSam state --------- ");
		ExploDelayOn = false;
		StressOrMore = false;
		if (!FailurePlayed)
		{
			Current.PlaySound(Sound'SCX_Mus_Common.StopNGo_Death', SLOT_Music);
			FailurePlayed = true;
		}
	}
}

state s_Success
{
	function BeginState()
	{
		log(" --------- EMusic in s_Success state --------- ");
		ExploDelayOn = false;
		StressOrMore = false;
		Current.PlaySound(Sound'SCX_Mus_Common.StopNGo_Success', SLOT_Music);
	}
}

state s_Failure
{
	function BeginState()
	{
		log(" --------- EMusic in s_Failure state --------- ");
		ExploDelayOn = false;
		StressOrMore = false;
		if (!FailurePlayed)
		{
			Current.PlaySound(Sound'SCX_Mus_Common.StopNGo_Failure', SLOT_Music);
			FailurePlayed = true;
		}
	}
}

state s_Revive
{
	function BeginState()
	{
		Current.StopAllSoundsActor(false);
		Next.StopAllSoundsActor(false);
	}
}

state s_Empty
{
}

defaultproperties
{
    BufferFightTimer=10.0000000
    BufferStressTimer=10.0000000
    BufferStressHighTimer=10.0000000
    BufferExploTimer=600.0000000
    BufferAIZoneTimer=15.0000000
    P_Stress=Sound'SCX_Mus_Common.Play_Mus_Gen_PunchStress'
    FisherFightMusic=Sound'SCX_Mus_Common.Play_SngEndFisherFight'
    StopFisherFightMusic=Sound'SCX_Mus_Common.Stop_SngEndFisherFight'
    bHidden=True
    bIgnoreStasis=True
}