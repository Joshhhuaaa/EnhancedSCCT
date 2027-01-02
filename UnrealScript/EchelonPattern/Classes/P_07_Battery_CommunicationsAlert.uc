//=============================================================================
// P_07_Battery_CommunicationsAlert
//=============================================================================
class P_07_Battery_CommunicationsAlert extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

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
CommunicationsAlert:
    Log("");
    Log("BEFORE WAR");
CheckAlertLevel1BeforeWar:
    CheckAlertLevel(0, 'AlertLevel1BeforeWar');
    CheckVariables(V07_Battery(Level.VarObject).BaseOnRedAlert, PEDOT_Equal, 1, 'CheckAlertLevel1AfterWar');
    Sleep(1);
    Jump('CheckAlertLevel1BeforeWar');
CheckAlertLevel2BeforeWar:
    CheckAlertLevel(1, 'AlertLevel2BeforeWar');
    CheckVariables(V07_Battery(Level.VarObject).BaseOnRedAlert, PEDOT_Equal, 1, 'CheckAlertLevel2AfterWar');
    Sleep(1);
    Jump('CheckAlertLevel2BeforeWar');
CheckAlertLevel3BeforeWar:
    CheckAlertLevel(2, 'AlertLevel3BeforeWar');
    CheckVariables(V07_Battery(Level.VarObject).BaseOnRedAlert, PEDOT_Equal, 1, 'CheckAlertLevel3AfterWar');
    Sleep(1);
    Jump('CheckAlertLevel3BeforeWar');
CheckAlertLevelBaseBeforeWar:
    CheckAlertLevel(3, 'AlertLevelBaseBeforeWar');
    CheckVariables(V07_Battery(Level.VarObject).BaseOnRedAlert, PEDOT_Equal, 1, 'CheckAlertLevelBaseAfterWar');
    Sleep(1);
    Jump('CheckAlertLevelBaseBeforeWar');
AlertLevel1BeforeWar:
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0028", false, false);
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0001L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    Jump('CheckAlertLevel2BeforeWar');
AlertLevel2BeforeWar:
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0029", false, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "Note_0041L");
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0002L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_02Lam', 1, 0, , 0, false);
    EndConversation(false);
    Jump('CheckAlertLevel3BeforeWar');
AlertLevel3BeforeWar:
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0030", false, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "Note_0042L");
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0003L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    Jump('CheckAlertLevelBaseBeforeWar');
AlertLevelBaseBeforeWar:
    CheckVariables(V07_Battery(Level.VarObject).BIOSObjectiveComplete, PEDOT_Equal, 1, 'NextBefore');
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0031", false, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "Note_0043L");
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0009L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_04Lam', 1, 0, , 0, false);
    CheckVariables(V07_Battery(Level.VarObject).FoundLastLog, PEDOT_Equal, 1, 'AlertLevelBaseBeforeWarEnd');
    RemoveObjectiveFromMission("4", PSOS_Canceled);
AlertLevelBaseBeforeWarEnd:
    EndConversation(false);
    End();
NextBefore:
    CheckVariables(V07_Battery(Level.VarObject).MissileObjectiveComplete, PEDOT_Equal, 1, 'AllPrimariesCompleteBefore');
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0032", false, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "Note_0044L");
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0004L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_04Lam', 1, 0, , 0, false);
    CheckVariables(V07_Battery(Level.VarObject).FoundLastLog, PEDOT_Equal, 1, 'NextBeforeEnd');
    RemoveObjectiveFromMission("4", PSOS_Canceled);
NextBeforeEnd:
    EndConversation(false);
    End();
AllPrimariesCompleteBefore:
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0033", false, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "Note_0045L");
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0010L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_05Lam', 1, 0, , 0, false);
    CheckVariables(V07_Battery(Level.VarObject).FoundLastLog, PEDOT_Equal, 1, 'AllPrimariesCompleteBeforeEnd');
    RemoveObjectiveFromMission("4", PSOS_Canceled);
AllPrimariesCompleteBeforeEnd:
    EndConversation(false);
    End();
    Log("AFTER WAR");
CheckAlertLevel1AfterWar:
    Log("CheckAlertLevel1AfterWar");
    CheckAlertLevel(0, 'AlertLevel1AfterWar');
    Sleep(1);
    Jump('CheckAlertLevel1AfterWar');
CheckAlertLevel2AfterWar:
    CheckAlertLevel(1, 'AlertLevel2AfterWar');
    Sleep(1);
    Jump('CheckAlertLevel2AfterWar');
CheckAlertLevel3AfterWar:
    CheckAlertLevel(2, 'AlertLevel3AfterWar');
    Sleep(1);
    Jump('CheckAlertLevel3AfterWar');
CheckAlertLevelBaseAfterWar:
    CheckAlertLevel(3, 'AlertLevelBaseAfterWar');
    Sleep(1);
    Jump('CheckAlertLevelBaseAfterWar');
AlertLevel1AfterWar:
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0034", false, false);
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0005L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_06Lam', 1, 0, , 0, false);
    EndConversation(false);
    Jump('CheckAlertLevel2BeforeWar');
AlertLevel2AfterWar:
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0035", false, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "Note_0047L");
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0006L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_07Lam', 1, 0, , 0, false);
    EndConversation(false);
    Jump('CheckAlertLevel3BeforeWar');
AlertLevel3AfterWar:
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0036", false, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "Note_0048L");
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0007L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_08Lam', 1, 0, , 0, false);
    EndConversation(false);
    Jump('CheckAlertLevelBaseBeforeWar');
AlertLevelBaseAfterWar:
    CheckVariables(V07_Battery(Level.VarObject).BIOSObjectiveComplete, PEDOT_Equal, 1, 'NextAfter');
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0037", false, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "Note_0049L");
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0008L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_09Lam', 1, 0, , 0, false);
    CheckVariables(V07_Battery(Level.VarObject).FoundLastLog, PEDOT_Equal, 1, 'AlertLevelBaseAfterWarEnd');
    RemoveObjectiveFromMission("4", PSOS_Canceled);
AlertLevelBaseAfterWarEnd:
    EndConversation(false);
    End();
NextAfter:
    CheckVariables(V07_Battery(Level.VarObject).MissileObjectiveComplete, PEDOT_Equal, 1, 'AllPrimariesCompleteAfter');
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0038", false, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "Note_0050L");
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0011L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_09Lam', 1, 0, , 0, false);
    CheckVariables(V07_Battery(Level.VarObject).FoundLastLog, PEDOT_Equal, 1, 'NextAfterEnd');
    RemoveObjectiveFromMission("4", PSOS_Canceled);
NextAfterEnd:
    EndConversation(false);
    End();
AllPrimariesCompleteAfter:
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0039", false, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "Note_0051L");
    Speech(Localize("P_07_Battery_CommunicationsAlert", "Speech_0012L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_COM_07_030_10Lam', 1, 0, , 0, false);
    CheckVariables(V07_Battery(Level.VarObject).FoundLastLog, PEDOT_Equal, 1, 'AllPrimariesCompleteAfterEnd');
    RemoveObjectiveFromMission("4", PSOS_Canceled);
AllPrimariesCompleteAfterEnd:
    EndConversation(false);
    End();
    Log("UNUSED");
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0025", true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0026", true, false);
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_CommunicationsAlert", "POPUPMESSAGE_0027", true, false);
PEDEnd:
    End();
}

