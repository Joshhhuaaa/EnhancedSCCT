//=============================================================================
// P_06_Hokkaido_InterroMiddleShoin
//=============================================================================
class P_06_Hokkaido_InterroMiddleShoin extends EPattern;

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
        if (P.name == 'EDisplaceSoldier15')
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
    Log("Triggered if player grabs one of the guards in the middle shoin");
InterroMiddleShoin:
    Log("Sam interrogates a guard in the Middle Shoin");
    CheckFlags(InterroDone, true, 'InterroMiddleShoinLoop');
    SetFlags(InterroDone, true);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_090_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_090_02San', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_090_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_090_04San', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_090_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_090_06San', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_090_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_090_08San', 1, , , 0, false);
    End();
InterroMiddleShoinLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('MiddleShoinLoopA', 0.50, 'MiddleShoinLoopB', 1.00, , , , , ,);
MiddleShoinLoopA:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_090_09San', 1, , , 0, false);
    EndConversation(false);
    End();
MiddleShoinLoopB:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_090_10San', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

