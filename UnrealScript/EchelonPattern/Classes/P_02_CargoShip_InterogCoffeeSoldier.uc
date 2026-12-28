//=============================================================================
// P_02_CargoShip_InterogCoffeeSoldier
//=============================================================================
class P_02_CargoShip_InterogCoffeeSoldier extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FirstPartLacerdaFoundDone;
var int FirstPartLacerdaNotFoundDone;
var int SecondPartLacerdaFoundDone;
var int SecondPartLacerdaNotFoundDone;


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

    strOutput = strOutput @ "FirstPartLacerdaFoundDone =" @ FirstPartLacerdaFoundDone $ "LINE_BREAK";
    strOutput = strOutput @ "FirstPartLacerdaNotFoundDone =" @ FirstPartLacerdaNotFoundDone $ "LINE_BREAK";
    strOutput = strOutput @ "SecondPartLacerdaFoundDone =" @ SecondPartLacerdaFoundDone $ "LINE_BREAK";
    strOutput = strOutput @ "SecondPartLacerdaNotFoundDone =" @ SecondPartLacerdaNotFoundDone $ "LINE_BREAK";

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
    FirstPartLacerdaFoundDone = 0;
    FirstPartLacerdaNotFoundDone = 0;
    SecondPartLacerdaFoundDone = 0;
    SecondPartLacerdaNotFoundDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("P_InterogCoffeeSolider**********************(Comment)**Start Interogation Lacerda Localisaton is known");
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 0, 'StartLacerdaNOTFound');
    CheckVariables(FirstPartLacerdaFoundDone, PEDOT_Equal, 1, 'ContinueIfLacerdaFound');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_02Ped', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_04Ped', 1, , , 0, false);
    ChangeVariableValue(FirstPartLacerdaFoundDone, 1, PEDVMT_SetTo);
    EndConversation(false);
    End();
ContinueIfLacerdaFound:
    Log("P_InterogCoffeeSolider**********************(Label)***ContinueIfLacerdaNOTFound");
    CheckVariables(SecondPartLacerdaFoundDone, PEDOT_Equal, 1, 'JumpRandomSentences');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_11Ped', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_12Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_13Ped', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_14Fis', 0, , , 0, false);
    ChangeVariableValue(SecondPartLacerdaFoundDone, 1, PEDVMT_SetTo);
    EndConversation(false);
    End();
StartLacerdaNOTFound:
    Log("P_InterogCoffeeSolider**********************(Label)***StartLacerdaNOTFound");
    CheckVariables(FirstPartLacerdaNotFoundDone, PEDOT_Equal, 1, 'ContinueIfCaptainHasNotBeenInterogated');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_06Ped', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_07Fis', 0, , , 0, false);
    ChangeVariableValue(FirstPartLacerdaNotFoundDone, 1, PEDVMT_SetTo);
    EndConversation(false);
    End();
ContinueIfCaptainHasNotBeenInterogated:
    Log("P_InterogCoffeeSolider**********************(Label)***ContinueIfCaptainHasNotBeenInterogated");
    CheckVariables(SecondPartLacerdaNotFoundDone, PEDOT_Equal, 1, 'JumpRandomSentences');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_08Ped', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_10Ped', 1, , , 0, false);
    ChangeVariableValue(SecondPartLacerdaNotFoundDone, 1, PEDVMT_SetTo);
    EndConversation(false);
    End();
JumpRandomSentences:
    Log("P_InterogCoffeeSolider**********************(Label)***JumpRandomSentences");
    JumpRandom('FirstRandomSentence', 0.50, 'SecondRandomSentence', 1.00, , , , , ,);
    End();
FirstRandomSentence:
    Log("P_InterogCoffeeSolider**********************(Label)***FirstRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_15Ped', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentence:
    Log("P_InterogCoffeeSolider**********************(Label)***SecondRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_070_16Ped', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

