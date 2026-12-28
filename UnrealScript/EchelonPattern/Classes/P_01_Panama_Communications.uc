//=============================================================================
// P_01_Panama_Communications
//=============================================================================
class P_01_Panama_Communications extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_51Panama.uax
#exec OBJ LOAD FILE=..\Sounds\Coop_Agents_Dlg.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadyEnterTheArchaveRoom;
var int ArchaveSpeechDone;
var int SeverSpeechDone;
var int VPKoSpeechDone;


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

    strOutput = strOutput @ "AlreadyEnterTheArchaveRoom =" @ AlreadyEnterTheArchaveRoom $ "LINE_BREAK";
    strOutput = strOutput @ "ArchaveSpeechDone =" @ ArchaveSpeechDone $ "LINE_BREAK";
    strOutput = strOutput @ "SeverSpeechDone =" @ SeverSpeechDone $ "LINE_BREAK";
    strOutput = strOutput @ "VPKoSpeechDone =" @ VPKoSpeechDone $ "LINE_BREAK";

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
    AlreadyEnterTheArchaveRoom = 0;
    ArchaveSpeechDone = 0;
    SeverSpeechDone = 0;
    VPKoSpeechDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
PanamaBriefings:
    Log("P_Communications***********************************(Label)**PanamaBriefings*This event will explain what the player need to do in this mission.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    SendPatternEvent('P_01_Panama_AlarmSystem', 'CheckAlarmLevel1');
    SendPatternEvent('P_01_Panama_Outside', 'StartOutSideConversation');
    SendPatternEvent('P_01_Panama_Objectives', 'AccessArchiveRoom');
    SendPatternEvent('P_01_Panama_MeetingRoom', 'ArchavePopUpMessage');
    Speech(Localize("P_01_Panama_Communications", "Speech_0024L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
FindArchivesBeforeLocatedVP:
    Log("P_Communications***********************************(Label)***FindArchivesBeforeLocatedVP***********Triggered if they get to the archive room before having located the VP");
    CheckVariables(V01_Panama(Level.VarObject).EnteredArchiveRoom, PEDOT_Equal, 1, 'StopPattern');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0007L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_02Lam', 1, 0, , 0, false);
    EndConversation(false);
    ChangeVariableValue(V01_Panama(Level.VarObject).EnteredArchiveRoom, 1, PEDVMT_SetTo);
    SendPatternEvent('P_01_ArchiveRoom', 'VPCondition');
    End();
FindArchivesVPKO:
    Log("P_Communications***********************************(Label)***FindArchivesVPKO***Triggered if they get to the archive room and the VP is KO'd.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0008L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
FindArchivesFirstTimeWithVP:
    Log("P_Communications***********************************(Label)**FindArchivesFirstTimeWithVP****Triggered if they get to the archive room for the first time with the VP");
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0009L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_04Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
FindArchivesAfterFirstTimeWithVP:
    Log("P_Communications***********************************(Label)**FindArchivesAfterFirstTimeWithVP******Triggered if they get to the archive room after the first time, with the VP");
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0010L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
OnlyOneHack:
    Log("P_Communications***********************************(Label)**OnlyOneHack*****Triggered if they only use one person on the scanner. Or only hack one.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0011L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_06Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
EnterInsideArchives:
    Log("P_Communications***********************************(Label)**EnterInsideArchives****Triggered when the enter the Archive room.");
    CheckVariables(AlreadyEnterTheArchaveRoom, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(AlreadyEnterTheArchaveRoom, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0012L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_07Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AccessingTheArchives:
    Log("P_Communications***********************************(Label)**AccessingTheArchives****Triggered when they access the archives");
    CheckVariables(ArchaveSpeechDone, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(ArchaveSpeechDone, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    SendUnrealEvent('GoingToFarVolume1');
    SendUnrealEvent('GoingToFarVolume2');
    SendPatternEvent('P_01_Panama_Objectives', 'AccessArchiveRoomDone');
    SendPatternEvent('P_01_Panama_MeetingRoom', 'ServerPopUpMessage');
    SendUnrealEvent('MotionSensorThirdFloor', 'Activate');
    Speech(Localize("P_01_Panama_Communications", "Speech_0013L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_08Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
PlayerGonigToFarBeforeAccessArchiv:
    Log("P_Communications***********************************(Label)**PlayerGonigToFarBeforeAccessArchiv");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0025L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_09Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
PlayerAtAutoSlidingBeforeAccessArchiv:
    Log("P_Communications***********************************(Label)**PlayerAtAutoSlidingBeforeAccessArchiv");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0026L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_10Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AccessingTheServer:
    Log("P_Communications***********************************(Label)**AccessingTheServer***Triggered when the players access the server.");
    CheckVariables(SeverSpeechDone, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(SeverSpeechDone, 1, PEDVMT_SetTo);
    SendPatternEvent('P_01_Panama_Objectives', 'AccessServerDone');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0014L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_11Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
KillTheVP:
    Log("P_Communications***********************************(Label)**KillTheVP****Triggered when they kill the VP.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0015L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_12Lam', 1, 0, , 0, false);
    SendPatternEvent('P_01_Panama_Objectives', 'MissionFailedPanama');
    EndConversation(false);
    End();
KnockTheVP:
    Log("P_Communications***********************************(Label)**KnockTheVP**Triggered if they knock the VP before opening the retinal scanner.");
    CheckVariables(V01_Panama(Level.VarObject).VPUsedForeRetinalScan, PEDOT_Equal, 1, 'StopPattern');
    CheckVariables(VPKoSpeechDone, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(VPKoSpeechDone, 1, PEDVMT_SetTo);
    CheckVariables(V01_Panama(Level.VarObject).EnteredArchiveRoom, PEDOT_Equal, 1, 'StopPattern');
    SendPatternEvent('P_01_Panama_TheVP', 'VPHealtKnocked');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0016L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_13Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
KoVpBeforeRetinal:
    Log("P_Communications***********************************(Label)**KoVpBeforeRetinal");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0027L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_14Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
DestroyingComputer:
    Log("P_Communications***********************************(Label)**DestroyingComputer*Triggered when a computer is destroyed.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0017L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_COM_51_010_15Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Briefing:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0021L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_BRF_51_000_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
TVorRadioBroadcasts:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0022L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_SPC_51_000_01ODe', 1, 0, , 0, false);
    Speech(Localize("P_01_Panama_Communications", "Speech_0023L", "Localization\\P_01_Panama"), Sound'SCX_Voice_51Panama.Play_SPC_51_000_03ODe', 1, 0, , 0, false);
    EndConversation(false);
    End();
LoadingScreen:
    Log("");
    Speech(Localize("P_01_Panama_Communications", "Speech_0028L", "Localization\\P_01_Panama"), Sound'Coop_Agents_Dlg.Play_Com_Act_Syn_A', 1, 0, , 0, false);
StopPattern:
    End();
PEDEnd:
    End();
}

