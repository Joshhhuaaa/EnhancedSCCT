//=============================================================================
// P_02_CargoShip_InterogServerSoldier
//=============================================================================
class P_02_CargoShip_InterogServerSoldier extends EPattern;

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
    Log("P_InterogServerSoldier*************************(Comment)**Start Interogation");
    CheckVariables(InterogationFinished, PEDOT_Equal, 1, 'JumpRandomSentences');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_120_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_120_02Gus', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_120_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_120_04Gus', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_120_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_120_06Gus', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_120_07Fis', 0, , , 0, false);
    EndConversation(false);
    Log("P_InterogServerSoldier*************************(Comment)**Set Flag Interogation Finished To TRUE");
    ChangeVariableValue(InterogationFinished, 1, PEDVMT_SetTo);
    End();
JumpRandomSentences:
    Log("P_InterogServerSoldier*************************(Label)**JumpRandomSentences");
    JumpRandom('FirstRandomSentence', 0.50, 'SecondRandomSentence', 1.00, , , , , ,);
    End();
FirstRandomSentence:
    Log("P_InterogServerSoldier*************************(Label)**FirstRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_120_08Gus', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentence:
    Log("P_InterogServerSoldier*************************(Label)**SecondRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_120_09Gus', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

