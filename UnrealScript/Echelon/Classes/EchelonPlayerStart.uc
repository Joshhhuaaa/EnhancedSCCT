class EchelonPlayerStart extends PlayerStart;

var(Sound) SoundData array<Sound>	m_StartSounds;
var(Sound) SoundData Sound			AmbianceSounds[4];

var()				name		PatternID;		//Id of the pattern to trigger
var()				name		JumpLabel;		//Label to jump to when the pattern is triggered

var()(PlayerEvents)	name			UnconsciousPatternID,
									UnconsciousLabel;
var()(PlayerEvents) Actor			UnconsciousRevivePoint;
var()(PlayerEvents) float			UnconsciousTimer;
var()(PlayerEvents) array<EAIZone>	UnconsciousEAIZonesToDisable;
var()(PlayerEvents) Actor			ConversationTarget;

var int		NbTicks;
var bool	bInUse;

auto state s_initial
{
	function Tick(float Other)
	{
		local INT iSoundNb;

		NbTicks++;

		if (NbTicks > 1)
		{
			if (m_StartSounds.Length != 0)
			{
				for (iSoundNb = 0; iSoundNb < m_StartSounds.Length; iSoundNb++)
				{
					//Play sounds
					PlaySound(m_StartSounds[iSoundNb], SLOT_Ambient);
				}
			}

			SetReverbEffect(Region.Zone.ReverbEffect);

			if (EZoneInfo(Region.Zone).StartExploMusicWhenEntering)
			{
				if (EchelonLevelInfo(Level).MusicObj != None)
					EchelonLevelInfo(Level).MusicObj.SetExplorationMode(true, EZoneInfo(Region.Zone).FadeInExplo, EZoneInfo(Region.Zone).FadeInType, EZoneInfo(Region.Zone).MusicDelay);
			}
			else if (EZoneInfo(Region.Zone).StopExploMusicWhenEntering)
			{
				if (EchelonLevelInfo(Level).MusicObj != None)
					EchelonLevelInfo(Level).MusicObj.SetExplorationMode(false, 0.0f, FADE_LINEAR, EZoneInfo(Region.Zone).MusicDelay);
			}

			if (EchelonLevelInfo(Level).MusicObj != None)
				EchelonLevelInfo(Level).MusicObj.SetFlags(EZoneInfo(Region.Zone).PlayStress, EZoneInfo(Region.Zone).PlayStressHigh, EZoneInfo(Region.Zone).PlayFight, EZoneInfo(Region.Zone).PlayFisherFight, EZoneInfo(Region.Zone).SwitchExplorationMusics);

			Disable('Tick');
		}
	}
}

function SendInitialPattern()
{
	EchelonLevelInfo(Level).SendPatternEvent(PatternID, JumpLabel);
}

defaultproperties
{
    UnconsciousTimer=5.0000000
    bFindBaseOnBuild=False
    bStatic=False
}