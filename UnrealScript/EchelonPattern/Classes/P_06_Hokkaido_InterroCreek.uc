//=============================================================================
// P_06_Hokkaido_InterroCreek
//=============================================================================
class P_06_Hokkaido_InterroCreek extends EPattern;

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
        if (P.name == 'EDisplaceSoldier0')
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
    Log("Sam interrogates the guard on the rocks near the lake shore");
InterroCreek:
    Log("Start creek interrogation");
    CheckVariables(InterroDone, PEDOT_Equal, 1, 'InterroCreekLoop');
    SetFlags(InterroDone, true);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_02Ana', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_04Ana', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_06Ana', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_08Ana', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_10Ana', 1, , , 0, false);
    EndConversation(false);
    End();
InterroCreekLoop:
    Log("");
    JumpRandom('CreekLoopA', 0.50, 'CreekLoopB', 1.00, , , , , ,);
CreekLoopA:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_19Ana', 1, , , 0, false);
    EndConversation(false);
    End();
CreekLoopB:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_010_20Ana', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

