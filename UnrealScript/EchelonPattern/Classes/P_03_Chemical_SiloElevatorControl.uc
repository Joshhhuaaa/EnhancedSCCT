//=============================================================================
// P_03_Chemical_SiloElevatorControl
//=============================================================================
class P_03_Chemical_SiloElevatorControl extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Machine.uax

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
        if (A.name == 'SM_SiloSwitch_00_CHB_3')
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
StartSiloElevatorControlPattern:
    Log("This pattern handles the controls related to the silo missile elevator.");
ActivateElevator:
    Log("");
	SoundActors[0].PlaySound(Sound'SCX_Machine.Play_Sfx_LightHouse_On_1', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('SiloElevatorMoverA');
    SendUnrealEvent('ESwitchObject_SiloB_SwitchUp', 'INTERACTION_Deactivate');
    SendUnrealEvent('ESwitchObject_SiloB_SwitchDown', 'INTERACTION_Deactivate');
    Sleep(9);
    SendUnrealEvent('ESwitchObject_SiloB_SwitchUp', 'INTERACTION_Activate');
    SendUnrealEvent('ESwitchObject_SiloB_SwitchDown', 'INTERACTION_Activate');
    End();
ActivateElevatorPower:
    Log("");
    SendUnrealEvent('ESwitchObject_SiloB_SwitchUp', 'INTERACTION_Activate');
    SendUnrealEvent('ESwitchObject_SiloB_SwitchDown', 'INTERACTION_Activate');
    End();
StopSiloElevatorControlPattern:
    Log("");
    End();
PEDEnd:
    End();
}

