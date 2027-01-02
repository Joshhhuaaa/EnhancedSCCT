//=============================================================================
// P_03_Bank_VaultMainDoor
//=============================================================================
class P_03_Bank_VaultMainDoor extends EPattern;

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
        if (A.name == 'Mover32')
            SoundActors[0] = A;
        if (A.name == 'Mover30')
            SoundActors[1] = A;
        if (A.name == 'X03_VaultFloorLight01_0')
            SoundActors[2] = A;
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
    Log("This pattern operates the main vault door and its lock.");
OpenVaultMiniDoor:
    Log("When Sam opens the door in the small vault.");
    SendUnrealEvent('MiniVaultDoor', 'Toggle');
    End();
PackageVaultMainDoor:
    Log("When Sam picks up the package in the small vault.");
    SendPatternEvent('Comm', 'DepositBoxGotCommunications');
    SendPatternEvent('acc', 'EnablePanelsVaultAccess');
    End();
TeleLockVaultMainDoor:
    Log("When both locks have been sync picked, releases lock.");
    Sleep(1);
    SendUnrealEvent('Roulette');
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLock', SLOT_SFX);
    Sleep(1);
    SendUnrealEvent('PinA');
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultTubeGate', SLOT_SFX);
    Sleep(0.25);
    SendUnrealEvent('PinB');
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultTubeGate', SLOT_SFX);
    Sleep(0.25);
    SendUnrealEvent('PinC');
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultTubeGate', SLOT_SFX);
    SendPatternEvent('Comm', 'DualLockDone');
    End();
ChargeVaultMainDoor:
    Log("After the charge detonates, opening the vault door.");
    DisableMessages(true, true);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaulElectricBlast', SLOT_SFX);
    SendPatternEvent('Comm', 'VaultOpeningCommunications');
    SendUnrealEvent('DaVaultUglyPrevent', 'Toggle');
    SendUnrealEvent('DaOdaVaultUglyPreventB', 'Toggle');
    SendUnrealEvent('EMPk', 'Activate');
    SendUnrealEvent('EMPa', 'Activate');
    SendUnrealEvent('EMPb', 'Activate');
    SendUnrealEvent('EMPc', 'Activate');
    SendUnrealEvent('EMPd', 'Activate');
    SendUnrealEvent('EMPe', 'Activate');
    SendUnrealEvent('EMPf', 'Activate');
    SendUnrealEvent('EMPg', 'Activate');
    SendUnrealEvent('EMPi', 'Activate');
    SendUnrealEvent('EMPh', 'Activate');
    SendUnrealEvent('EMPj', 'Activate');
    SendUnrealEvent('EMPl', 'Activate');
    SendUnrealEvent('EMPm', 'Activate');
    Sleep(2);
    SendUnrealEvent('MainVaultDoor');
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultDoor', SLOT_SFX);
    SendUnrealEvent('DaVoltSmokA', 'Activate');
    Sleep(8.5);
    SendUnrealEvent('DaVaultUglyPrevent', 'Toggle');
    SendUnrealEvent('VaultFenceA');
    SendUnrealEvent('VaultFenceB');
	SoundActors[1].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultGrid', SLOT_SFX);
    Sleep(1);
    SendUnrealEvent('VaultStairs');
	SoundActors[1].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLadder', SLOT_SFX);
    Sleep(1);
    SendUnrealEvent('DaOdaVaultUglyPreventB', 'Toggle');
    SendUnrealEvent('VaultGrillB');
    SendUnrealEvent('VaultGrillA');
	SoundActors[1].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultGrid', SLOT_SFX);
    Sleep(1);
    SendUnrealEvent('VaultLighswisseA');
	SoundActors[2].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    Sleep(0.25);
    SendUnrealEvent('VaultLighswisseB');
	SoundActors[2].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    Sleep(0.25);
    SendUnrealEvent('VaultLighswisseC');
	SoundActors[2].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    Sleep(0.25);
    SendUnrealEvent('VaultLighswisseD');
	SoundActors[2].PlaySound(Sound'SCX_Mover.Play_Sfx_03_VaultLight', SLOT_SFX);
    TriggerDynamicEvent('MainVault');
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_VaultMainDoor", "POPUPMESSAGE_0001", false, false);
    DisableMessages(false, false);
    End();
LasersVaultMainDoor:
    Log("When Sam triggers an alarm from the lasers inside the main vault.");
    CheckVariables(V03_Bank(Level.VarObject).LasersVaultTripped, PEDOT_Equal, 1, 'TheEndVaultMainDoor');
    CheckVariables(V03_Bank(Level.VarObject).CamVaultSaw, PEDOT_Equal, 1, 'TheEndVaultMainDoor');
    ChangeVariableValue(V03_Bank(Level.VarObject).LasersVaultTripped, 1, PEDVMT_SetTo);
    SendPatternEvent('Alarm', 'TheEnd');
    SendPatternEvent('Comm', 'BustedByLaserCommunications');
    GoToBaseAlert('VaultBooth');
    SendPatternEvent('Obj', 'BaseAlertFallbackObjectives');
    End();
CameraVaultMainDoor:
    Log("When Sam triggers an alarm from the camera inside the main vault.");
    CheckVariables(V03_Bank(Level.VarObject).CamVaultSaw, PEDOT_Equal, 1, 'TheEndVaultMainDoor');
    CheckVariables(V03_Bank(Level.VarObject).LasersVaultTripped, PEDOT_Equal, 1, 'TheEndVaultMainDoor');
    ChangeVariableValue(V03_Bank(Level.VarObject).CamVaultSaw, 1, PEDVMT_SetTo);
    SendPatternEvent('Alarm', 'TheEnd');
    SendPatternEvent('Comm', 'BustedByCamCommunications');
    GoToBaseAlert('VaultBooth');
    SendPatternEvent('Obj', 'BaseAlertFallbackObjectives');
    End();
TheEndVaultMainDoor:
    Log("Where patterns are sent to end.");
    End();
PEDEnd:
    End();
}

