//=============================================================================
// P_06_Hokkaido_InterroNedichPals
//=============================================================================
class P_06_Hokkaido_InterroNedichPals extends EPattern;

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
        if (P.name == 'EDisplaceSoldier12')
            Members[1] = P.controller;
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
    Log("Triggered if player interrogates any of Nedich's pals");
InterroNedichPals:
    Log("Sam interrogates one of Nedich's pals");
    CheckFlags(InterroDone, true, 'InterroNedichPalsLoop');
    SetFlags(InterroDone, true);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_02Jor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_04Jor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_06Jor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_08Jor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_10Jor', 1, , , 0, false);
    EndConversation(false);
    End();
InterroNedichPalsLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('NedichPalsLoopA', 0.50, 'NedichPalsLoopB', 1.00, , , , , ,);
NedichPalsLoopA:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_11Jor', 1, , , 0, false);
    EndConversation(false);
    End();
NedichPalsLoopB:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_070_12Jor', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

