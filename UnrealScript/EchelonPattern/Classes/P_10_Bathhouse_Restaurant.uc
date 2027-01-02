//=============================================================================
// P_10_Bathhouse_Restaurant
//=============================================================================
class P_10_Bathhouse_Restaurant extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_MaskingSound.uax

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
        if (P.name == 'EJapaneseServant0')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EJapaneseServant0')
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
StartPatterns_Restaurant:
    Log("This pattern handles the start and stop of the patterns related to the Restaurant area.");
    CheckNPCState(1, 'ExitPattern', NPCState_Dead);
    CheckNPCState(1, 'ExitPattern', NPCState_Unconscious);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Stop_PortableDrill', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    SendPatternEvent('P_10_Bathhouse_LightShutters', 'StartLightShuttersPattern');
ExitPattern:
    End();
StopPatterns_Restaurant:
    Log("");
    SendPatternEvent('P_10_Bathhouse_LightShutters', 'StopLightShuttersPattern');
    SendPatternEvent('P_10_Bathhouse_LightShutters_Timer', 'StartLightShuttersTimerPattern');
    SendPatternEvent('P_10_Bathhouse_LightShutters_Repair', 'StopLightShuttersRepairPattern');
    End();
PEDEnd:
    End();
}

