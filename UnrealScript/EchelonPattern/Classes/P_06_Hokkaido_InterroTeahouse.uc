//=============================================================================
// P_06_Hokkaido_InterroTeahouse
//=============================================================================
class P_06_Hokkaido_InterroTeahouse extends EPattern;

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
        if (P.name == 'EDisplaceSoldier20')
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
    Log("Triggered if player grabs the guard outside the teahouse");
InterroTeahouse:
    Log("Sam interrogates the guard near the teahouse");
    CheckFlags(InterroDone, true, 'InterroTeahouseLoop');
    SetFlags(InterroDone, true);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_02Ant', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_04Ant', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_06Ant', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_08Ant', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_10Ant', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_11Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_12Ant', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_13Fis', 0, , , 0, false);
    EndConversation(false);
    End();
InterroTeahouseLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('TeahouseLoopA', 0.50, 'TeahouseLoopB', 1.00, , , , , ,);
TeahouseLoopA:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_14Ant', 1, , , 0, false);
    EndConversation(false);
    End();
TeahouseLoopB:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_100_15Ant', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

