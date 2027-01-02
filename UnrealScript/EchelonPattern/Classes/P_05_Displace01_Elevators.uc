//=============================================================================
// P_05_Displace01_Elevators
//=============================================================================
class P_05_Displace01_Elevators extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Elevator.uax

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
        if (A.name == 'Mover5')
            SoundActors[0] = A;
        if (A.name == 'Mover0')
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
    Log("This pattern manages the activation and movement of the lobby elevators.");
PowerReactivation:
    Log("The power is returned to the elevator system by interaction with the main console in the electrical room.");
    SendUnrealEvent('EPowerBoxElevatorRight', 'Activate');
    SendUnrealEvent('EPowerBoxElevatorLeft', 'Activate');
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_Elevators", "Note_0010L");
    End();
ElevGreetLeft:
    Log("Sam walks into the elevator for the first time and is greeted.");
    SendUnrealEvent('ElevGreetTrigLeft', 'Deactivate');
    SendUnrealEvent('ElevGreetTrigRight', 'Deactivate');
    JumpRandom('Greet1Left', 0.50, 'Greet2Left', 1.00, , , , , ,);
Greet1Left:
	SoundActors[0].PlaySound(Sound'SCX_Barks_Elevator.Play_SPC_Ele_Fem_Dis_1', SLOT_SFX);
    End();
Greet2Left:
	SoundActors[0].PlaySound(Sound'SCX_Barks_Elevator.Play_SPC_Ele_Fem_Dis_2', SLOT_SFX);
    End();
ElevGreetRight:
    Log("Sam walks into the elevator for the first time and is greeted.");
    SendUnrealEvent('ElevGreetTrigLeft', 'Deactivate');
    SendUnrealEvent('ElevGreetTrigRight', 'Deactivate');
    JumpRandom('Greet1Right', 0.50, 'Greet2Right', 1.00, , , , , ,);
Greet1Right:
	SoundActors[1].PlaySound(Sound'SCX_Barks_Elevator.Play_SPC_Ele_Fem_Dis_1', SLOT_SFX);
    End();
Greet2Right:
	SoundActors[1].PlaySound(Sound'SCX_Barks_Elevator.Play_SPC_Ele_Fem_Dis_2', SLOT_SFX);
    End();
PEDEnd:
    End();
}

