//=============================================================================
// P_10_Bathhouse_InterroPrivateBath02
//=============================================================================
class P_10_Bathhouse_InterroPrivateBath02 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int InterrogationPlayed;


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

    strOutput = strOutput @ "InterrogationPlayed =" @ InterrogationPlayed $ "LINE_BREAK";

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
    InterrogationPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartInterrogateCivilian02:
    Log("This pattern handles the interrogation of the civilian in the second private bath.");
    CheckVariables(InterrogationPlayed, PEDOT_Equal, 1, 'InterrogateCivilian02Loops');
    ChangeVariableValue(InterrogationPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_02Har', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_04Har', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_06Har', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_08Har', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_10Har', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateCivilian02Loops:
    Log("");
    JumpRandom('InterrogateCivilian02LoopA', 0.50, 'InterrogateCivilian02LoopB', 1.00, , , , , ,);
InterrogateCivilian02LoopA:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_11Har', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateCivilian02LoopB:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_140_12Har', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

