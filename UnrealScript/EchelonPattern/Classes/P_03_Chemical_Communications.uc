//=============================================================================
// P_03_Chemical_Communications
//=============================================================================
class P_03_Chemical_Communications extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_53Chemical.uax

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
COM_MapStart:
    Log("First communication at the beginning of the map.");
    SendPatternEvent('P_03_Chemical_MissileLaunch', 'StartMissileLaunchPattern');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0001L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
COM_TestLaunch:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0002L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_02Lam', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_Communications", "POPUPMESSAGE_0015", false, true);
    End();
COM_HearConversationMissileRoom:
    Log("This event will Completes OBJ_53_P_20, Adds OBJ_53_P_30");
    SendPatternEvent('P_03_Chemical_Objectives', 'RecoverViralProtocol');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0003L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_Communications", "POPUPMESSAGE_0016", false, true);
    End();
COM_GetProtocol:
    Log("Triggered when they get the protocol, if they don't have monkey blood.");
    CheckVariables(V03_ChemBunker(Level.VarObject).OBJ_RecoverProtocol_Done, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(V03_ChemBunker(Level.VarObject).OBJ_RecoverProtocol_Done, 1, PEDVMT_SetTo);
    SendPatternEvent('P_03_Chemical_Objectives', 'OBJ_GettingProtocol');
    SendUnrealEvent('ECryoTank', 'EVENT_AddNote');
    SendUnrealEvent('ECryoBloodVial', 'Activate');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0004L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_Communications", "POPUPMESSAGE_0017", false, true);
    End();
GetBloodBeforeProtocol:
    Log("Triggered if they get monkey blood before getting the protocol");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0011L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_04Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
GetProtocolHavingMonkeyBlood:
    Log("Triggered when they get the protocol, if they already have monkey blood");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0013L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_06Lam', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_Communications", "POPUPMESSAGE_0018", false, true);
    End();
GetMonkeyBlood:
    Log("Triggered when they get the monkey blood after the protocol");
    CheckVariables(V03_ChemBunker(Level.VarObject).GotMonkeyBlood, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(V03_ChemBunker(Level.VarObject).GotMonkeyBlood, 1, PEDVMT_SetTo);
    SendPatternEvent('P_03_Chemical_Objectives', 'GettingMonkeyBlood');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0005L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_07Lam', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_Communications", "POPUPMESSAGE_0019", false, true);
    End();
COM_GetInsideCryo:
    Log("Triggered when they enter the cryo chamber");
    CheckVariables(V03_ChemBunker(Level.VarObject).OBJ_RecoverProtocol_Done, PEDOT_Equal, 0, 'COM_GetInsideCryo_Abort');
    SendUnrealEvent('COM_GetInsideCryo');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0006L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_13Lam', 1, 0, , 0, false);
    EndConversation(false);
COM_GetInsideCryo_Abort:
    End();
COM_SampleFinish:
    Log("Triggered when they finish making the sample ");
    SendPatternEvent('P_03_Chemical_CryoTankDown', 'ActivateIndustrialElevator');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0007L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_14Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
COM_RetrievedAntiVirusSample:
    Log("Triggered when they get the sample of the anti-virus");
    SendPatternEvent('P_03_Chemical_Objectives', 'OBJ_RetrievedAntiVirusSample');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0008L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_08Lam', 1, 0, , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_Communications", "Note_0022L");
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_Communications", "POPUPMESSAGE_0020", false, true);
    End();
COM_GetSampleVirus:
    Log("Triggered when they get the virus sample");
    SendPatternEvent('P_03_Chemical_Objectives', 'OBJ_VirusSampleAcquired');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0009L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_09Lam', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_Communications", "POPUPMESSAGE_0021", false, true);
    End();
COM_GetMonkeyTape:
    Log("Triggered if the players recover the monkey operation videotape ");
    SendPatternEvent('P_03_Chemical_Objectives', 'OBJ_GetMonkeyTape');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0010L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_11Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
ObjectivesNotCompleted:
    Log("Triggered at the zodiac if their objectives aren't complete");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0012L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_10Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
OverheardElevatorConversation:
    Log("Triggered if the overhear the elevator conversation.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_Communications", "Speech_0014L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_COM_53_010_12Lam', 1, 0, , 0, false);
    EndConversation(false);
StopPattern:
    End();
PEDEnd:
    End();
}

