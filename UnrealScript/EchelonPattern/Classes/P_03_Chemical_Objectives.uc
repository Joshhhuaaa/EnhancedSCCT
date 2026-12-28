//=============================================================================
// P_03_Chemical_Objectives
//=============================================================================
class P_03_Chemical_Objectives extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int MissionCompleted;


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

    strOutput = strOutput @ "MissionCompleted =" @ MissionCompleted $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier0')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite6')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanElite5')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier22')
            Members[4] = P.controller;
        if (P.name == 'ENorthKoreanSoldier23')
            Members[5] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    MissionCompleted = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern manages all the map's objectives.");
StartMapInitialObjectives:
    Log("Infiltrate the bunker down one of the silos.");
    AddObjectiveToMission("Localization\\P_03_ChemBunker", "P_03_Chemical_Objectives", "Objective_0033", "OBJ_53_O_20", PSOT_Opportunity, 10, PSOT_Objective_Everyone, 0, 0, "Objective_0034");
P01:
    AddObjectiveToMission("Localization\\P_03_ChemBunker", "P_03_Chemical_Objectives", "Objective_0025", "OBJ_53_P_10", PSOT_Primary, 10, PSOT_Objective_Everyone, 0, 7, "Objective_0026");
    End();
OBJ_InfiltrateBunker_Completed:
    Log("Objective OBJ_53_P_10 completed.");
    RemoveObjectiveFromMission("OBJ_53_P_10", PSOS_Completed);
P02:
    AddObjectiveToMission("Localization\\P_03_ChemBunker", "P_03_Chemical_Objectives", "Objective_0031", "OBJ_53_P_20", PSOT_Primary, 10, PSOT_Objective_Everyone, 0, 6, "Objective_0032");
    Sleep(30);
    SendPatternEvent('P_03_Chemical_Communications', 'COM_HearConversationMissileRoom');
    End();
OBJ_GettingProtocol:
    Log("Triggered when they get the protocol.");
    ChangeVariableValue(V03_ChemBunker(Level.VarObject).OBJ_RecoverProtocol_Done, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_53_P_20", PSOS_Completed);
P03:
    AddObjectiveToMission("Localization\\P_03_ChemBunker", "P_03_Chemical_Objectives", "Objective_0009", "OBJ_53_P_30", PSOT_Primary, 10, PSOT_Objective_Everyone, 0, 5, "Objective_0017");
    End();
GettingMonkeyBlood:
    Log("Triggered when they get the monkey blood after the protocol");
    ChangeVariableValue(V03_ChemBunker(Level.VarObject).OBJ_BloodSerum_Done, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_53_P_30", PSOS_Completed);
P04:
    AddObjectiveToMission("Localization\\P_03_ChemBunker", "P_03_Chemical_Objectives", "Objective_0010", "OBJ_53_P_40", PSOT_Primary, 10, PSOT_Objective_Everyone, 0, 4, "Objective_0018");
    End();
OBJ_RetrievedAntiVirusSample:
    Log("Triggered when they get the sample of the anti-virus.");
    SendPatternEvent('P_03_Chemical_MissileRoom', 'SecuritySetup');
    RemoveObjectiveFromMission("OBJ_53_P_40", PSOS_Completed);
P05:
    AddObjectiveToMission("Localization\\P_03_ChemBunker", "P_03_Chemical_Objectives", "Objective_0019", "OBJ_53_P_50", PSOT_Primary, 10, PSOT_Objective_Everyone, 0, 3, "Objective_0020");
    End();
OBJ_VirusSampleAcquired:
    Log("Triggered when they get the virus sample");
    ChangeVariableValue(V03_ChemBunker(Level.VarObject).OBJ_VirusSample_Done, 1, PEDVMT_SetTo);
    ChangeVariableValue(MissionCompleted, 1, PEDVMT_SetTo);
    SendUnrealEvent('EAIVolume_MissileBoat_ExtractionPoint');
    SendUnrealEvent('EAIVolume_ExtractionCheck');
    Teleport(2, 'EInfoPoint_MissileBoat_NKES01_SpawnGuard01', false, false,);
    Teleport(3, 'EInfoPoint_MissileBoat_NKES02_SpawnGuard01', false, false,);
    Teleport(4, 'EInfoPoint_MissileBoat_NKS03_SpawnPoint01', false, false,);
    Teleport(5, 'EInfoPoint_MissileBoat_NKS04_SpawnPoint01', false, false,);
    RemoveObjectiveFromMission("OBJ_53_P_50", PSOS_Completed);
P06:
    AddObjectiveToMission("Localization\\P_03_ChemBunker", "P_03_Chemical_Objectives", "Objective_0021", "OBJ_53_P_60", PSOT_Primary, 40, PSOT_Objective_Everyone, 0, 2, "Objective_0022");
    End();
OBJ_GetMonkeyTape:
    Log("Triggered if the players recover the monkey operation videotape ");
    RemoveObjectiveFromMission("OBJ_53_O_20", PSOS_Completed);
    End();
ExtractionToZodiac:
    Log("Exfiltrate to the primary extraction point");
P07:
    AddObjectiveToMission("Localization\\P_03_ChemBunker", "P_03_Chemical_Objectives", "Objective_0029", "OBJ_53_P_60", PSOT_Primary, 30, PSOT_Objective_Everyone, 0, 1, "Objective_0030");
    End();
MissionCompleted:
    Log("Check if the mission has been completed");
    RemoveObjectiveFromMission("OBJ_53_P_60", PSOS_Completed);
    EndMission(true, 0);
MissionNotCompleted:
    Log("");
    SendPatternEvent('P_03_Chemical_Communications', 'ObjectivesNotCompleted');
    SendUnrealEvent('EAIVolume_ExtractionCheck');
    End();
PEDEnd:
    End();
}

