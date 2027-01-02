//=============================================================================
// P_07_Battery_GPlayTimer
//=============================================================================
class P_07_Battery_GPlayTimer extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Mover.uax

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
        if (A.name == 'Mover12')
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
MissileTransport:
    Log("This pattern makes the missile move.");
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_07_MissileSlide_Start', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Sleep(0.7);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Start_07_MissileSlide', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Sleep(37);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Stop_07_MissileSlide', SLOT_SFX);
    End();
PEDEnd:
    End();
}

