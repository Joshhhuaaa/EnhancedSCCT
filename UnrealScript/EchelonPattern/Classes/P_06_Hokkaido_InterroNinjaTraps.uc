//=============================================================================
// P_06_Hokkaido_InterroNinjaTraps
//=============================================================================
class P_06_Hokkaido_InterroNinjaTraps extends EPattern;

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
        if (P.name == 'EDisplaceSoldier4')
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
    Log("Handles the interrogation at the first Ninja trap in the Old Shoin");
InterroNinjaTrap:
    Log("Sam interrogates the guard by the nightingale floor");
    CheckVariables(InterroDone, PEDOT_Equal, 1, 'InterroNinjaTrapLoop');
    ChangeVariableValue(InterroDone, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_030_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_030_02Jas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_030_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_030_04Jas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_030_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_030_06Jas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_030_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_030_08Jas', 1, , , 0, false);
    EndConversation(false);
    End();
InterroNinjaTrapLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('NinjaTrapLooA', 0.50, 'NinjaTrapLooB', 1.00, , , , , ,);
NinjaTrapLooA:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_030_09Jas', 1, , , 0, false);
    EndConversation(false);
    End();
NinjaTrapLooB:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_030_10Jas', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

