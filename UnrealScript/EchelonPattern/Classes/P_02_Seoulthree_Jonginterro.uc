//=============================================================================
// P_02_Seoulthree_Jonginterro
//=============================================================================
class P_02_Seoulthree_Jonginterro extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_52Seoul3.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int interro;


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

    strOutput = strOutput @ "interro =" @ interro $ "LINE_BREAK";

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
    interro = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
firstimeinterro:
    Log("When we interrogate Jong for the first time.");
    CheckVariables(interro, PEDOT_Equal, 1, 'DI_Jong');
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_INT_52_020_01Jon', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(interro, 1, PEDVMT_SetTo);
    End();
DI_Jong:
    Log("When we dual interrogate Jong");
    Talk(Sound'SCX_Voice_52Seoul3.Play_INT_52_020_02Jon', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

