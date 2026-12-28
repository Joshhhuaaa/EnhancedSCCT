//=============================================================================
// P_09_SeoulTwo_NDTinterog
//=============================================================================
class P_09_SeoulTwo_NDTinterog extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int interog_done;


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

    strOutput = strOutput @ "interog_done =" @ interog_done $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    interog_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("this controls the ndt roof interogation");
    CheckVariables(interog_done, PEDOT_Equal, 1, 'interog_loop');
    ChangeVariableValue(interog_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , ,);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_000_01Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_000_02Pin', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_000_03Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_000_04Pin', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_000_05Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_000_06Pin', 1, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_000_07Fis', 0, , , 0);
    EndConversation(false);
    End();
interog_loop:
    Log("");
    JumpRandom('interog_loop1', 0.50, 'interog_loop2', 1.00, , , , , ,);
    End();
interog_loop1:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_000_08Pin', 1, , , 0);
    EndConversation(false);
    End();
interog_loop2:
    Log("");
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_000_09Pin', 1, , , 0);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

