//=============================================================================
// P_05_Displace01_MemorableMoment
//=============================================================================
class P_05_Displace01_MemorableMoment extends EPattern;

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
        if (P.name == 'EDisplaceTechnician6')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier10')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'Mover11')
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
    Log("This pattern will manage all events associated with the memorable moment for Displace");
    Log("This pattern manages the Main Server in the main server room.");
MainServerInteract:
    Log("The player has just interacted with the main server");
    SendUnrealEvent('PorteEcranMover');
    End();
MainServerAccess:
    Log("Player has just interacted with main server AND has previously retrieved access algorithm.");
    CheckVariables(V05_Displace01(Level.VarObject).MainServerAccessed, PEDOT_Equal, 1, 'MainServerAccessed');
    ChangeVariableValue(V05_Displace01(Level.VarObject).MainServerAccessed, 1, PEDVMT_SetTo);
    SendPatternEvent('Elevators', 'PowerReactivation');
    SendPatternEvent('Obj', 'ServerAccessRemove');
    End();
MainServerAccessed:
    Log("Player has already interacted with main server");
    End();
ResetSlidingDoors:
    Log("Phase 1 of Memorable moment.: All sliding doors in Displace return to their active closed positions AND the sliding doors at the entrance to the server room are now functoning. Sam is trapped in Server room by closed sliding door.");
    SendUnrealEvent('DoorMotionSensor', 'Activate');
    SendUnrealEvent('DoorMotionSensorServer', 'Activate');
    End();
ECWindowWave:
    Log("After the doors resetting, the EC windows in the server cubicle phase to transparent in a cascade around Sam.");
    CheckNPCState(1, 'ECWindowWaveNPC', NPCState_Alive);
    CheckNPCState(2, 'ECWindowWaveNPC', NPCState_Alive);
    SendUnrealEvent('SecurityFrimsDetourTrigg', 'Deactivate');
    SendUnrealEvent('ServerTrappedNPCConvo1', 'Deactivate');
    SendUnrealEvent('ServerTrappedNPCConvo2', 'Deactivate');
    SendUnrealEvent('ServerControlSwitch', 'Activate');
    Log("To grimm ko comm");
    SendPatternEvent('Lambert', 'GrimsWarningKO');
    End();
ECWindowWaveNPC:
    Log("After the doors resetting, the EC windows in the server cubicle phase to transparent in a cascade around Sam. Activated by NPCs");
    Sleep(2);
    SendPatternEvent('SecurityEvents', 'TrappedNPCsFreed');
    End();
LightRamp:
    Log("The light switch controlling the server room lights has been toggled.");
    SendUnrealEvent('DoorMotionSensor', 'Activate');
    SendUnrealEvent('DoorMotionSensorServer', 'Activate');
    SendUnrealEvent('DoorMotionSensorServer', 'Event_OpenDoors');
    SendUnrealEvent('ServerGlowTrig', 'Deactivate');
    SendUnrealEvent('AnnxServerGlowTrig', 'Deactivate');
    SendUnrealEvent('EmergencyLights', 'Deactivate');
    SendUnrealEvent('SwitchReactivate', 'Activate');
    Sleep(3);
    SendUnrealEvent('ServerSwitchD3', 'Activate');
    Sleep(0.7);
    SendUnrealEvent('ServerSwitchA2', 'Activate');
    Sleep(0.7);
    SendUnrealEvent('ServerSwitchE1', 'Activate');
    Sleep(0.7);
    SendUnrealEvent('ServerSwitchD4', 'Activate');
    Sleep(0.3);
    SendUnrealEvent('ServerSwitchC2', 'Activate');
    Sleep(0.3);
    SendUnrealEvent('ServerSwitchE4', 'Activate');
    Sleep(0.3);
    SendUnrealEvent('ServerSwitchA3', 'Activate');
    Sleep(0.3);
    SendUnrealEvent('AnnxServerGlowTrig', 'Activate');
    SendUnrealEvent('ServerSwitchC1', 'Activate');
    Sleep(0.2);
    SendUnrealEvent('ServerSwitchB3', 'Activate');
    Sleep(0.2);
    SendUnrealEvent('ServerSwitchE2', 'Activate');
    Sleep(0.2);
    SendUnrealEvent('ServerSwitchC4', 'Activate');
    Sleep(0.2);
    SendUnrealEvent('ServerSwitchB1', 'Activate');
    Sleep(0.1);
    SendUnrealEvent('ServerSwitchB4', 'Activate');
    Sleep(0.1);
    SendUnrealEvent('ServerSwitchB2', 'Activate');
    Sleep(0.1);
    SendUnrealEvent('ServerSwitchD2', 'Activate');
    Sleep(0.1);
    SendUnrealEvent('ServerSwitchE3', 'Activate');
    Sleep(0.05);
    SendUnrealEvent('ServerSwitchA1', 'Activate');
    Sleep(0.05);
    SendUnrealEvent('ServerSwitchC3', 'Activate');
    Sleep(0.05);
    SendUnrealEvent('ServerSwitchA4', 'Activate');
    Sleep(0.05);
    SendUnrealEvent('ServerSwitchD1', 'Activate');
    Sleep(5);
    SendUnrealEvent('ServerECTrig', 'Activate');
    End();
GrimsWarningKO:
    Log("Triggered when the power comes back on if the guards are somehow unconscious ");
    SendPatternEvent('Lambert', 'GrimsWarningKO');
    End();
PEDEnd:
    End();
}

