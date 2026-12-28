//=============================================================================
// P_05_Displace01_DHackSequence
//=============================================================================
class P_05_Displace01_DHackSequence extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int DHackFailureProgress;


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

    strOutput = strOutput @ "DHackFailureProgress =" @ DHackFailureProgress $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ELambert0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    DHackFailureProgress = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern will manage various events in the whole executive/politician escort and distant hack sequence");
LaptopAccessed:
    Log("");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopAccessed, 1, PEDVMT_SetTo);
    End();
DHackSuccessCheck:
    Log("This checks if Sam has suceeded in hacking the laptop in the alotted time. If not he receives the appropriate Comm from grimm.");
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_Equal, 1, 'ServAlgoRetrieved');
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_DHackSequence", "POPUPMESSAGE_0032", false, false);
    CheckVariables(DHackFailureProgress, PEDOT_Equal, 0, 'DHackFailure1Comm');
    CheckVariables(DHackFailureProgress, PEDOT_Equal, 1, 'DHackFailure2Comm');
    CheckVariables(DHackFailureProgress, PEDOT_Equal, 2, 'DHackFailure3Comm');
ServAlgoRetrieved:
    End();
DHackFailure1Comm:
    Log("Triggered when Sam misses his first chance to wireless hack the laptop");
    ChangeVariableValue(DHackFailureProgress, 1, PEDVMT_IncreaseBy);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_110_05:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0007L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_05Gri', 1, 0, , 0, false);
COM_05_110_06:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0008L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
DHackFailure2Comm:
    Log("Triggered when Sam misses his second chance to wireless hack the laptop");
    ChangeVariableValue(DHackFailureProgress, 1, PEDVMT_IncreaseBy);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_110_07:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0009L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_07Gri', 1, 0, , 0, false);
COM_05_110_08:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0010L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_08Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
DHackFailure3Comm:
    Log("Triggered when Sam misses his third chance to wireless hack the laptop");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_110_09:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0011L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_09Gri', 1, 0, , 0, false);
COM_05_110_10:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0012L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
ExecKOd:
    Log("Triggered when Sam knocks out the exec before getting the code");
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_Equal, 1, 'ServAlgoRetrieved');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_110_11:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0015L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_11Gri', 1, 0, , 0, false);
COM_05_110_12:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0016L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_12Fis', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_DHackSequence", "POPUPMESSAGE_0033", false, false);
    End();
LaptopDestroy:
    Log("Triggered when Sam destroys the execs laptop if he hasn't hacked it");
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_Equal, 1, 'LaptopHacked');
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_DHackSequence", "POPUPMESSAGE_0034", false, false);
    ChangeObjectiveBeaconStatus("AltSynchLocation", true, , "", false);
    ChangeObjectiveBeaconStatus("LaptopLocation", false, , "", false);
    CheckAlertLevel(3, 'BALaptopDestroy');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_DHackSequence", "Speech_0035L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_97Gri', 1, -1, , , , , 1, , , , , true, false);
COM_05_110_21:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0022L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_21Gri', 1, 0, , 0, false);
COM_05_110_22:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0023L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_22Fis', 0, 0, , 0, false);
COM_05_110_23:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0026L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_23Gri', 1, 0, , 0, false);
COM_05_110_24:
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0027L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_24Fis', 0, 0, , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_DHackSequence", "Note_0029L");
LaptopHacked:
    End();
BALaptopDestroy:
    Log("BaseAlert:Triggered when Sam destroys the execs laptop if he hasn't hacked it");
COM_05_110_97:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_DHackSequence", "Speech_0030L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_97Gri', 1, 0, , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_DHackSequence", "Note_0031L");
    End();
PEDEnd:
    End();
}

