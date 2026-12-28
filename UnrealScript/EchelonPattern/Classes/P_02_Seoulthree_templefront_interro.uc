//=============================================================================
// P_02_Seoulthree_templefront_interro
//=============================================================================
class P_02_Seoulthree_templefront_interro extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_52Seoul3.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int interrog;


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

    strOutput = strOutput @ "interrog =" @ interrog $ "LINE_BREAK";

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
    interrog = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
interro_tankmecano:
    Log("When we interrogate the tank mecano");
    CheckVariables(interrog, PEDOT_Equal, 1, 'DI_tankmecano');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_INT_52_030_01Shi', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(interrog, 1, PEDVMT_SetTo);
    End();
DI_tankmecano:
    Log("When we dual interrogate the tank mecano");
    Talk(Sound'SCX_Voice_52Seoul3.Play_INT_52_030_02Shi', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

