//=============================================================================
// P_02_CargoShip_Objectives
//=============================================================================
class P_02_CargoShip_Objectives extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FifthContenerFound;
var int FindLacerdaObjAlreadyDone;
var int FindLacerdaObjGived;
var int FirstContenerFound;
var int FourthContenerFound;
var int OppotunityObjDone;
var int SecondaryOBJDone;
var int SecondContenerFound;
var int ThierdContenerFound;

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

    strOutput = strOutput @ "FifthContenerFound =" @ FifthContenerFound $ "LINE_BREAK";
    strOutput = strOutput @ "FindLacerdaObjAlreadyDone =" @ FindLacerdaObjAlreadyDone $ "LINE_BREAK";
    strOutput = strOutput @ "FindLacerdaObjGived =" @ FindLacerdaObjGived $ "LINE_BREAK";
    strOutput = strOutput @ "FirstContenerFound =" @ FirstContenerFound $ "LINE_BREAK";
    strOutput = strOutput @ "FourthContenerFound =" @ FourthContenerFound $ "LINE_BREAK";
    strOutput = strOutput @ "OppotunityObjDone =" @ OppotunityObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "SecondaryOBJDone =" @ SecondaryOBJDone $ "LINE_BREAK";
    strOutput = strOutput @ "SecondContenerFound =" @ SecondContenerFound $ "LINE_BREAK";
    strOutput = strOutput @ "ThierdContenerFound =" @ ThierdContenerFound $ "LINE_BREAK";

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
    FifthContenerFound = 0;
    FindLacerdaObjAlreadyDone = 0;
    FindLacerdaObjGived = 0;
    FirstContenerFound = 0;
    FourthContenerFound = 0;
    OppotunityObjDone = 0;
    SecondaryOBJDone = 0;
    SecondContenerFound = 0;
    ThierdContenerFound = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
MapStartOBJ:
    Log("**P_Objectives*****************************(Label)*MapStartOBJ");
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0001", "BillObjective", PSOT_Primary, 0, PSOT_Objective_Singular, 0, 9, "Objective_0024");
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0003", "LedgerObjective", PSOT_Primary, 0, PSOT_Objective_Singular, 0, 8, "Objective_0025");
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0018", "KillLacerda", PSOT_Primary, 75, PSOT_Objective_Everyone, 0, 5, "Objective_0026");
    ChangeObjectiveBeaconStatus("LacerdaBeacon", false, , "", false);
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0008", "ContactObj", PSOT_Secondary, 15, PSOT_Objective_Singular, 0, 4, "Objective_0027");
    Log("**P_Objectives*****************************(Comment)*DesactivatScriptVolume");
    SendUnrealEvent('MemorableMVolume');
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "POPUPMESSAGE_0061", false, false);
    SendPatternEvent('Emitters', 'HideCabinetFilleBeacon');
    End();
GivesOpportunityObj:
    Log("**P_Objectives***************************(Label)*GivesOpportunityObj");
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0019", "OpportunityObj", PSOT_Opportunity, 10, PSOT_Objective_Singular, 0, 9, "Objective_0028");
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "POPUPMESSAGE_0062", false, false);
    End();
GiveFindLacerdaObj:
    Log("**P_Objectives***************************(Label)*GiveFindLacerdaObj");
    CheckVariables(FindLacerdaObjGived, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    SendUnrealEvent('FindLacerdaPopUpVolume');
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0020", "FindLacerda", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 7, "Objective_0029");
    ChangeVariableValue(FindLacerdaObjGived, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "POPUPMESSAGE_0063", false, false);
    CheckVariables(V02_CargoShip(Level.VarObject).CaptainIsDead, PEDOT_Equal, 1, 'RemoveCaptainsBeaconShowComputer');
    ChangeObjectiveBeaconStatus("ComputerBeacon", false, , "", false);
    End();
RemoveCaptainsBeaconShowComputer:
    Log("P_Objectives***************************(Label)*RemoveCaptainsBeaconShowComputer");
    ChangeObjectiveBeaconStatus("CaptainBeacon", false, , "", false);
    End();
BonusObjCompleted:
    Log("**P_Objectives***************************(Label)*BonusObjCompleted");
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0021", "BonusObj", PSOT_Bonus, 0, PSOT_Objective_Singular, 0, 0, "Objective_0030");
    Sleep(1);
    RemoveObjectiveFromMission("BonusObj", PSOS_Completed);
    End();
GiveExtractionObjectives:
    Log("**P_Objectives***************************(Label)*GiveExtractionObjectives");
    SendUnrealEvent('EExtractionObjectiveInteraction');
    SendUnrealEvent('ExtractionPopUpVolume');
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0006", "Extraction", PSOT_Primary, 0, PSOT_Objective_Singular, 0, 1, "Objective_0031");
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "POPUPMESSAGE_0064", false, false);
    ChangeObjectiveBeaconStatus("ExtractionBeacon", true, , "", false);
    End();
ChekSecAndOpObjDoneBeforeBaseAlaert:
    Log("**P_Objectives****************(Label)*ChekSecAndOpObjDoneBeforeBaseAlaert");
    CheckVariables(SecondaryOBJDone, PEDOT_Equal, 1, 'SecdaryObjDoneBeforeBaseAlaert');
    CheckVariables(OppotunityObjDone, PEDOT_Equal, 1, 'OppotunityObjDoneBeforeBaseAlaert');
    RemoveObjectiveFromMission("ContactObj", PSOS_Canceled);
    RemoveObjectiveFromMission("OpportunityObj", PSOS_Canceled);
    SendUnrealEvent('Crate1', 'Interaction_Deactivate');
    SendUnrealEvent('Crate2', 'Interaction_Deactivate');
    SendUnrealEvent('Crate3', 'Interaction_Deactivate');
    SendUnrealEvent('Crate4', 'Interaction_Deactivate');
    SendUnrealEvent('Crate5', 'Interaction_Deactivate');
    SendUnrealEvent('Crate6', 'Interaction_Deactivate');
    End();
SecdaryObjDoneBeforeBaseAlaert:
    Log("");
    CheckVariables(OppotunityObjDone, PEDOT_Equal, 1, 'OppotunityObjDoneBeforeBaseAlaert');
    RemoveObjectiveFromMission("OpportunityObj", PSOS_Canceled);
    SendUnrealEvent('Crate1', 'Interaction_Deactivate');
    SendUnrealEvent('Crate2', 'Interaction_Deactivate');
    SendUnrealEvent('Crate3', 'Interaction_Deactivate');
    SendUnrealEvent('Crate4', 'Interaction_Deactivate');
    SendUnrealEvent('Crate5', 'Interaction_Deactivate');
    SendUnrealEvent('Crate6', 'Interaction_Deactivate');
    End();
OppotunityObjDoneBeforeBaseAlaert:
    Log("");
    End();
ContenerFound:
    Log("**P_Objectives****************(Label)*ContenerFound*****(Comment)Player found a contener");
    CheckVariables(FifthContenerFound, PEDOT_Equal, 1, 'AllContenersHaveBenFound');
    CheckVariables(FourthContenerFound, PEDOT_Equal, 1, 'FifthContenerFound');
    CheckVariables(ThierdContenerFound, PEDOT_Equal, 1, 'FourthContenerFound');
    CheckVariables(SecondContenerFound, PEDOT_Equal, 1, 'ThirdContenerFound');
    CheckVariables(FirstContenerFound, PEDOT_Equal, 1, 'SecContenerFound');
    ChangeVariableValue(FirstContenerFound, 1, PEDVMT_SetTo);
    SendPatternEvent('LambertComms', 'FirstWeaponCrateFound');
    End();
SecContenerFound:
    Log("**P_Objectives****************(Label)*SecContenerFound*****(Comment)Player found a contener");
    ChangeVariableValue(SecondContenerFound, 1, PEDVMT_SetTo);
    End();
ThirdContenerFound:
    Log("**P_Objectives****************(Label)*ThierdContenerFound*****(Comment)Player found a contener");
    ChangeVariableValue(ThierdContenerFound, 1, PEDVMT_SetTo);
    SendPatternEvent('LambertComms', 'AlfOfWeaponCrateFound');
    End();
FourthContenerFound:
    Log("**P_Objectives****************(Label)*FourthContenerFound*****(Comment) Player found a contener");
    ChangeVariableValue(FourthContenerFound, 1, PEDVMT_SetTo);
    SendPatternEvent('LambertComms', 'FourthWeaponCrateFound');
    End();
FifthContenerFound:
    Log("**P_Objectives****************(Label)*FifthContenerFound*****(Comment)Player found a contener");
    ChangeVariableValue(FifthContenerFound, 1, PEDVMT_SetTo);
    SendPatternEvent('LambertComms', 'FifthWeaponCrateFound');
    End();
AllContenersHaveBenFound:
    Log("**P_Objectives****************(Label)*AllContenersHaveBenFound*****(Comment) Set Pattern Variable To True");
    RemoveObjectiveFromMission("OpportunityObj", PSOS_Completed);
    SendPatternEvent('LambertComms', 'ALLTheWeaponCrateFound');
    ChangeVariableValue(OppotunityObjDone, 1, PEDVMT_SetTo);
    End();
ContactObjCompleted:
    Log("**P_Objectives*****************(Label)*SecondaryObjCompleted*******(Comment)*Set Game Variable *CargoShipSecondaryObjDone* To True");
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'DoNothig');
    CheckVariables(V02_CargoShip(Level.VarObject).FisherPosition, PEDOT_Equal, 0, 'RemoveComptactOBJ');
    RemoveObjectiveFromMission("ContactObj", PSOS_Completed);
    ChangeVariableValue(SecondaryOBJDone, 1, PEDVMT_SetTo);
    ChangeVariableValue(VGame(EchelonGameInfo(Level.Game).VarObject).g02SndObjDone, 1, PEDVMT_SetTo);
    End();
DoNothig:
    Log("**P_Objectives*****************(Label)*DoNothig******************");
    End();
RemoveComptactOBJ:
    Log("**P_Objectives*****************(Label)*RemoveComptactOBJ");
    RemoveObjectiveFromMission("ContactObj", PSOS_Canceled);
    End();
BillObjCompleted:
    Log("**P_Objectives*****************(Label)*BillObjCompleted***(Comment)*Sam Gets The BILL OF LADING Set Pattern Variable To True");
    CheckVariables(V02_CargoShip(Level.VarObject).BillObjDone, PEDOT_Equal, 1, 'JumpIfBillObjAlreadyCompleted');
    RemoveObjectiveFromMission("BillObjective", PSOS_Completed);
    ChangeVariableValue(V02_CargoShip(Level.VarObject).BillObjDone, 1, PEDVMT_SetTo);
    SendPatternEvent('LambertComms', 'FisherGetsTheBillOfLading');
    End();
JumpIfBillObjAlreadyCompleted:
    Log("**P_Objectives*****************(Label)*JumpIfBillObjAlreadyCompleted");
    End();
LedgerObjCompleted:
    Log("**P_MissionObjectives*****************(Label)*LedgerObjComplet***(Comment)*Sam gets the TRANSIT LEDGER Set Pattern Variable *LedgerObjDone* To True");
    CheckVariables(V02_CargoShip(Level.VarObject).LedgerObjDone, PEDOT_Equal, 1, 'JumpIfLedgerObjAlreadyCompleted');
    RemoveObjectiveFromMission("LedgerObjective", PSOS_Completed);
    ChangeVariableValue(V02_CargoShip(Level.VarObject).LedgerObjDone, 1, PEDVMT_SetTo);
    SendPatternEvent('LambertComms', 'FisherGetsTheTransitLedger');
    SendPatternEvent('OfficeAndInfirmary', 'OfficeSoldierGoPatrol');
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'DisableFallBackBlokingVolums');
    End();
JumpIfLedgerObjAlreadyCompleted:
    Log("**P_Objectives*****************(Label)*JumpIfLedgerObjAlreadyCompleted");
    End();
CaptainIsDead:
    Log("**P_Objectives*****************(Label)*CaptainIsDead");
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 0, 'CapDeadBeforeInterogation');
    End();
FindLacerdaObjCompletedSpecialCas:
    Log("**P_Objectives*****************(Label)*FindLacerdaObjCompletedISpecialCas**(Comment)**iThe Player breing the Captain Down.");
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    CheckVariables(FindLacerdaObjGived, PEDOT_Equal, 1, 'FindLacerdaObjAlreadyGived');
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0069", "FindLacerda", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0070");
    Log("**P_Objectives***************(Comment) Set Flag FindLacerdaObjDone to TRUE");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("FindLacerda", PSOS_Completed);
    ChangeObjectiveBeaconStatus("LacerdaBeacon", true, , "", false);
    ChangeObjectiveBeaconStatus("CaptainBeacon", false, , "", false);
    ChangeObjectiveBeaconStatus("ComputerBeacon", false, , "", false);
    Log("**P_Objectives*****************************(Comment)*ActivatAIVolumes and CHECK if BASE ALERT");
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    Log("**P_Objectives****************************(Comment)*ActivatScriptVolum");
    SendUnrealEvent('MemorableMVolume');
    End();
FindLacerdaObjCompletedInterog:
    Log("**P_Objectives*****************(Label)*FindLacerdaObjCompletedInterog**(Comment)**introgate the captain");
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    CheckVariables(FindLacerdaObjGived, PEDOT_Equal, 1, 'FindLacerdaObjAlreadyGived');
    Sleep(5);
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0022", "FindLacerda", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0033");
    Log("**P_Objectives***************(Comment) Set Flag FindLacerdaObjDone to TRUE");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("FindLacerda", PSOS_Completed);
    ChangeObjectiveBeaconStatus("LacerdaBeacon", true, , "", false);
    ChangeObjectiveBeaconStatus("CaptainBeacon", false, , "", false);
    ChangeObjectiveBeaconStatus("ComputerBeacon", false, , "", false);
    Log("**P_Objectives*****************************(Comment)*ActivatAIVolumes and CHECK if BASE ALERT");
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    Log("**P_Objectives****************************(Comment)*ActivatScriptVolum");
    SendUnrealEvent('MemorableMVolume');
    End();
FindLacerdaObjAlreadyGived:
    Log("**P_Objectives*****************(Label)*FindLacerdaObjAlreadyGived***************(Comment) Set Flag FindLacerdaObjDone to TRUE");
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    ChangeVariableValue(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, 1, PEDVMT_SetTo);
    Sleep(5);
    RemoveObjectiveFromMission("FindLacerda", PSOS_Completed);
    ChangeObjectiveBeaconStatus("LacerdaBeacon", true, , "", false);
    Log("**P_Objectives*****************************(Comment)*ActivatAIVolumes and CHECK if BASE ALERT");
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    Log("**P_Objectives****************************(Comment)*ActivatScriptVolum");
    SendUnrealEvent('MemorableMVolume');
    End();
FindLacerdaObjCompletedComputer:
    Log("**P_Objectives*****************(Label)*FindLacerdaObjCompletedComputer**(Comment)**");
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    CheckVariables(FindLacerdaObjGived, PEDOT_Equal, 1, 'FindLacerdaObjAlreadyGivedCOMPUTER');
    AddObjectiveToMission("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Objective_0023", "FindLacerda", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0034");
    Log("**P_Objectives***************(Comment) Set Flag FindLacerdaObjDone to TRUE");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("FindLacerda", PSOS_Completed);
    ChangeObjectiveBeaconStatus("LacerdaBeacon", true, , "", false);
    SendPatternEvent('LambertComms', 'FisherGetsLacerdasLocalisation');
    Log("**P_Objectives*****************************(Comment)*ActivatAIVolumes and CHECK if BASE ALERT");
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    SendUnrealEvent('MemorableMVolume');
    End();
FindLacerdaObjAlreadyGivedCOMPUTER:
    Log("**P_Objectives*****************(Label)*FindLacerdaObjAlreadyGivedCOMPUTER***************(Comment) Set Flag FindLacerdaObjDone to TRUE");
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    ChangeVariableValue(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("FindLacerda", PSOS_Completed);
    ChangeObjectiveBeaconStatus("LacerdaBeacon", true, , "", false);
    SendPatternEvent('LambertComms', 'FisherGetsLacerdasLocalisation');
    Log("**P_Objectives*****************************(Comment)*ActivatAIVolumes and CHECK if BASE ALERT");
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'JumpIfBaseAlertOrAlreadyDone');
    Log("**P_Objectives****************************(Comment)*ActivatScriptVolum");
    SendUnrealEvent('MemorableMVolume');
    End();
JumpIfBaseAlertOrAlreadyDone:
    Log("**P_Objectives*****************(Label)*JumpIfBaseAlertOrAlreadyDone*********(Comment)**Don't Activate The Memorable Moment Volum Or Find Lacerda Obj Already Done");
    End();
CapDeadBeforeInterogation:
    Log("**P_Objectives****************(Label)*CapDeadBeforeInterogation********************(Comment)**Send Pattern Event *ShouldHaveInterogTheCaptain*>To P_LambertComms");
    CheckVariables(FindLacerdaObjGived, PEDOT_Equal, 0, 'CaptainIsDeadButObjFindLacNotGivedYet');
    SendPatternEvent('LambertComms', 'ShouldHaveInterogTheCaptain');
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "POPUPMESSAGE_0068", false, false);
    End();
CaptainIsDeadButObjFindLacNotGivedYet:
    Log("**P_Objectives****************(Label)*CaptainIsDeadButObjFindLacNotGivedYet");
    End();
LacerdaIsDaed:
    Log("**P_Objectives****************(Label)*LacerdaIsDaed***(Comment)*Set Pattern Variable To True");

    ChangeVariableValue(V02_CargoShip(Level.VarObject).KillLacerdaObjDone, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("KillLacerda", PSOS_Completed);
    CheckVariables(SecondaryOBJDone, PEDOT_Equal, 1, 'End');
    RemoveObjectiveFromMission("ContactObj", PSOS_Canceled);
End:
    End();
    End();
OkToGiveExtractionOBJ:
    Log("**P_Objectives****************(Label)*OkToGiveExtractionOBJ");
    SendPatternEvent('LambertComms', 'LambertGiveExtractionOBJ');
    End();
DoNothing:
    Log("**P_Objectives************************************(Label)*DoNothing");
    End();
PopUpExtractionBox:
    Log("**P_Objectives*******************(Label)*PopUpExtractionBox");
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "POPUPMESSAGE_0065", false, false);
    End();
Extraction:
    Log("**P_Objectives*******************(Label)*Extraction***(Comment) Mission End > Level Change");
    RemoveObjectiveFromMission("Extraction", PSOS_Completed);
    EndMission(true, 0);
    End();
Note1:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0035L");
    End();
Note2:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0036L");
    End();
Note3:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0037L");
    End();
Note4:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0038L");
    End();
Note5:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0039L");
    End();
Note6:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0040L");
    End();
Note7:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0041L");
    End();
Note8:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0042L");
    End();
Note9:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0043L");
    End();
Note10:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0044L");
    End();
Note11:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0045L");
    End();
Note12:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0046L");
    End();
Note13:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0047L");
    End();
Note14:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0048L");
    End();
Note15:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0049L");
    End();
Note16:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0050L");
    End();
Note17:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0051L");
    End();
LoadingScreenText1:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0052L");
    End();
LoadingScreenText2:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0053L");
    End();
LoadingScreenText3:
    Log("You are outnumbered and outgunned. Think if you want to stay alive.");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0054L");
    End();
LoadingScreenText4:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0055L");
    End();
LoadingScreenText5:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0056L");
    End();
LoadingScreenText6:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0057L");
    End();
LoadingScreenText7:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0058L");
    End();
LoadingScreenText8:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0059L");
    End();
LoadingScreenText9:
    Log("");
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_Objectives", "Note_0060L");
    End();
PEDEnd:
    End();
}

