//=============================================================================
// P_03_Bank_Objectives
//=============================================================================
class P_03_Bank_Objectives extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int B_Goal_Done;
var int B_Goal_Given;
var int F_C4_Done;
var int F_C4_Given;
var int F_Extract_Done;
var int F_Extract_Given;
var int O_Plant_Done;
var int O_Plant_Given;
var int O_PlantA_got;
var int O_PlantB_got;
var int O_PlantC_got;
var int O_PlantCPU_destroyed;
var int O_PlantD_got;
var int O_PlantE_got;
var int O_PlantF_got;
var int O_PlantG_got;
var int O_PlantH_got;
var int OpportunityCounter;
var int P_Extract_Done;
var int P_Extract_Given;
var int P_Info_Done;
var int P_Info_Given;
var int P_Money_Done;
var int P_Money_Given;
var int P_Serial_Given;
var int S_Tran_Done;
var int S_Tran_Given;
var int S_TranA_got;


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

    strOutput = strOutput @ "B_Goal_Done =" @ B_Goal_Done $ "LINE_BREAK";
    strOutput = strOutput @ "B_Goal_Given =" @ B_Goal_Given $ "LINE_BREAK";
    strOutput = strOutput @ "F_C4_Done =" @ F_C4_Done $ "LINE_BREAK";
    strOutput = strOutput @ "F_C4_Given =" @ F_C4_Given $ "LINE_BREAK";
    strOutput = strOutput @ "F_Extract_Done =" @ F_Extract_Done $ "LINE_BREAK";
    strOutput = strOutput @ "F_Extract_Given =" @ F_Extract_Given $ "LINE_BREAK";
    strOutput = strOutput @ "O_Plant_Done =" @ O_Plant_Done $ "LINE_BREAK";
    strOutput = strOutput @ "O_Plant_Given =" @ O_Plant_Given $ "LINE_BREAK";
    strOutput = strOutput @ "O_PlantA_got =" @ O_PlantA_got $ "LINE_BREAK";
    strOutput = strOutput @ "O_PlantB_got =" @ O_PlantB_got $ "LINE_BREAK";
    strOutput = strOutput @ "O_PlantC_got =" @ O_PlantC_got $ "LINE_BREAK";
    strOutput = strOutput @ "O_PlantCPU_destroyed =" @ O_PlantCPU_destroyed $ "LINE_BREAK";
    strOutput = strOutput @ "O_PlantD_got =" @ O_PlantD_got $ "LINE_BREAK";
    strOutput = strOutput @ "O_PlantE_got =" @ O_PlantE_got $ "LINE_BREAK";
    strOutput = strOutput @ "O_PlantF_got =" @ O_PlantF_got $ "LINE_BREAK";
    strOutput = strOutput @ "O_PlantG_got =" @ O_PlantG_got $ "LINE_BREAK";
    strOutput = strOutput @ "O_PlantH_got =" @ O_PlantH_got $ "LINE_BREAK";
    strOutput = strOutput @ "OpportunityCounter =" @ OpportunityCounter $ "LINE_BREAK";
    strOutput = strOutput @ "P_Extract_Done =" @ P_Extract_Done $ "LINE_BREAK";
    strOutput = strOutput @ "P_Extract_Given =" @ P_Extract_Given $ "LINE_BREAK";
    strOutput = strOutput @ "P_Info_Done =" @ P_Info_Done $ "LINE_BREAK";
    strOutput = strOutput @ "P_Info_Given =" @ P_Info_Given $ "LINE_BREAK";
    strOutput = strOutput @ "P_Money_Done =" @ P_Money_Done $ "LINE_BREAK";
    strOutput = strOutput @ "P_Money_Given =" @ P_Money_Given $ "LINE_BREAK";
    strOutput = strOutput @ "P_Serial_Given =" @ P_Serial_Given $ "LINE_BREAK";
    strOutput = strOutput @ "S_Tran_Done =" @ S_Tran_Done $ "LINE_BREAK";
    strOutput = strOutput @ "S_Tran_Given =" @ S_Tran_Given $ "LINE_BREAK";
    strOutput = strOutput @ "S_TranA_got =" @ S_TranA_got $ "LINE_BREAK";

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
    B_Goal_Done = 0;
    B_Goal_Given = 0;
    F_C4_Done = 0;
    F_C4_Given = 0;
    F_Extract_Done = 0;
    F_Extract_Given = 0;
    O_Plant_Done = 0;
    O_Plant_Given = 0;
    O_PlantA_got = 0;
    O_PlantB_got = 0;
    O_PlantC_got = 0;
    O_PlantCPU_destroyed = 0;
    O_PlantD_got = 0;
    O_PlantE_got = 0;
    O_PlantF_got = 0;
    O_PlantG_got = 0;
    O_PlantH_got = 0;
    OpportunityCounter = 0;
    P_Extract_Done = 0;
    P_Extract_Given = 0;
    P_Info_Done = 0;
    P_Info_Given = 0;
    P_Money_Done = 0;
    P_Money_Given = 0;
    P_Serial_Given = 0;
    S_Tran_Done = 0;
    S_Tran_Given = 0;
    S_TranA_got = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with all of the game logic of the bank mission.");
    Log("TheMaybeObjectives");
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0033", "34", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0034");
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0035", "35", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0036");
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0037", "36", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0038");
    Log("PrimaryObjectivesStart");
StartMapPrimaryGoals:
    Log("Primary goals given to Sam at the start of the mission.");
    SendPatternEvent('Comm', 'IntroGardenCommunications');
    SendPatternEvent('Alarm', 'NumberOneAlarmCheck');
    SendPatternEvent('ConvGar', 'MilestoneConvGarden');
    SendPatternEvent('WaitsRamon', 'WaitsRamonMilestone');
    SendPatternEvent('WaitsIiago', 'WaitsIiagoMilestone');
    SendPatternEvent('acc', 'DisablePanelsVaultAccess');
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0039", "EnterIt", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 7, "Objective_0040");
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Objectives", "POPUPMESSAGE_0047", false, false);
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0001", "Info", PSOT_Primary, 0, PSOT_Objective_Everyone, , 5, "Objective_0018");
    ChangeVariableValue(P_Info_Given, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0002", "Money", PSOT_Primary, 75, PSOT_Objective_Everyone, , 4, "Objective_0019");
    ChangeVariableValue(P_Money_Given, 1, PEDVMT_SetTo);
    Jump('SecondaryGoal');
    End();
AddBumpPrimaryObjectives:
    Log("Added goal for Sam if he missed it on the earlier mission.");
    ChangeVariableValue(B_Goal_Given, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0010", "LacerdaDebt", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 6, "Objective_0021");
    End();
InfoVaultObjectives:
    Log("When Sam aquires the information inside the main vault.");
    CheckVariables(P_Info_Done, PEDOT_Equal, 1, 'TheEndObjectives');
    RemoveObjectiveFromMission("Info", PSOS_Completed);
    SendPatternEvent('Comm', 'InfoGottenCommunications');
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Objectives", "POPUPMESSAGE_0049", false, false);
    End();
MoneyVaultObjectives:
    Log("When Sam aquires the money inside the main vault.");
    SendUnrealEvent('VaultLaser', 'Activate');
    CheckVariables(P_Money_Done, PEDOT_Equal, 1, 'TheEndObjectives');
    RemoveObjectiveFromMission("Money", PSOS_Completed);
    SendPatternEvent('Comm', 'MoneyGottenCommunications');
    ChangeVariableValue(P_Money_Done, 1, PEDVMT_SetTo);
    CheckVariables(B_Goal_Given, PEDOT_Equal, 1, 'MoneyJumpVaultObjectives');
    ChangeVariableValue(V03_Bank(Level.VarObject).PrimariesDone, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0052", "ExtractA", PSOT_Primary, 0, PSOT_Objective_Everyone, , 3, "Objective_0053");
    ChangeVariableValue(P_Extract_Given, 1, PEDVMT_SetTo);
    SendUnrealEvent('WayOutVolumeA');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'FurtherBFallbackObjectives');
    End();
MoneyJumpVaultObjectives:
    Log("Where pattern jumps to if bumped priamry was active in mission after picking up the money.");
    CheckVariables(B_Goal_Done, PEDOT_Equal, 0, 'TheEndObjectives');
    ChangeVariableValue(V03_Bank(Level.VarObject).PrimariesDone, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0041", "ExtractA", PSOT_Primary, 0, PSOT_Objective_Everyone, , 3, "Objective_0042");
    ChangeVariableValue(P_Extract_Given, 1, PEDVMT_SetTo);
    SendUnrealEvent('WayOutVolumeA');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'FurtherBFallbackObjectives');
    End();
ExtractPrimaryObjectives:
    Log("When Sam reaches the primary extraction point.");
    CheckVariables(V03_Bank(Level.VarObject).PrimariesDone, PEDOT_Equal, 0, 'NoExtractPrimaryObjectives');
    RemoveObjectiveFromMission("ExtractA", PSOS_Completed);
    EndMission(true, 0);
    End();
NoExtractPrimaryObjectives:
    Log("When Sam reaches the primary extraction point but hasn't completed his primary objectives yet.");
    SendPatternEvent('Comm', 'NoExtractCommunications');
    End();
RemindBumpObjective:
    Log("RemindBumpObjective");
    CheckVariables(B_Goal_Given, PEDOT_Equal, 0, 'TheEndObjectives');
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Objectives", "POPUPMESSAGE_0046", false, false);
    End();
PanelRemindObj:
    Log("PanelRemindObj");
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Objectives", "POPUPMESSAGE_0050", false, false);
    End();
RemindExtractObj:
    Log("RemindExtractObj");
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Objectives", "POPUPMESSAGE_0051", false, false);
    End();
BumpedPrimaryObjectives:
    Log("When Sam accomplishes the bumped primary objective.");
    CheckVariables(B_Goal_Given, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(B_Goal_Done, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(B_Goal_Done, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("LacerdaDebt", PSOS_Completed);
    SendPatternEvent('Comm', 'BumpedDoneCommunications');
    CheckVariables(P_Money_Done, PEDOT_Equal, 0, 'TheEndObjectives');
    ChangeVariableValue(V03_Bank(Level.VarObject).PrimariesDone, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0043", "ExtractA", PSOT_Primary, 0, PSOT_Objective_Everyone, , 3, "Objective_0044");
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Objectives", "POPUPMESSAGE_0045", false, false);
    ChangeVariableValue(P_Extract_Given, 1, PEDVMT_SetTo);
    SendPatternEvent('Comm', 'GoToExtractCommunications');
    SendUnrealEvent('RemindVol', 'Toggle');
    End();
SerialNumberObjectives:
    Log("When Sam nears the lobby, his objectives getting updated.");
    SendPatternEvent('Comm', 'RoofBriefCommunications');
    SendUnrealEvent('EExtractionInteractionNormal');
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0013", "Authorize", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 8, "Objective_0023");
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Objectives", "POPUPMESSAGE_0048", false, false);
    ChangeVariableValue(V03_Bank(Level.VarObject).ThreeCPUgoalgiven, 1, PEDVMT_SetTo);
    End();
AuthorizeDoneObjectives:
    Log("When Sam has authorized the vault access from the 3 CPUs.");
    RemoveObjectiveFromMission("Authorize", PSOS_Completed);
    SendPatternEvent('Comm', 'ThreeHacksDoneCommunications');
    End();
EEVObjective:
    Log("EEVObjective");
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Objectives", "POPUPMESSAGE_0054", false, false);
    End();
    Log("PrimaryObjectivesEnd");
    Log("SecondaryObjectivesStart");
SecondaryGoal:
    Log("Secondary goals given to Sam at the start of the mission.");
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0004", "Tran", PSOT_Secondary, 15, PSOT_Objective_Everyone, , 1, "Objective_0024");
    Jump('EarlyAddedOpportunityObjectives');
    End();
TransactionObjectives:
    Log("When Sam obtains the transaction records.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckAlertLevel(3, 'TheEndObjectives');
    CheckVariables(S_TranA_got, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(S_TranA_got, 1, PEDVMT_SetTo);
    ChangeVariableValue(V03_Bank(Level.VarObject).SecondaryDone, 1, PEDVMT_SetTo);
    ChangeVariableValue(VGame(EchelonGameInfo(Level.Game).VarObject).g03SndObjDone, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("Tran", PSOS_Completed);
    SendPatternEvent('Comm', 'SecondaryDoneACommunications');
    End();
    Log("SecondaryObjectivesEnd");
    Log("OpportunityObjectivesStart");
EarlyAddedOpportunityObjectives:
    Log("Opportunity goals given to Sam early in the mission.");
    CheckVariables(O_Plant_Given, PEDOT_Equal, 1, 'TheEndObjectives');
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0008", "PlantEmails", PSOT_Opportunity, 10, PSOT_Objective_Everyone, , 1, "Objective_0025");
    ChangeVariableValue(O_Plant_Given, 1, PEDVMT_SetTo);
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g02SndObjDone, PEDOT_Equal, 1, 'TheEndObjectives');
    Jump('AddBumpPrimaryObjectives');
    End();
PlantAOpportunityObjectives:
    Log("When Sam plants the first e-mail on a computer.");
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantA_got, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantA_got, 1, PEDVMT_SetTo);
    ChangeVariableValue(OpportunityCounter, 1, PEDVMT_IncreaseBy);
    Jump('PlantChecksObjectives');
    End();
PlantAdestroyedObjectives:
    Log("When Sam destroys computer A he needs to plant an e-mail on.");
    CheckVariables(O_PlantA_got, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantCPU_destroyed, 1, PEDVMT_SetTo);
    Jump('PlantFailedJumpObjectives');
    End();
PlantBOpportunityObjectives:
    Log("When Sam plants the second e-mail on a computer.");
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantB_got, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantB_got, 1, PEDVMT_SetTo);
    ChangeVariableValue(OpportunityCounter, 1, PEDVMT_IncreaseBy);
    Jump('PlantChecksObjectives');
    End();
PlantBdestroyedObjectives:
    Log("When Sam destroys computer B he needs to plant an e-mail on.");
    CheckVariables(O_PlantB_got, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantCPU_destroyed, 1, PEDVMT_SetTo);
    Jump('PlantFailedJumpObjectives');
    End();
PlantCOpportunityObjectives:
    Log("When Sam plants the third e-mail on a computer.");
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantC_got, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantC_got, 1, PEDVMT_SetTo);
    ChangeVariableValue(OpportunityCounter, 1, PEDVMT_IncreaseBy);
    Jump('PlantChecksObjectives');
    End();
PlantCdestroyedObjectives:
    Log("When Sam destroys computer C he needs to plant an e-mail on.");
    CheckVariables(O_PlantC_got, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantCPU_destroyed, 1, PEDVMT_SetTo);
    Jump('PlantFailedJumpObjectives');
    End();
PlantDOpportunityObjectives:
    Log("When Sam plants the fourth e-mail on a computer.");
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantD_got, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantD_got, 1, PEDVMT_SetTo);
    ChangeVariableValue(OpportunityCounter, 1, PEDVMT_IncreaseBy);
    Jump('PlantChecksObjectives');
    End();
PlantDdestroyedObjectives:
    Log("When Sam destroys computer D he needs to plant an e-mail on.");
    CheckVariables(O_PlantD_got, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantCPU_destroyed, 1, PEDVMT_SetTo);
    Jump('PlantFailedJumpObjectives');
    End();
PlantEOpportunityObjectives:
    Log("When Sam plants the fifth e-mail on a computer.");
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantE_got, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantE_got, 1, PEDVMT_SetTo);
    ChangeVariableValue(OpportunityCounter, 1, PEDVMT_IncreaseBy);
    Jump('PlantChecksObjectives');
    End();
PlantEdestroyedObjectives:
    Log("When Sam destroys computer E he needs to plant an e-mail on.");
    CheckVariables(O_PlantE_got, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantCPU_destroyed, 1, PEDVMT_SetTo);
    Jump('PlantFailedJumpObjectives');
    End();
PlantFOpportunityObjectives:
    Log("When Sam plants the sixth e-mail on a computer.");
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantF_got, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantF_got, 1, PEDVMT_SetTo);
    ChangeVariableValue(OpportunityCounter, 1, PEDVMT_IncreaseBy);
    Jump('PlantChecksObjectives');
    End();
PlantFdestroyedObjectives:
    Log("When Sam destroys computer F he needs to plant an e-mail on.");
    CheckVariables(O_PlantF_got, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantCPU_destroyed, 1, PEDVMT_SetTo);
    Jump('PlantFailedJumpObjectives');
    End();
PlantGOpportunityObjectives:
    Log("When Sam plants the seventh e-mail on a computer.");
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantG_got, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantG_got, 1, PEDVMT_SetTo);
    ChangeVariableValue(OpportunityCounter, 1, PEDVMT_IncreaseBy);
    Jump('PlantChecksObjectives');
    End();
PlantGdestroyedObjectives:
    Log("When Sam destroys computer G he needs to plant an e-mail on.");
    CheckVariables(O_PlantG_got, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantCPU_destroyed, 1, PEDVMT_SetTo);
    Jump('PlantFailedJumpObjectives');
    End();
PlantHOpportunityObjectives:
    Log("When Sam plants the eight e-mail on a computer.");
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantH_got, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantH_got, 1, PEDVMT_SetTo);
    ChangeVariableValue(OpportunityCounter, 1, PEDVMT_IncreaseBy);
    Jump('PlantChecksObjectives');
    End();
PlantHdestroyedObjectives:
    Log("When Sam destroys computer H he needs to plant an e-mail on.");
    CheckVariables(O_PlantH_got, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(O_PlantCPU_destroyed, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(O_PlantCPU_destroyed, 1, PEDVMT_SetTo);
    Jump('PlantFailedJumpObjectives');
    End();
PlantFailedJumpObjectives:
    Log("When Sam has destroyed a computer before uploading an email on it.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckAlertLevel(3, 'TheEndObjectives');
    RemoveObjectiveFromMission("PlantEmails", PSOS_Canceled);
    SendPatternEvent('Comm', 'OppComputerDestroyed');
    End();
PlantChecksObjectives:
    Log("Where pattern is sent to check for opportuniyt objectives being done or not.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckAlertLevel(3, 'TheEndObjectives');
    CheckVariables(OpportunityCounter, PEDOT_Equal, 1, 'PlantOneObjectives');
    CheckVariables(OpportunityCounter, PEDOT_Equal, 4, 'PlantFourObjectives');
    CheckVariables(OpportunityCounter, PEDOT_Equal, 7, 'PlantSevenObjectives');
    CheckVariables(OpportunityCounter, PEDOT_Equal, 8, 'PlantDoneObjectives');
    SendPatternEvent('SamGen', 'SamGenericsObjective');
    End();
PlantOneObjectives:
    Log("First planted e-mail link to comm.");
    SendPatternEvent('Comm', 'OpportunityFirstCommunications');
    End();
PlantFourObjectives:
    Log("Fourth planted e-mail link to comm.");
    SendPatternEvent('Comm', 'OpportunityFourthCommunications');
    End();
PlantSevenObjectives:
    Log("Seventh planted e-mail link to comm.");
    SendPatternEvent('Comm', 'OpportunitySeventhCommunications');
    End();
PlantDoneObjectives:
    Log("When all eight e-mails have been planted.");
    CheckVariables(O_Plant_Done, PEDOT_Equal, 1, 'TheEndObjectives');
    RemoveObjectiveFromMission("PlantEmails", PSOS_Completed);
    SendPatternEvent('Comm', 'OpportunityLastCommunications');
    ChangeVariableValue(O_Plant_Done, 1, PEDVMT_SetTo);
    End();
    Log("OpportunityObjectivesEnd");
    Log("FallbackObjectivesStart");
BaseAlertFallbackObjectives:
    Log("Fallback objectives given to Sam when in base alert.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(V03_Bank(Level.VarObject).BaseAlert, 1, PEDVMT_SetTo);
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g03SndObjDone, PEDOT_Equal, 1, 'basealertobjA');
    RemoveObjectiveFromMission("Tran", PSOS_Canceled);
basealertobjA:
    Log("basealertobjA");
    CheckVariables(O_Plant_Done, PEDOT_Equal, 1, 'basealertobjB');
    RemoveObjectiveFromMission("PlantEmails", PSOS_Canceled);
basealertobjB:
    Log("basealertobjB");
    CheckVariables(V03_Bank(Level.VarObject).PrimariesDone, PEDOT_Equal, 0, 'HoldFallbackObjectives');
    Jump('FurtherFallbackObjectives');
    End();
FurtherFallbackObjectives:
    Log("Fallback goals given to Sam.");
    SendPatternEvent('Comm', 'BaseAlertBCommunication');
    End();
FurtherBFallbackObjectives:
    Log("Fallback goals given to Sam.");
    End();
HoldFallbackObjectives:
    Log("Where pattern is sent if primary goals aren't done when base alert happens.");
    SendPatternEvent('Comm', 'BaseAlertACommunication');
    End();
    Log("FallbackObjectivesEnd");
BonusObjectives:
    Log("When Sam deletes the camera archives, the bonus objective.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckAlertLevel(3, 'TheEndObjectives');
    CheckVariables(V03_Bank(Level.VarObject).BonusFound, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(V03_Bank(Level.VarObject).BonusFound, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_03_Bank", "P_03_Bank_Objectives", "Objective_0017", "Hidden", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 1, "Objective_0030");
    RemoveObjectiveFromMission("Hidden", PSOS_Completed);
    SendPatternEvent('Comm', 'BonusDoneCommunications');
    End();
TheEndObjectives:
    Log("Where patterns are sent to end.");
    End();
PEDEnd:
    End();
}

