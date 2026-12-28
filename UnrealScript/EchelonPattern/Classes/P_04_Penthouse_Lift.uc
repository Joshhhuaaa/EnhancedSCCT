//=============================================================================
// P_04_Penthouse_Lift
//=============================================================================
class P_04_Penthouse_Lift extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Mover.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Magic_elevator;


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

    strOutput = strOutput @ "Magic_elevator =" @ Magic_elevator $ "LINE_BREAK";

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
        if (A.name == 'ESoundTrigger19')
            SoundActors[0] = A;
        if (A.name == 'ESoundTrigger23')
            SoundActors[1] = A;
        if (A.name == 'ESoundTrigger26')
            SoundActors[2] = A;
        if (A.name == 'ESoundTrigger21')
            SoundActors[3] = A;
        if (A.name == 'ESoundTrigger24')
            SoundActors[4] = A;
        if (A.name == 'ESoundTrigger25')
            SoundActors[5] = A;
        if (A.name == 'ESoundTrigger20')
            SoundActors[6] = A;
    }

    if (!bInit)
    {
		bInit = true;
    Magic_elevator = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
Elevator1:
    Log("**************** Sam is in the elevator volume *******************");
    CheckVariables(V04_Penthouse(Level.VarObject).elevator_repaired, PEDOT_Equal, 1, 'MAgic_elevator');
    SendUnrealEvent('door_corridor', 'Activate');
    SendUnrealEvent('door_elevator', 'Activate');
    Sleep(0.5);
    SendUnrealEvent('powerbox1', 'Activate');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Elevator_Street_Repaired, 1, PEDVMT_SetTo);
    SendPatternEvent('P_04_Penthouse_Animation_Repair', 'End');
    SendPatternEvent('C_L', 'NewDefault');
MAgic_elevator:
    Log("****************** The elevator is coming up ********************");
    CheckVariables(Magic_elevator, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(Magic_elevator, 1, PEDVMT_SetTo);
    SendPatternEvent('C_L', 'End');
	SoundActors[2].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    SendUnrealEvent('ELightSwitch_1');
    SendUnrealEvent('ELightSwitch_2');
    SendUnrealEvent('ELightSwitch_3');
    SendUnrealEvent('ELightSwitch_4');
    SendUnrealEvent('ELightSwitch_5');
    SendUnrealEvent('ELightSwitch_6');
    SendUnrealEvent('ELightSwitch_7');
    Sleep(2);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    SendUnrealEvent('ELightSwitch_7');
    Sleep(0.75);
	SoundActors[1].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    SendUnrealEvent('ELightSwitch_6');
    Sleep(0.75);
	SoundActors[2].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    SendUnrealEvent('ELightSwitch_5');
    Sleep(0.75);
	SoundActors[3].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    SendUnrealEvent('ELightSwitch_4');
    Sleep(0.75);
	SoundActors[4].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    SendUnrealEvent('ELightSwitch_3');
    Sleep(0.75);
	SoundActors[5].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    SendUnrealEvent('ELightSwitch_2');
    Sleep(0.75);
	SoundActors[6].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    SendUnrealEvent('ELightSwitch_1');
    Sleep(0.75);
    SendUnrealEvent('EElevatorButton_top');
    SendUnrealEvent('on');
    End();
Disable_Geo:
    TriggerDynamicEvent('elevator_repaired');
    ShakeCamera(2000, 5000, 30000);
    Sleep(1);
    SendUnrealEvent('Trigger_trappes');
    End();
Trappe_Geos:
    Log("*************** Desactivation Temporaire des geos de la trappe *****************");
    TriggerDynamicEvent('Trappes');
    Sleep(3);
    TriggerDynamicEvent('Trappes_ON');
End:
    End();
PEDEnd:
    End();
}

