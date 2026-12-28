//=============================================================================
// P_10_Bathhouse_Communications
//=============================================================================
class P_10_Bathhouse_Communications extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Com_SpyNotFoundMeetingStart_Played;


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

    strOutput = strOutput @ "Com_SpyNotFoundMeetingStart_Played =" @ Com_SpyNotFoundMeetingStart_Played $ "LINE_BREAK";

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
    Com_SpyNotFoundMeetingStart_Played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles all the HQ conversation for the Bathhouse");
Briefing_Lambert:
    Log("");
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0073L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_BRF_10_000_01Lam', 1, 0, , 0, false);
    End();
Briefing_Grimsdottir:
    Log("");
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0074L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_BRF_10_000_02Gri', 1, 0, , 0, false);
    End();
Briefing_Redding:
    Log("");
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0075L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_BRF_10_000_03Red', 1, 0, , 0, false);
    End();
Com_MeetingPartA:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0002L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_MeetingPartB:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0003L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0088L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_MeetingPartC:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0005L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0008L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_08Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Com_MeetingPartD:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0009L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_16Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0010L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_17Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Com_MeetingPartE:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0011L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_23Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0012L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SPC_10_030_24Fis', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "POPUPMESSAGE_0129", false, false);
    End();
Com_BathhouseInfiltration:
    Log("Lambert tells Sam not to kill civilians.");
    SendPatternEvent('P_10_Bathhouse_Objectives', 'OBJ_10_P_Infiltrate_Completed');
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_BathhouseInfiltration');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0001L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0013L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0014L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0015L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_BathhouseInfiltration:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0113L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_99Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_KillFirstCivilian:
    Log("Triggered when Sam kills the first civilian.");
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_KillFirstCivilian');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0016L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0017L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0018L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_07Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0019L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_08Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_KillFirstCivilian:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0114L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_98Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_KillSecondCivilian:
    Log("Triggered when Sam kills the second civilian.");
    SendPatternEvent('P_10_Bathhouse_Objectives', 'CancelOppAndSecObjectives');
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_KillSecondCivilian');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0020L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_09Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0021L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_KillSecondCivilian:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0115L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_97Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_DisplaceBodyguards:
    Log("Lambert tells Sam about the Displace bodyguards.");
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_DisplaceBodyguards');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0022L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_010_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0023L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_010_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0024L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_010_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0025L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_010_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_DisplaceBodyguards:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0116L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_010_99Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_ManagerOffice:
    Log("Lambert tells Sam to go to the manager's office.");
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "Note_0092L");
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_ManagerOffice');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0026L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0027L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_ManagerOffice:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0117L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_99Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_LockerRoom_OBJ10P10_NO:
    Log("Triggered if Sam gets to locker room before completing OBJ_10_P_10");
    CheckVariables(V10_Bathhouse(Level.VarObject).OBJ_10_P_10, PEDOT_Equal, 1, 'Com_LockerRoom_OBJ10P10_NO_End');
    CheckVariables(V10_Bathhouse(Level.VarObject).SamKiller, PEDOT_Equal, 1, 'Com_LockerRoom_OBJ10P10_NO_End');
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_LockerRoom_OBJ_10_P_10_NO');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0030L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0031L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0032L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Sum_LockerRoom_OBJ_10_P_10_NO:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0118L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_98Lam', 0, 0, , 0, false);
    EndConversation(false);
Com_LockerRoom_OBJ10P10_NO_End:
    End();
Com_PrivateBaths_OBJ10P10_NO:
    Log("Triggered if Sam approaches private baths before completing OBJ_10_P_10.");
    CheckVariables(V10_Bathhouse(Level.VarObject).OBJ_10_P_10, PEDOT_Equal, 1, 'Com_PrivateBaths_OBJ10P10_NO_End');
    CheckVariables(V10_Bathhouse(Level.VarObject).SamKiller, PEDOT_Equal, 1, 'Com_PrivateBaths_OBJ10P10_NO_End');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0033L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0034L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0035L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_08Lam', 1, 0, , 0, false);
    EndConversation(false);
Com_PrivateBaths_OBJ10P10_NO_End:
    End();
Com_PrivateBaths_SpiesNotFound:
    Log("Triggered if Sam approaches private baths before finding the two I-SDF guys");
    CheckVariables(Com_SpyNotFoundMeetingStart_Played, PEDOT_Equal, 1, 'Com_PrivateBaths_SpiesNotFound_End');
    CheckVariables(V10_Bathhouse(Level.VarObject).MeetingReady, PEDOT_Equal, 0, 'Com_PrivateBaths_SpiesNotFound_End');
    CheckVariables(V10_Bathhouse(Level.VarObject).ISDF_Located, PEDOT_Equal, 1, 'Com_PrivateBaths_SpiesNotFound_End');
    ChangeVariableValue(Com_SpyNotFoundMeetingStart_Played, 1, PEDVMT_SetTo);
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "Note_0094L");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0036L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_09Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0039L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_10Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0040L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_11Lam', 1, 0, , 0, false);
    EndConversation(false);
Com_PrivateBaths_SpiesNotFound_End:
    End();
Com_SpyingRoom:
    Log("Triggered if Sam finds the two I-SDF guys.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0041L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_12Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0042L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_13Fis', 0, 0, , 0, false);
    EndConversation(false);
    CheckVariables(V10_Bathhouse(Level.VarObject).OBJ_10_P_10, PEDOT_Equal, 1, 'Com_SpyingRoom_OBJ10P10_YES');
    CheckVariables(V10_Bathhouse(Level.VarObject).OBJ_10_P_10, PEDOT_Equal, 0, 'Com_SpyingRoom_OBJ10P10_NO');
Com_SpyingRoom_OBJ10P10_YES:
    Log("Continuous if Sam finds I-SDF guys after accessing owner's computer.");
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "Note_0095L");
    CheckVariables(V10_Bathhouse(Level.VarObject).SamKiller, PEDOT_Equal, 1, 'Sum_SpyingRoom_OBJ_10_P_10_YES_K');
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_SpyingRoom_OBJ_10_P_10_YES');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0043L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_14Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0046L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_15Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0047L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_16Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Sum_SpyingRoom_OBJ_10_P_10_YES:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0119L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_96Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_SpyingRoom_OBJ_10_P_10_YES_K:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0121L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_88Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_SpyingRoom_OBJ10P10_NO:
    Log("Continuous if Sam finds I-SDF guys before accessing owner's computer.");
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "Note_0128L");
    CheckVariables(V10_Bathhouse(Level.VarObject).SamKiller, PEDOT_Equal, 1, 'Sum_SpyingRoom_OBJ_10_P_10_NO_K');
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_SpyingRoom_OBJ_10_P_10_NO');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0048L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_21Lam', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0049L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_22Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0050L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_23Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Sum_SpyingRoom_OBJ_10_P_10_NO:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0120L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_95Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_SpyingRoom_OBJ_10_P_10_NO_K:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0122L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_87Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_HackOwnerComputer:
    Log("Triggered when Sam hacks the owner's computer.");
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "Note_0090L");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0053L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0054L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0055L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_03Gri', 1, 0, , 0, false);
    EndConversation(false);
    CheckVariables(V10_Bathhouse(Level.VarObject).ISDF_Located, PEDOT_Equal, 1, 'Com_HackOwnerComputerSpiesFound');
    CheckVariables(V10_Bathhouse(Level.VarObject).ISDF_Located, PEDOT_Equal, 0, 'Com_HackOwnerComputerSpiesNotFound');
Com_HackOwnerComputerSpiesFound:
    Log("Continuous if Sam has located the I-SDF guys.");
    CheckVariables(V10_Bathhouse(Level.VarObject).SamKiller, PEDOT_Equal, 1, 'Sum_HackOwnerCompSpiesFound_K');
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_HackOwnerCompSpiesFound');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0056L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0057L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0058L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "POPUPMESSAGE_0130", false, false);
    End();
Sum_HackOwnerCompSpiesFound:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0123L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_99Gri', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "POPUPMESSAGE_0131", false, false);
    End();
Sum_HackOwnerCompSpiesFound_K:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0124L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_89Gri', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "POPUPMESSAGE_0134", false, false);
    End();
Com_HackOwnerComputerSpiesNotFound:
    Log("Continuous if Sam has NOT located the I-SDF guys.");
    CheckVariables(V10_Bathhouse(Level.VarObject).SamKiller, PEDOT_Equal, 1, 'Sum_HackOwnerCompSpiesNotFound_K');
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_HackOwnerCompSpiesNotFound');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0059L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0060L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_08Gri', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0061L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_09Fis', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "POPUPMESSAGE_0135", false, false);
    End();
Sum_HackOwnerCompSpiesNotFound:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0125L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_98Gri', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "POPUPMESSAGE_0136", false, false);
    End();
Sum_HackOwnerCompSpiesNotFound_K:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0126L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_88Gri', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "POPUPMESSAGE_0137", false, false);
    End();
Com_HackShetlandLaptop:
    Log("Triggered when Sam hacks Shetland's computer.");
    CheckVariables(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, PEDOT_Equal, 1, 'Sum_HackShetlandLaptop');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0062L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_110_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0063L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_110_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0064L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_110_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0067L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_110_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0068L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_110_05Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
Sum_HackShetlandLaptop:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0127L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_110_99Gri', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_TapPhoneLines:
    Log("Triggered when the map starts.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0069L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_200_01Red', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0070L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_200_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0071L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_200_03Red', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0072L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_200_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "POPUPMESSAGE_0132", false, false);
    End();
Com_TapPhoneLineA:
    Log("Triggered when Sam taps the first phone line.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0076L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_200_05Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
Com_TapPhoneLineB:
    Log("Triggered when Sam taps the second phone line.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0078L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_200_06Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
Com_TapPhoneLineC:
    Log("Triggered when Sam taps the last phone line.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0080L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_200_07Red', 1, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0081L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_200_08Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Com_Alarm01:
    Log("Triggered when Sam triggers the first alarm.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0082L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_030_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Com_Alarm02:
    Log("Triggered when Sam triggers the second alarm.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0084L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_030_02Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Com_Alarm03:
    Log("Triggered when Sam triggers the third alarm.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0085L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_030_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Com_BaseAlert:
    Log("Triggered when Sam triggers the base alert.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0086L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_030_04Lam', 1, 0, , 0, false);
    EndConversation(false);
    SendPatternEvent('P_10_Bathhouse_Objectives', 'CancelOppAndSecObjectives');
    End();
Com_BombWarning:
    Log("Triggered when Sam enters the furnace B room.");
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "Note_0093L");
    SendPatternEvent('P_10_Bathhouse_Objectives', 'AddPrimaryObjective_OBJ_10_P_50');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_Communications", "Speech_0087L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_030_71Lam', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_Communications", "POPUPMESSAGE_0133", false, false);
    End();
PEDEnd:
    End();
}

