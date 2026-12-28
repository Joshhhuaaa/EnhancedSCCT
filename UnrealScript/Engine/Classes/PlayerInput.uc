// ***********************************************************************************************
// * BEGIN UBI MODIF
// * dchabot (13 nov. 2001)
// ***********************************************************************************************

class PlayerInput extends Object within PlayerController
	config(User)
	native
	transient;

var globalconfig	bool	bInvertMouseUp;
var globalconfig	bool	bInvertMouseSide;
var globalconfig	float	MouseSensitivity;

// Joshua - Determines whether diagonal movement is normalized so moving diagonally is no faster than moving in one direction
native(4000) final function bool NormalizeMovement();

//=============================================================================
// Input related functions.

// Postprocess the player's input.
event PlayerInput(float DeltaTime)
{
	local float inputMagnitude;

	// Add mouse
	//log("[PlayerInput update] " $ Name $ " | aTurn " $ aTurn $ " | aLookUp " $ aLookUp $ " | aMouseX " $ aMouseX $ " | aMouseY " $ aMouseY);
	aTurn += aMouseX / DeltaTime;
	aLookUp += aMouseY / DeltaTime;

	if (bInvertMouseUp)
		aLookUp = -aLookUp;
	if (bInvertMouseSide)
		aTurn = -aTurn;

	if (bStopInput)
	{
		aBakStrafe = aStrafe;
		aBakForward = aForward;
		aStrafe = 0;
		aForward = 0;

		if (!bOverrideStopInput)
		{
			aTurn = 0;
			aLookUp = 0;
			aMouseX = 0;
			aMouseY = 0;
		}

		bFire = 0;
		bAltFire = 0;
	}

	// Joshua - Normalize movement
	if (aForward != 0 && aStrafe != 0 && NormalizeMovement())
	{
		if (Abs(aForward) == Abs(aStrafe))
			inputMagnitude = Sqrt(2.0);
		else
			inputMagnitude = Sqrt(aForward * aForward + aStrafe * aStrafe);

		if (inputMagnitude > 1.0)
		{
			aForward /= inputMagnitude;
			aStrafe  /= inputMagnitude;
		}
	}

	// Handle walking.
	//HandleWalking();
}


// ***********************************************************************************************
// * END UBI MODIF
// * dchabot (13 nov. 2001)
// ***********************************************************************************************

defaultproperties
{
    MouseSensitivity=100.0000000
}