//=============================================================================
// P_05_Displace01_Lambert
//=============================================================================
class P_05_Displace01_Lambert extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Mover.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            EventJump('NoKill');
            break;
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
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ELambert0')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'Mover11')
            SoundActors[0] = A;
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
    Log("This pattern manages all comunications coming from HQ.");
GrimmLaptopRetreiveComm:
    Log("Triggered when the exec and the NYC Civ leave the meeting room. ");
    CheckVariables(V05_Displace01(Level.VarObject).LaptopInHand, PEDOT_Equal, 0, 'NoLaptop');
    SendPatternEvent('OfficeEvents', 'GotoWindow');
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_Equal, 1, 'NoLaptop');
    PopUpMessage("Localization\\P_05_Displace01", "P_05_Displace01_Lambert", "POPUPMESSAGE_0081", false, false);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Lambert", "Speech_0089L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_99Gri', 1, -1, , , , , 1, , , , , true, false);
COM_05_110_01:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0017L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_01Gri', 1, 0, , 0, false);
COM_05_110_02:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0018L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_02Fis', 0, 0, , 0, false);
COM_05_110_03:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0019L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_03Gri', 1, 0, , 0, false);
COM_05_110_04:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0020L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_04Fis', 0, 0, , 0, false);
    EndConversation(false);
NoLaptop:
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_Lambert", "Note_0069L");
    End();
ECWindowReddingComm:
    Log("Triggered when Sam first sees the electrochromic windows");
    CheckVariables(V05_Displace01(Level.VarObject).LobbyWindowCnv, PEDOT_Equal, 1, 'ECwindowSeen');
    CheckVariables(V05_Displace01(Level.VarObject).ECWindowIntro, PEDOT_Equal, 1, 'ECwindowSeen');
    Sleep(2);
    CheckAlertLevel(3, 'BAECWindowReddingComm');
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_Lambert", "Note_0082L");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Lambert", "Speech_0090L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_200_99Red', 1, -1, , , , , 1, , , , , true, false);
    ChangeVariableValue(V05_Displace01(Level.VarObject).ECWindowIntro, 1, PEDVMT_SetTo);
COM_05_200_01:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0021L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_200_01Red', 1, 0, , 0, false);
COM_05_200_02:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0022L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_200_02Fis', 0, 0, , 0, false);
COM_05_200_03:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0023L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_200_03Red', 1, 0, , 0, false);
COM_05_200_04:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0024L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_200_04Fis', 0, 0, , 0, false);
COM_05_200_05:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0025L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_200_05Red', 1, 0, , 0, false);
COM_05_200_06:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0026L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_200_06Fis', 0, 0, , 0, false);
    EndConversation(false);
ECwindowSeen:
    End();
BAECWindowReddingComm:
    Log("BaseAlert:Triggered when Sam first sees the electrochromic windows");
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_Lambert", "Note_0083L");
COM_05_200_99:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0078L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_200_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
ReddingIDNedichComm:
    Log("Triggered when Sam ID's Milan Nedich by accessing the ops computers");
    CheckVariables(VGame(EchelonGameInfo(Level.Game).VarObject).g04SndObjDone, PEDOT_Equal, 1, 'NedichIDd');
    CheckVariables(V05_Displace01(Level.VarObject).PenthouseSecObjComplete, PEDOT_Equal, 1, 'NedichIDd');
    ChangeVariableValue(V05_Displace01(Level.VarObject).PenthouseSecObjComplete, 1, PEDVMT_SetTo);
    SendPatternEvent('Obj', 'PenthouseBPRemove');
    CheckAlertLevel(3, 'BAReddingIDNedichComm');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Lambert", "Speech_0091L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_99Red', 1, -1, , , , , 1, , , , , true, false);
COM_05_210_01:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0027L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_01Red', 1, 0, , 0, false);
COM_05_210_02:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0028L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_02Fis', 0, 0, , 0, false);
COM_05_210_03:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0029L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_03Red', 1, 0, , 0, false);
COM_05_210_04:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0032L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_04Fis', 0, 0, , 0, false);
COM_05_210_05:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0033L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_05Red', 1, 0, , 0, false);
COM_05_210_06:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0034L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_06Fis', 0, 0, , 0, false);
    EndConversation(false);
NedichIDd:
    End();
BAReddingIDNedichComm:
    Log("BaseAlert:Triggered when Sam ID's Milan Nedich by accessing the ops computers");
COM_05_210_99:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0080L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_210_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
GrimsDetour:
    Log("Triggered as Sam gets into the security desk area.");
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_Lambert", "Note_0084L");
    ChangeObjectiveBeaconStatus("", false, , "R&D Vent", true);
    CheckAlertLevel(3, 'BAGrimsDetour');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Lambert", "Speech_0087L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_99Gri', 1, -1, , , , , 1, , , , , true, false);
COM_05_100_01:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0035L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_01Gri', 1, 0, , 0, false);
COM_05_100_02:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0038L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_02Fis', 0, 0, , 0, false);
COM_05_100_03:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0039L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_03Gri', 1, 0, , 0, false);
COM_05_100_04:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0040L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
BAGrimsDetour:
    Log("BaseAlert:Triggered as Sam gets into the security desk area.");
COM_05_100_99:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0074L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
FireRangeExitComm:
    Log("Triggered when Sam gets into the firing range area");
    CheckVariables(V05_Displace01(Level.VarObject).VentComm, PEDOT_Equal, 1, 'FireRangeExitCommCancel');
    CheckAlertLevel(3, 'BAFireRangeExitComm');
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_Lambert", "Note_0085L");
    ChangeObjectiveBeaconStatus("", false, , "R&D Vent", true);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_05_Displace01_Lambert", "Speech_0088L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_98Gri', 1, -1, , , , , 1, , , , , true, false);
COM_05_100_05:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0001L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_05Gri', 1, 0, , 0, false);
COM_05_100_06:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0002L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_06Fis', 0, 0, , 0, false);
COM_05_100_07:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0003L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_07Gri', 1, 0, , 0, false);
    EndConversation(false);
FireRangeExitCommCancel:
    End();
BAFireRangeExitComm:
    Log("BaseAlert:Triggered when Sam gets into the firing range area");
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_Lambert", "Note_0086L");
    ChangeObjectiveBeaconStatus("", false, , "R&D Vent", true);
COM_05_100_98:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0076L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
GrimsWarning:
    Log("Triggered when the guard approach the server room ");
    SendUnrealEvent('ServerFlapA', 'Activate');
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_MetalShutter', SLOT_SFX);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_100_08:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0004L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_08Gri', 1, 0, , 0, false);
COM_05_100_09:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0005L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_09Fis', 0, 0, , 0, false);
    SendPatternEvent('Emitters', 'City');
COM_05_100_10:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0006L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_10Gri', 1, 0, , 0, false);
COM_05_100_11:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0007L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_11Fis', 0, 0, , 0, false);
COM_05_100_12:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0008L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_12Gri', 1, 0, , 0, false);
COM_05_100_13:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0009L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_13Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
GrimsWarningKO:
    Log("Triggered when the power comes back on if the guards are somehow unconscious ");
    SendUnrealEvent('ServerFlapA', 'Activate');
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_MetalShutter', SLOT_SFX);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_100_14:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0010L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_14Gri', 1, 0, , 0, false);
COM_05_100_15:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0011L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_15Fis', 0, 0, , 0, false);
    SendPatternEvent('Emitters', 'City');
COM_05_100_16:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0012L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_16Gri', 1, 0, , 0, false);
COM_05_100_17:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0013L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_17Fis', 0, 0, , 0, false);
COM_05_100_18:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0014L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_18Gri', 1, 0, , 0, false);
COM_05_100_19:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0015L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_19Fis', 0, 0, , 0, false);
COM_05_100_20:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0016L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_20Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
ElevatorPowerComm:
    Log("Communication Triggered when Sam leaves the server area if the elevators don't have power and the guard is knocked out");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_100_21:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0041L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_21Gri', 1, 0, , 0, false);
COM_05_100_22:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0042L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_22Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
ElevatorGrimsWarning:
    Log("Triggered as Sam takes the elevator up.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
COM_05_100_23:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0043L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_23Gri', 1, 0, , 0, false);
COM_05_100_24:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0046L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_24Fis', 0, 0, , 0, false);
COM_05_100_25:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0047L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_25Gri', 1, 0, , 0, false);
COM_05_100_26:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0048L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_26Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
AddFiredoorNote:
    Log("Player has retrieved firedoor doorcode");
    SendUnrealEvent('EKeyPadFire', 'event_ShowCode');
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_Lambert", "Note_0073L");
    End();
    Log("This pattern contains all HQ comm summaries");
BRF_05_000_01:
    Log("Lambert Briefing");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0050L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_BRF_05_000_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
BRF_05_000_02:
    Log("Grimsdottir Briefing");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0051L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_BRF_05_000_02Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
BRF_05_000_03:
    Log("Redding Briefing");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0052L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_BRF_05_000_03Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("Lambert Objective Summaries");
COM_05_010_99:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0055L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("Grim Security Summaries");
COM_05_100_97:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0056L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_100_97Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("Grim Laptop Summaries");
COM_05_110_99:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0061L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_110_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("O'Dell News snippets");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
SPC_05_000_01:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0067L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_SPC_05_000_01ODe', 1, 0, , 0, false);
SPC_05_000_03:
    Speech(Localize("P_05_Displace01_Lambert", "Speech_0068L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_SPC_05_000_03ODe', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

