class EVentInteraction extends EInteractObject
	native;

var EVent		Vent;

var float	DynOccTransitionTime;
var float	CurrTime;
var bool	UpdateVent;
var bool	IsEntering;
var bool    bGoingOut;

// Low center must be 28 units above ground
// Med center must be 146 units above ground
// High center must be 250 units above ground

function PostBeginPlay()
{
	Super.PostBeginPlay();

	if (Vent == none)
		GetVent();

	SetCollisionSize(20, 130);
}

function StartOcclusionManagement(float time, bool bIn)
{
	if (Vent == none)
		GetVent();

	if (Vent.LinkedDynOccluder != None)
	{
		IsEntering = bIn;
		DynOccTransitionTime = time;
		UpdateVent = true;
		CurrTime = 0.0f;
	}
}

event GetVent()
{
	Vent = EVent(Owner);
	if (Vent == None)
		Log("EVentInteraction problem with Owner");
}

function string	GetDescription()
{
	local EPlayerController EPC;

	EPC = EPlayerController(InteractionPlayerController);

	if (EPC != None && EPC.IsInState('s_Vent'))
	{
		if ((Vector(EPC.Pawn.Rotation) dot Vector(Vent.Rotation)) > 0.0)
			return Localize("Interaction", "ExitBack", "Localization\\HUD");
		else
			return Localize("Interaction", "ExitFront", "Localization\\HUD");
	}
	else
		return Localize("Interaction", "EnterCrawlSpace", "Localization\\HUD");
}

function InitInteract(Controller Instigator)
{
	local EInteractObject Obj;
	local EPlayerController EPC;
	local vector testPos, HitNormal, HitLocation;

	EPC = EPlayerController(InteractionPlayerController);

	if (Vent == none)
		GetVent();

	// Make pawn interact
	Instigator.Interaction = self;

	if (EPC.IsInState('s_Vent'))
	{
		EPC.bInTransition = true;
		EPC.KillPawnSpeed();

		if (!EPC.m_GECanGoBackward && ((Vector(EPC.Pawn.Rotation) dot Vector(Vent.Rotation)) > 0.0))
		{
			EPC.m_SMInTrans = Vent.EntranceHeight == VENT_Low; // only for Low

			testPos = vect(-72.0, 0.0, 0.0);
			switch (Vent.EntranceHeight)
			{
				case VENT_Low:
					EPC.JumpLabel = 'VentStLoBg0';
					break;
				case VENT_Med:
					EPC.JumpLabel = 'VentStMdBg0';
					break;
				case VENT_High:
					EPC.JumpLabel = 'VentStHiBg0';
					break;
			}
			Instigator.GotoState(, 'OutBack');
		}
		else //  if (!EPC.m_GECanGoForward)
		{
			EPC.m_SMInTrans = Vent.EntranceHeight == VENT_Low; // only for Low
			testPos = vect(72.0, 0.0, 0.0);
			if (EPC.m_GECanGoForward)
				Log("ERROR OUT VENT");
			switch (Vent.EntranceHeight)
			{
				case VENT_Low:
					EPC.JumpLabel = 'VentPrLoEd0';
					break;
				case VENT_Med:
					EPC.JumpLabel = 'VentPrMdEd0';
					break;
				case VENT_High:
					EPC.JumpLabel = 'VentPrHiEd0';
					break;
			}
			Instigator.GotoState(, 'OutFront');
		}

		//Send AI Scripted Pattern when exiting the vent
		Vent.SendPattern(GOEV_Exit, EPC.Pawn);

		testPos = EPC.Pawn.ToWorld(testPos);
		EPC.Pawn.Trace(HitLocation, HitNormal, testPos - vect(0, 0, 300), testPos, vect(1.0, 1.0, 1.0), , ETT_AsPlayer, true);
		EPC.Pawn.m_locationEnd = HitLocation;
		EPC.Pawn.m_locationEnd.Z += EPC.Pawn.ProneHeight;
		EPC.Pawn.m_locationEnd.Z += 1.15; //cylinder don't touch the ground...minor adjustment

		ForEach EPC.ePawn.TouchingActors(class'EInteractObject', Obj)
			Obj.StartOcclusionManagement(1.5f, false);
	}
	else
	{
		switch (Vent.EntranceHeight)
		{
			case VENT_Low:
				EPC.Pawn.Crouch(false);
				EPC.Pawn.bWantsToCrouch = true;
				EPC.JumpLabel = 'VentStLoBg0';
				break;
			case VENT_Med:
				EPC.Pawn.UnCrouch(false);
				EPC.Pawn.bWantsToCrouch = false;
				EPC.JumpLabel = 'VentStMdBg0';
				break;
			case VENT_High:
				EPC.Pawn.UnCrouch(false);
				EPC.Pawn.bWantsToCrouch = false;
				EPC.JumpLabel = 'VentStHiBg0';
				break;
		}

		//Send AI Scripted Pattern when exiting the vent
		Vent.SendPattern(GOEV_Enter, EPC.Pawn);

		StartOcclusionManagement(Instigator.Pawn.GetAnimTime(EPC.JumpLabel), true);
		Instigator.GotoState('s_Vent', 'In');
	}
}

function Tick(float DeltaTime)
{
	if (UpdateVent)
	{
		CurrTime += DeltaTime;

		if (IsEntering)
		{
			if (CurrTime <= DynOccTransitionTime)
			{
				Vent.SetOpeningFactor(1.0f - (CurrTime / DynOccTransitionTime));
			}
			else if (CurrTime > DynOccTransitionTime && CurrTime < DynOccTransitionTime * 1.05f)
			{
				Vent.SetOpeningFactor(0.0f);
			}
			else if (CurrTime < DynOccTransitionTime * 2.05f)
			{
				Vent.SetOpeningFactor((CurrTime - DynOccTransitionTime * 1.05f) / DynOccTransitionTime);
			}
			else
			{
				Vent.SetOpeningFactor(1.0f); //Close the "door" behind us.
				UpdateVent = false;
			}
		}
		else
		{
			if (CurrTime <= DynOccTransitionTime)
			{
				Vent.SetOpeningFactor(CurrTime / DynOccTransitionTime);
			}
			else
			{
				Vent.SetOpeningFactor(1.0f); //Close the "door" behind us.
				UpdateVent = false;
			}
		}
	}
}

function PostInteract(Controller Instigator)
{
	Super.PostInteract(Instigator);
	if (!Level.bMultiplayerMap || bGoingOut)
		Instigator.Interaction = None;
}

function SetInteractLocation(Pawn InteractPawn)
{
	local vector MovePos, X, Y, Z;
	local EPawn InteractEPawn;
	local vector HitLocation, HitNormal;

	if (Vent == none)
		GetVent();

	InteractEPawn = EPawn(InteractPawn);
	if (InteractEPawn == None)
		return;

	GetAxes(Vent.Rotation, X, Y, Z);

	MovePos		= Vent.Location;
	MovePos    -= (InteractEPawn.CollisionRadius + 1.0) * X;

	InteractPawn.m_orientationStart		= InteractPawn.Rotation;
	InteractEPawn.m_orientationEnd		= Rotator(X);
	InteractPawn.m_locationStart		= InteractPawn.Location;
	InteractPawn.m_locationEnd		= MovePos;
	InteractPawn.m_locationEnd.Z = InteractPawn.m_locationStart.Z;
}

cpptext
{
	virtual UBOOL IsAvailable();
	virtual void InitInteract( AController *instigator, BYTE actionIdx );
}

defaultproperties
{
    iPriority=4000
}