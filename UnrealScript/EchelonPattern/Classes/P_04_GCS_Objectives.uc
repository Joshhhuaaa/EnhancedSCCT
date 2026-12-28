//=============================================================================
// P_04_GCS_Objectives
//=============================================================================
class P_04_GCS_Objectives extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\Coop_GCS_SFX.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int DisarmBombPopupDone;
var int EliminateSoldierPopupDone;
var int PlaceBug;
var int ToxinSecured;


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

    strOutput = strOutput @ "DisarmBombPopupDone =" @ DisarmBombPopupDone $ "LINE_BREAK";
    strOutput = strOutput @ "EliminateSoldierPopupDone =" @ EliminateSoldierPopupDone $ "LINE_BREAK";
    strOutput = strOutput @ "PlaceBug =" @ PlaceBug $ "LINE_BREAK";
    strOutput = strOutput @ "ToxinSecured =" @ ToxinSecured $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanColonel0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    DisarmBombPopupDone = 0;
    EliminateSoldierPopupDone = 0;
    PlaceBug = 0;
    ToxinSecured = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("INSERTION");
IdentifyThreat:
    Log("Players are assigned the objective: OBJ_CO_04_P_10- Identify the nature of the threat.");
    SendUnrealEvent('LockerRoomKeypad', 'Interaction_Deactivate');
    AddObjectiveToMission("Localization\\P_04_GCS", "P_04_GCS_Objectives", "Objective_0001", "OBJ_54_P_10", PSOT_Primary, 90, PSOT_Objective_Everyone, 0, 10, "Objective_0008");
    PopUpMessage("Localization\\P_04_GCS", "P_04_GCS_Objectives", "POPUPMESSAGE_0030", false, false);
    End();
    Log("BOMBS");
DisarmBombs:
    Log("This event gives the players two new objectives:  Disarm all 3 bombs and Bug the phone in the main Hall before Chu reaches it.  It also completes the Identify the nature of the threat objective ");
    AddObjectiveToMission("Localization\\P_04_GCS", "P_04_GCS_Objectives", "Objective_0002", "OBJ_54_P_20", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 8, "Objective_0009");
    AddObjectiveToMission("Localization\\P_04_GCS", "P_04_GCS_Objectives", "Objective_0003", "OBJ_54_P_30", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 7, "Objective_0010");
    RemoveObjectiveFromMission("OBJ_54_P_10", PSOS_Completed);
    PopUpMessage("Localization\\P_04_GCS", "P_04_GCS_Objectives", "POPUPMESSAGE_0031", false, false);
    End();
AllBombsDone:
    Log("This pattern removes the Disarm all bombs objective when completed");
    RemoveObjectiveFromMission("OBJ_54_P_20", PSOS_Completed);
    End();
BigFail:
    Sleep(1.5);
    TriggerDynamicEvent('ActivateBombGEO');
	PlaySound(Sound'Coop_GCS_SFX.Play_Sfx_C04_BigBomb', SLOT_SFX);
    ShakeCamera(500, 10000, 250);
    Sleep(5);
    EndMission(false, 0);
    End();
BigFail1:
    Sleep(1.5);
    CheckVariables(V04_GCS(Level.VarObject).BombADisarmed, PEDOT_Equal, 1, 'CancelBigFail1');
    TriggerDynamicEvent('ActivateBombGEO');
	PlaySound(Sound'Coop_GCS_SFX.Play_Sfx_C04_BigBomb', SLOT_SFX);
    ShakeCamera(500, 10000, 250);
    Sleep(5);
    EndMission(false, 0);
    End();
CancelBigFail1:
    Log("P_OBJ***************************************CancelBigFail1");
    End();
BigFail2:
    Sleep(1.5);
    CheckVariables(V04_GCS(Level.VarObject).BombBDisarmed, PEDOT_Equal, 1, 'CancelBigFail2');
    TriggerDynamicEvent('ActivateBombGEO');
	PlaySound(Sound'Coop_GCS_SFX.Play_Sfx_C04_BigBomb', SLOT_SFX);
    ShakeCamera(500, 10000, 250);
    Sleep(5);
    EndMission(false, 0);
    End();
CancelBigFail2:
    Log("P_OBJ***************************************CancelBigFail2");
    End();
BigFail3:
    Sleep(1.5);
    CheckVariables(V04_GCS(Level.VarObject).BombCDisarmed, PEDOT_Equal, 1, 'CancelBigFail3');
    TriggerDynamicEvent('ActivateBombGEO');
	PlaySound(Sound'Coop_GCS_SFX.Play_Sfx_C04_BigBomb', SLOT_SFX);
    ShakeCamera(500, 10000, 250);
    Sleep(5);
    EndMission(false, 0);
    End();
CancelBigFail3:
    Log("P_OBJ***************************************CancelBigFail3");
    End();
    Log("CHU");
FailChuDead:
    Log("This Pattern fails the mission because of the the death of Chu");
    EndMission(false, 0);
    End();
BugIsOn:
    Log("");
    Sleep(4 + FRand() * (5 - 4));
    SendPatternEvent('P_04_GCS_Communications', 'PhoneBuggedComm');
    SendPatternEvent('P_04_GCS_ConvPubPhoneChu', 'ChuGoToPhone');
    End();
BugTel:
    Log("This pattern sets the flag when the players bug the phone.");
    ChangeVariableValue(PlaceBug, 2, PEDVMT_SetTo);
    End();
PubPhoneConvEared:
    Log("This Pattern Completes the Bug the telephone Objective and Assigns the Get the Chemical and Kill the infected Soldiers Objectives.");
    AddObjectiveToMission("Localization\\P_04_GCS", "P_04_GCS_Objectives", "Objective_0014", "OBJ_54_P_40", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 5, "Objective_0015");
    AddObjectiveToMission("Localization\\P_04_GCS", "P_04_GCS_Objectives", "Objective_0042", "OBJ_54_P_50", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 4, "Objective_0043");
    AddObjectiveToMission("Localization\\P_04_GCS", "P_04_GCS_Objectives", "Objective_0044", "OBJ_54_O_20", PSOT_Opportunity, 5, PSOT_Objective_Everyone, 0, 6, "Objective_0045");
    RemoveObjectiveFromMission("OBJ_54_P_30", PSOS_Completed);
    PopUpMessage("Localization\\P_04_GCS", "P_04_GCS_Objectives", "POPUPMESSAGE_0032", false, false);
    End();
    Log("DYING SOLIDER");
AgentInjectsAntidote:
    Log("When Agent injects the antidote");
    ChangeVariableValue(V04_GCS(Level.VarObject).AgentInjectedAntidote, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_54_P_40", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_04_GCS", "P_04_GCS_Objectives", "Objective_0046", "OBJ_54_O_30", PSOT_Opportunity, 0, PSOT_Objective_Everyone, 0, 3, "Objective_0047");
    PopUpMessage("Localization\\P_04_GCS", "P_04_GCS_Objectives", "POPUPMESSAGE_0048", false, false);
    End();
AgentSecuredToxin:
    Log("When an agent secures the toxin in the bathroom");
    ChangeVariableValue(ToxinSecured, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_54_O_30", PSOS_Completed);
    End();
InfectedSoldierDead:
    Log("Objectif Succes of killing the infcted soldier");
    RemoveObjectiveFromMission("OBJ_54_P_50", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_04_GCS", "P_04_GCS_Objectives", "Objective_0018", "OBJ_54_P_60", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 2, "Objective_0019");
    End();
    Log("STOP TRAIN");
StopTrain:
    Log("Assigns the Stop the Train Objective to the players.");
    AddObjectiveToMission("Localization\\P_04_GCS", "P_04_GCS_Objectives", "Objective_0006", "OBJ_54_P_70", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 1, "Objective_0013");
    PopUpMessage("Localization\\P_04_GCS", "P_04_GCS_Objectives", "POPUPMESSAGE_0034", false, false);
    End();
JumpTheMetro:
    Log("Logic for Jumping the last Metro train.");
    RemoveObjectiveFromMission("OBJ_54_P_70", PSOS_Completed);
    RemoveObjectiveFromMission("OBJ_54_P_60", PSOS_Completed);
    EndMission(true, 0);
    End();
    Log("BONUS");
FollowCHUCompleted:
    Log("If they follow CHU to the locker");
    RemoveObjectiveFromMission("OBJ_54_O_20", PSOS_Completed);
    End();
LaptopInfo:
    Log("Players receive information about the detonators from hacking a laptop.");
    AddObjectiveToMission("Localization\\P_04_GCS", "P_04_GCS_Objectives", "Objective_0022", "OBJ_54_O_10", PSOT_Opportunity, 5, PSOT_Objective_Everyone, 0, 9, "Objective_0023");
    RemoveObjectiveFromMission("OBJ_54_O_10", PSOS_Completed);
EndPatternsHere:
    End();
    Log("Objective Popup Messages");
BombPopup:
    Log("Popup for the bomb objectives");
    CheckVariables(DisarmBombPopupDone, PEDOT_Equal, 1, 'EndPatternsHere');
    ChangeVariableValue(DisarmBombPopupDone, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_04_GCS", "P_04_GCS_Objectives", "POPUPMESSAGE_0035", false, false);
    End();
GetToxinPopup:
    Log("When the players enter the locker room");
    PopUpMessage("Localization\\P_04_GCS", "P_04_GCS_Objectives", "POPUPMESSAGE_0036", false, false);
    End();
EliminateSoldierPopup:
    Log("When the players enter the bathrooms");
    CheckVariables(EliminateSoldierPopupDone, PEDOT_Equal, 1, 'EndPatternsHere');
    ChangeVariableValue(EliminateSoldierPopupDone, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_04_GCS", "P_04_GCS_Objectives", "POPUPMESSAGE_0037", false, false);
    End();
PEDEnd:
    End();
}

