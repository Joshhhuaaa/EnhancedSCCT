//=============================================================================
// P_11_KokuboSosho_SamGenerics
//=============================================================================
class P_11_KokuboSosho_SamGenerics extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Sam.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_SamOrganic.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int DarkSaid;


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

    strOutput = strOutput @ "DarkSaid =" @ DarkSaid $ "LINE_BREAK";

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
    DarkSaid = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles all scripted Sam comments");
SamGenericsStinks:
    Log("Sam stinks comments");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Env_Stinky', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsHumid:
    Log("Sam humid comment");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Wea_HumidArea', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsSeeNPC:
    Log("Sam NPC comment");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_HighNPC', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsObjective:
    Log("Sam objective comment");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsFrustrated:
    Log("Sam unhappy comment");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Unhappy', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsBeatUp:
    Log("Sam beat up comment");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Interrogated', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsDark:
    Log("Sam dark comment");
    CheckVariables(DarkSaid, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(DarkSaid, 1, PEDVMT_SetTo);
    Sleep(1);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Env_Dark', 0, , , 0, true);
    EndConversation(false);
    End();
TheEnd:
    Log("Ends pattern");
    End();
PEDEnd:
    End();
}

