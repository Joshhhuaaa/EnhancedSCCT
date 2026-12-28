//=============================================================================
// P_02_CargoShip_InterogTopDeckSold
//=============================================================================
class P_02_CargoShip_InterogTopDeckSold extends EPattern;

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
    Log("P_InterogTopDeckSold*****************************(Comment)**Start Interogation");
    CheckVariables(InterogationFinished, PEDOT_Equal, 1, 'JumpRandomSentences');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_110_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_110_02Vin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_110_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_110_04Vin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_110_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_110_06Vin', 1, , , 0, false);
    EndConversation(false);
    Log("P_InterogTopDeckSold*****************************(Comment)**Set Flag Interogation Finished To TRUE");
    ChangeVariableValue(InterogationFinished, 1, PEDVMT_SetTo);
    End();
JumpRandomSentences:
    Log("P_InterogTopDeckSold*****************************(Label)**JumpRandomSentences");
    JumpRandom('FirstRandomSentences', 0.50, 'SecondRandomSentences', 1.00, , , , , ,);
    End();
FirstRandomSentences:
    Log("P_InterogTopDeckSold*****************************(Label)**FirstRandomSentences");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_110_07Vin', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentences:
    Log("P_InterogTopDeckSold*****************************(Label)**SecondRandomSentences");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_110_08Vin', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

