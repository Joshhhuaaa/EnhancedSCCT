//=============================================================================
// EDummyActor
//
// Simple actor that can collide to reserve space when an NPC moves outside it's cylinder.
//
//=============================================================================

class EDummyActor extends Actor
	native;

var bool m_bActive;

event ClearLocation()
{
	local int i;
	if (m_bActive)
	{
		ColFlagCamera		= ECF_None;
		ColFlagHavok		= ECF_None;
		ColFlagNPC			= ECF_None;
		ColFlagNPCShot		= ECF_None;
		ColFlagNPCVision	= ECF_None;
		ColFlagPlayer		= ECF_None;
		ColFlagProj			= ECF_None;

		bCollides = false;
		SetCollision(false);
		SetCollisionSize(0.0f, 0.0f);
		m_bActive = false;

		for (i = 0; i < Level.NavObstacles.Length; i++)
		{
			if (Level.NavObstacles[i] == self)
			{
				Level.NavObstacles.Remove(i, 1);
				return;
			}
		}
	}
}

event ReserveLocation(vector vPos, optional bool bDontBlockPlayer)
{
	if (!m_bActive)
	{
		bCollides = false;
		SetCollision(false);
		SetLocation(vPos);

		ColFlagCamera		= ECF_None;
		ColFlagHavok		= ECF_None;
		ColFlagNPC			= ECF_Block;
		ColFlagNPCShot		= ECF_None;
		ColFlagNPCVision	= ECF_None;
		if (bDontBlockPlayer)
			ColFlagPlayer		= ECF_None;
		else
			ColFlagPlayer		= ECF_Block;
		ColFlagProj			= ECF_None;

		SetCollisionSize(Owner.CollisionRadius, Owner.CollisionHeight);
		bCollides = true;
		SetCollision(true);
		Level.NavObstacles[Level.NavObstacles.Length] = self;

		m_bActive = true;
	}
}

function PostBeginPlay()
{
	Super.PostBeginPlay();

	bHidden = true;
	m_bActive = true;
	ClearLocation();
}

cpptext
{
	virtual void	NotifyBump(AActor *Other, int Pill);
	UPrimitive* ShouldBeTraceBy(AActor *SourceActor, DWORD TraceFlags, UBOOL &bProjHit);
}
