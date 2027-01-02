//=============================================================================
// P_09_SeoulTwo_Drone3
//=============================================================================
class P_09_SeoulTwo_Drone3 extends EPattern;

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
        if (P.name == 'EUAVDrone2')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger2')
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
Start_Drone3:
    Log("drone 3 patrol");
    CheckVariables(V09_SeoulTwo(Level.VarObject).bumped_objective, PEDOT_Equal, 1, 'TheEndObjectives');
wall:
    Log("blows wall");
    SendUnrealEvent('wall');
    SendUnrealEvent('WallSmoke');
    CheckVariables(V09_SeoulTwo(Level.VarObject).bumped_objective, PEDOT_Equal, 0, 'sleep_short');
sleep_long:
    Sleep(4);
sleep_short:
    Sleep(2);
	SoundActors[0].PlaySound(Sound'SCx_DestroyableObject.Play_Sfx_Cargo_Explosion_1', SLOT_SFX);
TheEndObjectives:
    Log("where drone pattern comes to end");
    End();
PEDEnd:
    End();
}

