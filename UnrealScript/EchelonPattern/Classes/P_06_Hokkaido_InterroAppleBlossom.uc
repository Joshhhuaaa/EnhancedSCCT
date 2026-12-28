//=============================================================================
// P_06_Hokkaido_InterroAppleBlossom
//=============================================================================
class P_06_Hokkaido_InterroAppleBlossom extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int InterroDone;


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

    strOutput = strOutput @ "InterroDone =" @ InterroDone $ "LINE_BREAK";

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
    InterroDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Triggered if player interrogates the guard in the apple blossom courtyard");
InterroAppleBlossoms:
    Log("Sam interrogates the guard in the apple blossom courtyard");
    CheckVariables(InterroDone, PEDOT_Equal, 1, 'InterroAppleBlossomsLoop');
    SetFlags(InterroDone, true);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_02Tol', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_04Tol', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_06Tol', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_08Tol', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_09Fis', 0, , , 0, false);
    EndConversation(false);
    End();
InterroAppleBlossomsLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('AppleBlossomsLoopA', 0.34, 'AppleBlossomsLoopB', 0.67, 'AppleBlossomsLoopC', 1.00, , , ,);
AppleBlossomsLoopA:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_10Tol', 1, , , 0, false);
    EndConversation(false);
    End();
AppleBlossomsLoopB:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_080_11Tol', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

