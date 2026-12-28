//=============================================================================
// P_06_Hokkaido_InterroGardenOS
//=============================================================================
class P_06_Hokkaido_InterroGardenOS extends EPattern;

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
        if (P.name == 'EDisplaceSoldier10')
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
    Log("Triggered if player interrogates a guard in the middle garden.");
InterroGardenOS:
    Log("Sam interrogates one of the guards in the middle garden");
    CheckVariables(InterroDone, PEDOT_Equal, 1, 'InterroGardenOSLoop');
    ChangeVariableValue(InterroDone, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_060_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_060_02Wen', 1, , , 0, false);
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_InterroGardenOS", "Note_0019L");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_060_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_060_04Wen', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_060_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_060_06Wen', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_060_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_060_08Wen', 1, , , 0, false);
    EndConversation(false);
    End();
InterroGardenOSLoop:
    Log("These lines randomly loop at the end of the above interrogation if continued");
    JumpRandom('GardenOSLoopA', 0.50, 'GardenOSLoopB', 1.00, , , , , ,);
GardenOSLoopA:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_060_09Wen', 1, , , 0, false);
    EndConversation(false);
    End();
GardenOSLoopB:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_060_10Wen', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

