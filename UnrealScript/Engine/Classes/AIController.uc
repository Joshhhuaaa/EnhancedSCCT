//=============================================================================
// AIController, the base class of AI.
//
// Controllers are non-physical actors that can be attached to a pawn to control
// its actions.  AIControllers implement the artificial intelligence for the pawns they control.
//
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class AIController extends Controller
	native;


event PreBeginPlay()
{
	Super.PreBeginPlay();
	if (bDeleteMe)
		return;

	Skill = 0;
}


/* UpdateTactics() - called every 0.5 seconds if bAdvancedTactics is true and is
performing a latent MoveToward() */
/*event UpdateTactics()
{
	if (bTacticalDir)
	{
		bTacticalDir = false;
		bNoTact = (FRand() < 0.3);
	}
	else
	{
		bTacticalDir = true;
		bNoTact = (FRand() < 0.3);
	}
}*/


/* PrepareForMove()
Give controller a chance to prepare for a move along the navigation network, from
Anchor (current node) to Goal, given the reachspec for that movement.

Called if the reachspec doesn't support the pawn's current configuration.
By default, the pawn will crouch when it hits an actual obstruction. However,
Pawns with complex behaviors for setting up their smaller collision may want
to call that behavior from here
*/
//event PrepareForMove(NavigationPoint Goal, ReachSpec Path);

defaultproperties
{
    bCanOpenDoors=True
    bCanDoSpecial=True
    MinHitWall=-0.5000000
}