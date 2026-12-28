//=============================================================================
// P_02_Seoulthree_fake_jong_interro
//=============================================================================
class P_02_Seoulthree_fake_jong_interro extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_52Seoul3.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int inter;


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

    strOutput = strOutput @ "inter =" @ inter $ "LINE_BREAK";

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
    inter = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
firsttimetalk:
    Log("First time we talk to the fake jong");
    CheckVariables(inter, PEDOT_Equal, 1, 'DI_fakejong');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_INT_52_000_01Yon', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(inter, 1, PEDVMT_SetTo);
    ChangeVariableValue(V02_seoulthree(Level.VarObject).interro_jong, 1, PEDVMT_SetTo);
    End();
DI_fakejong:
    Log("When we dual interrogate fake Jong");
    Talk(Sound'SCX_Voice_52Seoul3.Play_INT_52_000_02Yon', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

