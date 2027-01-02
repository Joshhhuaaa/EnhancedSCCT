//=============================================================================
// P_09_SeoulTwo_SKSoundEFX
//=============================================================================
class P_09_SeoulTwo_SKSoundEFX extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Gun.uax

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
        if (A.name == 'ESoundTrigger0')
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
    Log("controls sounds related to patterns");
start_soundfight:
    Log("plays buffer sounds for fight 1");
    SendPatternEvent('NKSoundEFX', 'start_soundfight');
jump_random:
    Log("sksound random jump");
    Sleep(0.25 + FRand() * (7 - 0.25));
    JumpRandom('XM8_single_shot', 0.60, 'XM8_burst_fire', 0.70, 'XM8_single_shots', 1.00, , , ,);
XM8_single_shot:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Xm8_Sin', SLOT_SFX);
    Sleep(1 + FRand() * (3 - 1));
    Jump('jump_random');
XM8_single_shots:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Xm8_Sin', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Xm8_Sin', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
    Jump('jump_random');
XM8_burst_fire:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Xm8_Bur', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
	SoundActors[0].PlaySound(Sound'SCX_Gun.StopNgo_Xm8_Bur', SLOT_SFX);
    Jump('jump_random');
TheEndObjectives:
    End();
PEDEnd:
    End();
}

