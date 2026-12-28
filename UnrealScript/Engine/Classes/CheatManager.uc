//=============================================================================
// CheatManager
// Object within playercontroller that manages "cheat" commands
// only spawned in single player mode
//=============================================================================

class CheatManager extends Object within PlayerController
	native;

// ***********************************************************************************************
// * BEGIN UBI MODIF
// ***********************************************************************************************
var bool bGhost;
var Actor RadiiActorList[8];
var int iCurViewActor;
var bool bInVisitorMode;
var int idxVisitorActor;
var float visitorTimeElapsed;

/*
Scale the player's size to be F * default size
*/
exec function ChangeSize(float F)
{
	if (Pawn.SetCollisionSize(Pawn.Default.CollisionRadius * F, Pawn.Default.CollisionHeight * F))
	{
		Pawn.SetDrawScale(F);
		Pawn.SetLocation(Pawn.Location);
	}
}

exec function CauseEvent(name EventName)
{
	TriggerEvent(EventName, Pawn, Pawn);
}

exec function MoveTo(name ActorName)
{
	local Actor A;
	ForEach DynamicActors(class'Actor', A)
	{
		if (A.name != ActorName)
			continue;
		Pawn.SetLocation(A.ToWorld(A.CollisionRadius * vect(2, 0, 0)));
		Pawn.Controller.SetRotation(A.Rotation + Rot(0, 32767, 0));
		return;
	}
}

exec function Fly()
{
	Pawn.SetCollision(true);
	Pawn.bCollides = true;
	Outer.GotoState('PlayerFlying');
}

exec function Walk()
{
	if (Pawn != None)
	{
		Pawn.SetCollision(true);
		Pawn.SetPhysics(PHYS_Walking);
		Pawn.bCollides = true;
		ClientReStart();
	}
}

exec function ToggleGhost()
{
	if (Level.Pauser != None || bStopInput)
		return;
	if (Pawn.Controller == None && !bGhost)
		return;

	if (bGhost)
		Walk();
	else
		Ghost();
	bGhost = !bGhost;
}

exec function ToggleCrNoise()
{
	Pawn.NONoisewhenCrouched = !Pawn.NONoisewhenCrouched;
}

exec function Ghost()
{
	Pawn.SetCollision(false);
	Pawn.bCollides = false;
	Outer.GotoState('PlayerFlying');
}

exec function FollowHost()
{
	local PlayerController HostEPC, ClientEPC;
	local int i;

	if (!Level.bMultiplayerMap)
		return;

	HostEPC = Level.Game.pPlayerList[0];
	ClientEPC = Level.Game.pPlayerList[1];
	log(ClientEPC $ " Follows " $ HostEPC);
	ClientEPC.Pawn.SetCollision(false);
	ClientEPC.Pawn.bCollides = false;

	ClientEPC.Pawn.SetLocation(HostEPC.Pawn.Location);
	ClientEPC.Pawn.SetRotation(HostEPC.Pawn.Rotation);

	ClientEPC.Pawn.SetCollision(true);
	ClientEPC.Pawn.bCollides = true;
}

exec function FollowClient()
{
	local PlayerController HostEPC, ClientEPC;
	local int i;

	if (!Level.bMultiplayerMap)
		return;

	HostEPC = Level.Game.pPlayerList[0];
	ClientEPC = Level.Game.pPlayerList[1];
	log(HostEPC $ " Follows " $ ClientEPC);
	HostEPC.Pawn.SetCollision(false);
	HostEPC.Pawn.bCollides = false;

	HostEPC.Pawn.SetLocation(ClientEPC.Pawn.Location);
	HostEPC.Pawn.SetRotation(ClientEPC.Pawn.Rotation);

	HostEPC.Pawn.SetCollision(true);
	HostEPC.Pawn.bCollides = true;
}

exec function Invisible()
{
	local int i;

	//Pawn.bInvisible = !Pawn.bInvisible;

	for (i = 0; i < Level.Game.pPlayerList.Length; i++)
	{
		Level.Game.pPlayerList[i].Pawn.bInvisible = !Level.Game.pPlayerList[i].Pawn.bInvisible;
	}
}

exec function Hide()
{
	Pawn.bHidden = !Pawn.bHidden;
}

/* Avatar()
Possess a pawn of the requested class
*/
exec function Avatar(string ClassName)
{
	local class<actor> NewClass;
	local Pawn P;

	NewClass = class<actor>(DynamicLoadObject(ClassName, class'Class'));
	if (NewClass != None)
	{
		Foreach DynamicActors(class'Pawn', P)
		{
			if ((P.Class == NewClass) && (P != Pawn))
			{
				if (Pawn.Controller != None)
					Pawn.Controller.PawnDied();
				Possess(P);
				break;
			}
		}
	}
}

exec function Summon(string ClassName)
{
	local class<actor> NewClass;
	local vector SpawnLoc;

	log("Fabricate " $ ClassName);
	NewClass = class<actor>(DynamicLoadObject(ClassName, class'Class'));
	if (NewClass != None)
	{
		if (Pawn != None)
			SpawnLoc = Pawn.Location;
		else
			SpawnLoc = Location;
		Spawn(NewClass, , , SpawnLoc + 72 * Vector(Rotation) + vect(0, 0, 1) * 15);
	}
}

exec function PlayersOnly()
{
	Level.bPlayersOnly = !Level.bPlayersOnly;
}

exec function CheatView(class<actor> aClass, optional bool bQuiet)
{
	ViewClass(aClass, bQuiet, true);
}

// ***********************************************************
// Changing viewtarget

/*exec function ViewSelf(optional bool bQuiet)
{
	if (Pawn != None)
		SetViewTarget(Pawn);
	else
		SetViewtarget(outer);
	FixFOV();
}*/

exec function ViewClass(class<actor> aClass, optional bool bQuiet, optional bool bCheat)
{
	local actor other, first;
	local bool bFound;

	first = None;
	ForEach AllActors(aClass, other)
	{
		if (bFound || (first == None))
		{
			first = other;
			if (bFound)
				break;
		}
		if (other == ViewTarget)
			bFound = true;
	}

	if (first != None)
	{
		SetViewTarget(first);

		//FixFOV();
	}
	//else
	//	ViewSelf(bQuiet);
}

// ***********************************************************************************************
// * Purpose : For Viewing Targets in a radius outwards from player
//		Only for Pawns - won't show a Pawn if it doesn't have a Controller. (no cams/turrets/dead ppl)
// ***********************************************************************************************
exec function ViewClassRadii(class<actor> aClass)
{
	local Actor CurActor;
	local int i;
	local float MinimumDistance, CurSize, CurrentActorDistance;

	// if list is empty, fill radiiactorlist with actors moving outwards from player
	if (RadiiActorList[0] == none)
	{
		MinimumDistance = 0.0f;

		for (i = 0; i < 8; i++)
		{
			CurrentActorDistance = 1000000.0f;

			foreach AllActors(aClass, CurActor)
			{
				if (Pawn(CurActor) != none && Pawn(CurActor).Controller != none)
				{
					CurSize = VSize(CurActor.Location - Pawn.Location);

					if (CurSize > MinimumDistance && CurSize < CurrentActorDistance)
					{
						//log(i $ "==>  Considering actor:  "$ CurActor $ "   at Distance : " $ CurSize $
						//	"  within minimum / currentactor distances[ " $ MinimumDistance $ "," $ CurrentActorDistance $ "]");

						RadiiActorList[i] = CurActor;
						CurrentActorDistance = CurSize;
					}
				}
			}

			MinimumDistance = CurrentActorDistance;
		}
	}

	// list is built

	if (iCurViewActor < 8 && RadiiActorList[iCurViewActor] != none)
	{
		SetViewTarget(RadiiActorList[iCurViewActor]);

		iCurViewActor++;

		//ViewTarget.BecomeViewTarget();

		//FixFOV();
	}
	else
	{
		// return to player view, clear the list so it will be rebuilt
		//log("Rebuilding List....");

		SetViewTarget(Pawn);
		iCurViewActor = 0;
		for (i = 0; i < 8; i++)
			RadiiActorList[i] = none;
	}

}


// dkalina - set viewtarget to actor specified by name or tag
exec function ShowActor(name InName)
{
	local Pawn NameMatch;
	local Actor Match;

	// try to match by name

	foreach DynamicActors(class'Pawn', NameMatch)
	{
		if (NameMatch.Name == InName)
			Match = NameMatch;
	}

	// try by tag if there's no name match

	if (Match == none)
		Match = GetMatchingActor(InName);

	if (Match == none)
		return;

	SetViewTarget(Match);
	//ViewTarget.BecomeViewTarget();
	//FixFOV();
}

//-------------------------------------[Matthew Clarke - 29 Mar 2004]-----
// Function : CheatManager::TriggerAlarm
//
// Description : Simulates an alarm to closest trigger device
//------------------------------------------------------------------------
exec function TA()
{
	local Actor		oClosestTriggerDevice;
	local EAIZone	oClosestTriggerDeviceZone;
	local int		i;
	local int		j;
	local float		fClosestTriggerDistance;

	fClosestTriggerDistance = 9999999.9f;

	for (i = 0; i < Level.EAIZones.Length; i++)
	{
		if (Level.EAIZones[i].bEnabled)
		{
			// Check Alarm trigger devices : cameras, alarm panel, computers
			for (j = 0; j < Level.EAIZones[i].AlarmTriggerDev.Length; j++)
			{
				if (VSize(Level.EAIZones[i].AlarmTriggerDev[j].Location
					- Level.Game.pPlayerList[0].Location)
						< fClosestTriggerDistance)
				{
					// Found new closest AlarmTriggerDev
					oClosestTriggerDevice = Level.EAIZones[i].AlarmTriggerDev[j];
					fClosestTriggerDistance = VSize(Level.EAIZones[i].AlarmTriggerDev[j].Location
						- Level.Game.pPlayerList[0].Location);
					oClosestTriggerDeviceZone = Level.EAIZones[i];
				}
			}

			// Check NPCs with CBs
			for (j = 0; j < Level.EAIZones[i].Members.Length; j++)
			{
				if ((Level.EAIZones[i].Members[j].bCanTriggerAlarmWithoutPanel)
					&& (!Level.EAIZones[i].Members[j].bDisableAI)
					&& (!Level.EAIZones[i].Members[j].IsInState('s_Inert')))
				{
					if (VSize(Level.EAIZones[i].Members[j].Location
						- Level.Game.pPlayerList[0].Location)
						< fClosestTriggerDistance)
					{
						// Found new closest NPC w/ CB
						oClosestTriggerDevice = Level.EAIZones[i].Members[j];
						fClosestTriggerDistance = VSize(Level.EAIZones[i].Members[j].Location
							- Level.Game.pPlayerList[0].Location);
						oClosestTriggerDeviceZone = Level.EAIZones[i];
					}
				}
			}
		}
	}

	if ((oClosestTriggerDevice != None) && (oClosestTriggerDeviceZone != None))
	{
		log("CheatManager::TriggerAlarm() : Alarm faked on:" @ oClosestTriggerDeviceZone.Tag $ "("
			$ oClosestTriggerDeviceZone $ ")" @ oClosestTriggerDevice.Tag $ "("
			$ oClosestTriggerDevice $ ")");

		// Trigger alarm based at oClosestTriggerDevice
		oClosestTriggerDeviceZone.StartAlarm(None, oClosestTriggerDevice.Location);
	}
	else
	{
		log("CheatManager::TriggerAlarm() : No alarm triggering device/NPC found.");
	}
}

//-------------------------------------[Matthew Clarke - 29 Mar 2004]-----
// Function : CheatManager::ReportAlarm
//
// Description : Displays in log the alarm level for each zone
//------------------------------------------------------------------------
exec function RA()
{
	local int		i;
	local string	strLine;

	log("----- Alarm/Alert Level Report -----");

	log("Global Alert Level :" @ Level.CurrentAlertLevel + 1);

	for (i = 0; i < Level.EAIZones.Length; i++)
	{
		strLine = Level.EAIZones[i].Tag $ "("
					$ Level.EAIZones[i] $ ") :"
					@ (Level.EAIZones[i].CurrentAlertLevel + 1);

		// If a stage is pending, we show it at end of line, because it might seem confusing otherwise.
		if (Level.EAIZones[i].bStagePending)
		{
			strLine = strLine @ " Pending stage :" @ (Level.EAIZones[i].PendingStage + 1);
		}

		log(strLine);
	}

	log("-----          END           -----");
}

//------------------------------------[Matthew Clarke - 14 June 2004]-----
// Function : CheatManager::EnableZone
//
// Description : Enable an EAIZone from the console
//------------------------------------------------------------------------
exec function En(Name ZoneName)
{
	local EAIZone A;

	if (ZoneName != '')
	{
		foreach AllActors(class'EAIZone', A)
		{
			if (A.Name == ZoneName)
			{
				A.EnableZone(true, Level.Game.pPlayerList[0].Pawn);
			}
		}
	}
}

//------------------------------------[Matthew Clarke - 14 June 2004]-----
// Function : CheatManager::DisableZone
//
// Description : Disable an EAIZone from the console
//------------------------------------------------------------------------
exec function Dis(Name ZoneName)
{
	local EAIZone A;

	if (ZoneName != '')
	{
		foreach AllActors(class'EAIZone', A)
		{
			if (A.Name == ZoneName)
			{
				A.EnableZone(false, Level.Game.pPlayerList[0].Pawn);
			}
		}
	}
}

//------------------------------------[Matthew Clarke - 14 June 2004]-----
// Function : CheatManager::EnableAllZones
//
// Description : Enable all EAIZones from the console
//------------------------------------------------------------------------
exec function EnAll()
{
	local EAIZone A;

	foreach AllActors(class'EAIZone', A)
	{
		A.EnableZone(true, Level.Game.pPlayerList[0].Pawn);
	}
}

//------------------------------------[Matthew Clarke - 14 June 2004]-----
// Function : CheatManager::DisableAllZones
//
// Description : Disable all EAIZones from the console
//------------------------------------------------------------------------
exec function DisAll()
{
	local EAIZone A;

	foreach AllActors(class'EAIZone', A)
	{
		A.EnableZone(false, Level.Game.pPlayerList[0].Pawn);
	}
}

//------------------------------------------[Nam Hoang- 01 June 2004]-----
// Function : CheatManager::TestIp
//
// Description : Test InfoPoint as search point
//------------------------------------------------------------------------
exec function TestIp(name ipName)
{
	local Pawn ClosestPawn;
	local Pawn npc;
	local EInfoPoint ip;
	local EInfoPoint MatchingIp;
	local float fShortestDist;

	fShortestDist = 9999999.9f;

	foreach AllActors(class'EInfoPoint', ip)
	{
		if (ip.Name == ipName)
		{
			MatchingIp = ip;
			break;
		}
	}

	if (MatchingIp != None)
	{
		foreach DynamicActors(class'Pawn', npc)
		{
			if (npc.bIsNPCPawn)
			{
				if (VSize(npc.Location - MatchingIp.Location) < fShortestDist)
				{
					fShortestDist = VSize(npc.Location - MatchingIp.Location);
					ClosestPawn = npc;
				}
			}
		}

		if (ClosestPawn != None)
		{
			if (!ClosestPawn.Controller.TestSearchPoint(MatchingIp))
			{
				log("### TestIp failed ### EInfoPoint" @ ip.Name @ "NPC" @ ClosestPawn.Name);
			}
		}
		else
		{
			log("## Did not find pawn for testing" @ MatchingIp.Name);
		}
	}
	else
	{
		log("### Did not find matching EInfoPoint with name" @ ipName);
	}
}

//-------------------------------------[Alexandre Desjardins - 21 juin 2004]-----
// Function : CheatManager::ReportActiveNPC
//
// Description : Displays in log the Name and Tag of all active(bDisableAI == false) NPCs
//------------------------------------------------------------------------
exec function ActiveNPC()
{
	local int		i;
	local int		j;
	local string	strLine;

	log("----- Active NPC Level Report -----");

	for (i = 0; i < Level.EAIZones.Length; ++i)
	{
		log(Level.EAIZones[i].Name @ ":" @ Level.EAIZones[i].Tag);

		for (j = 0; j < Level.EAIZones[i].Members.Length; ++j)
		{
			if (!Level.EAIZones[i].Members[j].bDisableAI && Level.EAIZones[i].Members[j].CurrentEAIZone == Level.EAIZones[i])
				log("  NPC :" @ Level.EAIZones[i].Members[j].Name @ " " @ Level.EAIZones[i].Members[j].Tag);
		}
	}

	log("-----          END           -----");
}

native(2058) final function int GetNumActors(Actor pawn);
native(2059) final function Actor GetActorForIndex(Actor pawn, int index);

//==============================================================================
// visitor mode
//==============================================================================
exec function StartVisitorMode()
{
	log("[VISITORMODE] Starting...");
	idxVisitorActor = 0;
	bInVisitorMode = true;
}

exec function StopVisitorMode()
{
	log("[VISITORMODE] Stopping...");
	bInVisitorMode = false;
}

function UpdateVisitorMode(float deltaTime)
{
	local int numActors;
	local Actor currentActor;
	numActors = GetNumActors(Pawn);

	// visited all actors? restart!
	if (idxVisitorActor >= numActors)
	{
		log("[VISITORMODE] Restarting...");
		idxVisitorActor = 0;
	}

	// go to next actor?
	while (idxVisitorActor < numActors)
	{
		currentActor = GetActorForIndex(Pawn, idxVisitorActor);
		if (currentActor != none && currentActor.bIsPawn || currentActor.bIsSoftBody || currentActor.bIsRope || currentActor.IsA('StaticMeshActor'))
			break;
		++idxVisitorActor;
	}

	// nothing to visit?
	if (idxVisitorActor >= numActors)
		currentActor = none;

	// visit next object?
	visitorTimeElapsed += deltaTime;
	if (visitorTimeElapsed > 1.0f && currentActor != none)
	{
		// visit current actor
		log("[VISITORMODE] Visiting " $ currentActor.Name);
		Pawn.SetLocation(currentActor.ToWorld(currentActor.CollisionRadius * vect(2, 0, 0)));
		Pawn.Controller.SetRotation(currentActor.Rotation + Rot(0, 32767, 0));

		visitorTimeElapsed = 0.0f;
		++idxVisitorActor;
	}
}
//------------------------------------------------------------------------------

