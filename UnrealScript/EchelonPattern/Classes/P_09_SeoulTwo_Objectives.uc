//=============================================================================
// P_09_SeoulTwo_Objectives
//=============================================================================
class P_09_SeoulTwo_Objectives extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Data_Recovered;
var int first_pilotsafe_played;
var int PilotAsafe;
var int PilotBsafe;
var int Plane_reached;
var int radar_fail;
var int radar_objective;
var int RadarAdisabled;
var int RadarBdisabled;
var int RadarCdisabled;
var int RadarDdisabled;
var int RadarEdisabled;
var int uav_obj;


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

    strOutput = strOutput @ "Data_Recovered =" @ Data_Recovered $ "LINE_BREAK";
    strOutput = strOutput @ "first_pilotsafe_played =" @ first_pilotsafe_played $ "LINE_BREAK";
    strOutput = strOutput @ "PilotAsafe =" @ PilotAsafe $ "LINE_BREAK";
    strOutput = strOutput @ "PilotBsafe =" @ PilotBsafe $ "LINE_BREAK";
    strOutput = strOutput @ "Plane_reached =" @ Plane_reached $ "LINE_BREAK";
    strOutput = strOutput @ "radar_fail =" @ radar_fail $ "LINE_BREAK";
    strOutput = strOutput @ "radar_objective =" @ radar_objective $ "LINE_BREAK";
    strOutput = strOutput @ "RadarAdisabled =" @ RadarAdisabled $ "LINE_BREAK";
    strOutput = strOutput @ "RadarBdisabled =" @ RadarBdisabled $ "LINE_BREAK";
    strOutput = strOutput @ "RadarCdisabled =" @ RadarCdisabled $ "LINE_BREAK";
    strOutput = strOutput @ "RadarDdisabled =" @ RadarDdisabled $ "LINE_BREAK";
    strOutput = strOutput @ "RadarEdisabled =" @ RadarEdisabled $ "LINE_BREAK";
    strOutput = strOutput @ "uav_obj =" @ uav_obj $ "LINE_BREAK";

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
        if (A.name == 'ESoundTrigger2')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    Data_Recovered = 0;
    first_pilotsafe_played = 0;
    PilotAsafe = 0;
    PilotBsafe = 0;
    Plane_reached = 0;
    radar_fail = 0;
    radar_objective = 1;
    RadarAdisabled = 0;
    RadarBdisabled = 0;
    RadarCdisabled = 0;
    RadarDdisabled = 0;
    RadarEdisabled = 0;
    uav_obj = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with all objectives for the Seoul Two mission. ");
    Log("Objectives Start");
StartMapPrimaryObj:
    Log("The goals recieved at the beginning of the map.");
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g08SndObjDone, PEDOT_Equal, 1, 'SeoulOneObj');
StartMapBumpedObj:
    Log("adds bumped obj");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).bumped_objective, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "POPUPMESSAGE_0086", false, false);
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0066", "OBJ_09_B_10 ", PSOT_Primary, 15, PSOT_Objective_Everyone, 0, 0, "Objective_0067");
    ChangeObjectiveBeaconStatus("MCC", true, , "", false);
SeoulOneObj:
    Log("lists out Seoul One Objectives");
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0068", "OBJ_08_P_10", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0069");
    RemoveObjectiveFromMission("OBJ_08_P_10", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0070", "OBJ_08_P_30", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0071");
    RemoveObjectiveFromMission("OBJ_08_P_30", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0072", "OBJ_08_P_20", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0073");
    RemoveObjectiveFromMission("OBJ_08_P_20", PSOS_Completed);
    Log("adds MCC as secondary obj from Seoul One completed");
    CheckVariables(V09_SeoulTwo(Level.VarObject).bumped_objective, PEDOT_Equal, 1, 'OppCheck');
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0074", "OBJ_08_S_10", PSOT_Secondary, 15, PSOT_Objective_Everyone, 0, 0, "Objective_0075");
    RemoveObjectiveFromMission("OBJ_08_S_10", PSOS_Completed);
OppCheck:
    Log("checks to see if op obj were done in seoul one");
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0082", "OBJ_08_O_10", PSOT_Opportunity, 3, PSOT_Objective_Everyone, 0, 0, "Objective_0083");
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g08OppObjDone, PEDOT_Equal, 0, 'OppRemove');
    RemoveObjectiveFromMission("OBJ_08_O_10", PSOS_Completed);
    Jump('Primary');
OppRemove:
    Log("cancels opp from seoul 1");
    RemoveObjectiveFromMission("OBJ_08_O_10", PSOS_Canceled);
Primary:
    Log("primary obj for seoul two");
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0047", "OBJ_09_P_10 ", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0048");
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0049", "OBJ_09_O_20", PSOT_Opportunity, 3, PSOT_Objective_Everyone, 0, 0, "Objective_0050");
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0084", "OBJ_09_O_10", PSOT_Opportunity, 4, PSOT_Objective_Everyone, 0, 0, "Objective_0085");
    Log("Smoke triggers");
    SendUnrealEvent('Smoke2');
    SendUnrealEvent('Smoke3');
    SendUnrealEvent('Smoke4');
    SendUnrealEvent('WallSmoke');
    SendUnrealEvent('IFVsmoke1');
    SendUnrealEvent('IFVsmoke2');
    SendUnrealEvent('Designate', 'interaction_deactivate');
    SendPatternEvent('HQcom', 'Lambert_Start');
    PopUpMessage("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "POPUPMESSAGE_0051", false, false);
    ChangeObjectiveBeaconStatus("Crash Site", true, , "", false);
    Sleep(4);
    End();
UAV_Obj:
    Log("Oppurtunity objectives that Sam gets at begining of map. ");
    CheckVariables(uav_obj, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(uav_obj, 1, PEDVMT_SetTo);
    Sleep(8);
    SendPatternEvent('HQcom', 'UAV_Spot');
    End();
    Log("Objectives Completed-Added");
Radar_Objective:
    Log("radar objectives that Sam gets at begining of map. ");
    SendPatternEvent('HQcom', 'Radar_Objective');
    PopUpMessage("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "POPUPMESSAGE_0053", false, false);
    End();
PLane_reached:
    Log("removes reacj plane and adds prevent data");
    CheckVariables(Plane_reached, PEDOT_Equal, 1, 'TheEndObjectives');
    Sleep(0.25);
    ChangeVariableValue(Plane_reached, 1, PEDVMT_SetTo);
    SendPatternEvent('E6_Fight', 'Fake_Fight');
    RemoveObjectiveFromMission("OBJ_09_P_10 ", PSOS_Completed);
    ChangeObjectiveBeaconStatus("Crash Site", false, , "", false);
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0018", "OBJ_09_P_20 ", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0025");
    PopUpMessage("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "POPUPMESSAGE_0054", false, false);
    ChangeObjectiveBeaconStatus("Plane", true, , "", false);
    Sleep(1);
    End();
Add_designation:
    Log("adds designation objective");
    SendUnrealEvent('Designate', 'interaction_activate');
    RemoveObjectiveFromMission("OBJ_09_P_20 ", PSOS_Completed);
    ChangeObjectiveBeaconStatus("Plane", false, , "", false);
    AddObjectiveToMission("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "Objective_0035", "OBJ_09_P_30", PSOT_Primary, 75, PSOT_Objective_Everyone, 0, 0, "Objective_0036");
    PopUpMessage("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Objectives", "POPUPMESSAGE_0055", false, false);
    End();
MCC_Tapped:
    Log("Sam taps the NK com center");
    SendUnrealEvent('wall');
    Sleep(0.25);
    ChangeObjectiveBeaconStatus("MCC", false, , "", false);
    SendPatternEvent('HQcom', 'MCC_Tapped');
    End();
Drone_Data:
    Log("this is the completion of gaining the info on the UAVs");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).uav_done, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_09_O_10", PSOS_Completed);
    SendPatternEvent('HQcom', 'UAV_info');
    End();
    Log("Radars");
Disable_Radars:
    Log("sam must hack the portable radar systems");
    CheckVariables(RadarAdisabled, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(RadarBdisabled, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(RadarCdisabled, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(RadarDdisabled, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(RadarEdisabled, PEDOT_Equal, 0, 'TheEndObjectives');
    RemoveObjectiveFromMission("OBJ_09_O_20", PSOS_Completed);
    CheckVariables(V09_SeoulTwo(Level.VarObject).first_plane_played, PEDOT_Equal, 0, 'send');
    CheckVariables(V09_SeoulTwo(Level.VarObject).plane_convo_end, PEDOT_Equal, 0, 'TheEndObjectives');
send:
    Log("sends com before plane reached");
    SendPatternEvent('HQcom', 'RadarE');
    End();
Radar_CheckA:
    Log("to check if Sam completedradar a");
    CheckVariables(RadarAdisabled, PEDOT_Equal, 1, 'TheEndObjectives');
    Jump('Radar_Failure');
    End();
Radar_CheckB:
    Log("to check if Sam completed each radar");
    CheckVariables(RadarBdisabled, PEDOT_Equal, 1, 'TheEndObjectives');
    Jump('Radar_Failure');
    End();
Radar_CheckC:
    Log("to check if Sam completed each radar");
    SendPatternEvent('bombdrop', 'start_patrol');
    CheckVariables(RadarCdisabled, PEDOT_Equal, 1, 'TheEndObjectives');
    Jump('Radar_Failure');
    End();
Radar_CheckD:
    Log("to check if Sam completed each radar");
    SendPatternEvent('Mrkt2_com', 'Propaganda');
    CheckVariables(RadarDdisabled, PEDOT_Equal, 1, 'TheEndObjectives');
    Jump('Radar_Failure');
    End();
RadarA:
    Log("RadarA disabled");
    CheckVariables(RadarAdisabled, PEDOT_Equal, 1, 'TheEndObjectives');
    SetFlags(RadarAdisabled, true);
    SendUnrealEvent('RadarA', 'Deactivate');
    SendPatternEvent('HQcom', 'RadarA');
    Jump('Disable_Radars');
    End();
RadarB:
    Log("RadarB disabled");
    CheckVariables(RadarBdisabled, PEDOT_Equal, 1, 'TheEndObjectives');
    SendUnrealEvent('RadarB', 'Deactivate');
    CheckVariables(radar_fail, PEDOT_Equal, 1, 'TheEndObjectives');
    SetFlags(RadarBdisabled, true);
    CheckVariables(RadarCdisabled, PEDOT_Equal, 1, 'three');
    SendPatternEvent('SamGenerics', 'SamGenericsObjective');
    Jump('Disable_Radars');
    End();
three:
    SendPatternEvent('HQcom', 'RadarC');
    Jump('Disable_Radars');
    End();
RadarC:
    Log("RadarC disabled");
    CheckVariables(RadarCdisabled, PEDOT_Equal, 1, 'TheEndObjectives');
    SendUnrealEvent('RadarC', 'Deactivate');
    CheckVariables(radar_fail, PEDOT_Equal, 1, 'TheEndObjectives');
    SetFlags(RadarCdisabled, true);
    CheckVariables(RadarBdisabled, PEDOT_Equal, 1, 'threeagain');
    SendPatternEvent('SamGenerics', 'SamGenericsObjective');
    Jump('Disable_Radars');
    End();
threeagain:
    SendPatternEvent('HQcom', 'RadarC');
    Jump('Disable_Radars');
    End();
RadarD:
    Log("RadarD disabled");
    CheckVariables(RadarDdisabled, PEDOT_Equal, 1, 'TheEndObjectives');
    SendUnrealEvent('RadarD', 'Deactivate');
    CheckVariables(radar_fail, PEDOT_Equal, 1, 'TheEndObjectives');
    SetFlags(RadarDdisabled, true);
    SendPatternEvent('HQcom', 'RadarD');
    Jump('Disable_Radars');
    End();
RadarE:
    Log("RadarE disabled");
    CheckVariables(RadarEdisabled, PEDOT_Equal, 1, 'TheEndObjectives');
    SendUnrealEvent('RadarE', 'Deactivate');
    CheckVariables(radar_fail, PEDOT_Equal, 1, 'TheEndObjectives');
    SetFlags(RadarEdisabled, true);
jump:
    Jump('Disable_Radars');
    End();
Radar_Failure:
    Log("speech if sam passes a radar");
    CheckVariables(radar_fail, PEDOT_Equal, 1, 'TheEndObjectives');
    RemoveObjectiveFromMission("OBJ_09_O_20", PSOS_Canceled);
    ChangeVariableValue(radar_fail, 1, PEDVMT_SetTo);
    SendPatternEvent('HQcom', 'Radar_Fail');
    End();
    Log("Pilots");
Save_Pilots:
    Log("check if both pilots safe");
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotAsafe, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotBsafe, PEDOT_Equal, 0, 'TheEndObjectives');
    SendPatternEvent('HQcom', 'Pilots_Saved');
    End();
PilotA:
    Log("pilot A is inside");
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotA_dead, PEDOT_Equal, 1, 'PilotAdead');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).PilotAsafe, 1, PEDVMT_SetTo);
    CheckVariables(first_pilotsafe_played, PEDOT_Equal, 1, 'Save_Pilots');
    ChangeVariableValue(first_pilotsafe_played, 1, PEDVMT_SetTo);
    SendPatternEvent('HQcom', 'First_Pilot_Saved');
    End();
PilotAdead:
    Log("");
    SendPatternEvent('Plane', 'Pilot_RemarkDeadA');
    End();
PilotB:
    Log("PIlot B is inside");
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotB_dead, PEDOT_Equal, 1, 'PilotBdead');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).PilotBsafe, 1, PEDVMT_SetTo);
    Log("PIlot B is safe");
    CheckVariables(first_pilotsafe_played, PEDOT_Equal, 1, 'Save_Pilots');
    ChangeVariableValue(first_pilotsafe_played, 1, PEDVMT_SetTo);
    Log("pilot safe played is true now");
    SendPatternEvent('HQcom', 'First_Pilot_Saved');
    Log("did we get here?");
    End();
PilotBdead:
    Log("if pilot b was killed in the process");
    SendPatternEvent('Plane', 'Pilot_RemarkDeadB');
    End();
PilotA_unsafe:
    Log("if the buggers drag pilot A back out...");
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotAsafe, PEDOT_Equal, 0, 'TheEndObjectives');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).PilotAsafe, 0, PEDVMT_SetTo);
    End();
PilotB_unsafe:
    Log("if the buggers drag pilot B back out...");
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotBsafe, PEDOT_Equal, 0, 'TheEndObjectives');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).PilotBsafe, 0, PEDVMT_SetTo);
    End();
TheEndObjectives:
    Log("where objectives are sent to end in the objective pattern");
    End();
PEDEnd:
    End();
}

