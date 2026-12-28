//=============================================================================
// P_11_KokuboSosho_Objectives
//=============================================================================
class P_11_KokuboSosho_Objectives extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCx_DestroyableObject.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int BumpedActive;
var int BumpedDone;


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

    strOutput = strOutput @ "BumpedActive =" @ BumpedActive $ "LINE_BREAK";
    strOutput = strOutput @ "BumpedDone =" @ BumpedDone $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'SM_ISDF_Walls1_KKS_4')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    BumpedActive = 0;
    BumpedDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with all objectives-related flags for the kokubo sosho mission.");
    Log("PrimaryObjectivesStart");
StartMapPrimaryObjectives:
    Log("PrimaryGoals given to Sam at the start of the mission.");
    AddObjectiveToMission("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "Objective_0007", "Hostage", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 4, "Objective_0022");
    AddObjectiveToMission("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "Objective_0005", "NoKill", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 9, "Objective_0023");
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "POPUPMESSAGE_0031", false, false);
    SendPatternEvent('Comm', 'StartMapCommunications');
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g10SndObjDone, PEDOT_Equal, 1, 'TheEndObjectives');
    Jump('BumpedObjectives');
    End();
RemindTalkObj:
    Log("RemindTalkObj");
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "POPUPMESSAGE_0034", false, false);
    End();
RemindReportObj:
    Log("RemindReportObj");
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "POPUPMESSAGE_0035", false, false);
    End();
BumpedObjectives:
    Log("Given to Sam at the start of the mission if missed in the bathhouse.");
    AddObjectiveToMission("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "Objective_0008", "Report", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 3, "Objective_0024");
    ChangeVariableValue(BumpedActive, 1, PEDVMT_SetTo);
    End();
ReportGotObjectives:
    Log("When Sam finds the mission report.");
    SendPatternEvent('Sec', 'WarRoomDoorsSecurity');
    RemoveObjectiveFromMission("WRaccess", PSOS_Completed);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "POPUPMESSAGE_0036", false, false);
    CheckVariables(BumpedActive, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(BumpedDone, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(BumpedDone, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("Report", PSOS_Completed);
    SendPatternEvent('Comm', 'BumpReportGotCommunications');
    End();
MadeItInObjectives:
    Log("When Sam gets inside the main building.");
    SendUnrealEvent('EAIVolume');
    SendUnrealEvent('EAIVolume');
    End();
ContactObjectives:
    Log("When Sam meets the US officers.");
    RemoveObjectiveFromMission("Hostage", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "Objective_0009", "War", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 6, "Objective_0025");
    AddObjectiveToMission("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "Objective_0037", "WRaccess", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 7, "Objective_0038");
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "POPUPMESSAGE_0032", false, false);
    SendUnrealEvent('SecureMotion');
    SendUnrealEvent('SecureMotionB');
    SendPatternEvent('Sec', 'LobbyLightsToggleNight');
    SendPatternEvent('Comm', 'GoToMeetingCommunications');
    End();
WarRoomMikObjectives:
    Log("When Sam has laser-miked the conversion in the war room.");
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).MeetingStarted, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("War", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "Objective_0010", "Laptop", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0026");
    SendPatternEvent('Comm', 'WarRoomHackCommunications');
    End();
LaptopSeenObjectives:
    Log("When Sam has witnessed the failed attack through accessing the laptop.");
    Sleep(3);
    AddObjectiveToMission("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "Objective_0011", "ISDFservers", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 8, "Objective_0027");
    SendPatternEvent('Sec', 'ElevDoorAccess');
    SendPatternEvent('Comm', 'WarRoomDoneACommunications');
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).WarRoomIsDone, 1, PEDVMT_SetTo);
    End();
ElevatorUpdateObjectives:
    Log("Goal update when Sam gets inside the last elevator.");
    RemoveObjectiveFromMission("NoKill", PSOS_Canceled);
    Log("Remove Level Pattern Here");
    AddObjectiveToMission("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "Objective_0017", "Kidnap", PSOT_Primary, 100, PSOT_Objective_Everyone, 0, 7, "Objective_0028");
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).NonLethal, 0, PEDVMT_SetTo);
    SendPatternEvent('Comm', 'HeadingDownCommunications');
    SendPatternEvent('TheEndNoKill', 'NoKill');
    End();
ISDFserversOutObjectives:
    Log("When Sam has taken out the ISDF servers.");
    RemoveObjectiveFromMission("ISDFservers", PSOS_Completed);
    SendPatternEvent('Sec', 'ISDFLastDoorSecurity');
    SendPatternEvent('Comm', 'ServersOutCommunications');
    End();
HaraKiriObjectives:
    Log("When Sam sees Otomo killing himself, his objectives switched.");
    SendPatternEvent('Comm', 'HaraKiriCommunications');
    End();
OtomoSavedObjectives:
    Log("When Sam manages to stabilize Otomo's bleeding.");
    SendUnrealEvent('BlowsOut');
    SendPatternEvent('Comm', 'OtomoSavedCommunications');
    SendPatternEvent('Oto', 'TheEnd');
    RemoveObjectiveFromMission("Kidnap", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "Objective_0020", "ExtractB", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 2, "Objective_0029");
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "POPUPMESSAGE_0033", false, false);
    End();
WayOutObjectives:
    Log("When Sam has Otomo in his hold and the placed C4 charge detonates.");
	SoundActors[0].PlaySound(Sound'SCx_DestroyableObject.Play_Sfx_11_KokoWaterexplosion', SLOT_SFX);
    RemoveObjectiveFromMission("ExtractB", PSOS_Completed);
    Sleep(11.50);
    EndMission(true, 0);
    End();
    Log("PrimaryObjectivesEnd");
BonusObjectives:
    Log("When Sam find the bonus objective.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckAlertLevel(3, 'TheEndObjectives');
    AddObjectiveToMission("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Objectives", "Objective_0021", "Hidden", PSOT_Bonus, 0, PSOT_Objective_Everyone, 5, 1, "Objective_0030");
    RemoveObjectiveFromMission("Hidden", PSOS_Completed);
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).BonusGot, 1, PEDVMT_SetTo);
    SendPatternEvent('Comm', 'BonusGotCommunications');
    End();
BonusBlewObjectives:
    Log("When the ISDF server blows up before getting the bonus objective.");
    End();
TheEndObjectives:
    Log("Where patterns are sent to end.");
    End();
PEDEnd:
    End();
}

