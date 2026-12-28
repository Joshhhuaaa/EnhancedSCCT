//=============================================================================
// P_02_CargoShip_InteroQuartCrowSold
//=============================================================================
class P_02_CargoShip_InteroQuartCrowSold extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int InterogationFinished;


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

    strOutput = strOutput @ "InterogationFinished =" @ InterogationFinished $ "LINE_BREAK";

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
    InterogationFinished = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("P_InteroQuartCrowSold****************************(Comment)***Start Interogation");
    CheckVariables(InterogationFinished, PEDOT_Equal, 1, 'JumpRandomSentences');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_080_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_080_02Mau', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_080_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_080_04Mau', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_080_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_080_06Mau', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_080_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_080_08Mau', 1, , , 0, false);
    Log("P_InteroQuartCrowSold****************************(Comment)**Set Flag Interogation Finished To TRUE");
    EndConversation(false);
    ChangeVariableValue(InterogationFinished, 1, PEDVMT_SetTo);
    End();
JumpRandomSentences:
    Log("P_InteroQuartCrowSold****************************(Label)**JumpRandomSentences");
    JumpRandom('FirstRandomSentence', 0.50, 'SecondRandomSentence', 1.00, , , , , ,);
    End();
FirstRandomSentence:
    Log("P_InteroQuartCrowSold****************************(Label)**FirstRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_080_09Mau', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentence:
    Log("P_InteroQuartCrowSold****************************(Label)**SecondRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_080_10Mau', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

