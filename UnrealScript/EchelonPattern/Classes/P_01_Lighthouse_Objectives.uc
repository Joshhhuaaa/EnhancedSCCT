//=============================================================================
// P_01_Lighthouse_Objectives
//=============================================================================
class P_01_Lighthouse_Objectives extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int cFrontCourtyardCrateScanned;
var int cLookoutCrateScanned;
var int cRearCourtyardCrateScanned;
var int cRearDungeonCrateScanned;
var int cWineCellarCrateScanned;
var int ExtractionObjectivePopupShown;
var int NumCratesScanned;
var int ScanObjectiveAdded;
var int SecondaryObjComplete;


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

    strOutput = strOutput @ "cFrontCourtyardCrateScanned =" @ cFrontCourtyardCrateScanned $ "LINE_BREAK";
    strOutput = strOutput @ "cLookoutCrateScanned =" @ cLookoutCrateScanned $ "LINE_BREAK";
    strOutput = strOutput @ "cRearCourtyardCrateScanned =" @ cRearCourtyardCrateScanned $ "LINE_BREAK";
    strOutput = strOutput @ "cRearDungeonCrateScanned =" @ cRearDungeonCrateScanned $ "LINE_BREAK";
    strOutput = strOutput @ "cWineCellarCrateScanned =" @ cWineCellarCrateScanned $ "LINE_BREAK";
    strOutput = strOutput @ "ExtractionObjectivePopupShown =" @ ExtractionObjectivePopupShown $ "LINE_BREAK";
    strOutput = strOutput @ "NumCratesScanned =" @ NumCratesScanned $ "LINE_BREAK";
    strOutput = strOutput @ "ScanObjectiveAdded =" @ ScanObjectiveAdded $ "LINE_BREAK";
    strOutput = strOutput @ "SecondaryObjComplete =" @ SecondaryObjComplete $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceTechnician2')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    cFrontCourtyardCrateScanned = 0;
    cLookoutCrateScanned = 0;
    cRearCourtyardCrateScanned = 0;
    cRearDungeonCrateScanned = 0;
    cWineCellarCrateScanned = 0;
    ExtractionObjectivePopupShown = 0;
    NumCratesScanned = 0;
    ScanObjectiveAdded = 0;
    SecondaryObjComplete = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This is the Objectives Pattern.  All objectives are spawned and completed from here.");
Start:
    Log("Initialize the objectives.");
    AddObjectiveToMission("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "Objective_0024", "OBJ_01_P_20", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0025");
    AddObjectiveToMission("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "Objective_0001", "OBJ_01_P_10", PSOT_Primary, 90, PSOT_Objective_Everyone, 0, 0, "Objective_0016");
    AddObjectiveToMission("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "Objective_0005", "OBJ_01_S_10", PSOT_Secondary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0018");
    PopUpMessage("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "POPUPMESSAGE_0026", false, false);
    SetFlags(VGame(EchelonGameInfo(Level.Game).VarObject).SecondaryObjBumped, true);
    Log("Starting Objectives Added");
    Log("temporary");
    End();
AddEquipmentObjective:
    AddObjectiveToMission("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "Objective_0011", "OBJ_01_P_30", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0019");
    Log("New Objective Added: Discover where the guerillas got their arms and equipment.");
    PopUpMessage("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "POPUPMESSAGE_0027", false, false);
    End();
AddScanObjective:
    AddObjectiveToMission("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "Objective_0008", "OBJ_01_O_10", PSOT_Opportunity, 10, PSOT_Objective_Everyone, 0, 0, "Objective_0020");
    ChangeVariableValue(ScanObjectiveAdded, 1, PEDVMT_SetTo);
    Log("New Objective Added: Scan Crates");
    End();
LevelComplete:
    Log("The level has been completed.  Doing cleanup, bumping Secondary Objective if needed.");
    CheckFlags(SecondaryObjComplete, true, 'LevelCompleteEnd');
    SetFlags(VGame(EchelonGameInfo(Level.Game).VarObject).SecondaryObjBumped, true);
    RemoveObjectiveFromMission("OBJ_01_S_10", PSOS_Canceled);
LevelCompleteEnd:
    End();
    Log("Crate Scanning Logic");
    Log("");
RearDungeonCrateEEVScanned:
    Log("The crate in the RearDungeon has been scanned by Sam's EEV.");
    CheckVariables(cRearDungeonCrateScanned, PEDOT_Equal, 1, 'SkipEverything');
    SendUnrealEvent('RearDungeonWeaponsCrate');
RearDungeonCrateScanned:
    ChangeVariableValue(NumCratesScanned, 1, PEDVMT_IncreaseBy);
    ChangeVariableValue(cRearDungeonCrateScanned, 1, PEDVMT_SetTo);
    Jump('AnyCrateScanned');
    Log("");
WineCellarCrateEEVScanned:
    Log("The crate in the WineCellar has been scanned by Sam's EEV.");
    CheckVariables(cWineCellarCrateScanned, PEDOT_Equal, 1, 'SkipEverything');
    SendUnrealEvent('WineCellarWeaponsCrate');
WineCellarCrateScanned:
    ChangeVariableValue(NumCratesScanned, 1, PEDVMT_IncreaseBy);
    ChangeVariableValue(cWineCellarCrateScanned, 1, PEDVMT_SetTo);
    Jump('AnyCrateScanned');
    Log("");
FrontCourtyardCrateEEVScanned:
    Log("The crate in the FrontCourtyard has been scanned by Sam's EEV.");
    CheckVariables(cFrontCourtyardCrateScanned, PEDOT_Equal, 1, 'SkipEverything');
    SendUnrealEvent('FrontCourtyardWeaponsCrate');
FrontCourtyardCrateScanned:
    ChangeVariableValue(NumCratesScanned, 1, PEDVMT_IncreaseBy);
    ChangeVariableValue(cFrontCourtyardCrateScanned, 1, PEDVMT_SetTo);
    Jump('AnyCrateScanned');
    Log("");
RearCourtyardCrateInteraction1:
    Log("Used 1st interaction for rear courtyard scan.");
    SendUnrealEvent('RearCourtyardWeaponsCrate2');
    Jump('RearCourtyardCrateScanned');
RearCourtyardCrateInteraction2:
    Log("Used 2nd interaction for rear courtyard scan.");
    SendUnrealEvent('RearCourtyardWeaponsCrate1');
    Jump('RearCourtyardCrateScanned');
RearCourtyardCrateEEVScanned:
    Log("The crate in the RearCourtyard has been scanned by Sam's EEV.");
    CheckVariables(cRearCourtyardCrateScanned, PEDOT_Equal, 1, 'SkipEverything');
    SendUnrealEvent('RearCourtyardWeaponsCrate2');
    SendUnrealEvent('RearCourtyardWeaponsCrate1');
RearCourtyardCrateScanned:
    ChangeVariableValue(NumCratesScanned, 1, PEDVMT_IncreaseBy);
    ChangeVariableValue(cRearCourtyardCrateScanned, 1, PEDVMT_SetTo);
    Jump('AnyCrateScanned');
    Log("");
LookoutCrateEEVScanned:
    Log("The crate in the lookout has been scanned by Sam's EEV.");
    CheckVariables(cLookoutCrateScanned, PEDOT_Equal, 1, 'SkipEverything');
    SendUnrealEvent('LookoutWeaponsCrate');
LookoutCrateScanned:
    ChangeVariableValue(NumCratesScanned, 1, PEDVMT_IncreaseBy);
    ChangeVariableValue(cLookoutCrateScanned, 1, PEDVMT_SetTo);
    Jump('AnyCrateScanned');
    Log("");
AnyCrateScanned:
    Log("A crate has been scanned by Sam.  React in the appropriate way.");
    CheckVariables(NumCratesScanned, PEDOT_Equal, 1, 'FirstCrateScanned');
    CheckVariables(NumCratesScanned, PEDOT_Equal, 4, 'FourthCrateScanned');
    CheckVariables(NumCratesScanned, PEDOT_Equal, 5, 'AllCratesScanned');
    Log("Sam makes a noise");
    SendPatternEvent('SamProgress', 'SamGenericsObjective');
    End();
FirstCrateScanned:
    Log("The first crate has been scanned");
    CheckVariables(ScanObjectiveAdded, PEDOT_Equal, 0, 'FirstCrateScannedPremature');
    SendPatternEvent('Communications', 'FirstBarcode');
    End();
FirstCrateScannedPremature:
    Log("The first crate has been scanned before the objective was set.");
    SendPatternEvent('God', 'HighTechCommTriggered');
    SendPatternEvent('Communications', 'HighTechGunsPremature');
    End();
FourthCrateScanned:
    Log("The fourth crate has been scanned.");
    SendPatternEvent('Communications', 'SecondToLastBarcode');
    End();
AllCratesScanned:
    Log("All crates scanned.  Objective complete.");
    RemoveObjectiveFromMission("OBJ_01_O_10", PSOS_Completed);
    SendPatternEvent('Communications', 'LastBarcode');
    End();
SkipEverything:
    Log("skipping...");
    End();
    Log("Misc Objectives");
ScratchLacerda:
    Log("Scratches the Lacerda objective");
    RemoveObjectiveFromMission("OBJ_01_S_10", PSOS_Canceled);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gLacerdaObjectiveComplete, 1, PEDVMT_SetTo);
    End();
ExtractionReached:
    Log("The player has reached the extraction point properly.");
    RemoveObjectiveFromMission("OBJ_01_P_40", PSOS_Completed);
    RemoveObjectiveFromMission("OBJ_01_S_10", PSOS_Canceled);
    End();
    Log("Morgenholt related Objectives.");
NoMorgenholtObjective:
    Log("Remove Rescue Morgenholt Objective");
    RemoveObjectiveFromMission("OBJ_01_P_20", PSOS_Canceled);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gMorgenholtObjectiveComplete, 1, PEDVMT_SetTo);
    Jump('PrimaryCompleteCheck');
    End();
DataDestroyed:
    Log("Objective OBJ_01_P_10 (recover information about Mass Kernels) complete");
    RemoveObjectiveFromMission("OBJ_01_P_10", PSOS_Completed);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gServerObjectiveComplete, 1, PEDVMT_SetTo);
    Jump('PrimaryCompleteCheck');
    End();
EquipmentSourceFound:
    Log("Objective OBJ_01_P_30 is complete.");
    RemoveObjectiveFromMission("OBJ_01_P_30", PSOS_Completed);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, 1, PEDVMT_SetTo);
    SendUnrealEvent('MariaNarcissaFileCabinet', 'INTERACTION_Deactivate');
    Log("Deactivated File Cabinet");
    Jump('PrimaryCompleteCheck');
    End();
    Log("");
    Log("Logic related to completing the bonus objective.  The Grimmsdottir communications called after the objective is complete depends on if the radio operator has completed his conversation with the Maria Narcissa");
BonusObjectiveComplete:
    Log("The Objective OBJ_01_B_10 (disable the guerilla's communication capabilities) has been completed.");
    AddObjectiveToMission("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "Objective_0013", "OBJ_01_B_10", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0021");
    RemoveObjectiveFromMission("OBJ_01_B_10", PSOS_Completed);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioDestroyed, 1, PEDVMT_SetTo);
    CheckNPCState(1, 'BonusCheckRadioGuy', NPCState_Dead);
    Sleep(3);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioDestructionTimeout, 1, PEDVMT_SetTo);
    Jump('BonusRegularComm');
BonusCheckRadioGuy:
    Log("Check to see if the radio guy died less than 3 seconds ago.  If yes, the radio guy pattern takes care of it.  If not, call the Grim radio conversation.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioGuyDeadTimeout, PEDOT_Equal, 0, 'BonusRadioEnd');
BonusRegularComm:
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioConversationProgress, PEDOT_Equal, 1, 'BonusConvComplete');
    Log("Check to see if Sam has already been berated for killing the radio guy.  If so, just pat him on the back for destroying the radio.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioSamScolded, PEDOT_Equal, 1, 'BonusConvComplete');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioSamScolded, 1, PEDVMT_SetTo);
    SendPatternEvent('Communications', 'GrimRadioDestroyNoConv');
    Jump('BonusRadioEnd');
BonusConvComplete:
    SendPatternEvent('Communications', 'GrimRadioDestroy');
BonusRadioEnd:
    End();
BonusObjectiveCompleteNoChecks:
    AddObjectiveToMission("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "Objective_0014", "OBJ_01_B_10", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0022");
    RemoveObjectiveFromMission("OBJ_01_B_10", PSOS_Completed);
    End();
    Log("");
    Log("");
PrimaryCompleteCheck:
    Log("Checks to see if all the Primary Objectives have been completed.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtObjectiveComplete, PEDOT_Equal, 0, 'PrimariesNotComplete');
    CheckVariables(V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, PEDOT_Equal, 0, 'PrimariesNotComplete');
    CheckVariables(V01_Lighthouse(Level.VarObject).gServerObjectiveComplete, PEDOT_Equal, 0, 'PrimariesNotComplete');
    Log("Primaries Complete!");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gPrimariesComplete, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "Objective_0033", "OBJ_01_P_40", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0034");
    SendPatternEvent('God', 'PrimariesComplete');
    Sleep(2.5 + FRand() * (6 - 2.5));
    SendPatternEvent('Communications', 'LambertPrimariesComplete');
    PopUpMessage("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "POPUPMESSAGE_0029", false, false);
    End();
PrimariesNotComplete:
    Log("The primary objectives haven't been completed yet.");
    End();
    Log("");
    Log("Extra Popup Patterns");
ServerObjectivePopup:
    Log("Popup for Server Objective");
    PopUpMessage("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "POPUPMESSAGE_0030", false, false);
    End();
EEVPopupHint:
    Log("Gives a hint to the player about the EEV.");
    PopUpMessage("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "POPUPMESSAGE_0035", false, false);
    End();
ScanCrateObjectivePopup:
    Log("Popup for scanning crate objective");
    PopUpMessage("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "POPUPMESSAGE_0031", false, false);
    End();
ExtractionObjectivePopup:
    Log("Popup for Extraction Objective");
    CheckVariables(V01_Lighthouse(Level.VarObject).gPrimariesComplete, PEDOT_Equal, 0, 'skipme');
    CheckVariables(ExtractionObjectivePopupShown, PEDOT_Equal, 1, 'skipme');
    ChangeVariableValue(ExtractionObjectivePopupShown, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Objectives", "POPUPMESSAGE_0032", false, false);
skipme:
    End();
PEDEnd:
    End();
}

