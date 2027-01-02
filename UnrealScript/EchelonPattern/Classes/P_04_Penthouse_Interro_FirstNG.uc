//=============================================================================
// P_04_Penthouse_Interro_FirstNG
//=============================================================================
class P_04_Penthouse_Interro_FirstNG extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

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

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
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
    Log("This pattern deals with the  interrogation of the first National Guard met in the corridor");
    Log("*********************Triggered when Sam interrogates a National Guard in the Corridors***********************");
    CheckVariables(V04_Penthouse(Level.VarObject).InterroCorridor_done, PEDOT_Equal, 1, 'Random');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).InterroCorridor_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_02Sta', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_04Sta', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_06Sta', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_08Sta', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_10Sta', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_11Fis', 0, , , 0, false);
    EndConversation(false);
END:
    End();
Random:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Random1', 0.50, 'Random2', 1.00, , , , , ,);
Random1:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_12Sta', 1, , , 0, false);
    EndConversation(false);
    End();
Random2:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_020_13Sta', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

