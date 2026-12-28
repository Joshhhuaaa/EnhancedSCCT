//=============================================================================
// P_04_Penthouse_Objectives
//=============================================================================
class P_04_Penthouse_Objectives extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Bump_already_called;
var int opp2_cancelled;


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

    strOutput = strOutput @ "Bump_already_called =" @ Bump_already_called $ "LINE_BREAK";
    strOutput = strOutput @ "opp2_cancelled =" @ opp2_cancelled $ "LINE_BREAK";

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
    Bump_already_called = 0;
    opp2_cancelled = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with all the map objectives");
    Log("All primary objectives");
    Log("»»»»»»»»»»»»»»»»»»»» These labels deal with Primary Objective 1 ««««««««««««««««««««");
    Log("This label is launched at the beggining of the map");
PO1:
    Log("ACCESS ZHERKEZHI'S SERVER");
    Log("desactivation des interactions d'extraction / des vents de l'ascenseur de la penthouse");
    SendUnrealEvent('EVolume_Primary_Extraction');
    SendUnrealEvent('Event1', 'Interaction_DeActivate');
    SendUnrealEvent('Event2', 'Interaction_DeActivate');
    SendUnrealEvent('Event3', 'Interaction_DeActivate');
    SendUnrealEvent('Event4', 'Interaction_DeActivate');
    SendUnrealEvent('ECustomObjectiveInteraction_Outputs', 'Interaction_DeActivate');
    Log("Lancement des loops *Sam is a killer*");
    SendPatternEvent('SIAK', 'loop');
    Log("Lancement des anims de wait");
    SendPatternEvent('Anim_NG_Wait', 'Anim_David');
    Log("Lancement des POPUPS");
    SendPatternEvent('POPUPS', 'Start');
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0046", "ZipLine", PSOT_Primary, 75, PSOT_Objective_Everyone, 0, 9, "Objective_0047");
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0004", "PO1_OK", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 8, "Objective_0025");
    SendPatternEvent('Lamb', 'Intro');
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0039L");
    Log("******************* Beacon in the Panic room is hidden *****************");
    ChangeObjectiveBeaconStatus("PanicRoom", false, , "", false);
    Log("******************** All the switches are disabled when you enter the Server Room *******************************");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    Jump('BP01');
    End();
    Log("This label is launched from the Zipline");
PO0_OK:
    Log("Primary Objective 0 completed");
    RemoveObjectiveFromMission("ZipLine", PSOS_Completed);
    End();
    Log("This label is launched from the computer of the Panic Room");
PO1_OK:
    Log("Primary Objective 1 completed");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).PO1_done, 1, PEDVMT_SetTo);
    SendPatternEvent('Lamb', 'Dvorak');
    RemoveObjectiveFromMission("PO1_OK", PSOS_Completed);
    Log("**** opens the access to the roof ****");
    SendUnrealEvent('door_roof', 'ToggleUse');
    Log("**** the volume that sends the information about the¸Mag Lock door  is disabled ****");
    SendUnrealEvent('lasers');
    SendPatternEvent('Lamb', 'WD_PO1');
    Jump('PO3');
    End();
    Log("»»»»»»»»»»»»»»»»»»»» These labels deal with Primary Objective 2 ««««««««««««««««««««");
    Log("This label is launched when Sam has reached the penthouse");
PO2:
    Log("INTERROGATE ONE OF THE MERCS TO FIND OUT WHO THEY WORK FOR");
    Log("**** communication from Lambert ****");
    SendPatternEvent('Lamb', 'Mercs');
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0003", "PO2_OK", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 5, "Objective_0026");
    ChangeObjectiveBeaconStatus("Displace", false, , "", false);
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "POPUPMESSAGE_0053", false, false);
    End();
    Log("This Label is launched at the end of the interrogation");
PO2_OK:
    Log("Primary Objective 2 completed");
    RemoveObjectiveFromMission("PO2_OK", PSOS_Completed);
    Log("**** the first interrogation is a success *****");
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0021L");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).PO2done, 1, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).BP01_OK, PEDOT_Equal, 0, 'com1');
    CheckVariables(V04_Penthouse(Level.VarObject).PO4, PEDOT_Equal, 0, 'com1');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Primaries_done, 1, PEDVMT_SetTo);
    SendUnrealEvent('EVolume_Primary_Extraction');
    SendPatternEvent('popups', 'extraction');
com1:
    Log("**** communication from Lambert ****");
    SendPatternEvent('Lamb', 'WD_PO2');
    Log("**** the secondary objective is sent ****");
    Jump('SO1');
    End();
PO2_OK_SB:
    Log("Primary Objective 2 completed, in the server building");
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 0, 'PO2_OK');
    End();
Door_Code:
    Log("****************** Door Code found ****************");
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0045L");
    End();
    Log("»»»»»»»»»»»»»»»»»»»» These Labels deal with Primary Objective 3 ««««««««««««««««««««");
    Log("This Label is launched by the computer of the Panic Room ");
PO3:
    Log("FIND DVORAK");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).PO3, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0005", "PO3_OK", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 7, "Objective_0027");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "POPUPMESSAGE_0054", false, false);
    CheckVariables(V04_Penthouse(Level.VarObject).Help1, PEDOT_Equal, 0, 'end');
    ChangeObjectiveBeaconStatus("Find_Dvorak", true, , "", false);
    End();
    Log("This label is launched when Sam has reached the Server Room");
PO3_OK:
    Log("Primary Objective 3 completed");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).PO3, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("PO3_OK", PSOS_Completed);
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0040L");
    End();
    Log("»»»»»»»»»»»»»»»»»»»» These Labels deal with Primary Objective 4 ««««««««««««««««««««");
    Log("This label is called when Sam has reached the Server Room");
PO4:
    Log("RETRIEVE DVORAK'S OUTPUTS");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).retrieve_Outputs, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0006", "PO4_OK", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 6, "Objective_0028");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "POPUPMESSAGE_0055", false, false);
    End();
    Log("this label is launched when the Dvorak Gameplay has been completed by the player");
PO4_OK:
    Log("Primary Objective 4 completed");
    SendUnrealEvent('disappear');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).retrieve_Outputs, 0, PEDVMT_SetTo);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).PO4, 1, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 0, 'PO4_OK_Suite');
    CheckVariables(V04_Penthouse(Level.VarObject).BP01_OK, PEDOT_Equal, 0, 'PO4_OK_Suite');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Primaries_done, 1, PEDVMT_SetTo);
    SendUnrealEvent('EVolume_Primary_Extraction');
    SendPatternEvent('popups', 'extraction');
PO4_OK_Suite:
    RemoveObjectiveFromMission("PO4_OK", PSOS_Completed);
    SendPatternEvent('Lamb', 'Extraction');
    End();
    Log("Bump Primary Objective");
    Log("This pattern deals with the bump primary objective received from the bank");
BP01:
    Log("RETRIEVE BANK TRANSACTION RECORDS");
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g03SndObjDone, PEDOT_Equal, 1, 'NOBump');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BP01_OK, 0, PEDVMT_SetTo);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BP01, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0011", "BP01_OK", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 4, "Objective_0029");
    End();
NOBump:
    Log("********************** There is no bump *******************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BP01_OK, 1, PEDVMT_SetTo);
    End();
    Log("This label is launched by the computer situated at Zherkezhi's room");
BP01_OK:
    Log("Bump Primary completed");
    CheckVariables(V04_Penthouse(Level.VarObject).BP01, PEDOT_Equal, 0, 'end');
    CheckVariables(Bump_already_called, PEDOT_Equal, 1, 'end');
    ChangeVariableValue(Bump_already_called, 1, PEDVMT_SetTo);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BP01_OK, 1, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 0, 'com2');
    CheckVariables(V04_Penthouse(Level.VarObject).PO4, PEDOT_Equal, 0, 'com2');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Primaries_done, 1, PEDVMT_SetTo);
    Log("***************** Primary Extraction Available *************");
    SendUnrealEvent('EVolume_Primary_Extraction');
    SendPatternEvent('popups', 'extraction');
com2:
    Log("**** lambert communication ****");
    SendPatternEvent('Lamb', 'WD_BP01');
    RemoveObjectiveFromMission("BP01_OK", PSOS_Completed);
    End();
    Log("All Extraction Objectives");
    Log("after having accomplished primary objectives Sam has to accomplish Primary extraction or Fallback objective");
PEorFO:
    Log("This Label is launched when all the primary objectives have been completed");
    Log("»»»»»»»»»»»»»»»»»»»» These labels deal with Primary Extraction ««««««««««««««««««««");
PE1:
    Log("Primary Extraction Go back to the elevator ");
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0007", "PE1_OK", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0030");
    End();
PE1_OK:
    Log("Check avant de terminer la mission");
    CheckAlertLevel(3, 'FO_OK');
PE1_OK_bis:
    RemoveObjectiveFromMission("PE1_OK", PSOS_Completed);
    Log("********************* La map est finie ! ****************************");
    EndMission(true, 0);
    End();
    Log("»»»»»»»»»»»»»»»»»»»» These labels deal with FallBack Objectives ««««««««««««««««««««");
    Log("This Label is launched when all the primary objective have been completed");
FO_OK:
    Log("Mission Complete");
    FadeToBlack(false);
    RemoveObjectiveFromMission("PE1_Ok", PSOS_Completed);
    EndMission(true, 0);
    End();
    Log("These labels are used when Base Alert is activated, cad after 3 alarms");
BA_ON:
    Log("Base Alert is ON");
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0051L");
    SendPatternEvent('SNM', 'BaseAlert');
    Log("**** all non primary objectives are cancelled ****");
check_plans:
    CheckVariables(V04_Penthouse(Level.VarObject).Help1, PEDOT_Equal, 1, 'check_cameras');
    RemoveObjectiveFromMission("OPP1_ON", PSOS_Canceled);
check_cameras:
    CheckVariables(V04_Penthouse(Level.VarObject).Help2, PEDOT_Equal, 1, 'check_nedich');
    RemoveObjectiveFromMission("OPP2_ON", PSOS_Canceled);
check_nedich:
    CheckVariables(V04_Penthouse(Level.VarObject).SO1_ok, PEDOT_Equal, 1, 'PE1');
    ChangeVariableValue(VGame(EchelonGameInfo(Level.Game).VarObject).g04SndObjDone, 0, PEDVMT_SetTo);
    RemoveObjectiveFromMission("SO1_OK", PSOS_Canceled);
    End();
    Log("All Opportunity objectives");
    Log("»»»»»»»»»»»»»»»»»»»» These label deal with Opportunity Objective 1 ««««««««««««««««««««");
    Log("This Label is launched when Sam is on the zipline");
Opp1_OK:
    Log("FIND ARCHITECTURAL PLANS");
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0001", "OPP1_ON", PSOT_Bonus, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0032");
    Log("**** communication from Lambert ****");
    SendPatternEvent('Lamb', 'WD_OP1');
    RemoveObjectiveFromMission("OPP1_ON", PSOS_Completed);
    Log("**** help 1 activated (used to find the panic room easier) ****");
    CheckVariables(V04_Penthouse(Level.VarObject).Help1, PEDOT_Equal, 1, 'end');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Help1, 1, PEDVMT_SetTo);
    ChangeObjectiveBeaconStatus("", false, , "Panic Room", true);
    ChangeObjectiveBeaconStatus("", false, , "RoofTop", true);
    ChangeObjectiveBeaconStatus("", false, , "Old Building", true);
    ChangeObjectiveBeaconStatus("", false, , "Dvorak Server", true);
check_2:
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 0, 'beacon_PO2');
Check_Z:
    CheckVariables(V04_Penthouse(Level.VarObject).PO1_done, PEDOT_Equal, 1, 'beacon_PO1');
    ChangeObjectiveBeaconStatus("Find_Dvorak", false, , "", false);
check_3:
    CheckVariables(V04_Penthouse(Level.VarObject).PO3, PEDOT_Equal, 0, 'beacon_PO3');
check_4:
    CheckVariables(V04_Penthouse(Level.VarObject).PO4, PEDOT_Equal, 0, 'beacon_PO4');
    End();
beacon_PO1:
    Log("");
    ChangeObjectiveBeaconStatus("PanicRoom", true, , "", false);
    Jump('check_3');
beacon_PO2:
    Log("");
    ChangeObjectiveBeaconStatus("Displace", true, , "", false);
    Jump('Check_Z');
beacon_PO3:
    Log("");
    ChangeObjectiveBeaconStatus("Find_Dvorak", true, , "", false);
    Jump('check_4');
beacon_PO4:
    Log("");
    ChangeObjectiveBeaconStatus("PanicRoom", true, , "", false);
    End();
    Log("»»»»»»»»»»»»»»»»»»»» These labels deal with Opportunity Objective 2 ««««««««««««««««««««");
    Log("This label is launched when Sam sees his first camera (in the fire escape or in the main floor)");
Opp2:
    Log("TAP EACH OF THE PENTHOUSE'S CAMERAS");
    CheckAlertLevel(3, 'end');
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'end');
    Log("**** communication from Lambert ****");
    SendPatternEvent('Lamb', 'IRCams');
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0002", "OPP2_ON", PSOT_Opportunity, 10, PSOT_Objective_Everyone, 0, 0, "Objective_0033");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "POPUPMESSAGE_0057", false, false);
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0041L");
    SendUnrealEvent('EVolume_IRcams');
    End();
    Log("This label is launched when Sam destroyes a camera");
Opp2_Canceled:
    Log("******************* Cameras objective is cancelled ****************");
    CheckVariables(opp2_cancelled, PEDOT_Equal, 1, 'end');
    ChangeVariableValue(opp2_cancelled, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OPP2_ON", PSOS_Canceled);
    SendUnrealEvent('CameraA', 'Interaction_DeActivate');
    SendUnrealEvent('CameraB', 'Interaction_DeActivate');
    SendUnrealEvent('CameraC', 'Interaction_DeActivate');
    SendUnrealEvent('CameraD', 'Interaction_DeActivate');
    SendUnrealEvent('CameraE', 'Interaction_DeActivate');
    SendUnrealEvent('CameraF', 'Interaction_DeActivate');
    SendPatternEvent('Lamb', 'IRcams_failed');
    End();
    Log("This Label is used when Sam has taped his last camera");
OPP2_OK:
    Log("Opportunity Objective 2 completed");
    SendPatternEvent('Lamb', 'WD_OP2');
    RemoveObjectiveFromMission("OPP2_ON", PSOS_Completed);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Help2, 1, PEDVMT_SetTo);
    End();
    Log("These labels are launched everytime a bug is planted on 1 of the 6 cameras of the penthouse");
BugA:
    Log("Camera of the fire escape is taped");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BugA, 1, PEDVMT_SetTo);
    Log("**** each time a camera is taped, the pattern will check if all the cameras have been taped ****");
    Jump('Bugs_Check');
    End();
BugB:
    Log("Camera of the terrasse is taped");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BugB, 1, PEDVMT_SetTo);
    Jump('Bugs_Check');
    End();
BugC:
    Log("Camera of the elevator is taped");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BugC, 1, PEDVMT_SetTo);
    Jump('Bugs_Check');
    End();
BugD:
    Log("Camera of the living room is taped");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BugD, 1, PEDVMT_SetTo);
    Jump('Bugs_Check');
    End();
BugE:
    Log("Camera of Zherkezhi's room is taped");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BugE, 1, PEDVMT_SetTo);
    Jump('Bugs_Check');
BugF:
    Log("Camera of the panic room is taped");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BugF, 1, PEDVMT_SetTo);
    Jump('Bugs_Check');
    End();
    Log("This Label is used evertime a bug is planted on a camera to check if opportunity objective 2 is complete or not. ");
Bugs_Check:
    Log("Check begins");
    SendPatternEvent('CR', 'CompteARebours');
    CheckVariables(V04_Penthouse(Level.VarObject).BugA, PEDOT_Equal, 1, 'bugs_check1');
    End();
bugs_check1:
    CheckFlags(V04_Penthouse(Level.VarObject).BugB, true, 'bugs_check2');
    End();
bugs_check2:
    CheckFlags(V04_Penthouse(Level.VarObject).BugC, true, 'bugs_check3');
    End();
bugs_check3:
    CheckFlags(V04_Penthouse(Level.VarObject).BugD, true, 'bugs_check4');
    End();
bugs_check4:
    CheckFlags(V04_Penthouse(Level.VarObject).BugE, true, 'bugs_check5');
    End();
bugs_check5:
    CheckFlags(V04_Penthouse(Level.VarObject).BugF, true, 'endcheck');
    End();
endcheck:
    Jump('OPP2_OK');
    End();
    Log("This label deals with the Secondary Objective");
    Log("This label is loaded when Sam has accomplished Primary Objective 2 (interrogate any guard or find the info on the filling cabinet in the server building)");
SO1:
    Log("DISCOVER WHO IS IN CHARGE OF THE ZHERKEZHI PROTECTION DETAIL");
    CheckAlertLevel(3, 'end');
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'end');
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0008", "SO1_OK", PSOT_Secondary, 15, PSOT_Objective_Everyone, 0, 0, "Objective_0034");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "POPUPMESSAGE_0058", false, false);
    End();
    Log("This label is launched after having interrogate one of the 2 guards that has the info (the first in the living room, the other in the greenhouse) ");
SO1_OK:
    Log("Secondary Objective completed");
    ChangeVariableValue(VGame(EchelonGameInfo(Level.Game).VarObject).g04SndObjDone, 1, PEDVMT_SetTo);
    CheckAlertLevel(3, 'end');
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0022L");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).SO1_ok, 1, PEDVMT_SetTo);
    SendPatternEvent('Lamb', 'WD_SO1');
    RemoveObjectiveFromMission("SO1_OK", PSOS_Completed);
end:
    End();
Added_Objectives:
    Log("");
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0035", "ZipLine", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0036");
    AddObjectiveToMission("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Objective_0037", "Top", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0038");
Added_Notes:
    Log("");
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0042L");
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0048L");
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0043L");
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Objectives", "Note_0044L");
    End();
PEDEnd:
    End();
}

