//=============================================================================
// P_04_Penthouse_Interro_genericNG
//=============================================================================
class P_04_Penthouse_Interro_genericNG extends EPattern;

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
    Log("This pattern deals with the interrogation of any national guard");
Gneric:
    Log("***************************** A National guard is beeing interrogated **************");
    CheckVariables(V04_Penthouse(Level.VarObject).InterroGnericNG_done, PEDOT_Equal, 1, 'Random');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).InterroGnericNG_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_030_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_030_02Cli', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_030_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_030_04Cli', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_030_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_030_06Cli', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_030_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
Random:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Random1', 0.50, 'Random3', 1.00, , , , , ,);
Random1:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_030_08Cli', 1, , , 0, false);
    EndConversation(false);
    End();
Random3:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_030_09Cli', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

