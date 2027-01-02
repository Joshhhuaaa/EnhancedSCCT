//=============================================================================
// P_08_SeoulOne_Objectives
//=============================================================================
class P_08_SeoulOne_Objectives extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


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
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("(Objectives) => This pattern deals with all objectives for the Seoul One mission");
    Log("(Objectives) => Objectives Start");
    Log("»»»»»»»»»»»»»»»»»»»» The goals recieved at the beginning of the map ««««««««««««««««««««");
P10:
    Log("(Objectives) => Locate and retrieve data drives from the NDT");
    AddObjectiveToMission("Localization\\P_08_SeoulOne", "P_08_SeoulOne_Objectives", "Objective_0001", "OBJ_08_P_10", PSOT_Primary, 25, PSOT_Objective_Everyone, 0, 0, "Objective_0016");
O10:
    Log("(Objectives) => Stop the North Korean Propaganda Broadcasts.");
    AddObjectiveToMission("Localization\\P_08_SeoulOne", "P_08_SeoulOne_Objectives", "Objective_0004", "OBJ_08_O_10", PSOT_Opportunity, 10, PSOT_Objective_Everyone, 0, 0, "Objective_0017");
    Log("(Objectives) => HQcom - Lambert_Start");
    SendPatternEvent('P_08_SeoulOne_HQcom', 'Lambert_Start');
    Log("(Objectives) => Deactivate fire volume near elite agents");
    SendPatternEvent('P_08_SeoulOne_BackTh_Elite', 'Inactive_Fire_Volume');
    End();
    Log("»»»»»»»»»»»»»»»»»»»» The goals completed/added ««««««««««««««««««««");
    Log("(Objectives) => [Primary objective P10 completed]");
Data_retrieved:
    Log("(Objectives) => Data drives retrieved");
    Log("(Objectives) => Activate mover (open panel)");
    SendUnrealEvent('Mover_NDT_Drives_Front', 'Activate');
    SendUnrealEvent('Mover_NDT_Drives_case', 'Activate');
    RemoveObjectiveFromMission("OBJ_08_P_10", PSOS_Completed);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).P10_completed, 1, PEDVMT_SetTo);
    SendPatternEvent('P_08_SeoulOne_Sam_Generics', 'SamGenericsObjective');
    Sleep(1);
    SendPatternEvent('P_08_SeoulOne_HQcom', 'Drives_taken');
    Log("(Objectives) => [P20 launched when data retrieved from the server room in NDT building]");
P20:
    Log("(Objectives) => Launch P20 (access rooftop obj)");
    AddObjectiveToMission("Localization\\P_08_SeoulOne", "P_08_SeoulOne_Objectives", "Objective_0011", "OBJ_08_P_20", PSOT_Primary, 25, PSOT_Objective_Everyone, 0, 0, "Objective_0018");
    End();
    Log("(Objectives) => [P20 completed when elevator is activated]");
Elevator_activated:
    Log("(Objectives) => Get to the rooftop to transfer the data to the EA-6B");
    RemoveObjectiveFromMission("OBJ_08_P_20", PSOS_Completed);
    SendPatternEvent('P_08_SeoulOne_Sam_Generics', 'SamGenericsObjective');
    Sleep(1);
    SendPatternEvent('P_08_SeoulOne_HQcom', 'Mission_completed');
    End();
    Log("(Objectives) => [P30 Launched when Sam is entering the theater back alley)");
P30:
    Log("(Objectives) => Interrogate a Special Forces agent to determine the location of Jong.");
    AddObjectiveToMission("Localization\\P_08_SeoulOne", "P_08_SeoulOne_Objectives", "Objective_0006", "OBJ_08_P_30", PSOT_Primary, 25, PSOT_Objective_Everyone, 0, 0, "Objective_0019");
    SendPatternEvent('P_08_SeoulOne_HQcom', 'Jong_location_required');
    Log("(Objectives) => Launch SF state check");
    SendPatternEvent('P_08_SeoulOne_Check_Elite', 'Check');
    End();
    End();
P30_Failed:
    Log("(Objectives) => Interrogation failed");
    CheckVariables(V08_SeoulOne(Level.VarObject).P30_completed, PEDOT_Equal, 1, 'End_Objectives');
    SendPatternEvent('P_08_SeoulOne_HQcom', 'Jong_location_failed');
    End();
P40:
    Log("(Objectives) => [Exfiltrate to the primary extraction point.) (When ???)");
    End();
F10:
    Log("(Objectives) => Exfiltrate to any available extraction point (but there is ONLY ONE extraction point)");
    End();
Extraction_done:
    Log("(Objectives) => Extraction_done");
    RemoveObjectiveFromMission("OBJ_08_P_40", PSOS_Completed);
    RemoveObjectiveFromMission("OBJ_08_F_10", PSOS_Completed);
    End();
Elite_interrogated:
    Log("(Objectives) => Elite soldier has been interrogated");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).P30_completed, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_08_P_30", PSOS_Completed);
    Log("(Objective) => Add a 'Sleep' to let some time between elite interrogation and Lambert conversation about completed objective");
    Sleep(1);
    SendPatternEvent('P_08_SeoulOne_HQcom', 'Jong_location_retrieved');
    End();
    Log("(Objective) => MCC");
S10_tap_MCC:
    Log("(Objectives) => Tap a Mobile Command Center. ");
    AddObjectiveToMission("Localization\\P_08_SeoulOne", "P_08_SeoulOne_Objectives", "Objective_0015", "OBJ_08_S_10", PSOT_Secondary, 15, PSOT_Objective_Everyone, 0, 0, "Objective_0022");
    SendPatternEvent('P_08_SeoulOne_HQcom', 'MCC_01_seen');
    End();
MCC_01_tapped:
    Log("(Objectives) => MCC_01_tapped");
    CheckVariables(V08_SeoulOne(Level.VarObject).S10_completed, PEDOT_Equal, 1, 'End_Objectives');
    RemoveObjectiveFromMission("OBJ_08_S_10", PSOS_Completed);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).S10_completed, 1, PEDVMT_SetTo);
    ChangeVariableValue(VGame(EchelonGameInfo(Level.Game).VarObject).g08SndObjDone, 1, PEDVMT_SetTo);
    SendPatternEvent('P_08_SeoulOne_Sam_Generics', 'SamGenericsObjective');
    Sleep(1);
    SendPatternEvent('P_08_SeoulOne_HQcom', 'MCC_01_tapped');
    End();
    Log("(Objective) => Speaker: North Korean Propaganda");
No_More_Propaganda_Check:
    Log("(Objectives) => [O10 Stop the North Korean Propaganda broadcasts]");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Speaker_Disabled, 1, PEDVMT_IncreaseBy);
    CheckVariables(V08_SeoulOne(Level.VarObject).One_Dead, PEDOT_Equal, 2, 'End_Objectives');
    CheckVariables(V08_SeoulOne(Level.VarObject).Speaker_Disabled, PEDOT_Equal, 1, 'Propaganda_step1');
    CheckVariables(V08_SeoulOne(Level.VarObject).Speaker_Disabled, PEDOT_Equal, 2, 'Propaganda_step3');
    CheckVariables(V08_SeoulOne(Level.VarObject).Speaker_Disabled, PEDOT_Equal, 3, 'No_More_Propaganda');
    End();
Propaganda_step1:
    Log("(Objectives) => First speaker disabled");
    CheckVariables(V08_SeoulOne(Level.VarObject).Speaker_anticipate, PEDOT_Equal, 1, 'Propaganda_step2');
    SendPatternEvent('P_08_SeoulOne_HQcom', 'First_Speaker');
    End();
Propaganda_step2:
    Log("(Objectives) => First speaker disabled - Anticipated");
    CheckVariables(V08_SeoulOne(Level.VarObject).Elite_Interro_ON_air, PEDOT_Equal, 1, 'End_Objectives');
    SendPatternEvent('P_08_SeoulOne_HQcom', 'First_Speaker_Anticipate');
    End();
Propaganda_step3:
    Log("(Objectives) => One more to go");
    SendPatternEvent('P_08_SeoulOne_HQcom', 'Third_Speaker');
    End();
No_More_Propaganda:
    Log("(Objectives) => No more propaganda !!");
    RemoveObjectiveFromMission("OBJ_08_O_10", PSOS_Completed);
    ChangeVariableValue(VGame(EchelonGameInfo(Level.Game).VarObject).g08OppObjDone, 1, PEDVMT_SetTo);
    SendPatternEvent('P_08_SeoulOne_Sam_Generics', 'SamGenericsObjective');
    Sleep(1);
    SendPatternEvent('P_08_SeoulOne_HQcom', 'Last_Speaker');
    End();
O10_SpeakerA:
    Log("(Objectives) => SpeakerA disabled");
    CheckVariables(V08_SeoulOne(Level.VarObject).SpeakerA_Disabled, PEDOT_Equal, 1, 'End_Objectives');
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).SpeakerA_Disabled, 1, PEDVMT_SetTo);
    SendUnrealEvent('SpeakerA_BOX', 'INTERACTION_Deactivate');
    SendUnrealEvent('SpeakerA', 'INTERACTION_Deactivate');
    Jump('No_More_Propaganda_Check');
O10_SpeakerB:
    Log("(Objectives) => SpeakerB disabled");
    CheckVariables(V08_SeoulOne(Level.VarObject).SpeakerB_Disabled, PEDOT_Equal, 1, 'End_Objectives');
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).SpeakerB_Disabled, 1, PEDVMT_SetTo);
    SendUnrealEvent('SpeakerB_BOX', 'INTERACTION_Deactivate');
    SendUnrealEvent('SpeakerB', 'INTERACTION_Deactivate');
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elite_Interro_ON_air, 0, PEDVMT_SetTo);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Speaker_anticipate, 0, PEDVMT_SetTo);
    Jump('No_More_Propaganda_Check');
O10_SpeakerC:
    Log("(Objectives) => SpeakerC disabled");
    CheckVariables(V08_SeoulOne(Level.VarObject).SpeakerC_Disabled, PEDOT_Equal, 1, 'End_Objectives');
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).SpeakerC_Disabled, 1, PEDVMT_SetTo);
    SendUnrealEvent('SpeakerC_BOX', 'INTERACTION_Deactivate');
    SendUnrealEvent('SpeakerC', 'INTERACTION_Deactivate');
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elite_Interro_ON_air, 0, PEDVMT_SetTo);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Speaker_anticipate, 0, PEDVMT_SetTo);
    Jump('No_More_Propaganda_Check');
End_Objectives:
    End();
    Log("Objectives End");
PEDEnd:
    End();
}

