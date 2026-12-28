//=============================================================================
// P_00_Training_Coop_GoalsActiv
//=============================================================================
class P_00_Training_Coop_GoalsActiv extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int detect_cam;
var int InvertedHack_Done;
var int RetinalHack_Done;
var int TomoeNageLaser_Done;
var int WallPanelDone;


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

    strOutput = strOutput @ "detect_cam =" @ detect_cam $ "LINE_BREAK";
    strOutput = strOutput @ "InvertedHack_Done =" @ InvertedHack_Done $ "LINE_BREAK";
    strOutput = strOutput @ "RetinalHack_Done =" @ RetinalHack_Done $ "LINE_BREAK";
    strOutput = strOutput @ "TomoeNageLaser_Done =" @ TomoeNageLaser_Done $ "LINE_BREAK";
    strOutput = strOutput @ "WallPanelDone =" @ WallPanelDone $ "LINE_BREAK";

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
    detect_cam = 0;
    InvertedHack_Done = 0;
    RetinalHack_Done = 0;
    TomoeNageLaser_Done = 0;
    WallPanelDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This Pattern handles all the objectives in the map");
    Log("TEAMMATE SHOULDER OBJECTIVE START");
OBJ_00_P_01:
    Log("The first objective, check the wall panels");
    SendPatternEvent('Popups', 'MTR_00_000_02');
    SendPatternEvent('checkstatez', 'StartMapCloseLasers');
    AddObjectiveToMission("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Objective_0080", "OBJ_00_P_01", PSOT_Primary, 12, PSOT_Objective_Everyone, 0, 9, "Objective_0081");
    End();
OBJ_00_P_01_Done:
    Log("When we succeed the wall panels objectives");
    CheckVariables(WallPanelDone, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(WallPanelDone, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_00_P_01", PSOS_Completed);
    End();
    Log("TEAMMATE SHOULDER OBJECTIVE END / BOOST OVER WALL OBJECTIVE START");
OBJ_00_P_02:
    Log("Give the boost over wall objective");
    AddObjectiveToMission("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Objective_0068", "OBJ_00_P_02", PSOT_Primary, 12, PSOT_Objective_Everyone, 0, 8, "Objective_0069");
    SendPatternEvent('Popups', 'MTR_00_000_10');
    End();
OBJ_00_P_02_Done:
    Log("Completes the Boost Over Wall Objective");
    RemoveObjectiveFromMission("OBJ_00_P_02", PSOS_Completed);
    End();
    Log("BOOST OVER WALL OBJECTIVE END /  CAMERA JAMMER OBJECTIVE START");
OBJ_00_P_03:
    Log("When we get close to the cameras, we get an objective not to get seen. If we do get seen, we fail the objective");
    AddObjectiveToMission("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Objective_0006", "OBJ_00_P_03", PSOT_Primary, 12, PSOT_Objective_Everyone, 0, 7, "Objective_0016");
    SendPatternEvent('Popups', 'MTR_00_000_037');
    AddNote("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Note_0076L");
    End();
OBJ_00_P_03_Failed:
    Log("When we fail the cam jam move, we cancel the objective");
    ChangeVariableValue(detect_cam, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_00_P_03", PSOS_Canceled);
    End();
OBJ_00_P_03_Done:
    Log("Jam accomplished perfectly");
    CheckVariables(detect_cam, PEDOT_Equal, 1, 'StopPattern');
    RemoveObjectiveFromMission("OBJ_00_P_03", PSOS_Completed);
    SendUnrealEvent('Cam', 'Deactivate');
    End();
    Log("CAMERA JAMMER OBJECTIVE END /  TOMOE NAGE OBJECTIVE START");
OBJ_00_P_04:
    Log("We set the objective to do the tomo nagea");
    AddObjectiveToMission("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Objective_0007", "OBJ_00_P_04", PSOT_Primary, 12, PSOT_Objective_Everyone, 0, 6, "Objective_0017");
    SendPatternEvent('Popups', 'TomoeNageShortCut');
    AddNote("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Note_0077L");
    End();
OBJ_00_P_04_Check:
    Log("Check if the tomoe nage move has been completed properly before setting the objective to complete");
    CheckVariables(V00_Training_COOP(Level.VarObject).TomoeNageLasers_Failed, PEDOT_Equal, 1, 'StopPattern');
    Jump('OBJ_00_P_04_Done');
    End();
OBJ_00_P_04_Done:
    Log("When we passed the lasers without being detected");
    CheckVariables(V00_Training_COOP(Level.VarObject).TomoeNageLasers_Failed, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(TomoeNageLaser_Done, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_00_P_04", PSOS_Completed);
    End();
OBJ_00_P_04_Failed:
    Log("When we got detected by the laser, we fail the objective");
    CheckVariables(TomoeNageLaser_Done, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(V00_Training_COOP(Level.VarObject).TomoeNageLasers_Failed, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_00_P_04", PSOS_Canceled);
    End();
    Log("TOMOE NAGE OBJECTIVE END /   INVERTED COMPUTER HACK OBJECTIVE START");
OBJ_00_P_05:
    Log("We set the objective for the hangover teammate");
    AddObjectiveToMission("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Objective_0008", "OBJ_00_P_05", PSOT_Primary, 12, PSOT_Objective_Everyone, 0, 5, "Objective_0018");
    SendPatternEvent('Popups', 'MTR_00_000_12');
    AddNote("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Note_0087L");
    End();
OBJ_00_P_05_Done:
    Log("The objective for the pro move has been successfully completed.");
    CheckVariables(V00_Training_COOP(Level.VarObject).HangOver_Failed, PEDOT_Equal, 1, 'StopPattern');
    RemoveObjectiveFromMission("OBJ_00_P_05", PSOS_Completed);
    End();
OBJ_00_P_05_Check:
    Log("Checks if the player is in an inverted descent before activating the volume with the popup");
OBJ_00_P_05_Failed:
    Log("When we don't do the pro move to take care of the guard.");
    CheckVariables(V00_Training_COOP(Level.VarObject).HangOver_Failed, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(V00_Training_COOP(Level.VarObject).TomoeNageLasers_Failed, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_00_P_05", PSOS_Canceled);
    End();
    Log("INVERTED COMPUTER HACK OBJECTIVE END /    DUAL RETINAL SCAN OBJECTIVE START");
OBJ_00_P_06:
    Log("We set the dual retinal scanner objective");
    AddObjectiveToMission("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Objective_0072", "OBJ_00_P_06", PSOT_Primary, 12, PSOT_Objective_Everyone, 0, 4, "Objective_0073");
    SendPatternEvent('Popups', 'MTR_00_000_25');
    AddNote("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Note_0078L");
    End();
OBJ_00_P_06_Success:
    Log("When we succeed the dual retinal scanner");
    ChangeVariableValue(RetinalHack_Done, 1, PEDVMT_IncreaseBy);
    CheckVariables(RetinalHack_Done, PEDOT_NotEqual, 2, 'StopPattern');
    RemoveObjectiveFromMission("OBJ_00_P_06", PSOS_Completed);
    Jump('OBJ_00_P_07');
    End();
note_revive:
    Log("We give a note that explains how to do the revive");
    AddNote("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Note_0012L");
    End();
    Log("DUAL RETINAL SCAN OBJECTIVE END /     DUAL RAPPELLING OBJECTIVE START");
OBJ_00_P_07:
    Log("We set the objective for the dual rappelling");
    AddObjectiveToMission("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Objective_0074", "OBJ_00_P_07", PSOT_Primary, 12, PSOT_Objective_Everyone, 0, 3, "Objective_0075");
    End();
OBJ_00_P_07_Done:
    Log("We complete the dual rappelling objective");
    RemoveObjectiveFromMission("OBJ_00_P_07", PSOS_Completed);
    SendPatternEvent('Popups', 'MTR_00_000_35');
    AddNote("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Note_0088L");
    Jump('OBJ_00_P_08');
    End();
    Log("DUAL RAPPELLING OBJECTIVE END / REACH END OF TRAINING START");
OBJ_00_P_08:
    Log("Reach the end of the training");
    AddObjectiveToMission("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Objective_0084", "OBJ_00_P_08", PSOT_Primary, 16, PSOT_Objective_Everyone, 0, 2, "Objective_0085");
    AddNote("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Note_0086L");
    End();
    Log("REACH END OF TRAINING END");
MissionCompleted:
    Log("Mission Completed");
    RemoveObjectiveFromMission("OBJ_00_P_08", PSOS_Completed);
    EndMission(true, 0);
    End();
ShareEquipmentNote:
    Log("Adds a note about the sharing equipment");
    AddNote("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Note_0079L");
    SendPatternEvent('Popups', 'MTR_00_000_08');
    End();
unusedplayernotes:
    Log("Note qu'on utilise pas pour l'instant. Fais seulement pour la traduction des notes...");
    AddNote("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Note_0027L");
    AddNote("Localization\\P_00_Training_COOP", "P_00_Training_Coop_GoalsActiv", "Note_0029L");
StopPattern:
    End();
PEDEnd:
    End();
}

