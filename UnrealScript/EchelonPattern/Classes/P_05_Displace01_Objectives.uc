//=============================================================================
// P_05_Displace01_Objectives
//=============================================================================
class P_05_Displace01_Objectives extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int BGuardMainframe;
var int OpsMainframe;
var int RDMainframe;
var int TracerProgress;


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

    strOutput = strOutput @ "BGuardMainframe =" @ BGuardMainframe $ "LINE_BREAK";
    strOutput = strOutput @ "OpsMainframe =" @ OpsMainframe $ "LINE_BREAK";
    strOutput = strOutput @ "RDMainframe =" @ RDMainframe $ "LINE_BREAK";
    strOutput = strOutput @ "TracerProgress =" @ TracerProgress $ "LINE_BREAK";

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
    BGuardMainframe = 0;
    OpsMainframe = 0;
    RDMainframe = 0;
    TracerProgress = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Objectives for Displace");
OBJInit:
    Log("Objectives set when launching map");
    SendPatternEvent('AlarmCheck', 'CheckAlertLevel1');
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0001", "OBJ_05_P_10", PSOT_Primary, 75, PSOT_Objective_Everyone, 0, 0, "Objective_0095");
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0038", "OBJ_05_P_20", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0096");
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0039", "OBJ_05_P_30", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0097");
    ChangeObjectiveBeaconStatus("AltSynchLocation", false, , "", false);
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "POPUPMESSAGE_0113", false, false);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Objectives", "Speech_0121L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_99Lam', 1, -1, , , , , 1, , , , , true, false);
COM_05_010_01:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0013L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_01Lam', 1, 0, , 0, false);
COM_05_010_02:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0043L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_02Fis', 0, 0, , 0, false);
COM_05_010_03:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0044L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g04SndObjDone, PEDOT_Equal, 0, 'BumpedPrimaryObjAdd');
    End();
    Log("Opportinutiy Objective");
OppObjAdd:
    Log("Opportinity Objectives. Given when Sam gets near one of the mainframes");
    SendUnrealEvent('OppObjAddTriggerA', 'Deactivate');
    SendUnrealEvent('OppObjAddTriggerB', 'Deactivate');
    SendUnrealEvent('OppObjAddC', 'Deactivate');
    SendUnrealEvent('OppObjAddD', 'Deactivate');
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0082", "OBJ_05_O_10", PSOT_Opportunity, 10, PSOT_Objective_Everyone, 0, 0, "Objective_0098");
    CheckAlertLevel(3, 'BAOppObjAdd');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Objectives", "Speech_0122L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_99Gri', 1, -1, , , , , 1, , , , , true, false);
COM_05_120_01:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0016L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_01Gri', 1, 0, , 0, false);
COM_05_120_02:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0048L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_02Fis', 0, 0, , 0, false);
COM_05_120_03:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0049L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_03Gri', 1, 0, , 0, false);
COM_05_120_04:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0050L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
BAOppObjAdd:
    Log("BaseAlert:Opportinity Objectives. Given when Sam gets near one of the mainframes");
COM_05_120_99:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0110L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
BumpedPrimaryObjAdd:
    Log("The player did not accomplish the secondary objective in penthouse and gets it added as a primary in Displace");
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0011", "OBJ_05_BP_10", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0099");
    End();
OBJExtraction:
    Log("Player has finished his mission and must head to extraction point. Add Extraction objective");
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0008", "OBJ_05_P_50", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0100");
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "POPUPMESSAGE_0114", false, false);
    Jump('ExtractionVolume');
    End();
    Log("Objective Removal");
ServAlgoRemove:
    Log("Player has retrieved server algorithm. Removal of objective.");
    ChangeVariableValue(V05_Displace01(Level.VarObject).ServAlgoRetrieved, 1, PEDVMT_SetTo);
    SendUnrealEvent('EServerAlgoTrig', 'Activate');
    RemoveObjectiveFromMission("OBJ_05_P_20", PSOS_Completed);
    End();
ServerAccessRemove:
    Log("Player has accessed main server. Removal of objective");
    CheckAlertLevel(3, 'BAServerAccessRemove');
    RemoveObjectiveFromMission("OBJ_05_P_30", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0094", "OBJ_05_P_40", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0101");
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0125", "OBJ_05_S_10", PSOT_Secondary, 15, PSOT_Objective_Everyone, 0, 0, "Objective_0126");
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Note_0127L");
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "POPUPMESSAGE_0115", false, false);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_010_05:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0054L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g04SndObjDone, PEDOT_Equal, 0, 'ServerAccessWONedich');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0020L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_06Fis', 0, 0, , 0, false);
COM_05_010_07:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0057L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_07Lam', 1, 0, , 0, false);
    EndConversation(false);
    Jump('COM_05_010_12');
    End();
ServerAccessWONedich:
    Log("Sam hasn't found out about Milan Nedich");
    RemoveObjectiveFromMission("OBJ_05_BP_10", PSOS_Completed);
    ChangeVariableValue(V05_Displace01(Level.VarObject).PenthouseSecObjComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Objectives", "Speech_0119L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_98Lam', 1, -1, , , , , 1, , , , , true, false);
COM_05_010_08:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0058L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_08Fis', 0, 0, , 0, false);
COM_05_010_09:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0059L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_09Lam', 1, 0, , 0, false);
COM_05_010_10:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0060L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_10Fis', 0, 0, , 0, false);
COM_05_010_11:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0061L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_11Lam', 1, 0, , 0, false);
    EndConversation(false);
COM_05_010_12:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0062L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_12Fis', 0, 0, , 0, false);
COM_05_010_13:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0063L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_13Lam', 1, 0, , 0, false);
    EndConversation(false);
    SendPatternEvent('MMoment', 'ECWindowWave');
    End();
BAServerAccessRemove:
    Log("BaseAlert:Player has accessed main server. Removal of objective");
    RemoveObjectiveFromMission("OBJ_05_P_30", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0107", "OBJ_05_P_40", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0108");
    RemoveObjectiveFromMission("OBJ_05_BP_10", PSOS_Completed);
    ChangeVariableValue(V05_Displace01(Level.VarObject).PenthouseSecObjComplete, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "POPUPMESSAGE_0116", false, false);
    SendPatternEvent('MMoment', 'ResetSlidingDoors');
COM_05_010_98:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0109L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_98Lam', 1, 0, , 0, false);
    EndConversation(false);
    SendPatternEvent('MMoment', 'ECWindowWave');
    End();
MilanCPURemove:
    Log("Milan Nedich's CPU has been accessed and player has info he needs. Removal of objective");
    CheckAlertLevel(3, 'MilanCPURemoveBA');
    RemoveObjectiveFromMission("OBJ_05_P_40", PSOS_Completed);
    ChangeVariableValue(V05_Displace01(Level.VarObject).MilanCPUAccessed, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0128", "OBJ_05_P_50", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0129");
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "POPUPMESSAGE_0130", false, false);
    SendUnrealEvent('ExtractionVolume', 'Activate');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Objectives", "Speech_0120L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_97Lam', 1, -1, , , , , 1, , , , , true, false);
COM_05_010_14:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0064L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_14Lam', 1, 0, , 0, false);
COM_05_010_15:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0067L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_15Fis', 0, 0, , 0, false);
COM_05_010_16:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0068L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_16Lam', 1, 0, , 0, false);
COM_05_010_17:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0069L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_17Fis', 0, 0, , 0, false);
COM_05_010_18:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0070L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_18Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
MilanCPURemoveBA:
    Log("BaseAlert:Milan Nedich's CPU has been accessed and player has info he needs. Removal of objective");
    RemoveObjectiveFromMission("OBJ_05_P_40", PSOS_Completed);
    ChangeVariableValue(V05_Displace01(Level.VarObject).MilanCPUAccessed, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0131", "OBJ_05_P_50", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0132");
    SendUnrealEvent('ExtractionVolume', 'Activate');
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "POPUPMESSAGE_0133", false, false);
COM_05_010_97:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0106L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_97Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
PenthouseBPRemove:
    Log("The player has retrieved the info on who dispatched Displace personel to Zherkhezi's penthouse. Removal of Objective");
    ChangeVariableValue(V05_Displace01(Level.VarObject).PenthouseSecObjComplete, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_05_BP_10", PSOS_Completed);
    End();
MilanSecondaryRemove:
    Log("Player has laser miced a conversation between a displace executive and mercenary revealing the true identity of Milan Nedich. Removal of objective.");
    RemoveObjectiveFromMission("OBJ_05_S_10", PSOS_Completed);
    ChangeVariableValue(VGame(EchelonGameInfo(Level.Game).VarObject).g05SndObjDone, 1, PEDVMT_SetTo);
    ChangeVariableValue(V05_Displace01(Level.VarObject).SecObjComplete, 1, PEDVMT_SetTo);
    CheckAlertLevel(3, 'BAMilanSecondaryRemove');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Objectives", "Speech_0123L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_98Red', 1, -1, , , , , 1, , , , , true, false);
COM_05_210_07:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0073L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_07Red', 1, 0, , 0, false);
COM_05_210_08:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0074L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_08Fis', 0, 0, , 0, false);
COM_05_210_09:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0077L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_09Red', 1, 0, , 0, false);
COM_05_210_10:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0078L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_10Fis', 0, 0, , 0, false);
COM_05_210_11:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0079L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_11Red', 1, 0, , 0, false);
COM_05_210_12:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0080L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_12Fis', 0, 0, , 0, false);
COM_05_210_13:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0081L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_13Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
BAMilanSecondaryRemove:
    Log("BaseAlert:Player has laser miced a conversation between a displace executive and mercenary revealing the true identity of Milan Nedich. Removal of objective.");
COM_05_210_98:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0112L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_98Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
BonusObjFear:
    Log("The player retrieves the tech specs on the fear inducing gadget");
    CheckAlertLevel(3, 'BaseAlertCancel');
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0092", "OBJ_05_N_10 ", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0103");
    RemoveObjectiveFromMission("OBJ_05_N_10 ", PSOS_Completed);
BaseAlertCancel:
    End();
BonusObjTurret:
    Log("The player retrieves the tech specs on the turret tests");
    CheckAlertLevel(3, 'BaseAlertCancel');
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_Objectives", "Objective_0093", "OBJ_05_N_20 ", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0104");
    RemoveObjectiveFromMission("OBJ_05_N_20 ", PSOS_Completed);
    End();
    Log("This pattern manages the opportunity objective of inserting tracer programs in various mainframes of Displace.");
OpsMainframe:
    Log("The player accesses the ops mainframe secure access");
    CheckVariables(OpsMainframe, PEDOT_Equal, 1, 'Accessed');
    CheckAlertLevel(3, 'Accessed');
    ChangeVariableValue(OpsMainframe, 1, PEDVMT_SetTo);
    Jump('OppObjCheck');
    End();
BGuardMainframe:
    Log("The player accesses the bodyguards mainframe secure access");
    CheckVariables(BGuardMainframe, PEDOT_Equal, 1, 'Accessed');
    CheckAlertLevel(3, 'Accessed');
    ChangeVariableValue(BGuardMainframe, 1, PEDVMT_SetTo);
    Jump('OppObjCheck');
    End();
RDMainframe:
    Log("The player accesses the RD mainframe secure access");
    CheckVariables(RDMainframe, PEDOT_Equal, 1, 'Accessed');
    CheckAlertLevel(3, 'Accessed');
    ChangeVariableValue(RDMainframe, 1, PEDVMT_SetTo);
    Jump('OppObjCheck');
Accessed:
    End();
OppObjCheck:
    Log("This will check if and how many opp objectives the player has completed and then redirect to the appropriate comm");
    CheckVariables(TracerProgress, PEDOT_Equal, 0, 'Tracer1Complete');
    CheckVariables(TracerProgress, PEDOT_Equal, 1, 'Tracer2Complete');
    CheckVariables(TracerProgress, PEDOT_Equal, 2, 'Tracer3Complete');
    End();
Tracer1Complete:
    Log("Triggered when Sam taps the first division server.");
    ChangeVariableValue(TracerProgress, 1, PEDVMT_IncreaseBy);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_120_05:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0083L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_05Gri', 1, 0, , 0, false);
COM_05_120_06:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0084L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Tracer2Complete:
    Log("Triggered when Sam taps the second to last division server.");
    ChangeVariableValue(TracerProgress, 1, PEDVMT_IncreaseBy);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_120_07:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0085L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_07Gri', 1, 0, , 0, false);
COM_05_120_08:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0086L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_08Fis', 0, 0, , 0, false);
COM_05_120_09:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0087L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_09Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
Tracer3Complete:
    Log("Triggered when Sam taps the last division server.");
    ChangeVariableValue(TracerProgress, 1, PEDVMT_IncreaseBy);
    ChangeVariableValue(V05_Displace01(Level.VarObject).OppOBJComplete, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_05_O_10", PSOS_Completed);
    CheckAlertLevel(3, 'BATracer3Complete');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Objectives", "Speech_0124L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_98Gri', 1, -1, , , , , 1, , , , , true, false);
COM_05_120_10:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0088L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_10Gri', 1, 0, , 0, false);
COM_05_120_11:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0089L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_11Fis', 0, 0, , 0, false);
COM_05_120_12:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0090L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_12Gri', 1, 0, , 0, false);
COM_05_120_13:
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0091L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_13Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
BATracer3Complete:
    Log("BaseAlert:Triggered when Sam taps the last division server.");
COM_05_120_98:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Objectives", "Speech_0111L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_120_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
OppObjCancel:
    Log("BaseAlert is triggered and objective is canceled");
    SendUnrealEvent('OppObjAddTriggerA', 'Deactivate');
    SendUnrealEvent('OppObjAddTriggerB', 'Deactivate');
    SendUnrealEvent('OppObjAddC', 'Deactivate');
    SendUnrealEvent('OppObjAddD', 'Deactivate');
    End();
    Log("This pattern manages the Displace extraction process.");
ExtractionCheck:
    Log("Verify That objectives are complete");
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V05_Displace01(Level.VarObject).MainServerAccessed, V05_Displace01(Level.VarObject).MilanCPUAccessed, V05_Displace01(Level.VarObject).PenthouseSecObjComplete, 0, 1, 1, 1, 0, 'ExtractionVolume');
    End();
ExtractionVolume:
    Log("Activates the extraction volume");
    SendUnrealEvent('ExtractionVolume', 'Activate');
    End();
Extract:
    Log("The player has completed his objectives and is interacting with Firedoor");
    RemoveObjectiveFromMission("OBJ_05_P_10", PSOS_Completed);
    RemoveObjectiveFromMission("OBJ_05_P_50", PSOS_Completed);
    EndMission(true, 0);
    End();
    Log("Used to detect location of peeing guard");
SamInBathroom:
    Log("Sam steps into the sec bathroom");
    ChangeVariableValue(V05_Displace01(Level.VarObject).BathroomFlag, 1, PEDVMT_SetTo);
    End();
SamOutBathroom:
    Log("Sam steps out of the sec bathroom");
    ChangeVariableValue(V05_Displace01(Level.VarObject).BathroomFlag, 0, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

