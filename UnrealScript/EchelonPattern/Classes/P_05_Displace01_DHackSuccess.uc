//=============================================================================
// P_05_Displace01_DHackSuccess
//=============================================================================
class P_05_Displace01_DHackSuccess extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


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
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern will manage sucess of the distant hack sequence or manual retrieval");
DHackSucessComm:
    Log("Triggered when Sam wirelessly hacks the laptop");
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_Equal, 1, 'LaptopHacked');
    SendPatternEvent('Obj', 'ServAlgoRemove');
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_DHackSuccess", "POPUPMESSAGE_0012", false, false);
    CheckAlertLevel(3, 'BADHackSucessComm');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_DHackSuccess", "Speech_0014L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_98Gri', 1, -1, , , , , 1, , , , , true, false);
COM_05_110_13:
    Speech(Localize("P_05_Displace01_DHackSuccess", "Speech_0001L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_13Gri', 1, 0, , 0, false);
COM_05_110_14:
    Speech(Localize("P_05_Displace01_DHackSuccess", "Speech_0002L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_14Fis', 0, 0, , 0, false);
COM_05_110_15:
    Speech(Localize("P_05_Displace01_DHackSuccess", "Speech_0003L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_15Gri', 1, 0, , 0, false);
COM_05_110_16:
    Speech(Localize("P_05_Displace01_DHackSuccess", "Speech_0004L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_16Fis', 0, 0, , 0, false);
COM_05_110_17:
    Speech(Localize("P_05_Displace01_DHackSuccess", "Speech_0005L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_17Gri', 1, 0, , 0, false);
COM_05_110_18:
    Speech(Localize("P_05_Displace01_DHackSuccess", "Speech_0006L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_18Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
BADHackSucessComm:
    Log("BaseAlert:Triggered when Sam wirelessly hacks the laptop");
COM_05_110_98:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_DHackSuccess", "Speech_0011L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
ManualAccess:
    Log("Triggered when Sam gets the access algorithm by any method other than wireless hacking");
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_Equal, 1, 'LaptopHacked');
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_DHackSuccess", "POPUPMESSAGE_0013", false, false);
    SendPatternEvent('Obj', 'ServAlgoRemove');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_110_19:
    Speech(Localize("P_05_Displace01_DHackSuccess", "Speech_0007L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_19Gri', 1, 0, , 0, false);
COM_05_110_20:
    Speech(Localize("P_05_Displace01_DHackSuccess", "Speech_0008L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_20Fis', 0, 0, , 0, false);
    EndConversation(false);
LaptopHacked:
    End();
AddSecDoorKeycodeNote:
    Log("Player gets the keycode to the security door in his notes");
    SendUnrealEvent('EKeyPadOffice', 'event_ShowCode');
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_DHackSuccess", "Note_0010L");
    End();
PEDEnd:
    End();
}

