//=============================================================================
// P_10_Bathhouse_Objectives
//=============================================================================
class P_10_Bathhouse_Objectives extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Sam.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Mus_Common.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int OBJ_10_O_10;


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

    strOutput = strOutput @ "OBJ_10_O_10 =" @ OBJ_10_O_10 $ "LINE_BREAK";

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
        if (A.name == 'EInfoPoint293')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    OBJ_10_O_10 = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern manages all the map's objectives.");
StartMapInitialObjectives:
    Log("Add all the primary objectives.");
    AddObjectiveToMission("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Objective_0028", "OBJ_10_P_Infiltrate", PSOT_Primary, 75, PSOT_Objective_Everyone, 0, 9, "Objective_0029");
    AddObjectiveToMission("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Objective_0035", "OBJ_10_P_10", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 8, "Objective_0036");
    AddObjectiveToMission("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Objective_0003", "OBJ_10_O_10", PSOT_Opportunity, 10, PSOT_Objective_Everyone, 0, 0, "Objective_0020");
    End();
OBJ_10_P_Infiltrate_Completed:
    Log("Primary objective OBJ_10_P_Infiltrate Completed : Gain entry to the bath house.");
    RemoveObjectiveFromMission("OBJ_10_P_Infiltrate", PSOS_Completed);
    End();
AddSecondaryObjective:
    Log("Add objective OBJ_10_S_10 : Find out who gave the I-SDF assault team their orders.");
    AddObjectiveToMission("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Objective_0018", "OBJ_10_S_10", PSOT_Secondary, 15, PSOT_Objective_Everyone, 0, 5, "Objective_0021");
    End();
SecondaryObjectiveCompleted:
    Log("OBJ_10_S_10 Completed : Find out who gave the I-SDF assault team their orders.");
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g10SndObjDone, PEDOT_Equal, 1, 'SkipCompletedSecondaryObjective');
    CheckVariables(V10_Bathhouse(Level.VarObject).SamKiller, PEDOT_Equal, 1, 'SkipCompletedSecondaryObjective');
    CheckAlertLevel(3, 'StopObjectivesPattern');
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    RemoveObjectiveFromMission("OBJ_10_S_10", PSOS_Completed);
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).SecondaryObjCompleted, 1, PEDVMT_SetTo);
    ChangeVariableValue(VGame(EchelonGameInfo(Level.Game).VarObject).g10SndObjDone, 1, PEDVMT_SetTo);
SkipCompletedSecondaryObjective:
    End();
OBJ_10_P_10_Completed:
    Log("Primary objective OBJ_10_P_10 Completed : Discover who Shetland's contact is.");
    CheckVariables(V10_Bathhouse(Level.VarObject).OBJ_10_P_10, PEDOT_Equal, 1, 'StopObjectivesPattern');
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).OBJ_10_P_10, 1, PEDVMT_SetTo);
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).MeetingReady, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_10_P_10", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Objective_0016", "OBJ_10_P_20", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 9, "Objective_0022");
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Note_0032L");
    SendUnrealEvent('EAIVolume_Com_LockerRoom_OBJ10P10_NO');
    SendUnrealEvent('EAIVolume_Com_PrivateBaths_OBJ10P10_NO');
    SendUnrealEvent('EAIVolume_PrivateBaths_VentChat01_A');
    SendUnrealEvent('EAIVolume_PrivateBaths_VentChat01_B');
    SendUnrealEvent('EAIVolume_EavesdropMeeting');
    SendUnrealEvent('EAIVolume_PrivateBaths_ToiletEvent_A');
    SendUnrealEvent('EAIVolume_PrivateBaths_ToiletEvent_B');
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_HackOwnerComputer');
    SendPatternEvent('P_10_Bathhouse_MeetingSecurity', 'StartMeetingSecurityPattern');
    End();
OBJ_10_P_20_Completed:
    Log("Primary objective OBJ_10_P_20 Completed : Eavesdrop on Shetland's meeting before the I-SDF takes him down.");
    RemoveObjectiveFromMission("OBJ_10_P_20", PSOS_Completed);
    End();
AddPrimaryObjective_OBJ_10_P_40:
    Log("Add objective OBJ_10_P_40 : Eliminate Shetland.");
    AddObjectiveToMission("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Objective_0024", "OBJ_10_P_40", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 8, "Objective_0025");
    End();
OBJ_10_P_40_Completed:
    Log("Objective OBJ_10_P_40 completed : Eliminate Shetland");
	SoundActors[0].PlaySound(Sound'SCX_Mus_Common.Stop_theme_Mus_Gen_Shetland3', SLOT_Ambient);
    RemoveObjectiveFromMission("OBJ_10_P_40", PSOS_Completed);
    End();
AddPrimaryObjective_OBJ_10_P_50:
    Log("Add objective OBJ_10_P_50 : Disarm Shetland's bombs.");
    AddObjectiveToMission("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Objective_0026", "OBJ_10_P_50", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 9, "Objective_0027");
    End();
OBJ_10_P_50_Completed:
    Log("Objective OBJ_10_P_50 completed : Disarm Shetland's bombs.");
    RemoveObjectiveFromMission("OBJ_10_P_50", PSOS_Completed);
    End();
BonusObjective:
    Log("Add and complete the bonus objective.");
    AddObjectiveToMission("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Objective_0030", "OBJ_10_B_10", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0031");
    RemoveObjectiveFromMission("OBJ_10_B_10", PSOS_Completed);
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).BonusObjectiveCompleted, 1, PEDVMT_SetTo);
    End();
OBJ_10_O_10:
    Log("Opportunity objective OBJ_10_O_10:  Tap the bathhouse telephone lines.");
    CheckVariables(V10_Bathhouse(Level.VarObject).SamKiller, PEDOT_Equal, 1, 'StopObjectivesPattern');
    CheckAlertLevel(3, 'StopObjectivesPattern');
    ChangeVariableValue(OBJ_10_O_10, 1, PEDVMT_IncreaseBy);
    CheckVariables(OBJ_10_O_10, PEDOT_Equal, 1, 'OBJ_10_O_10_A');
    CheckVariables(OBJ_10_O_10, PEDOT_Equal, 2, 'OBJ_10_O_10_B');
    CheckVariables(OBJ_10_O_10, PEDOT_Equal, 3, 'OBJ_10_O_10_C');
OBJ_10_O_10_A:
    Log("Completes OBJ_10_O_10 part A.");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_TapPhoneLineA');
    Jump('OBJ_10_O_10_Check');
OBJ_10_O_10_B:
    Log("Completes OBJ_10_O_10 part B.");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_TapPhoneLineB');
    Jump('OBJ_10_O_10_Check');
OBJ_10_O_10_C:
    Log("Completes OBJ_10_O_10 part C.");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_TapPhoneLineC');
    Jump('OBJ_10_O_10_Check');
OBJ_10_O_10_Check:
    CheckVariables(OBJ_10_O_10, PEDOT_NotEqual, 3, 'StopObjectivesPattern');
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).OppObjCompleted, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_10_O_10", PSOS_Completed);
    End();
CancelOppAndSecObjectives:
    Log("Cancel the secondary and opportunity objectives.");
CancelSecondaryObjective:
    CheckVariables(V10_Bathhouse(Level.VarObject).SecondaryObjCompleted, PEDOT_Equal, 1, 'CancelOpportunityObjective');
    AddObjectiveToMission("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Objective_0043", "OBJ_10_S_10", PSOT_Secondary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0044");
    RemoveObjectiveFromMission("OBJ_10_S_10", PSOS_Canceled);
CancelOpportunityObjective:
    CheckVariables(V10_Bathhouse(Level.VarObject).OppObjCompleted, PEDOT_Equal, 1, 'StopObjectivesPattern');
    AddObjectiveToMission("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Objectives", "Objective_0047", "OBJ_10_O_10", PSOT_Opportunity, 10, PSOT_Objective_Everyone, 0, 0, "Objective_0048");
    RemoveObjectiveFromMission("OBJ_10_O_10", PSOS_Canceled);
    SendUnrealEvent('EGameplayObject_Pool_PhonePanel01', 'INTERACTION_Deactivate');
    SendUnrealEvent('EGameplayObject_PrivateBaths_PhonePanel01', 'INTERACTION_Deactivate');
    SendUnrealEvent('EGameplayObject_StreetSewer_PhonePanel01', 'INTERACTION_Deactivate');
    End();
StopObjectivesPattern:
    End();
PEDEnd:
    End();
}

