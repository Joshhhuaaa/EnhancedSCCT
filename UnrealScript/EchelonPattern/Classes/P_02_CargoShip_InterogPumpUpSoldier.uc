//=============================================================================
// P_02_CargoShip_InterogPumpUpSoldier
//=============================================================================
class P_02_CargoShip_InterogPumpUpSoldier extends EPattern;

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
    Log("P_InterogUpPumpSoldier*****************************(Comment)***StartInterogation");
    CheckVariables(InterogationFinished, PEDOT_Equal, 1, 'RandomSentences');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_040_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_040_02Sau', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_040_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_040_04Sau', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_040_05Fis', 0, , , 0, false);
    EndConversation(false);
    Log("P_InterogUpPumpSoldier*************************(Comment)**Set Flag Interogation Finished To TRUE");
    ChangeVariableValue(InterogationFinished, 1, PEDVMT_SetTo);
    End();
RandomSentences:
    Log("P_InterogUpPumpSoldier*****************************(Label)**RandomSentences");
    JumpRandom('FirstRandomSentence', 0.50, 'SecondRandomSentence', 1.00, , , , , ,);
    End();
FirstRandomSentence:
    Log("P_InterogUpPumpSoldier*****************************(Label)**FirstRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_040_06Sau', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentence:
    Log("P_InterogUpPumpSoldier*****************************(Label)**SecondRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_040_07Sau', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

