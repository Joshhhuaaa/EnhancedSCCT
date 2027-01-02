//=============================================================================
// P_03_Chemical_MissileExplosion
//=============================================================================
class P_03_Chemical_MissileExplosion extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCx_DestroyableObject.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;


    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject17')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartMissileExplosionPattern:
    Log("This pattern handles the explosion of the missile in the missile room.");
    SendUnrealEvent('ExploMissile');
	SoundActors[0].PlaySound(Sound'SCx_DestroyableObject.Play_Sfx_Cargo_Explosion_1', SLOT_SFX, 0.0f, FADE_LINEAR, 119.9f, true);
    Sleep(2);
    EndMission(false, 0);
StopMissileExplosionPattern:
    Log("");
    End();
PEDEnd:
    End();
}

