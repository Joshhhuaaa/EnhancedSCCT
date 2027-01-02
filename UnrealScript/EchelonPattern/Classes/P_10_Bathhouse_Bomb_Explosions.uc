//=============================================================================
// P_10_Bathhouse_Bomb_Explosions
//=============================================================================
class P_10_Bathhouse_Bomb_Explosions extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\Coop_GCS_SFX.uax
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
        if (A.name == 'SM_ConcreteBag_01_BH_3')
            SoundActors[0] = A;
        if (A.name == 'EInfoPoint293')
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
StartBombEmittersPattern:
    Log("This pattern handles the explosion of the bombs in the furnace B area.");
CheckExitDoorTiming:
    Log("");
    CheckVariables(V10_Bathhouse(Level.VarObject).BombDefusalCompleted, PEDOT_Equal, 0, 'BlowBombs');
    End();
BlowBombs:
    Log("Detonate all the bombs.");
	SoundActors[1].PlaySound(Sound'Coop_GCS_SFX.Play_Bomb_BipFinExplo', SLOT_Ambient);
    Sleep(1);
    SendUnrealEvent('ExploMachine');
    SendUnrealEvent('EAIVolume_FurnaceB_BombDefusalCheckA');
    SendUnrealEvent('EAIVolume_FurnaceB_BombDefusalCheckB');
    SendUnrealEvent('EFireVolume_Furnace_B_BombFireVolume01');
    SendUnrealEvent('EFireVolume_Furnace_B_BombFireVolume02');
    SendUnrealEvent('EFireVolume_Furnace_B_BombFireVolume03');
	SoundActors[0].PlaySound(Sound'SCx_DestroyableObject.Play_Sfx_Cargo_Explosion_1', SLOT_Ambient, 0.0f, FADE_LINEAR, 119.9f, true);
    StopDisplayingSleep();
    ShakeCamera(4000, 100000, 30000);
    End();
PEDEnd:
    End();
}

