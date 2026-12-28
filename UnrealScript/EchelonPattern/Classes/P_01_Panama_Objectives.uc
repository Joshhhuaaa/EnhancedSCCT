//=============================================================================
// P_01_Panama_Objectives
//=============================================================================
class P_01_Panama_Objectives extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ExtractionPanamaSetting;
var int FirstGrilleOpen;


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

    strOutput = strOutput @ "ExtractionPanamaSetting =" @ ExtractionPanamaSetting $ "LINE_BREAK";
    strOutput = strOutput @ "FirstGrilleOpen =" @ FirstGrilleOpen $ "LINE_BREAK";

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
    ExtractionPanamaSetting = 0;
    FirstGrilleOpen = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
AccessArchiveRoom:
    Log("P_Objectives*****************************************(Label)****AccessArchiveRoom********All objectives are spawned and completed from here.");
    SendPatternEvent('P_01_Panama_MeetingRoom', 'ArchavePopUpMessage');
    AddObjectiveToMission("Localization\\P_01_Panama", "P_01_Panama_Objectives", "Objective_0001", "OBJ_51_P_10", PSOT_Primary, 100, PSOT_Objective_Everyone, 0, 1, "Objective_0021");
    End();
AccessArchiveRoomDone:
    Log("P_Objectives*****************************************(Label)****AccessArchiveRoomDone");
    RemoveObjectiveFromMission("OBJ_51_P_10", PSOS_Completed);
    SendPatternEvent('P_01_Panama_MeetingRoom', 'ServerPopUpMessage');
    AddObjectiveToMission("Localization\\P_01_Panama", "P_01_Panama_Objectives", "Objective_0019", "OBJ_51_P_20", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0022");
    End();
AccessServerDone:
    Log("P_Objectives*****************************************(Label)****AccessServerDone");
    RemoveObjectiveFromMission("OBJ_51_P_20", PSOS_Completed);
GiveExtractionObj:
    Log("P_Objectives*****************************************(Label)****GiveExtractionObj");
    SendPatternEvent('P_01_Panama_MeetingRoom', 'ExtractionPopUpMessage');
    AddObjectiveToMission("Localization\\P_01_Panama", "P_01_Panama_Objectives", "Objective_0020", "OBJ_51_P_30", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0023");
    ChangeVariableValue(ExtractionPanamaSetting, 1, PEDVMT_IncreaseBy);
    End();
ExtraObjective:
    Log("P_Objectives*****************************************(Label)****ExtraObjective");
    AddObjectiveToMission("Localization\\P_01_Panama", "P_01_Panama_Objectives", "Objective_0024", "GDN_51_000_07", PSOT_Secondary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0025");
    End();
GetExtraction:
    Log("P_Objectives*****************************************(Label)****GetExtraction*************************** After when the player will get the missing files info in the Server Room, this event will send a message to the player to get the extraction zone.");
    CheckVariables(ExtractionPanamaSetting, PEDOT_Equal, 1, 'MissionSuccessPanama');
    End();
DoNothing:
    Log("P_Objectives*****************************************(Label)****DoNothing");
    End();
MissionSuccessPanama:
    Log("P_Objectives*****************************************(Label)****MissionSuccessPanama");
    RemoveObjectiveFromMission("OBJ_51_P_30", PSOS_Completed);
    Sleep(1.5);
    EndMission(true, 0);
    End();
MissionFailedPanama:
    Log("P_Objectives*****************************************(Label)****MissionFailedPanama");
    EndMission(false, 0);
    End();
ExpoFirstGrilleOpen:
    Log("ExpoFirstGrilleOpen");
    ChangeVariableValue(FirstGrilleOpen, 1, PEDVMT_SetTo);
    End();
ExpoSecondGrilleOpen:
    Log("ExpoSecondGrilleOpen");
    CheckVariables(FirstGrilleOpen, PEDOT_Equal, 1, 'FistGrilleAlreadyOpen');
    SendPatternEvent('P_01_Panama_SecurityRoom01', 'ChangeExpoRoomSubNav');
    SendUnrealEvent('ESlidingDoor02');
    End();
FistGrilleAlreadyOpen:
    Log("FistGrilleAlreadyOpen");
    End();
PEDEnd:
    End();
}

