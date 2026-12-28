//=============================================================================
// P_02_CargoShip_InterogBreakSoldBow
//=============================================================================
class P_02_CargoShip_InterogBreakSoldBow extends EPattern;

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
    Log("P_InterogBreakSoldBow********************(Comment)***Start Interogation");
    CheckVariables(InterogationFinished, PEDOT_Equal, 1, 'JumpRandomSentences');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_030_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_030_02Aur', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_030_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_030_04Aur', 1, , , 0, false);
    SendPatternEvent('obj', 'Note13');
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_030_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_030_06Aur', 1, , , 0, false);
    EndConversation(false);
    Log("P_InterogBreakSoldBow********************(Comment)***Set Flag Interogation Finished To TRUE");
    ChangeVariableValue(InterogationFinished, 1, PEDVMT_SetTo);
    End();
JumpRandomSentences:
    Log("P_InterogBreakSoldBow********************(Label)**JumpRandomSentences");
    JumpRandom('FirstRandomSentence', 0.50, 'SecondRandomSentence', 1.00, , , , , ,);
    End();
FirstRandomSentence:
    Log("P_InterogBreakSoldBow********************(Label)**FirstRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_030_09Aur', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentence:
    Log("P_InterogBreakSoldBow********************(Label)**SecondRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_030_10Aur', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

