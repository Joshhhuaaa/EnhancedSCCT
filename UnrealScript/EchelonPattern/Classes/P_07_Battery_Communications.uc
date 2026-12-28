//=============================================================================
// P_07_Battery_Communications
//=============================================================================
class P_07_Battery_Communications extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Alarm.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_Silence.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int RedAlert;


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

    strOutput = strOutput @ "RedAlert =" @ RedAlert $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ELambert0')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    RedAlert = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("ENTRANCE");
Insertion:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    SendPatternEvent('CommunicationsAlert', 'CommunicationsAlert');
    Speech(Localize("P_07_Battery_Communications", "Speech_0003L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_000_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0004L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_000_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0005L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_000_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0006L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_000_04Fis', 0, 0, , 0, false);
POPIntentionalLaunch:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_Communications", "POPUPMESSAGE_0245", true, false);
    Log("OPPORTUNITY OBJECTIVE");
    Sleep(2);
    Speech(Localize("P_07_Battery_Communications", "Speech_0099L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_01Red', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0100L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0101L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_03Red', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0102L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_04Fis', 0, 0, , 0, false);
    ChangeVariableValue(V07_Battery(Level.VarObject).InsertionCommFinished, 1, PEDVMT_SetTo);
POPFindLogs:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_Communications", "POPUPMESSAGE_0246", true, false);
    EndConversation(false);
    End();
FoundLogs:
    CheckVariables(V07_Battery(Level.VarObject).FoundFirstLog, PEDOT_Equal, 0, 'FoundFirstLog');
    CheckVariables(V07_Battery(Level.VarObject).FoundSecondLog, PEDOT_Equal, 0, 'FoundSecondLog');
    CheckVariables(V07_Battery(Level.VarObject).FoundThirdLog, PEDOT_Equal, 0, 'FoundThirdLog');
    CheckVariables(V07_Battery(Level.VarObject).FoundLastLog, PEDOT_Equal, 0, 'FoundLastLog');
    End();
FoundFirstLog:
    ChangeVariableValue(V07_Battery(Level.VarObject).FoundFirstLog, 1, PEDVMT_SetTo);
    CheckAlertLevel(3, 'EndPatternsHere');
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0103L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_05Red', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0104L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0105L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_07Red', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0106L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_08Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
FoundSecondLog:
    ChangeVariableValue(V07_Battery(Level.VarObject).FoundSecondLog, 1, PEDVMT_SetTo);
    CheckAlertLevel(3, 'EndPatternsHere');
    SendPatternEvent('SamGenerics', 'SamGenericsObjectives');
    End();
FoundThirdLog:
    ChangeVariableValue(V07_Battery(Level.VarObject).FoundThirdLog, 1, PEDVMT_SetTo);
    CheckAlertLevel(3, 'EndPatternsHere');
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0107L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_09Red', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0108L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
FoundLastLog:
    ChangeVariableValue(V07_Battery(Level.VarObject).FoundLastLog, 1, PEDVMT_SetTo);
    CheckAlertLevel(3, 'EndPatternsHere');
    BeginConversation(TR_HEADQUARTER, 2, Localize("P_07_Battery_Communications", "Speech_0247L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_98Red', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0109L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_11Red', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0110L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_12Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
FoundLastLogSumm:
    Speech(Localize("P_07_Battery_Communications", "Speech_0235L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_200_98Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("MISSILE BAY");
FirstMissileHacked:
    CheckVariables(V07_Battery(Level.VarObject).MissileAHacked, PEDOT_NotEqual, V07_Battery(Level.VarObject).MissileBHacked, 'SecondMissileHacked');
    CheckAlertLevel(3, 'EndPatternsHere');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0012L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_010_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0013L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_010_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0014L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_010_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0015L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_010_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SecondMissileHacked:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    CheckAlertLevel(3, 'SecondMissileHackedSumm');
    Speech(Localize("P_07_Battery_Communications", "Speech_0017L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_010_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0018L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_010_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0021L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_010_07Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SecondMissileHackedSumm:
    Speech(Localize("P_07_Battery_Communications", "Speech_0221L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_010_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("COMMAND CENTER");
FirstPrimaryObjComplete:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    CheckAlertLevel(3, 'FirstPrimaryObjCompleteSumm');
    Speech(Localize("P_07_Battery_Communications", "Speech_0060L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0061L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0062L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_07Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0063L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_08Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0064L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_09Gri', 1, 0, , 0, false);
    EndConversation(false);
POPTapLauncher:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_Communications", "POPUPMESSAGE_0239", true, false);
    End();
FirstPrimaryObjCompleteSumm:
    Speech(Localize("P_07_Battery_Communications", "Speech_0226L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
AfterInteroColonel:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    CheckAlertLevel(3, 'AfterInteroColonelSumm');
    SendPatternEvent('Objectives', 'ColonelInterogated');
    Speech(Localize("P_07_Battery_Communications", "Speech_0009L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_000_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0010L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_000_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0011L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_000_07Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AfterInteroColonelSumm:
    SendPatternEvent('Objectives', 'ColonelInterogated');
    Speech(Localize("P_07_Battery_Communications", "Speech_0220L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_000_98Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
TechDies:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    CheckAlertLevel(3, 'TechDiesSumm');
    Speech(Localize("P_07_Battery_Communications", "Speech_0054L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0055L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0056L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0057L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_04Fis', 0, 0, , 0, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_Communications", "Note_0215L");
    EndConversation(false);
    End();
TechDiesSumm:
    Speech(Localize("P_07_Battery_Communications", "Speech_0227L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_100_99Gri', 1, 0, , 0, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_Communications", "Note_0228L");
    EndConversation(false);
    End();
    Log("EAST BATTERY");
AfterMissileLaunched:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Sleep(7);
    CheckAlertLevel(3, 'AfterMissileLaunchedSumm');
    Speech(Localize("P_07_Battery_Communications", "Speech_0030L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_07Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0031L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_08Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0032L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_09Lam', 1, 0, , 0, false);
	SoundActors[0].PlaySound(Sound'SCX_Alarm.Stop_SFX_02AlarmCargo', SLOT_Ambient);
    Speech(Localize("P_07_Battery_Communications", "Speech_0033L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_10Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0128L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_12Lam', 1, 0, , 0, false);
    SendPatternEvent('TimersMissile', 'AbortMissileTimer');
    SendUnrealEvent('ESpeakerSystemMegaphone', 'Special');
    AddNote("Localization\\P_07_Battery", "P_07_Battery_Communications", "Note_0216L");
    EndConversation(false);
POPAquireCodes:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_Communications", "POPUPMESSAGE_0240", true, false);
    End();
AfterMissileLaunchedSumm:
    Speech(Localize("P_07_Battery_Communications", "Speech_0222L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_98Lam', 1, 0, , 0, false);
	SoundActors[0].PlaySound(Sound'SCX_Alarm.Stop_SFX_02AlarmCargo', SLOT_Ambient);
    SendPatternEvent('TimersMissile', 'AbortMissileTimer');
    SendUnrealEvent('ESpeakerSystemMegaphone');
    AddNote("Localization\\P_07_Battery", "P_07_Battery_Communications", "Note_0223L");
    EndConversation(false);
    End();
AbortCodesObtained:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    CheckAlertLevel(3, 'AbortCodesObtainedSumm');
    Speech(Localize("P_07_Battery_Communications", "Speech_0067L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0206L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_03Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0069L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_04Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0070L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_05Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0071L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_06Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0072L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_07Fis', 0, 0, , 0, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_Communications", "Note_0217L");
    EndConversation(false);
POPAbortMissile:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_Communications", "POPUPMESSAGE_0241", true, false);
    End();
AbortCodesObtainedSumm:
    Speech(Localize("P_07_Battery_Communications", "Speech_0229L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_96Gri', 1, 0, , 0, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_Communications", "Note_0230L");
    EndConversation(false);
    End();
MissileAborted:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    CheckAlertLevel(3, 'MissileAbortedSumm');
    Speech(Localize("P_07_Battery_Communications", "Speech_0073L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_08Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0074L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_09Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0075L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_10Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0076L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_11Fis', 0, 0, , 0, false);
    CheckVariables(V07_Battery(Level.VarObject).BIOSObjectiveComplete, PEDOT_Equal, 1, 'GoToExtraction');
    Speech(Localize("P_07_Battery_Communications", "Speech_0077L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_12Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0078L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_13Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
MissileAbortedSumm:
    CheckVariables(V07_Battery(Level.VarObject).BIOSObjectiveComplete, PEDOT_Equal, 1, 'GoToExtractionSumm');
    Speech(Localize("P_07_Battery_Communications", "Speech_0231L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
GoToExtraction:
    Speech(Localize("P_07_Battery_Communications", "Speech_0079L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_14Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0080L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_15Fis', 0, 0, , 0, false);
    EndConversation(false);
POPExtract:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_Communications", "POPUPMESSAGE_0242", true, false);
    End();
GoToExtractionSumm:
    Speech(Localize("P_07_Battery_Communications", "Speech_0232L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_110_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("WEST BATTERY");
ToOpenPanel:
    CheckVariables(V07_Battery(Level.VarObject).LauncherPanelOpen, PEDOT_Equal, 1, 'EndPatternsHere');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0081L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0082L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0083L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_03Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
ToOpenPanelSumm:
    Speech(Localize("P_07_Battery_Communications", "Speech_0236L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
PanelOpened:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    CheckAlertLevel(3, 'PanelOpenedSumm');
    Speech(Localize("P_07_Battery_Communications", "Speech_0086L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_04Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
PanelOpenedSumm:
    Speech(Localize("P_07_Battery_Communications", "Speech_0233L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
BiosScanned:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    CheckAlertLevel(3, 'BiosScannedSumm');
    Log("Radio changes to play O'dell's -War has broken out- announcement.");
    SendUnrealEvent('ESpeakerSystemRadio', 'Deactivate');
    SendUnrealEvent('ESpeakerSystemRadioAfterWar', 'Activate');
    SendUnrealEvent('ESpeakerSystemMegaphone', 'Deactivate');
    SendUnrealEvent('EastBlastDoor');
    TriggerDynamicEvent('EastMissile');
    SendPatternEvent('GPlayMissileBay', 'JumpToRedAlert');
    SendPatternEvent('ConvoMissileBay_01', 'JumpToRedAlert');
    Speech(Localize("P_07_Battery_Communications", "Speech_0087L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0088L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0091L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_07Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0092L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_08Fis', 0, 0, , 0, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_Communications", "Note_0243L");
    Speech(Localize("P_07_Battery_Communications", "Speech_0093L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_09Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0094L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_10Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0260L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0261L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0262L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0263L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_04Fis', 0, 0, , 0, false);
    SendUnrealEvent('MissileLights', 'Activate');
	SoundActors[0].PlaySound(Sound'SCX_Alarm.Play_SFX_02AlarmCargo', SLOT_Ambient);
    Speech(Localize("P_07_Battery_Communications", "Speech_0264L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0265L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_06Fis', 0, 0, , 0, false);
    EndConversation(false);
POPStopMissile:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_Communications", "POPUPMESSAGE_0266", true, false);
    End();
BiosScannedSumm:
    SendUnrealEvent('EastBlastDoor');
    SendUnrealEvent('MissileLights', 'Activate');
    SendUnrealEvent('ESpeakerSystemRadio');
    TriggerDynamicEvent('EastMissile');
    SendPatternEvent('GPlayMissileBay', 'JumpToRedAlert');
    SendPatternEvent('ConvoMissileBay_01', 'JumpToRedAlert');
    Speech(Localize("P_07_Battery_Communications", "Speech_0244L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_96Gri', 1, 0, , 0, false);
	SoundActors[0].PlaySound(Sound'SCX_Alarm.Play_SFX_02AlarmCargo', SLOT_Ambient);
    Speech(Localize("P_07_Battery_Communications", "Speech_0267L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_020_99Lam', 1, 0, , 0, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_Communications", "Note_0268L");
    EndConversation(false);
    End();
GoToMissile:
    Speech(Localize("P_07_Battery_Communications", "Speech_0098L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_120_12Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
EndPatternsHere:
    End();
    Log("***UNASSIGNED***  SPECIAL NEWS EVENTS");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0116L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_000_01ODe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0118L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_000_03ODe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0119L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_010_01ODe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0120L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_010_03ODe', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("***UNASSIGNED***  INTERCOM COMMUNICATIONS");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0181L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_020_01spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0182L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_020_02spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0183L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_020_03spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0184L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_020_04spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0185L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_020_05spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0186L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_020_06spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0187L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_020_07spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0188L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_020_08spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0189L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_020_09spe', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("***UNASSIGNED***  MISSILE COUNTDOWN");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0190L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_01spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0191L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_02spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0192L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_03spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0193L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_04spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0194L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_05spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0196L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_06spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0197L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_07spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0198L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_08spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0199L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_09spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0200L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_10spe', 0, 0, , 0, false);
    Speech(Localize("P_07_Battery_Communications", "Speech_0201L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_SPC_07_030_11spe', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("HQ SUMMARIES");
    Log("***UNASSIGNED*** SIDE ROUTINE CONVERSATIONS");
PEDEnd:
    End();
}

