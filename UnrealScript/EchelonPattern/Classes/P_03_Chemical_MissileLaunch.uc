//=============================================================================
// P_03_Chemical_MissileLaunch
//=============================================================================
class P_03_Chemical_MissileLaunch extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_53Chemical.uax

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
        if (P.name == 'ELambert0')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject40')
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
StartMissileLaunchPattern:
    Log("This pattern handles the missile launch.");
    SendUnrealEvent('SiloDoorMoverB', 'Activate');
    Log("We are go for test launch. Commence ignition in five");
	LatentPlaySound(0, Sound'SCX_Voice_53Chemical.Play_SPC_53_010_03Voi', SLOT_Voice);
    SendUnrealEvent('SiloDoorMover');
    Log("Four. Three. Disengage couplings.");
	LatentPlaySound(0, Sound'SCX_Voice_53Chemical.Play_SPC_53_010_04Voi', SLOT_Voice);
    SendUnrealEvent('MissileMover', 'Activate');
    Log("Lift off.");
	LatentPlaySound(0, Sound'SCX_Voice_53Chemical.Play_SPC_53_010_06Voi', SLOT_Voice);
    SendUnrealEvent('MissileCol');
    Log("The vehicle has cleared the silo. All lights are green. Mission clock, go from zero.");
	LatentPlaySound(0, Sound'SCX_Voice_53Chemical.Play_SPC_53_010_07Voi', SLOT_Voice);
    Log("She's all your flight.");
	LatentPlaySound(0, Sound'SCX_Voice_53Chemical.Play_SPC_53_010_08Voi', SLOT_Voice);
    SendPatternEvent('P_03_Chemical_Communications', 'COM_TestLaunch');
StopMissileLaunchPattern:
    Log("");
    End();
PEDEnd:
    End();
}

