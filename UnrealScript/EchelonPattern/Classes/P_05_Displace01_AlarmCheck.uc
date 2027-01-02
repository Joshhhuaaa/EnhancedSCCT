//=============================================================================
// P_05_Displace01_AlarmCheck
//=============================================================================
class P_05_Displace01_AlarmCheck extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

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
        if (P.name == 'ELambert0')
            Members[1] = P.controller;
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
    Log("Manages all alarm level comms by Lambert.");
CheckAlertLevel1:
    Log("");
    CheckAlertLevel(0, 'CommAlertLevel1');
    Sleep(3);
    Jump('CheckAlertLevel1');
CheckAlertLevel2:
    Log("");
    CheckAlertLevel(1, 'CommAlertLevel2');
    Sleep(3);
    Jump('CheckAlertLevel2');
CheckAlertLevel3:
    Log("");
    CheckAlertLevel(2, 'CommAlertLevel3');
    Sleep(3);
    Jump('CheckAlertLevel3');
CheckAlertBase:
    Log("");
    CheckAlertLevel(3, 'CommAlertBase');
    Sleep(3);
    Jump('CheckAlertBase');
    End();
CommAlertLevel1:
    Log("");
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_AlarmCheck", "POPUPMESSAGE_0008", false, false);
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
COM_05_020_01:
    Speech(Localize("P_05_Displace01_AlarmCheck", "Speech_0001L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_020_01Lam', 1, 0, , 0, true);
    EndConversation(false);
    Jump('CheckAlertLevel2');
    End();
CommAlertLevel2:
    Log("");
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_AlarmCheck", "POPUPMESSAGE_0009", false, false);
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_AlarmCheck", "Note_0012L");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
COM_05_020_02:
    Speech(Localize("P_05_Displace01_AlarmCheck", "Speech_0002L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_020_02Lam', 1, 0, , 0, true);
    EndConversation(false);
    Jump('CheckAlertLevel3');
    End();
CommAlertLevel3:
    Log("");
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_AlarmCheck", "POPUPMESSAGE_0010", false, false);
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_AlarmCheck", "Note_0013L");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
COM_05_020_03:
    Speech(Localize("P_05_Displace01_AlarmCheck", "Speech_0003L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_020_03Lam', 1, 0, , 0, true);
    EndConversation(false);
    Jump('CheckAlertBase');
    End();
CommAlertBase:
    Log("");
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_AlarmCheck", "POPUPMESSAGE_0011", false, false);
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_AlarmCheck", "Note_0014L");
    SendPatternEvent('Obj', 'OppObjCancel');
    MultipleCheck(2, 2, 2, 2, 1, 1, 1, 1, V05_Displace01(Level.VarObject).MainServerAccessed, V05_Displace01(Level.VarObject).MilanCPUAccessed, V05_Displace01(Level.VarObject).PenthouseSecObjComplete, V05_Displace01(Level.VarObject).ServAlgoRetrieved, 1, 1, 1, 1, 'CommAlertBasePrimairiesComplete');
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
COM_05_020_04:
    Speech(Localize("P_05_Displace01_AlarmCheck", "Speech_0006L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_020_04Lam', 1, 0, , 0, true);
    EndConversation(false);
    Jump('CancelObj');
    End();
CommAlertBasePrimairiesComplete:
    Log("");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
COM_05_020_05:
    Speech(Localize("P_05_Displace01_AlarmCheck", "Speech_0007L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_020_05Lam', 1, 0, , 0, true);
    EndConversation(false);
    Jump('CancelObj');
    End();
CancelObj:
    Log("Cancels sec/opp/bon obj if not completed");
OppObjCheck:
    CheckVariables(V05_Displace01(Level.VarObject).OppOBJComplete, PEDOT_Equal, 1, 'SecObjCheck');
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_AlarmCheck", "Objective_0017", "OBJ_05_O_10", PSOT_Opportunity, 10, PSOT_Objective_Everyone, 0, 0, "Objective_0018");
    RemoveObjectiveFromMission("OBJ_05_O_10", PSOS_Canceled);
SecObjCheck:
    CheckVariables(V05_Displace01(Level.VarObject).SecObjComplete, PEDOT_Equal, 1, 'SecOppObjRemoved');
    AddObjectiveToMission("Localization\\P_05_Displace01", "P_05_Displace01_AlarmCheck", "Objective_0015", "OBJ_05_S_10", PSOT_Secondary, 15, PSOT_Objective_Everyone, 0, 0, "Objective_0016");
    RemoveObjectiveFromMission("OBJ_05_S_10", PSOS_Canceled);
SecOppObjRemoved:
    End();
PEDEnd:
    End();
}

