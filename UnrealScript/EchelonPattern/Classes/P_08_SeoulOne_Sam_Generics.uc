//=============================================================================
// P_08_SeoulOne_Sam_Generics
//=============================================================================
class P_08_SeoulOne_Sam_Generics extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Sam.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int NDTlight;
var int Trucklight;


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

    strOutput = strOutput @ "NDTlight =" @ NDTlight $ "LINE_BREAK";
    strOutput = strOutput @ "Trucklight =" @ Trucklight $ "LINE_BREAK";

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
    NDTlight = 0;
    Trucklight = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles all scripted Sam comments");
NDTlights:
    Log("Sam dark comment when NDT light destroyed");
    ChangeVariableValue(NDTlight, 1, PEDVMT_IncreaseBy);
    CheckVariables(NDTlight, PEDOT_Equal, 2, 'Trucklights_2');
    End();
NDTlights_2:
    Log("Sam dark comment when both NDT lights destroyed");
    Jump('SamGenericsDark');
    End();
Trucklights:
    Log("Sam dark comment when truck light destroyed");
    ChangeVariableValue(Trucklight, 1, PEDVMT_IncreaseBy);
    CheckVariables(Trucklight, PEDOT_Equal, 2, 'Trucklights_2');
    End();
Trucklights_2:
    Log("Sam dark comment when both truck lights destroyed");
    Jump('SamGenericsDark');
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
    Sleep(0.5);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Env_Dark', 0, , , 0, true);
    EndConversation(false);
    End();
TheEnd:
    Log("Ends pattern");
PEDEnd:
    End();
}

