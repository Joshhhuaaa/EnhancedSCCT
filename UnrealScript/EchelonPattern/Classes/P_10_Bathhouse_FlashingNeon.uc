//=============================================================================
// P_10_Bathhouse_FlashingNeon
//=============================================================================
class P_10_Bathhouse_FlashingNeon extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Dysfunction.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int LightON;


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

    strOutput = strOutput @ "LightON =" @ LightON $ "LINE_BREAK";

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
        if (A.name == 'EGameplayObjectLight45')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    LightON = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartFlashingNeonPattern:
    Log("This pattern handles the neon flashing in the public baths.");
ReinitLight:
    Log("Reinit the light.");
    CheckVariables(LightON, PEDOT_Equal, 0, 'OpenLight');
    CheckVariables(LightON, PEDOT_Equal, 1, 'CloseLight');
OpenLight:
    Log("Open the light.");
    ChangeVariableValue(LightON, 1, PEDVMT_SetTo);
    SendUnrealEvent('ELightSwitch_FlashingNeon');
	SoundActors[0].PlaySound(Sound'SCX_Dysfunction.Play_Sfx_Light_Flicker', SLOT_SFX);
    Sleep(6);
    Jump('ReinitLight');
CloseLight:
    Log("Close the light.");
    ChangeVariableValue(LightON, 0, PEDVMT_SetTo);
    SendUnrealEvent('ELightSwitch_FlashingNeon');
	SoundActors[0].PlaySound(Sound'SCX_Dysfunction.Stop_Sfx_Light_Flicker', SLOT_SFX);
    Sleep(6);
    Jump('ReinitLight');
StopFlashingNeonPattern:
    Log("");
    End();
PEDEnd:
    End();
}

