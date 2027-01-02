//=============================================================================
// P_10_Bathhouse_FakeFight
//=============================================================================
class P_10_Bathhouse_FakeFight extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Fight_UsaExp.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Fight_JapanExp.uax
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
        if (A.name == 'EGameplayObject90')
            SoundActors[0] = A;
        if (A.name == 'EGameplayObject91')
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
StartFakeFightPattern:
    Log("This pattern handles the fake sound fight after the meeting has ended.");
    Log("");
RandomizeFXtoPlay:
    Log("");
    JumpRandom('PlayRandomEDGVoice', 0.25, 'PlayRandomISDFVoice', 0.50, 'PlayRandomDEGGun', 0.75, 'PlayRandomISDFGun', 1.00, ,);
PlayRandomEDGVoice:
    Log("");
    JumpRandom('EDG_Voice_Insult', 0.33, 'EDG_Voice_Defense', 0.66, 'EDG_Voice_Cover', 1.00, , , ,);
EDG_Voice_Insult:
	LatentPlaySound(0, Sound'SCX_Barks_Fight_UsaExp.Play_random_EXU_Fig_Sol_Ins', SLOT_SFX);
    Jump('RandomizeFXtoPlay');
EDG_Voice_Defense:
	LatentPlaySound(0, Sound'SCX_Barks_Fight_UsaExp.Play_random_EXU_Fig_Tea_Def', SLOT_SFX);
    Jump('RandomizeFXtoPlay');
EDG_Voice_Cover:
	LatentPlaySound(0, Sound'SCX_Barks_Fight_UsaExp.Play_random_EXU_Fig_Tea_Cov', SLOT_SFX);
    Jump('RandomizeFXtoPlay');
    Log("");
PlayRandomISDFVoice:
    Log("");
    JumpRandom('ISDF_Voice_Insult', 0.33, 'ISDF_Voice_Defense', 0.66, 'ISDF_Voice_Cover', 1.00, , , ,);
ISDF_Voice_Insult:
	LatentPlaySound(1, Sound'SCX_Barks_Fight_JapanExp.Play_random_EXJ_Fig_Sol_Ins', SLOT_SFX);
    Jump('RandomizeFXtoPlay');
ISDF_Voice_Defense:
	LatentPlaySound(1, Sound'SCX_Barks_Fight_JapanExp.Play_random_EXJ_Fig_Tea_Def', SLOT_SFX);
    Jump('RandomizeFXtoPlay');
ISDF_Voice_Cover:
	LatentPlaySound(1, Sound'SCX_Barks_Fight_JapanExp.Play_random_EXJ_Fig_Tea_Cov', SLOT_SFX);
    Jump('RandomizeFXtoPlay');
    Log("");
PlayRandomDEGGun:
    Log("");
    JumpRandom('EDG_GunShot', 0.50, 'EDG_GunBurstStart', 1.00, , , , , ,);
EDG_GunShot:
	LatentPlaySound(0, Sound'SCX_Gun.Play_Switch_G36c_Sin', SLOT_SFX);
    Jump('RandomizeFXtoPlay');
EDG_GunBurstStart:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_G36c_Bur', SLOT_SFX);
    Sleep(1 + FRand() * (3 - 1));
EDG_GunBurstStop:
	LatentPlaySound(0, Sound'SCX_Gun.StopNgo_G36c_Bur', SLOT_SFX);
    Jump('RandomizeFXtoPlay');
    Log("");
PlayRandomISDFGun:
    Log("");
    JumpRandom('ISDF_GunShot', 0.50, 'ISDF_GunBurstStart', 1.00, , , , , ,);
ISDF_GunShot:
	LatentPlaySound(1, Sound'SCX_Gun.Play_Switch_Type0_Sin', SLOT_SFX);
    Jump('RandomizeFXtoPlay');
ISDF_GunBurstStart:
	SoundActors[1].PlaySound(Sound'SCX_Gun.Play_Switch_Type0_Bur', SLOT_SFX);
    Sleep(1 + FRand() * (3 - 1));
ISDF_GunBurstStop:
	LatentPlaySound(1, Sound'SCX_Gun.StopNgo_Type0_Bur', SLOT_SFX);
    Jump('RandomizeFXtoPlay');
    Log("");
StopFakeFightPattern:
    Log("Stops the fake fight pattern.");
	LatentPlaySound(0, Sound'SCX_Gun.StopNgo_G36c_Bur', SLOT_SFX);
	LatentPlaySound(1, Sound'SCX_Gun.StopNgo_Type0_Bur', SLOT_SFX);
    End();
PEDEnd:
    End();
}

