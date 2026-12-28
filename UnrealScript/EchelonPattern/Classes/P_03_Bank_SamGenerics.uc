//=============================================================================
// P_03_Bank_SamGenerics
//=============================================================================
class P_03_Bank_SamGenerics extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Sam.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int SaidDark;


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

    strOutput = strOutput @ "SaidDark =" @ SaidDark $ "LINE_BREAK";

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
    SaidDark = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles all scripted Sam comments");
SamGenericsCold:
    Log("Sam cold comments");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Wea_ColdArea', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsStinks:
    Log("Sam stinks comment");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Env_Stinky', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsSlippery:
    Log("Sam slips comment");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Env_Silperry', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsObjective:
    Log("Sam objective comment");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsDark:
    Log("Sam dark comment");
    CheckVariables(SaidDark, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(SaidDark, 1, PEDVMT_SetTo);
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

