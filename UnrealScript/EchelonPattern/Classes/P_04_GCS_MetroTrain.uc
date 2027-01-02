//=============================================================================
// P_04_GCS_MetroTrain
//=============================================================================
class P_04_GCS_MetroTrain extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\Coop_GCS_SFX.uax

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
        if (A.name == 'EGameplayObject9')
            SoundActors[0] = A;
        if (A.name == 'Mover4')
            SoundActors[1] = A;
        if (A.name == 'EGameplayObject0')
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
    Log("This pattern is to make the metro train move forward and to trigger the alarm in the metro station.");
MetroDisarmed:
    Log("This pattern removes the possibility of moving the metro.");
    ChangeVariableValue(V04_GCS(Level.VarObject).AllBombsDisarmed, 1, PEDVMT_SetTo);
    End();
EndThisPattern:
    End();
PEDEnd:
    End();
}

