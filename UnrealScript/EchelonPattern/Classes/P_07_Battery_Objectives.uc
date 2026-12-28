//=============================================================================
// P_07_Battery_Objectives
//=============================================================================
class P_07_Battery_Objectives extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_Silence.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AbortCodesDownloaded;
var int BiosObjComplete;
var int BlastDoorsOpened;
var int CodesObtained;
var int FirstMissileSpeechRelayed;
var int MissileObjComplete;
var int MissilePrimedA;
var int MissilePrimedB;
var int SamHeardSpeech;
var int ShippingLogsA;
var int ShippingLogsB;
var int ShippingLogsC;
var int ShippingLogsD;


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

    strOutput = strOutput @ "AbortCodesDownloaded =" @ AbortCodesDownloaded $ "LINE_BREAK";
    strOutput = strOutput @ "BiosObjComplete =" @ BiosObjComplete $ "LINE_BREAK";
    strOutput = strOutput @ "BlastDoorsOpened =" @ BlastDoorsOpened $ "LINE_BREAK";
    strOutput = strOutput @ "CodesObtained =" @ CodesObtained $ "LINE_BREAK";
    strOutput = strOutput @ "FirstMissileSpeechRelayed =" @ FirstMissileSpeechRelayed $ "LINE_BREAK";
    strOutput = strOutput @ "MissileObjComplete =" @ MissileObjComplete $ "LINE_BREAK";
    strOutput = strOutput @ "MissilePrimedA =" @ MissilePrimedA $ "LINE_BREAK";
    strOutput = strOutput @ "MissilePrimedB =" @ MissilePrimedB $ "LINE_BREAK";
    strOutput = strOutput @ "SamHeardSpeech =" @ SamHeardSpeech $ "LINE_BREAK";
    strOutput = strOutput @ "ShippingLogsA =" @ ShippingLogsA $ "LINE_BREAK";
    strOutput = strOutput @ "ShippingLogsB =" @ ShippingLogsB $ "LINE_BREAK";
    strOutput = strOutput @ "ShippingLogsC =" @ ShippingLogsC $ "LINE_BREAK";
    strOutput = strOutput @ "ShippingLogsD =" @ ShippingLogsD $ "LINE_BREAK";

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
    AbortCodesDownloaded = 0;
    BiosObjComplete = 0;
    BlastDoorsOpened = 0;
    CodesObtained = 0;
    FirstMissileSpeechRelayed = 0;
    MissileObjComplete = 0;
    MissilePrimedA = 0;
    MissilePrimedB = 0;
    SamHeardSpeech = 0;
    ShippingLogsA = 0;
    ShippingLogsB = 0;
    ShippingLogsC = 0;
    ShippingLogsD = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartMapObjectives:
    Log("The goals received at the beginning of the mission.");
    Log("SEND PATTERN EVENTS TO TURN OFF ABORT CODE COMPUTER");
    SendUnrealEvent('AbortCodeComputer', 'TurnComputerOff');
    SendUnrealEvent('AbortCodeComputer', 'Interaction_Deactivate');
    SendUnrealEvent('AbortCodeMonitor', 'Interaction_Deactivate');
    Log("SEND PATTERN EVENTS FOR THE GARAGE AND OUTPOST");
    SendPatternEvent('GPlayOutpost', 'BeginUsingComputer');
    SendPatternEvent('GPlayGarage', 'InventoryCheck');
    SendPatternEvent('GPlayGarage_01', 'InventoryCheck');
    Log("START OBJECTIVES");
    AddObjectiveToMission("Localization\\P_07_Battery", "P_07_Battery_Objectives", "Objective_0001", "1", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0026");
    AddObjectiveToMission("Localization\\P_07_Battery", "P_07_Battery_Objectives", "Objective_0006", "4", PSOT_Opportunity, 10, PSOT_Objective_Everyone, 0, 0, "Objective_0027");
    SendPatternEvent('Communications', 'Insertion');
    End();
    Log("COMMAND CENTER OBJECTIVES");
SamHeardSpeech:
    Log("This pattern flags the variable that he heard the speech.");
    ChangeVariableValue(SamHeardSpeech, 1, PEDVMT_SetTo);
    ChangeVariableValue(V07_Battery(Level.VarObject).SamHeardCriticalSpeech, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("1", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_07_Battery", "P_07_Battery_Objectives", "Objective_0015", "5", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0028");
    SendPatternEvent('Communications', 'FirstPrimaryObjComplete');
    End();
HackTechComputer:
    Log("If Sam missed out on listening to the conversation, then this pattern will allow Sam to complete it.");
    CheckVariables(SamHeardSpeech, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(SamHeardSpeech, 1, PEDVMT_SetTo);
    ChangeVariableValue(V07_Battery(Level.VarObject).SamHeardCriticalSpeech, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("1", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_07_Battery", "P_07_Battery_Objectives", "Objective_0012", "5", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0029");
    SendPatternEvent('Communications', 'FirstPrimaryObjComplete');
    SendUnrealEvent('MissileBayInterro', 'Deactivate');
    End();
    Log("TEST RED ALERT");
TestRedAlert:
    Log("This pattern tests to see if the first Primary Objective is complete. If it is then this pattern will set off a Red Alert and trigger a new objective while raising the gates.");
    CheckVariables(V07_Battery(Level.VarObject).SamHeardCriticalSpeech, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(BlastDoorsOpened, PEDOT_Equal, 1, 'TheEndObjectives');
    SendUnrealEvent('WestBlastDoor');
    SendUnrealEvent('Jason', 'Activate');
    TriggerDynamicEvent('BlastDoorsOpen');
    ChangeVariableValue(BlastDoorsOpened, 1, PEDVMT_SetTo);
    End();
    Log("EAST BATTERY OBJECTIVES");
MissileLaunched:
    Log("Sam gets to the gate and the missile is launched.");
    RemoveObjectiveFromMission("6", PSOS_Canceled);
    AddObjectiveToMission("Localization\\P_07_Battery", "P_07_Battery_Objectives", "Objective_0017", "7", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0031");
    SendPatternEvent('Communications', 'AfterMissileLaunched');
    End();
MissileAbortCodes:
    Log("Sam has aquired the missile abort codes.");
    ChangeVariableValue(CodesObtained, 1, PEDVMT_SetTo);
    ChangeVariableValue(V07_Battery(Level.VarObject).AbortCodesObtained, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("7", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_07_Battery", "P_07_Battery_Objectives", "Objective_0018", "8", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0032");
    SendUnrealEvent('AbortCodeComputer', 'TurnComputerOn');
    SendUnrealEvent('AbortCodeComputer', 'Interaction_Activate');
    SendUnrealEvent('AbortCodeMonitor', 'Interaction_Activate');
    SendPatternEvent('Communications', 'AbortCodesObtained');
    End();
AbortMissile:
    Log("Sam has aborted the missile.");
    CheckVariables(CodesObtained, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(AbortCodesDownloaded, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(AbortCodesDownloaded, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("8", PSOS_Completed);
    ChangeVariableValue(MissileObjComplete, 1, PEDVMT_SetTo);
    ChangeVariableValue(V07_Battery(Level.VarObject).MissileObjectiveComplete, 1, PEDVMT_SetTo);
    SendUnrealEvent('ESpeakerSystemMegaphone', 'Deactivate');
    SendPatternEvent('Communications', 'MissileAborted');
    SendPatternEvent('TimersMissile', 'EndPatternHere');
    CheckVariables(BiosObjComplete, PEDOT_Equal, 1, 'Extract');
    End();
    Log("WEST BATTERY OBJECTIVES");
TapLauncherBios:
    Log("After Sam puts the launcher in maintance mode he can tap the BIOS.");
    SendUnrealEvent('MissileBayInterro', 'Activate');
    SendPatternEvent('Communications', 'BiosScanned');
    RemoveObjectiveFromMission("5", PSOS_Completed);
    Sleep(6);
    AddObjectiveToMission("Localization\\P_07_Battery", "P_07_Battery_Objectives", "Objective_0036", "6", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0037");
    ChangeVariableValue(BiosObjComplete, 1, PEDVMT_SetTo);
    ChangeVariableValue(V07_Battery(Level.VarObject).BIOSObjectiveComplete, 1, PEDVMT_SetTo);
    ChangeVariableValue(V07_Battery(Level.VarObject).BaseOnRedAlert, 1, PEDVMT_SetTo);
    CheckVariables(MissileObjComplete, PEDOT_Equal, 1, 'Extract');
    End();
    Log("OPPORTUNITY OBJECTIVES");
RetrieveShippingLogsObjectives:
    Log("Sam has to retrieve 4 shipping logs that will give an idea of the NK firepower.");
    CheckVariables(ShippingLogsA, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(ShippingLogsB, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(ShippingLogsC, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(ShippingLogsD, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckAlertLevel(3, 'TheEndObjectives');
    RemoveObjectiveFromMission("4", PSOS_Completed);
    End();
LogsRetievedAObjective:
    Log("");
    SetFlags(ShippingLogsA, true);
    SendPatternEvent('Communications', 'FoundLogs');
    Jump('RetrieveShippingLogsObjectives');
LogsRetievedBObjective:
    Log("");
    SetFlags(ShippingLogsB, true);
    SendPatternEvent('Communications', 'FoundLogs');
    Jump('RetrieveShippingLogsObjectives');
LogsRetievedCObjective:
    Log("");
    SetFlags(ShippingLogsC, true);
    SendPatternEvent('Communications', 'FoundLogs');
    Jump('RetrieveShippingLogsObjectives');
LogsRetievedDObjective:
    Log("");
    SetFlags(ShippingLogsD, true);
    SendPatternEvent('Communications', 'FoundLogs');
    Jump('RetrieveShippingLogsObjectives');
    Log("BONUS OBJECTIVES");
ColonelInterogated:
    Log("Bonus Objective added after Sam interogates the Colonel.");
    AddObjectiveToMission("Localization\\P_07_Battery", "P_07_Battery_Objectives", "Objective_0025", "2", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0033");
    RemoveObjectiveFromMission("2", PSOS_Completed);
    End();
PrimeMissilesObjectives:
    Log("Sam needs to prime all the missiles in the missile bay as a back-up plan to destroy the battery.");
    CheckVariables(FirstMissileSpeechRelayed, PEDOT_Equal, 1, 'SecondMissileChat');
    SendPatternEvent('Communications', 'FirstMissileHacked');
    ChangeVariableValue(FirstMissileSpeechRelayed, 1, PEDVMT_SetTo);
    Jump('FlagCheck');
SecondMissileChat:
    SendPatternEvent('Communications', 'SecondMissileHacked');
FlagCheck:
    CheckVariables(MissilePrimedA, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(MissilePrimedB, PEDOT_Equal, 0, 'TheEndObjectives');
    AddObjectiveToMission("Localization\\P_07_Battery", "P_07_Battery_Objectives", "Objective_0024", "3", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0034");
    RemoveObjectiveFromMission("3", PSOS_Completed);
    End();
MissilePrimedAObjective:
    Log("");
    ChangeVariableValue(MissilePrimedA, 1, PEDVMT_SetTo);
    Jump('PrimeMissilesObjectives');
MissilePrimedBObjective:
    Log("");
    ChangeVariableValue(MissilePrimedB, 1, PEDVMT_SetTo);
    Jump('PrimeMissilesObjectives');
    Log("EXTRACTION OBJECTIVE");
Extract:
    Log("After all primary objectives are complete, Sam can extract.");
    AddObjectiveToMission("Localization\\P_07_Battery", "P_07_Battery_Objectives", "Objective_0019", "9", PSOT_Primary, 90, PSOT_Objective_Everyone, 0, 0, "Objective_0035");
    SendUnrealEvent('UnlockExtractions', 'Activate');
    End();
MissionComplete:
    Log("Sam reaches the extraction point before the base is blown up!");
    CheckVariables(BiosObjComplete, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(MissileObjComplete, PEDOT_Equal, 0, 'TheEndObjectives');
    RemoveObjectiveFromMission("9", PSOS_Completed);
    EndMission(true, 0);
    Log("KILL PATTERNS HERE");
TheEndObjectives:
    Log("Where patterns are sent to end.");
    End();
PEDEnd:
    End();
}

