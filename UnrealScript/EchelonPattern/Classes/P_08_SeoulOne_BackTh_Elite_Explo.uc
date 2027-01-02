//=============================================================================
// P_08_SeoulOne_BackTh_Elite_Explo
//=============================================================================
class P_08_SeoulOne_BackTh_Elite_Explo extends EPattern;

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
        if (A.name == 'EGameplayObject0')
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
StartExplo:
    Log("P_Emitter**************************************(Label)*****StartExplo");
    SendUnrealEvent('Emitter_explo_gameover_01');
    SendUnrealEvent('Emitter');
	SoundActors[0].PlaySound(Sound'SCx_DestroyableObject.Play_Sfx_Cargo_Explosion_1', SLOT_SFX, 0.0f, FADE_LINEAR, 80.0f, true);
    Log("(Elite_Explo) = Activate Fire volume to kill Sam");
    Sleep(0.1);
    SendUnrealEvent('EFireVolume_Bomb_Elite', 'Activate');
    Sleep(2);
    End();
PEDEnd:
    End();
}

