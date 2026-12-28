//=============================================================================
// P_02_Seoulthree_backalleyinterro
//=============================================================================
class P_02_Seoulthree_backalleyinterro extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_52Seoul3.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int interrogation;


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

    strOutput = strOutput @ "interrogation =" @ interrogation $ "LINE_BREAK";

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
    interrogation = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
checktimestalked:
    Log("we check how many times we talked to the officer");
    CheckVariables(interrogation, PEDOT_Equal, 0, 'firsttimetalk');
firsttimetalk:
    Log("When we interrogate the officer for the first time.");
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_INT_52_010_01Sun', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V02_seoulthree(Level.VarObject).interro_officer, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

