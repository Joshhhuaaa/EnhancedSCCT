//=============================================================================
// P_09_SeoulTwo_NKSoundEFX
//=============================================================================
class P_09_SeoulTwo_NKSoundEFX extends EPattern;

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
        if (A.name == 'ESoundTrigger1')
            SoundActors[0] = A;
        if (A.name == 'ESoundTrigger4')
            SoundActors[1] = A;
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
    Log("plays buffer sounds for fight 1 ");
    Sleep(2);
jump_random:
    Log("");
    Sleep(0.25 + FRand() * (7 - 0.25));
    JumpRandom('AK101_single_shot', 0.60, 'AK101_burst_fire', 0.70, 'AK101_single_shots', 1.00, , , ,);
AK101_single_shot:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Aicw_Sin', SLOT_SFX);
    Sleep(1 + FRand() * (3 - 1));
    Jump('jump_random');
AK101_single_shots:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Aicw_Sin', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Aicw_Sin', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
    Jump('jump_random');
AK101_burst_fire:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Ak101_Bur', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
	SoundActors[0].PlaySound(Sound'SCX_Gun.StopNgo_Ak101_Bur', SLOT_SFX);
    Jump('jump_random');
    End();
start_soundfight2:
    Log("plays buffer sounds for fight 2");
    Sleep(1);
jump_random1:
    Log("");
    Sleep(0.25 + FRand() * (3 - 0.25));
    JumpRandom('AK101_single_shot1', 0.40, 'AK101_burst_fire1', 0.50, 'AK101_single_shots1', 0.80, 'jump_random1', 1.00, ,);
AK101_single_shot1:
	SoundActors[1].PlaySound(Sound'SCX_Gun.Play_Switch_Aicw_Sin', SLOT_SFX);
    Sleep(1 + FRand() * (3 - 1));
    Jump('jump_random1');
AK101_single_shots1:
	SoundActors[1].PlaySound(Sound'SCX_Gun.Play_Switch_Aicw_Sin', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Aicw_Sin', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
    Jump('jump_random1');
AK101_burst_fire1:
	SoundActors[1].PlaySound(Sound'SCX_Gun.Play_Switch_Ak101_Bur', SLOT_SFX);
    Sleep(0.25 + FRand() * (3 - 0.25));
	SoundActors[0].PlaySound(Sound'SCX_Gun.StopNgo_Ak101_Bur', SLOT_SFX);
    Sleep(0.25 + FRand() * (3 - 0.25));
    Jump('jump_random1');
TheEndObjectives:
    End();
PEDEnd:
    End();
}

