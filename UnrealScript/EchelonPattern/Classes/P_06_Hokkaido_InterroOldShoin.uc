//=============================================================================
// P_06_Hokkaido_InterroOldShoin
//=============================================================================
class P_06_Hokkaido_InterroOldShoin extends EPattern;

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
        if (P.name == 'EDisplaceSoldier7')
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
    Log("Sam interrogates a guard in the back area of the Old Shoin");
InterroOldShoin:
    Log("Triggered if player interrogates a guy in the Old Shoin near the bath");
    CheckFlags(InterroDone, true, 'InterroOldShoinLoop');
    SetFlags(InterroDone, true);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_050_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_050_02Jac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_050_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_050_04Jac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_050_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_050_06Jac', 1, , , 0, false);
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_InterroOldShoin", "Note_0018L");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_050_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
InterroOldShoinLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('OldShoinLoopA', 0.50, 'OldShoinLoopB', 1.00, , , , , ,);
OldShoinLoopA:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_050_08Jac', 1, , , 0, false);
    EndConversation(false);
    End();
OldShoinLoopB:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_050_09Jac', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

