//=============================================================================
// P_02_Seoulthree_goals_activ
//=============================================================================
class P_02_Seoulthree_goals_activ extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Machine.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int colonel_obj_given;
var int opp_obj_given;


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

    strOutput = strOutput @ "colonel_obj_given =" @ colonel_obj_given $ "LINE_BREAK";
    strOutput = strOutput @ "opp_obj_given =" @ opp_obj_given $ "LINE_BREAK";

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
        if (A.name == 'EGameplayObject3')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    colonel_obj_given = 0;
    opp_obj_given = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
firstobjective:
    Log("First objective when we start in the map.");
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0001", "1", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 1, "Objective_0013");
    PopUpMessage("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "POPUPMESSAGE_0042", false, false);
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0036L");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0037L");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0038L");
    End();
secondobjective:
    Log("When we found out Jong is not in the hotel, we get another objective to find an officer to let us know where to find Jong");
    CheckVariables(V02_seoulthree(Level.VarObject).interro_jong, PEDOT_Equal, 0, 'nointerrofake_j');
    SendUnrealEvent('reupdate_goals');
    ChangeVariableValue(V02_seoulthree(Level.VarObject).fakejdead_nomatter, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("1", PSOS_Completed);
    // Joshua - Opportunity objectives were worth 0%, capping the rating at 90%
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0002", "2", PSOT_Opportunity, 5, PSOT_Objective_Everyone, 0, 2, "Objective_0014");
    ChangeVariableValue(colonel_obj_given, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0040", "666", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0041");
    PopUpMessage("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "POPUPMESSAGE_0043", false, false);
    End();
nointerrofake_j:
    Log("when we didn't interrogate Fake jong, we cancel the goal instead of completing it.");
    ChangeVariableValue(V02_seoulthree(Level.VarObject).fakejdead_nomatter, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("1", PSOS_Canceled);
    // Joshua - Opportunity objectives were worth 0%, capping the rating at 90%
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0050", "2", PSOT_Opportunity, 5, PSOT_Objective_Everyone, 0, 2, "Objective_0051");
    ChangeVariableValue(colonel_obj_given, 1, PEDVMT_SetTo);
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0052", "666", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 0, "Objective_0053");
    PopUpMessage("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "POPUPMESSAGE_0054", false, false);
    End();
fifthobjective:
    Log("When we see the plane getting shot, Lambert gives the goal to destroy the tanks.");
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0006", "5", PSOT_Primary, 90, PSOT_Objective_Everyone, 0, 6, "Objective_0017");
    PopUpMessage("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "POPUPMESSAGE_0044", false, false);
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0039L");
    End();
deleteofficer:
    Log("If we don't interrogate the officer in the back alley, we remove the objective.");
    CheckVariables(colonel_obj_given, PEDOT_Equal, 1, 'check_if_interro_col');
    // Joshua - Opportunity objectives were worth 0%, capping the rating at 90%
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0055", "2", PSOT_Opportunity, 5, PSOT_Objective_Everyone, 0, 2, "Objective_0056");
check_if_interro_col:
    Log("We check if we interrogated the officer");
    CheckVariables(V02_seoulthree(Level.VarObject).interro_officer, PEDOT_Equal, 1, 'interro_officer_ok');
    RemoveObjectiveFromMission("2", PSOS_Canceled);
    End();
interro_officer_ok:
    Log("When we interrogated the officer");
    RemoveObjectiveFromMission("2", PSOS_Completed);
    End();
tanksdestroyed:
    Log("After destroying the tank, we still have to find Jong( from secondary objective to primary )");
    RemoveObjectiveFromMission("5", PSOS_Completed);
    End();
jongcyber_obj:
    Log("After Sam's speech, we know Jong is in the cyber café and we have to get him.");
    RemoveObjectiveFromMission("666", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0008", "7", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 8, "Objective_0018");
    PopUpMessage("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "POPUPMESSAGE_0045", false, false);
    End();
foundjong:
    Log("When we found Jong and knocked him out, we get the goal to take him to extraction.");
    RemoveObjectiveFromMission("7", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0009", "8", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 9, "Objective_0019");
    PopUpMessage("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "POPUPMESSAGE_0046", false, false);
    End();
jongextraction:
    Log("When we bring Jong to the truck");
    RemoveObjectiveFromMission("8", PSOS_Completed);
    End();
complete_alljong_obj:
    Log("Since we took Jong to the truck before destroying the tanks, we complete all the objectives regarding Jong");
    RemoveObjectiveFromMission("666", PSOS_Completed);
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0057", "7", PSOT_Primary, 0, PSOT_Objective_Everyone, 0, 8, "Objective_0058");
    RemoveObjectiveFromMission("7", PSOS_Completed);
    End();
bonus_obj_note:
    Log("We give the boat objective and a note to the players");
    SendUnrealEvent('lambert_boat_speech');
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0021L");
    // Joshua - Opportunity objectives were worth 0%, capping the rating at 90%
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0022", "9", PSOT_Opportunity, 5, PSOT_Objective_Everyone, 0, 4, "Objective_0023");
    ChangeVariableValue(opp_obj_given, 1, PEDVMT_SetTo);
    End();
oppobjcompleted:
    Log("When we destroy Jong's boat.");
    ChangeVariableValue(V02_seoulthree(Level.VarObject).jong_boat_disabled, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_Machine.Stop_Sfx_MachineIndus_Idle_8', SLOT_SFX);
    CheckVariables(V02_seoulthree(Level.VarObject).jong_volume_go_deact, PEDOT_Equal, 1, 'check_vol_deact_already');
    SendUnrealEvent('jong_boat_gameover');
check_vol_deact_already:
    Log("We skip the deactivation of Jong's game over volume with this label. ( we always see this label )");
    CheckVariables(opp_obj_given, PEDOT_Equal, 0, 'oppobj_notgiven');
    RemoveObjectiveFromMission("9", PSOS_Completed);
    End();
oppobj_notgiven:
    Log("When we didn't have the objective to destroy the boat but we do it anyway");
    // Joshua - Opportunity objectives were worth 0%, capping the rating at 90%
    AddObjectiveToMission("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Objective_0010", "9", PSOT_Opportunity, 5, PSOT_Objective_Everyone, 0, 4, "Objective_0020");
    RemoveObjectiveFromMission("9", PSOS_Completed);
    End();
backdoorcode:
    Log("When we trigger the computer in the hotel, we get the code for the back door. ( computer only accessible once the power has been put back )              7649");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0012L");
    SendUnrealEvent('EKeyPad0', 'event_ShowCode');
    End();
ventway:
    Log("We set the variable protect_jong to VENT(1)");
    ChangeVariableValue(V02_seoulthree(Level.VarObject).Protect_jong, 1, PEDVMT_SetTo);
    End();
jongcanescape:
    Log("We put a variable so that Jong can escape( to prevent Jong escaping when we don't want him to )");
    ChangeVariableValue(V02_seoulthree(Level.VarObject).Jong_can_escape, 1, PEDVMT_SetTo);
    End();
turretdeactiv:
    Log("When we deactivate the turret, we set a flag.");
    ChangeVariableValue(V02_seoulthree(Level.VarObject).turret_disable, 1, PEDVMT_SetTo);
    End();
addedtexttempo:
    Log("not called for now, just for translation");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0025L");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0027L");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0029L");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0030L");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0031L");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0034L");
    End();
newtexttoadd:
    Log("No used yet");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0047L");
    AddNote("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "Note_0048L");
    PopUpMessage("Localization\\P_02_seoulthree", "P_02_Seoulthree_goals_activ", "POPUPMESSAGE_0049", false, false);
    End();
PEDEnd:
    End();
}

