////////////////////////////////////////////////////////////////////////////////////////////////////////////
//
////////////////////////////////////////////////////////////////////////////////////////////////////////////
class EPattern extends Actor
	native;

//Level of Stress
enum StressSteps
{
	S_Casual,
	S_NormalA,
	S_NormalB,
	S_Repetition,
	S_HighStressA,
	S_HighStressB
};

// State Names
var name NAME_Idle;
var name NAME_Pattern;
var name NAME_Player;
var name NAME_DefaultReact;
var name NAME_PEDBegin;

//Members
var	Controller				Members[10];
var	EPawn					Pawns[10]; //hack to have pointer to pawn when controller deleted
var Actor					SoundActors[8];
//var EPawn					LastSpeaker;
var array<EPawn>			SpeakersMember;

//Current Pattern State
var int				        CurrentCharacter;
var Name			        CurrentJumpLabel;
var GoalType				CurrentGoalExpected;
var Name					CurrentGoalID;
var Name					CurrentTransKey;
var EAIEvent		        TriggerEvent;
var bool					bNoStop;
var StressSteps				Stress_ReactionStep;
var bool					bAlreadyReceivedAIEvent;

//Default patterns
var EAIController			AI;
var int						CoverIdx;
var int						FinalIsRight;
var vector					CoverLocation;
var bool					bCoverFireNeeded;
var bool					bPrepareForCoverFire;
var bool					bReadyForCoverFire;
var bool					bInSearch;
var bool					bInAttack;
var bool					bPreSearchDone;
var bool					bPreAttackDone;
var bool					bInRevive;
var bool					bFinalApproach;
var bool					bReachingAlarmPanel;
var bool                    bIsCivilian;
var bool                    bIsSoldier;
var bool                    bIsDrone;
var bool					bProne;

var array<Pawn.sAction>			ActionObjects;

var MoveFlags				FastCoverWaitFlag;

var int	CurrentNPCChokeZone;

//States (Behaviors) Civilian
var Name Revive;
var Name ReachHelp;
var Name ReachAlarmSwitch;
var Name Search;
var Name TakeCover;
var Name Stay;
var Name LightSwitched;
var Name LightSearch;
var Name DeadBodyHelper;
var Name InitLeading;
var Name StateAction;
var Name StateFollower;
var Name StateDoor;
var Name StateLadder;

var Name StateWaitHelp;
var Name StateProvideHelp;
var Name StateNPCGrabbed;

//States (Behaviors) Soldier
var Name Fire;
var Name CoverFire;
var Name PeekFire;
var Name Defend;
var Name CloseCombat;
var Name AlarmCall;

var Name					NextStateName;
var Name					NextJumpLabel;
var bool					bNPCSeeEnemyDuringPeeking;
var bool					bDefault;
var float					Pattern_PerfTimer;
var float					LastReactionTime;
var float					LastShootTime;
var float					LastSearchRequest;
var float					LastTimeCoverFailed;
var vector					LastLocCoverFailed;
var float					bLastOrganicEventTime;

var Name					JumpLabelPrivate;

//Polling
var bool					PollResult;

//Utility flags
var bool					bInterrupted; //the pattern as been interrupt
var bool			        bInit;
var bool			        bDisableMessages;
var bool                    bEventExclusivity;
var bool                    bDisableEventTrigger;
var bool					bPolling;
var bool					bBlocking;

//Barks
var AIEventType				WaitBarkID;

//Speech
var bool					bIsRunning;
var bool					bSpeechOK;
var bool					PlayBeep;
var bool					NeverInterrupt;
var bool					NeverPlayBeep;

//Speech fallback
var bool					FallbackInterrupted;
var bool					FallbackLocked;
var string					FallbackString;
var	Sound					FallbackSound;
var int						FallbackMember;
var byte					FallbackEvent;
var Sound					CurrentSpeech;
var int						SpeechPriority;

//Laser Mic Stuff
var bool					LaserMicConv;
var Name					LaserSuccessLabel;
var Name					LaserFailureLabel;
var float					CurrentProgression;
var float					SessionProgress;
var int						LaserSucessThreshold;

var EAIEvent	NewEvent;
var EAIEvent	StateEvent;
var EAIEvent	SaveEvent;
var EAIEvent	ResettedEvent; //EAIEvent with default values. Never change these values! this is to reset an EAIEvent ==> StateEvent = ResettedEvent

//Stack Behavior
//var int			BehaviorID;
var int			CurrentBehaviorID;
var bool		bBehaviorAdded;
var bool		bShouldMakeReaction;
var bool		bShouldHandSignal;

var array<EAIEvent> BehaviorList;

var actor		CurrentChangedActor;
var AIEventType CurrentEventType;

var EchelonEnums.eTransmissionType CurrConvType;

//Follower & Leader Stuff
var bool		bLeaderReady;
var bool		bFollowerReady;
var bool		bIsInTeam;
var bool		bIsLeader;
var bool		bIsFollower;
var bool		bLocationFound;
var bool		bRetrieveStateEvent;
var float		FollowerGrabbedTimeStamp;
var vector		FollowerGrabbedLocation;

var name		ContinueLabel;
var Array<name>		BackupLabels;

var bool		bTeamFromPattern;

var EAIPawn		Follower;
var EAIPAwn		Leader;

var EAIPawn		Helper;
var EAIPawn		HelpRequester;

//Flare
var bool		bHasFlareInHand;
var EInventoryItem		Flare;

//Speed when controlled by pattern
var float		TargetMovementRatio;

//Latent

native(1407) final latent function Speech(string Text, sound SoundData, int CharacterIndex, optional byte Event, optional EchelonEnums.eTransmissionType Type, optional float progression, optional bool bGameOver);
native(1408) final latent function Talk(sound SoundData, int CharacterIndex, optional float delay, optional bool blatent, optional float progression, optional bool DontCheck);
native(1410) final latent function WaitForGoal(optional GoalType Type, optional int CharacterIndex, optional name Label, optional Name GoalID, optional bool bBlocking, optional Name TransID);
native(2232) final latent function WaitForBark(AIEventType EventID);
native(1686) final latent function BeginConversation(EchelonEnums.eTransmissionType Type, int Priority, optional string text, optional Sound Snd, optional int CharIndex, optional byte Event, optional bool LaserMic, optional int SuccessLevel, optional name SuccessLabel, optional name FailureLabel, optional int SpeakerOne, optional int SpeakerTwo, optional int SpeakerThree, optional int SpeakerFour, optional int SpeakerFive, optional bool NeverInterrupt, optional bool NeverBeep);
native(1334) final latent function LatentPlaySound(int iActor, sound Sound, optional ESoundSlot Slot, optional float Fade, optional ESoundFadeType FadeType, optional float dbValue, optional bool Mask);
native(1336) final latent function WaitForSound(int CharacterIndex, sound Sound);

//General functions

native(1416) final function ProcessAI();
native(1425) final function StopSpeech();
native(1426) final function ResetGoals(int CharacterIndex, optional Name GoalID, optional bool bKeepReactions, optional bool bKeepLowerPriority, optional int MinPriority);
native(1427) final function DisableMessages(bool bDisableAIEvents, optional bool bDisableTriggers);
native(1428) final function SetFlags(out int Variable, bool Value);
native(2270) final function ChangeVariableValue(out int Variable, int Value, PEDVarModType ModType);
native(1429) final function CheckFlags(int Variable, bool bCheck, name JumpLabel);
native(2271) final function CheckVariables(int LeftOperand, PEDOperatorType Operator, int RightOperand, name JumpLabel);
native(1430) final function Jump(name JumpLabel);
native(1431) final function EventJump(name JumpLabel);
native(1432) final function GotoPatternState(name State, optional name JumpLabel, optional bool bSafe);
native(1433) final function End();
native(1434) final function GotoPatternLabel(name JumpLabel);
native(1435) final function JumpRandom(name JumpLabel1, float Limit1, optional name JumpLabel2, optional float Limit2, optional name JumpLabel3, optional float Limit3, optional name JumpLabel4, optional float Limit4, optional name JumpLabel5, optional float Limit5);
native(1436) final function SendUnrealEvent(name EventName, optional name EventID);
native(1437) final function SendPatternEvent(name PatternID, name JumpLabel, optional Controller PlayerControllerInstigator);
native(3333) final function AddObjectiveToMission(string package, string section, string key, string ID, ePSObjectiveType type, int ratingpt, optional ePSObjectiveRule rule, optional float TimeLimit, optional int ObjectivePriority, optional string detailkey);
native(2222) final function RemoveObjectiveFromMission(string ID, optional ePSObjectiveStatus Status);
native(2235) final function CheckNPCState(int MemberIndex, name JumpLabel, eNPCState NPCState);
native(2236) final function ShakeCamera(int Strength, int Speed, int FadeOut);
native(2238) final function EndMission(bool bMissionComplete, optional int iFailureType);
native(2239) final function MultipleCheck(int CT1, int CT2, int CT3, int CT4, int MS1, int MS2, int MS3, int MS4, int FS1, int FS2, int FS3, int FS4, int FV1, int FV2, int FV3, int FV4, name JumpLabel);
native(2252) final function KillNPC(Name VictimTag, optional Name KillerTag);
native(2265) final function Teleport(int MemberIndex, Name TeleportToActorTag, optional bool bDisableIt, optional bool bGhostIt, optional Name EAIZoneActorTag);
native(2267) final function TriggerDynamicEvent(name DynamicEventID);
native(2269) final function ChangeNavigationMesh(int MemberIndex, Name NavMesh, optional Name SubNavMesh, optional Name RetreatHelperActorTag);
native(2272) final function DisplaySleep(float SleepTime);
native(2274) final function GoToBaseAlert(optional Name EAIZoneActorTag);
native(2275) final function StopDisplayingSleep();
native(2320) final function FadeToBlack(bool bReverse);
native(2328) final function ChangeSamMesh(name MeshName);
native(2329) final function AttacksNeverKill(bool bReset);
native(2330) final function CheckAlertLevel(int AlertLevel, name JumpLabel);
native(2331) final function AddNote(string package, string section, string key);
native(2332) final function SetDistanceFog(Name ZoneTag, float _fStartDist, float _fEndDist, float _fDensity, float _fTargetDelay);
native(2333) final function SendAIEvent(int MemberIndex, AIEventType aAIEventType, optional Name RefActorTag);
native(2336) final function FollowerLeader(bool bStart, int MemberFollower, optional int MemberLeader);
native(2337) final function AttachObjectToBone(int MemberIndex, Name ObjectActorTag, Name BoneName, bool Detach);
native(2338) final function SetEnemy(int MemberIndex, Name EnemyTag);
native(2341) final function ChangeObjectiveBeaconStatus(string BeaconID, bool bShowBeacon, optional int NewBeaconPosition, optional string RoomID, optional bool bShowRoom);
native(2179) final function bool IsEventOrganic(EAIEvent aiType);
native(2339) final function bool IsDestinationReachable(vector DestinationLocation);
native(3469) final function RemoveChangedActorPLUS(EAIEvent aEAIEvent, optional bool bRemoveFromChangedActors);
native(3471) final function CheckForDrawGun();
native(3472) final function PopUpMessage(string package, string section, string key, optional bool bTraining, optional bool bPropagate);
native(2180) final function SetStress();
native(3487) final function bool IsBodyReachableForRevive(actor body, out vector GoToLocation);
native(3495) final function actor IsSomeoneAbleToReachBody(actor body);

native(2225) final function SendPreSearchPatternEvent();
native(2240) final function SendPostSearchPatternEvent();
native(2226) final function SendPreAttackPatternEvent();
native(2241) final function SendPostAttackPatternEvent();

native(1441) final function SendOtherGroupMemberInPostSearch();

//Behavior stack
native(2246) final function ResetBehaviors();
native(2247) final function AddBehavior(Name StateName, Name Label, optional EAIEvent aiEvent, optional int OwnerID, optional bool bInsertAfterCurrent);
native(2248) final function AddAndGoToNextBehavior(Name StateName, Name Label, optional EAIEvent aiEvent, optional int OwnerID);
native(2249) final function GoToNextBehavior(optional bool bAddCurrent);
native(2250) final function UpdateBehavior(int behaviorID, EAIEvent newEvent);
native(2254) final function int GetTopBehaviorID();
native(2263) final function CleanUpAndGoToNextBehavior(Name StateName, Name Label, optional EAIEvent aiEvent);
native(2273) final function RetrieveStack(EAIPawn destPawn, optional bool bIgnoreCurrentEvent);
native(3470) final function bool IsRelatedEvent(EAIEvent CurrentEvent, EAIEvent IncomingEvent);


native(2256) final function AddCurrentBehaviorToTop(Name StateName, Name Label, optional EAIEvent aiEvent, optional int OwnerID);
native(2257) final function RemoveTopBehavior();
native(2258) final function SwitchBehaviorIfNecessary(Name NewBehavior);
native(2259) final function NPCInert();
native(2262) final function SendAIMessage(Actor npc, EAIEvent aiEvent);


//Goals
native(1439) final function Goal_Set(int MemberIndex, GoalType Type, Name GoalID, byte Priority, optional Vector Location, optional Name FocusTag, optional Name TargetTag, optional Name Tag, optional Name Anim, optional bool Flag, optional float value, optional MoveFlags MoveFlag, optional vector Direction, optional MoveFlags WaitFlags, optional bool FlagB, optional bool FlagC, optional bool FlagD, optional bool FlagE, optional bool FlagF, optional name TagB, optional float fValueD, optional sound SoundData, optional int IndexC, optional Name TagE, optional float fValueE, optional bool FlagI, optional float fValueF, optional bool FlagO);
native(1440) final function Goal_Default(int MemberIndex, GoalType Type, Name GoalID, byte Priority, optional Vector Location, optional Name FocusTag, optional Name TargetTag, optional Name Tag, optional Name Anim, optional bool Flag, optional float value, optional MoveFlags MoveFlag, optional vector Direction, optional MoveFlags WaitFlags, optional float fValueE, optional float fValueF);
//native(1441) final function Goal(int MemberIndex, GoalType	Type, byte Priority, optional Vector	Location, optional Name	FocusTag, optional Name	TargetTag, optional Name Tag, optional Name Anim, optional bool Flag, optional float value, optional MoveFlags MoveFlag, optional vector Direction, optional MoveFlags WaitFlags);
native(1442) final function GOAL_MoveTo(Name GoalID, int Priority, Vector Location, MoveFlags MoveFlag, optional Vector Focus, optional bool bForcedPath, optional bool bBackward, optional bool bUseCoverPath, optional bool bShoot, optional Name Anim, optional float Speed, optional Name BlenOverAnim, optional bool bInfiniteBlendOver, optional Name BlenOverBone, optional bool bUseShortestEnemy, optional bool bStopAtGoal);
native(1443) final function GOAL_Wait(Name GoalID, int Priority, optional MoveFlags WaitFlag, optional vector Focus, optional float Timer, optional Name LoopAnim,  optional actor Target, optional float BlendToAlpha, optional bool bAimAtFocus, optional Name OverlayBone, optional bool bNoResetBlendChannel, optional float fSpeedRatio);
native(1444) final function GOAL_Anim(Name GoalID, optional Name TransID, optional int Priority, optional Name Anim, optional MoveFlags WaitFlag, optional actor Target, optional vector focus, optional bool bBackward, optional float ForwardDist, optional vector Location, optional vector Dir, optional bool bTween, optional Name OverlayBone, optional int DynEventIdx, optional bool bRootMotion, optional bool bDummyAttach, optional bool bMirrorAnim, optional bool bLookAtDuringAnim, optional bool bFastHurtAnim, optional Name TagE, optional float AnimRate, optional float TweeningTime, optional bool bAccelerateIfInAttack, optional bool bErasable, optional int iNumCycles, optional bool bHeadFocus);
native(1485) final function Reaction(EAIEvent aiEvent);
native(1471) final function UpdateGoal(Name GoalID, optional MoveFlags MoveFlag, optional Vector Location, optional Vector Focus, optional bool Flag, optional Actor Target, optional bool FlagB, optional Name Anim, optional float value, optional Name AnimB, optional bool FlagC, optional bool FlagF, optional bool FlagG, optional int Index, optional Name Tag, optional Name TagF, optional float fValueE, optional float fValueF, optional int IndexD);
native(2223) final function GOAL_Shoot(Name GoalID, int Priority, Actor Target, optional MoveFlags WaitFlag, optional bool bForceFire, optional Name Anim, optional float Timer, optional vector StrictFocus, optional bool bSpecialFire, optional bool bCoverFire, optional bool bNoTween, optional bool bForceGunUp);
native(1445) final function GOAL_Throw(Name GoalID, int Priority, string ObjectType, Name Anim, vector Target, optional float ReleasePercentage, optional float ExplodeTime, optional bool bIsUnderThrow, optional bool bIsLeftThrow, optional bool bAlreadyExists, optional Actor Object);
native(1447) final function GOAL_UseMachinery(Name GoalID, int Priority, Actor Target);

native(1446) final function SetStaticBlend(Name Anim, float Alpha, optional Name RootBone);
native(1448) final function ResetLatent();
native(2268) final function bool IsCurrentGoalDefault();
native(3466) final function	bool IsCurrentGoalFromScriptedPattern();

native(3054) final function bool IsStressed();
event bool IsSuspicious()
{
	return false;
}

event bool IsHandlingEvent(EAIEvent aiEvent)
{
	return false;
}

event NotifyFlareLightOut();
event bool HasFlare()
{
	return false;
}
event NotifyEnterDoorRadius(eDoorStatus doorStatus);

function NotifyAction();
function NotifyWeapon1();
function NotifyLight();
function NotifyFlashlight();
function bool IsInOutOfNavMeshSearch()
{
	return false;
}
function Stunned();
event PollingTick(float DeltaSeconds);
event OtherTick(float DeltaSeconds);
event bool InternEventShouldInterrupt(EAIEvent E)
{
	return false;
}

//
//Conversation/Interrogation
//
function AbortSpeech()
{
	// Stop all sounds
	StopSpeech();
	//StopSleep();

	Close(true);

	//Tell the audio that the speech is over
	CurrConvType = TR_NONE;
	NotifyAudioEndConversation();

	GotoState('');
}
event Close(optional bool bInterrupted)
{
	// Close conversation segment
	bIsRunning = false;

	// Notify Npc interaction conversation segment is over
	// When not interrupted, this is the normal Close from pattern
	if (!bInterrupted && ENpcZoneInteraction(Owner) != None)
		ENpcZoneInteraction(Owner).PostInteract(Members[0]);
}
function EndConversation(optional bool bCompleted)
{
	local name label;

	// Completely remove a speech from the Npc interaction
	if (bCompleted && ENpcZoneInteraction(Owner) != None)
		ENpcZoneInteraction(Owner).SpeechEnded();

	FallbackInterrupted = false;
	FallbackLocked = false;
	FallbackString = "";
	FallbackSound = None;
	FallbackMember = 0;
	FallbackEvent = 0;

	if (EchelonLevelInfo(Level) != None && EchelonLevelInfo(Level).MusicObj != None)
		EchelonLevelInfo(Level).MusicObj.RestoreVolume();

	if (CurrConvType != TR_INTERROGATION)
	{
		CurrConvType = TR_NONE;
		NotifyAudioEndConversation();

		if (BackupLabels.Length != 0 && !LaserMicConv)
		{
			label = BackupLabels[0];
			BackupLabels.Remove(0, 1);
			Jump(label);
		}
	}

	if (LaserMicConv)
	{
		LaserMicConv = false;

		if (LaserSucessThreshold <= SessionProgress)
		{
			Members[0].Pawn.PlaySound(Sound'SCX_FisherGadget.Play_Sfx_EEV_Lock', SLOT_Interface);
			GotoPatternLabel(LaserSuccessLabel);
		}
		else
			GotoPatternLabel(LaserFailureLabel);

		LaserSucessThreshold = 0;
		LaserSuccessLabel = '';
		LaserFailureLabel = '';
		CurrentProgression = 0;
		SessionProgress = 0;
		SetLaserMicSession(false);
	}
}


//events
event bool ReflexCallBack(EAIEvent Event)
{
	return false;
}
event EventCallBack(EAIEvent Event, Actor TriggerActor)
{
}
event AdjustDefaultPatternState(GoalType _GoalT)
{
}

event DoorOpenTypeIs(eOpenDoorType openType, actor door, vector vDoorMiddle)
{
}

event bool CanPerformSwitchTransition()
{
	return true;
}

event PostSwitchTransition()
{
}

function SendBarkRequest(AIEventType EventID, optional EPawn Partner, optional EBarkChoice eBarkChoice, optional int StressStep)
{
	AI.AIManager.BarkManager.SendBarkRequest(AI.EPawn, EventID, true, Partner, eBarkChoice, StressStep);
}

//---------------------------------------[Frederic Blais]-----
//
// StopPattern
//
// Description: Stop execution and stop voices
//
//------------------------------------------------------------
event StopPattern()
{
	StopSpeech();

	if (CurrConvType != TR_NONE)
	{
		Close(false);
		CurrConvType = TR_NONE;
		NotifyAudioEndConversation();
	}

	BackupLabels.Remove(0, BackupLabels.Length);

	//reset state
	//GotoState('idle');
	EventJump('PEDEnd');
}

//---------------------------------------[Frederic Blais]-----
//
//
//------------------------------------------------------------
function plog(coerce string S)
{
	if (AI != None)
		log(AI.EPawn.Tag $ " (" $ AI.EPawn $ "): " $ S, , LPATTERN);
	else
		log(S, , LPATTERN);
}


//---------------------------------------[Frederic Blais]-----
//
// PostBeginPlay
//
// Description: Post init.
//
//------------------------------------------------------------------------
function PostBeginPlay()
{
	local int i;

	Super.PostBeginPlay();
	InitPattern(); //Init members

	//hack
	for (i = 0; i < 10; i++)
	{
		if (Members[i] != None)
			Pawns[i] = EPawn(Members[i].Pawn);
	}

	bSpeechOK = true;
}

//--------------------------------------------------[Frederic Blais]-----
// InitPattern
//
//
//------------------------------------------------------------------------
function InitPattern()
{
	/* TODO multiplayer - use the pattern initiator instead of the local player */

	Members[0] = EchelonGameInfo(Level.Game).pPlayer;

	if (Controller(Owner) != None)
		Members[1] = Controller(Owner);
}

//--------------------------------------------------[Frederic Blais]-----
// DisplayDebug
//
//
//------------------------------------------------------------------------
function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	local String T;
	local String S;

	Canvas.DrawColor.B = 200;
	Canvas.DrawColor.R = 170;
	Canvas.DrawColor.G = 255;

	T = "PATTERN  State: " $ GetStateName() $ "  TriggerEvent:  ";

	S = GetAIEventString(TriggerEvent.EventType);

	T = T $ S;

	Canvas.DrawText(T, false);
	YPos += YL;
	Canvas.SetPos(4, YPos);
}




//--------------------------------------------------[Frederic Blais]-----
// GetTriggerEventString
//
//
//------------------------------------------------------------------------
event String GetAIEventString(AIEventType sEventType)
{
	switch (sEventType)
	{
		case AI_ACKNOWLEDGE: return "AI_ACKNOWLEDGE"; break;
		case AI_ALARM: return "AI_ALARM"; break;
		case AI_ALARM_REQUEST: return "AI_ALARM_REQUEST"; break;
		case AI_BACKUP_ATTACK: return "AI_BACKUP_ATTACK"; break;
		case AI_BACKUP_SEARCH: return "AI_BACKUP_SEARCH"; break;
		case AI_BARK_LIGHT_SWITCHED_OFF: return "AI_BARK_LIGHT_SWITCHED_OFF"; break;
		case AI_BARK_LIGHT_SWITCHED_ON: return "AI_BARK_LIGHT_SWITCHED_ON"; break;
		case AI_BARK_SEARCH_STATUS_ENEMY_END: return "AI_BARK_SEARCH_STATUS_ENEMY_END"; break;
		case AI_BARK_SEARCH_STATUS_GENERIC_UNREACHABLE: return "AI_BARK_SEARCH_STATUS_GENERIC_UNREACHABLE"; break;
		case AI_BARK_SECSEARCH_STATUS_ENEMY_END: return "AI_BARK_SECSEARCH_STATUS_ENEMY_END"; break;
		case AI_CANDLE_OUT: return "AI_CANDLE_OUT"; break;
		case AI_CASUAL_EVENT: return "AI_CASUAL_EVENT"; break;
		case AI_CHANGED_DOOR_BROKEN: return "AI_CHANGED_DOOR_BROKEN"; break;
		case AI_CHANGED_DOOR_OPENING: return "AI_CHANGED_DOOR_OPENING"; break;
		case AI_CHANGED_BROKEN_OBJECT: return "AI_CHANGED_BROKEN_OBJECT"; break;
		case AI_CHANGED_BROKEN_CAMERA: return "AI_CHANGED_BROKEN_CAMERA"; break;
		case AI_CHANGED_DEAD: return "AI_CHANGED_DEAD"; break;
		case AI_CHANGED_FLYING_OBJECT: return "AI_CHANGED_FLYING_OBJECT"; break;
		case AI_CHANGED_GRENADE: return "AI_CHANGED_GRENADE"; break;
		case AI_CHANGED_LIGHT_OUT: return "AI_CHANGED_LIGHT_OUT"; break;
		case AI_CHANGED_LIGHT_SWITCHED: return "AI_CHANGED_LIGHT_SWITCHED"; break;
		case AI_CHANGED_MALFUNCTIONING: return "AI_CHANGED_MALFUNCTIONING"; break;
		case AI_JAMMED_CAMERA: return "AI_JAMMED_CAMERA"; break;
		case AI_CHANGED_UNCONSCIOUS: return "AI_CHANGED_UNCONSCIOUS"; break;
		case AI_CHANGED_WALLMINE: return "AI_CHANGED_WALLMINE"; break;
		case AI_CHANGED_FOG: return "AI_CHANGED_FOG"; break;
		case AI_CHANGED_OBJECT: return "AI_CHANGED_OBJECT"; break;
		case AI_CHANGED_DEVICE_ON: return "AI_CHANGED_DEVICE_ON"; break;
		case AI_CHANGED_DEVICE_OFF: return "AI_CHANGED_DEVICE_OFF"; break;
		case AI_CHANGED_DEVICE_HACKED: return "AI_CHANGED_DEVICE_HACKED"; break;
		case AI_CHANGED_TURRET: return "AI_CHANGED_TURRET"; break;
		case AI_CHANGED_DOOR_OPENED: return "AI_CHANGED_DOOR_OPENED"; break;
		case AI_COOP_DEAD: return "AI_COOP_DEAD"; break;
		case AI_DEAD: return "AI_DEAD"; break;
		case AI_DESTINATION_OCCUPIED: return "AI_DESTINATION_OCCUPIED"; break;
		case AI_ENEMY_CHANGED: return "AI_ENEMY_CHANGED"; break;
		case AI_ENEMY_DEAD: return "AI_ENEMY_DEAD"; break;
		case AI_EXTERN_EVENTS: return "AI_EXTERN_EVENTS"; break;
		case AI_FOLLOWER_REACT: return "AI_FOLLOWER_REACT"; break;
		case AI_FOLLOWER_READY: return "AI_FOLLOWER_READY"; break;
		case AI_FOUND_DEAD_BODY: return "AI_FOUND_DEAD_BODY"; break;
		case AI_CHANGED_ENEMY_DEAD: return "AI_CHANGED_ENEMY_DEAD"; break;
		case AI_GET_DOWN: return "AI_GET_DOWN"; break;
		case AI_GOAL_COMPLETE: return "AI_GOAL_COMPLETE"; break;
		case AI_GOAL_FAILURE: return "AI_GOAL_FAILURE"; break;
		case AI_GO_OUT_STATE_DOOR: return "AI_GO_OUT_STATE_DOOR"; break;
		case AI_GO_STATE_DOOR: return "AI_GO_STATE_DOOR"; break;
		case AI_GO_OUT_STATE_LADDER: return "AI_GO_OUT_STATE_LADDER"; break;
		case AI_GO_STATE_LADDER: return "AI_GO_STATE_LADDER"; break;
		case AI_REACHED_ALARMCALL: return "AI_REACHED_ALARMCALL"; break;
		case AI_GO_STATE_FOLLOWER: return "AI_GO_STATE_FOLLOWER"; break;
		case AI_GO_STATE_FOLLOWER_FROMSCRIPTEDPATTERN: return "AI_GO_STATE_FOLLOWER_FROMSCRIPTEDPATTERN"; break;
		case AI_GRABBED: return "AI_GRABBED"; break;
		case AI_HEAR_ALARM: return "AI_HEAR_ALARM"; break;
		case AI_HEAR_BIG_SHATTER: return "AI_HEAR_BIG_SHATTER"; break;
		case AI_HEAR_DISFUNCTION: return "AI_HEAR_DISFUNCTION"; break;
		case AI_HEAR_DOOR: return "AI_HEAR_DOOR"; break;
		case AI_HEAR_EXPLOSION: return "AI_HEAR_EXPLOSION"; break;
		case AI_HEAR_FIRE_ALARM: return "AI_HEAR_FIRE_ALARM"; break;
		case AI_HEAR_GAZ: return "AI_HEAR_GAZ"; break;
		case AI_HEAR_GRENADE: return "AI_HEAR_GRENADE"; break;
		case AI_HEAR_GUNFIRE: return "AI_HEAR_GUNFIRE"; break;
		case AI_HEAR_GUN_RELOAD: return "AI_HEAR_GUN_RELOAD"; break;
		case AI_HEAR_WHISTLE: return "AI_HEAR_WHISTLE"; break;
		case AI_HEAR_HEAVY_FOOTSTEP: return "AI_HEAR_HEAVY_FOOTSTEP"; break;
		case AI_HEAR_OBJECT: return "AI_HEAR_OBJECT"; break;
		case AI_HEAR_OTHER_ENEMY: return "AI_HEAR_OTHER_ENEMY"; break;
		case AI_HEAR_QUIET_FOOTSTEP: return "AI_HEAR_QUIET_FOOTSTEP"; break;
		case AI_HEAR_RICOCHET: return "AI_HEAR_RICOCHET"; break;
		case AI_HEAR_SCREAM: return "AI_HEAR_SCREAM"; break;
		case AI_HEAR_SMALL_SHATTER: return "AI_HEAR_SMALL_SHATTER"; break;
		case AI_HEAR_LITTLE_VOICE: return "AI_HEAR_LITTLE_VOICE"; break;
		case AI_HEAR_VOICE: return "AI_HEAR_VOICE"; break;
		case AI_HEAR_SHOUT: return "AI_HEAR_SHOUT"; break;
		case AI_HEAR_WHISPER: return "AI_HEAR_WHISPER"; break;
		case AI_HELP_REQUEST: return "AI_HELP_REQUEST"; break;
		case AI_HIGH_IMPORTANCE: return "AI_HIGH_IMPORTANCE"; break;
		case AI_HIT_ENEMY: return "AI_HIT_ENEMY"; break;
		case AI_INCOMING_PAWN: return "AI_INCOMING_PAWN"; break;
		case AI_INTERN_EVENTS: return "AI_INTERN_EVENTS"; break;
		case AI_INTERRUPTED_CONV: return "AI_INTERRUPTED_CONV"; break;
		case AI_JOIN_FINAL: return "AI_JOIN_FINAL"; break;
		case AI_LEADER_CHANGED_EVENT: return "AI_LEADER_CHANGED_EVENT"; break;
		case AI_LEADER_DOOR_END: return "AI_LEADER_DOOR_END"; break;
		case AI_LEADER_DOOR_START: return "AI_LEADER_DOOR_START"; break;
		case AI_LOST_ENEMY: return "AI_LOST_ENEMY"; break;
		case AI_LOW_IMPORTANCE: return "AI_LOW_IMPORTANCE"; break;
		case AI_MEDIUM_IMPORTANCE: return "AI_MEDIUM_IMPORTANCE"; break;
		case AI_MEET_NPC: return "AI_MEET_NPC"; break;
		case AI_NAVMESH_CHANGED: return "AI_NAVMESH_CHANGED"; break;
		case AI_NEED_RELOAD: return "AI_NEED_RELOAD"; break;
		case AI_OUT_OF_SIGHT: return "AI_OUT_OF_SIGHT"; break;
		case AI_PANEL_TOUCHED: return "AI_PANEL_TOUCHED"; break;
		case AI_PATH_BLOCKED: return "AI_PATH_BLOCKED"; break;
		case AI_RELEASED: return "AI_RELEASED"; break;
		case AI_REQUEST_FINALA: return "AI_REQUEST_FINALA"; break;
		case AI_REVIVED: return "AI_REVIVED"; break;
		case AI_SEE_ENEMY_ALERT: return "AI_SEE_ENEMY_ALERT"; break;
		case AI_SEE_ENEMY_BARELY: return "AI_SEE_ENEMY_BARELY"; break;
		case AI_SEE_ENEMY_MOSTLY: return "AI_SEE_ENEMY_MOSTLY"; break;
		case AI_SEE_ENEMY_PARTIALLY: return "AI_SEE_ENEMY_PARTIALLY"; break;
		case AI_SEE_ENEMY_SHADOW: return "AI_SEE_ENEMY_SHADOW"; break;
		case AI_SEE_ENEMY_MIRROR: return "AI_SEE_ENEMY_MIRROR"; break;
		case AI_SEE_ENEMY_SURPRISED: return "AI_SEE_ENEMY_SURPRISED"; break;
		case AI_SEE_OTHER_ENEMY: return "AI_SEE_OTHER_ENEMY"; break;
		case AI_HIT_BY_OBJECT: return "AI_HIT_BY_OBJECT"; break;
		case AI_SHOT_BLOCKED: return "AI_SHOT_BLOCKED"; break;
		case AI_SHOT_JUST_MISSED: return "AI_SHOT_JUST_MISSED"; break;
		case AI_STOP_ATTACK: return "AI_STOP_ATTACK"; break;
		case AI_STOP_FINAL: return "AI_STOP_FINAL"; break;
		case AI_STOP_FOLLOW: return "AI_STOP_FOLLOW"; break;
		case AI_STRESSLEVEL_CHANGED: return "AI_STRESSLEVEL_CHANGED"; break;
		case AI_SWITCH_ALARM: return "AI_SWITCH_ALARM"; break;
		case AI_TAKE_DAMAGE: return "AI_TAKE_DAMAGE"; break;
		case AI_TAKE_DAMAGE_OTHER_ENEMY: return "AI_TAKE_DAMAGE_OTHER_ENEMY"; break;
		case AI_UNCONSCIOUS: return "AI_UNCONSCIOUS"; break;
		case AI_BARKS: return "AI_BARKS"; break;
		case AI_INVALID: return "AI_INVALID"; break;
		case AI_NONE: return "AI_NONE"; break;
		case AI_SEE_ENEMY_INVISIBLE: return "AI_SEE_ENEMY_INVISIBLE"; break;
		case AI_VALID: return "AI_VALID"; break;
		case AI_BARK_ATT_END: return "AI_BARK_ATT_END"; break;
		case AI_BARK_ATT_SOLO_ALERT: return "AI_BARK_ATT_SOLO_ALERT"; break;
		case AI_BARK_ATT_SOLO_CRY: return "AI_BARK_ATT_SOLO_CRY"; break;
		case AI_BARK_ATT_SOLO_FIRING: return "AI_BARK_ATT_SOLO_FIRING"; break;
		case AI_BARK_ATT_SOLO_INSULT: return "AI_BARK_ATT_SOLO_INSULT"; break;
		case AI_BARK_ATT_SOLO_HOSTAGE: return "AI_BARK_ATT_SOLO_HOSTAGE"; break;
		case AI_BARK_ATT_START: return "AI_BARK_ATT_START"; break;
		case AI_BARK_ATT_TEAM_SNIPER: return "AI_BARK_ATT_TEAM_SNIPER"; break;
		case AI_BARK_ATT_TEAM_SMOKECOVER: return "AI_BARK_ATT_TEAM_SMOKECOVER"; break;
		case AI_BARK_ATT_TEAM_COVERFIRE: return "AI_BARK_ATT_TEAM_COVERFIRE"; break;
		case AI_BARK_ATT_TEAM_DEFEND: return "AI_BARK_ATT_TEAM_DEFEND"; break;
		case AI_BARK_ATT_TEAM_FLANKLEFT: return "AI_BARK_ATT_TEAM_FLANKLEFT"; break;
		case AI_BARK_ATT_TEAM_FLANKMOVE: return "AI_BARK_ATT_TEAM_FLANKMOVE"; break;
		case AI_BARK_ATT_TEAM_FLANKRIGHT: return "AI_BARK_ATT_TEAM_FLANKRIGHT"; break;
		case AI_BARK_ATT_TEAM_HIT: return "AI_BARK_ATT_TEAM_HIT"; break;
		case AI_BARK_ATT_TEAM_HITHEAVY: return "AI_BARK_ATT_TEAM_HITHEAVY"; break;
		case AI_BARK_ATT_TEAM_KILL: return "AI_BARK_ATT_TEAM_KILL"; break;
		case AI_BARK_ATT_TEAM_MANDOWN: return "AI_BARK_ATT_TEAM_MANDOWN"; break;
		case AI_BARK_ATT_TEAM_NEEDHELP: return "AI_BARK_ATT_TEAM_NEEDHELP"; break;
		case AI_BARK_ATT_TEAM_RETREAT: return "AI_BARK_ATT_TEAM_RETREAT"; break;
		case AI_BARK_ATT_TEAM_SAMMOVING: return "AI_BARK_ATT_TEAM_SAMMOVING"; break;
		case AI_BARK_ATT_TEAM_SAMNOTVISIBLE: return "AI_BARK_ATT_TEAM_SAMNOTVISIBLE"; break;
		case AI_BARK_ATT_TEAM_SAMRELOAD: return "AI_BARK_ATT_TEAM_SAMRELOAD"; break;
		case AI_BARK_ATT_TEAM_SAMSURROUNDED: return "AI_BARK_ATT_TEAM_SAMSURROUNDED"; break;
		case AI_BARK_ATT_TEAM_STOPCOVERFIRE: return "AI_BARK_ATT_TEAM_STOPCOVERFIRE"; break;
		case AI_BARK_ATT_TEAM_TAKECOVER: return "AI_BARK_ATT_TEAM_TAKECOVER"; break;
		case AI_BARK_POKE_DEAD_RECENT: return "AI_BARK_POKE_DEAD_RECENT"; break;
		case AI_BARK_POKE_DEAD_UNCONSCIOUS: return "AI_BARK_POKE_DEAD_UNCONSCIOUS"; break;
		case AI_BARK_SEARCH_PRIMARY_END: return "AI_BARK_SEARCH_PRIMARY_END"; break;
		case AI_BARK_SEARCH_GIVE_DIRECTION: return "AI_BARK_SEARCH_GIVE_DIRECTION"; break;
		case AI_BARK_SEARCH_GIVE_QUIETORDER: return "AI_BARK_SEARCH_GIVE_QUIETORDER"; break;
		case AI_BARK_SEARCH_GIVE_STATUS_ENEMY: return "AI_BARK_SEARCH_GIVE_STATUS_ENEMY"; break;
		case AI_BARK_SEARCH_GIVE_STATUS_GENERIC: return "AI_BARK_SEARCH_GIVE_STATUS_GENERIC"; break;
		case AI_BARK_FORM_DUO_FAR: return "AI_BARK_FORM_DUO_FAR"; break;
		case AI_BARK_FORM_DUO_NEAR: return "AI_BARK_FORM_DUO_NEAR"; break;
		case AI_RAIN_WET: return "AI_RAIN_WET"; break;
		case AI_BARK_DOOR_BASH_WARNING: return "AI_BARK_DOOR_BASH_WARNING"; break;
		case AI_BARK_BEFORE_SHOOT_ENEMY: return "AI_BARK_BEFORE_SHOOT_ENEMY"; break;
		case AI_SPRINKLER_ON: return "AI_SPRINKLER_ON"; break;
		case AI_SPRINKLER_WET: return "AI_SPRINKLER_WET"; break;
		case AI_GO_STATE_PROVIDE_HELP: return "AI_GO_STATE_PROVIDE_HELP"; break;
		case AI_NPC_GRABBED: return "AI_NPC_GRABBED"; break;
		case AI_HAND_SIGNAL_OVER: return "AI_HAND_SIGNAL_OVER"; break;
		case AI_WAIT_FOLLOWER: return "AI_WAIT_FOLLOWER"; break;
		case AI_GET_OUT_LADDER_RADIUS: return "AI_GET_OUT_LADDER_RADIUS"; break;
		case AI_CHANGED_STICKY_CAMERA: return "AI_CHANGED_STICKY_CAMERA"; break;
		case AI_CHANGED_MATERIAL_CUT: return "AI_CHANGED_MATERIAL_CUT"; break;
		case AI_SEE_SEARCHING_FRIEND: return "AI_SEE_SEARCHING_FRIEND"; break;
		case AI_RECOVER_FROM_STUNNED: return "AI_RECOVER_FROM_STUNNED"; break;
		case AI_REQUEST_SWITCH_BRAIN: return "AI_REQUEST_SWITCH_BRAIN"; break;
		case AI_STEP_BACK: return "AI_STEP_BACK"; break;
		default: return "Unknown Type: " $ sEventType;
	}
}

function Tick(float DeltaTime)
{
}

event String GetVariableValueStrings()
{
	return "<No information for this pattern; Recompile it in Pattern Editor.>";
}

event SendThrownOject(Actor Obj)
{
}


//default state
state idle
{
}
auto state Pattern
{
}

defaultproperties
{
    NAME_Idle="Idle"
    NAME_Pattern="Pattern"
    NAME_Player="Player"
    NAME_DefaultReact="NAME_DefaultReact"
    NAME_PEDBegin="PEDBegin"
    bEventExclusivity=True
    bSpeechOK=True
    bHidden=True
    bIgnoreStasis=True
}