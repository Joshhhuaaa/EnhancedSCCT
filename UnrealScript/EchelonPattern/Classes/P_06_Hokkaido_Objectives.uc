//=============================================================================
// P_06_Hokkaido_Objectives
//=============================================================================
class P_06_Hokkaido_Objectives extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int LicencePlate_A;
var int LicencePlate_B;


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

    strOutput = strOutput @ "LicencePlate_A =" @ LicencePlate_A $ "LINE_BREAK";
    strOutput = strOutput @ "LicencePlate_B =" @ LicencePlate_B $ "LINE_BREAK";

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
    LicencePlate_A = 0;
    LicencePlate_B = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern takes care of all the objectives throughout the mission");
    Log("Primary Objectives Start");
StartMapPrimaryObjectives:
    Log("Primary objectives that Sam gets at the beginning of the mission");
    SendUnrealEvent('HelicopterTakeOff', 'DeActivate');
    SendUnrealEvent('EAIVolume_2ndPAth_Jeeps', 'DeActivate');
    SendPatternEvent('Comms', 'StarMapLambertComm');
    SendPatternEvent('AlarmCheck', 'NumberOneAlarmCheck');
    AddObjectiveToMission("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Objective_0001", "EliminateMilan", PSOT_Primary, 90, PSOT_Objective_Everyone, 0, 4, "Objective_0017");
    AddObjectiveToMission("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Objective_0008", "AbductZherkezhi", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 2, "Objective_0018");
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Note_0025L");
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Note_0026L");
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Note_0027L");
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Note_0028L");
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "POPUPMESSAGE_0029", false, false);
    Jump('OpportunityObj');
    End();
AddBumpedPrimaryObj:
    Log("Add the objective bumped from Displace");
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g05SndObjDone, PEDOT_Equal, 1, 'NoBump');
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).B_LicencePlates_Given, 1, PEDVMT_SetTo);
    ChangeVariableValue(VGame(EchelonGameInfo(Level.Game).VarObject).SecondaryObjBumped, 0, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Objective_0002", "LicencePlates", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 5, "Objective_0019");
NoBump:
    End();
EliminateShetland:
    Log("Adds the objective to eliminate Shetland right after he kills Zherkezhi");
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "POPUPMESSAGE_0031", false, false);
    AddObjectiveToMission("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Objective_0006", "EliminateShetland", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 1, "Objective_0020");
    End();
    Log("Primary Objectives End / Opportunity Objectives Start");
OpportunityObj:
    Log("Opportunity objectives that Sam gets at the beginning of the mission");
    AddObjectiveToMission("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Objective_0003", "HiddenMics", PSOT_Opportunity, 10, PSOT_Objective_Everyone, 0, 3, "Objective_0021");
    Jump('BonusObjectives');
    End();
    Log("Opportunity Objectives End / Bonus Objectives Start");
BonusObjectives:
    Log("Bonus objectives that Sam gets at the beginning of the mission");
    AddObjectiveToMission("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Objective_0012", "RecordMM", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0022");
    AddObjectiveToMission("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Objective_0013", "InterroMilan", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0023");
    Jump('AddBumpedPrimaryObj');
    End();
    Log("When Goals gets completed");
LicencePlateCounter_A:
    Log("Checks if all licence plates have been scanned");
    CheckVariables(LicencePlate_A, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(LicencePlate_A, 1, PEDVMT_SetTo);
    SendUnrealEvent('ECustomObjectiveInteraction_PlatesA', 'Interaction_DeActivate');
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).LicencePlateCounter, 1, PEDVMT_IncreaseBy);
    Jump('Final_Plates_Check');
LicencePlateCounter_B:
    Log("Checks if all licence plates have been scanned");
    CheckVariables(LicencePlate_B, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(LicencePlate_B, 1, PEDVMT_SetTo);
    SendUnrealEvent('ECustomObjectiveInteraction_PlatesB', 'Interaction_DeActivate');
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).LicencePlateCounter, 1, PEDVMT_IncreaseBy);
Final_Plates_Check:
    CheckVariables(V06_Hokkaido(Level.VarObject).LicencePlateCounter, PEDOT_Equal, 2, 'LicencePlateDone');
End:
    End();
LicencePlateDone:
    Log("When Sam scans both licence plates");
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g05SndObjDone, PEDOT_Equal, 1, 'NoBump');
    RemoveObjectiveFromMission("LicencePlates", PSOS_Completed);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).PrimaryOBJCompleted, 1, PEDVMT_IncreaseBy);
    SendPatternEvent('Comms', 'LicencePlateCommDone');
    Jump('GoToExtraction');
    End();
MicCompleted:
    Log("When Sam has retreived all the microphones");
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).O_HiddenMics_Done, 1, PEDVMT_SetTo);
    SendPatternEvent('Comms', 'AllMicDone');
    RemoveObjectiveFromMission("HiddenMics", PSOS_Completed);
    End();
NedichObjDone:
    Log("When Sam kills Nedich, OBJ is completed");
    RemoveObjectiveFromMission("EliminateMilan", PSOS_Completed);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).PrimaryOBJCompleted, 1, PEDVMT_IncreaseBy);
    Jump('GoToExtraction');
    End();
CancelZherkezhi:
    Log("When Shetland Kills Zherkzhi, cancel AbductZherkezhi OBJ");
    RemoveObjectiveFromMission("AbductZherkezhi", PSOS_Canceled);
    Jump('EliminateShetland');
    End();
CancelShetland:
    Log("When Shetland escapes, cancel EliminateShetland OBJ");
    RemoveObjectiveFromMission("EliminateShetland", PSOS_Canceled);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).PrimaryOBJCompleted, 1, PEDVMT_IncreaseBy);
    Sleep(5);
    Jump('GoToExtraction');
    End();
LaserMicCompleted:
    Log("When Sam completes his laser mic  bonus objective on Shetland and Zherkezhi");
    RemoveObjectiveFromMission("RecordMM", PSOS_Completed);
    End();
MissionDisaster:
    Log("If Sam has killed two civilians or if it's base alert, it cancels all OBJ except primaries");
    CheckVariables(V06_Hokkaido(Level.VarObject).O_HiddenMics_Done, PEDOT_Equal, 1, 'RemObjA');
    RemoveObjectiveFromMission("HiddenMics", PSOS_Canceled);
RemObjA:
    CheckVariables(V06_Hokkaido(Level.VarObject).B_RecordMM_Done, PEDOT_Equal, 1, 'RemObjB');
    RemoveObjectiveFromMission("RecordMM", PSOS_Canceled);
RemObjB:
    CheckVariables(V06_Hokkaido(Level.VarObject).B_InterroMilan_Done, PEDOT_Equal, 1, 'RemObjNone');
    RemoveObjectiveFromMission("InterroMilan", PSOS_Canceled);
RemObjNone:
    End();
GoToExtraction:
    Log("When Sam completes all of his primaries");
    CheckVariables(V06_Hokkaido(Level.VarObject).PrimaryOBJCompleted, PEDOT_LessThenOrEqual, 1, 'NotCompleted');
    CheckVariables(V06_Hokkaido(Level.VarObject).PrimaryOBJCompleted, PEDOT_Equal, 3, 'AddExtract');
    CheckVariables(V06_Hokkaido(Level.VarObject).B_LicencePlates_Given, PEDOT_Equal, 1, 'NotCompleted');
AddExtract:
    Log("");
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "POPUPMESSAGE_0033", false, false);
    AddObjectiveToMission("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Objectives", "Objective_0016", "Exfiltrate", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0024");
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).CanExfiltrate, 1, PEDVMT_SetTo);
    End();
MissionCompleted:
    Log("Triggered when Sam reaches an extraction point");
    CheckVariables(V06_Hokkaido(Level.VarObject).MemorableMomentFinished, PEDOT_Equal, 0, 'IfNotCompleted');
    CheckVariables(V06_Hokkaido(Level.VarObject).NedichDied, PEDOT_Equal, 0, 'IfNotCompleted');
    CheckVariables(V06_Hokkaido(Level.VarObject).CanExfiltrate, PEDOT_Equal, 0, 'IfNotCompleted');
    RemoveObjectiveFromMission("Exfiltrate", PSOS_Completed);
    EndMission(true, 0);
    End();
IfNotCompleted:
    Log("");
    SendPatternEvent('Comms', 'Extract_NotCompleted');
NotCompleted:
    End();
PEDEnd:
    End();
}

