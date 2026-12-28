//=============================================================================
// P_11_KokuboSosho_Communications
//=============================================================================
class P_11_KokuboSosho_Communications extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int KOtalkedabout;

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

    strOutput = strOutput @ "KOtalkedabout =" @ KOtalkedabout $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EAIGenericNPC43')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    KOtalkedabout = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles all HQ communications given to the player.");
BriefingsCommunications:
    Log("Briefings before mission.");
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0126L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_BRF_11_000_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0127L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_BRF_11_000_02Gri', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0128L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_BRF_11_000_03Red', 1, 0, , 0, false);
    End();
StartMapCommunications:
    Log("Comm received at start of mission.");
    SendPatternEvent('Alarm', 'NumberOneAlarmCheck');
    SendPatternEvent('Sec', 'GuardsNonLethal');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_11_KokuboSosho_Communications", "Speech_0184L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_000_99Lam', 1, 2, , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0001L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_000_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0002L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_000_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0005L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_000_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0006L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_000_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0183", false, false);
    End();
SummStartMap:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0131L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_000_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
GoToMeetingCommunications:
    Log("When Sam is told to go in the basement to record the ongoing meeting.");
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "Note_0160L");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'SummGoToMeeting');
    CheckAlertLevel(3, 'SummGoToMeeting');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_11_KokuboSosho_Communications", "Speech_0185L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_010_99Lam', 1, 2, , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0007L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_010_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0010L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_010_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0011L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_010_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummGoToMeeting:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0132L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_010_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
KOWeaponsCommunications:
    Log("When Sam spots a soldier using a new weapon.");
    SendUnrealEvent('LTLvol', 'Deactivate');
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "Note_0162L");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'SummKOWeapons');
    CheckAlertLevel(3, 'SummKOWeapons');
    CheckVariables(KOtalkedabout, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(KOtalkedabout, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_11_KokuboSosho_Communications", "Speech_0186L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_300_99Red', 1, 1, , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0012L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_300_01Red', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0013L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_300_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0014L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_300_03Red', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0017L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_300_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummKOWeapons:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0157L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_300_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
BumpReportGotCommunications:
    Log("When Sam finds the missing report while opening the war room access.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'SummBumpReportGot');
    CheckAlertLevel(3, 'SummBumpReportGot');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_11_KokuboSosho_Communications", "Speech_0187L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_020_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0076L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_020_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0077L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_020_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0083L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_020_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummBumpReportGot:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0133L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_020_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
WarRoomRecordCommunications:
    Log("Comm when Sam is about to laser-mic the meeting.");
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0166", false, false);
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'SummWarRoomRecord');
    CheckAlertLevel(3, 'SummWarRoomRecord');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_11_KokuboSosho_Communications", "Speech_0188L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_030_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0027L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_030_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0030L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_030_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0084L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_030_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummWarRoomRecord:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0134L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_030_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
GrimVentCommunications:
    Log("Grim speaking to Sam as he enters the war room vent.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'SummGrimVent');
    CheckAlertLevel(3, 'SummGrimVent');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_11_KokuboSosho_Communications", "Speech_0189L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_200_99Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0108L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_200_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0109L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_200_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0110L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_200_03Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummGrimVent:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0156L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_200_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
WarRoomHackCommunications:
    Log("Comm when Sam has recorded the meeting and now needs to distant hack a laptop.");
    Sleep(1);
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'SummWarRoomHack');
    CheckAlertLevel(3, 'SummWarRoomHack');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0031L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0032L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0033L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0085L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0086L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0034L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_200_04Gri', 1, 0, , 0, false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0167", false, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0089L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_200_05Fis', 0, 0, , 0, false);
    EndConversation(false);
    SendUnrealEvent('FakeHackPrevent', 'Toggle');
    SendPatternEvent('War', 'LoopsAfterPartAWarRoomEvent');
    End();
SummWarRoomHack:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0135L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_99Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0136L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_200_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0178", false, false);
    SendUnrealEvent('FakeHackPrevent', 'Toggle');
    SendPatternEvent('War', 'LoopsAfterPartAWarRoomEvent');
    End();
WarRoomDoneACommunications:
    Log("Comm received after witnessing the failed attack on the laptop sreen.");
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "Note_0161L");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'SummWarRoomDoneA');
    CheckAlertLevel(3, 'SummWarRoomDoneA');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_11_KokuboSosho_Communications", "Speech_0190L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_98Lam', 1, 2, , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0035L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0038L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0039L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_08Lam', 1, 0, , 0, false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0168", false, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0040L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_09Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0114L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_10Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0115L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_11Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0116L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_12Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0117L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_13Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummWarRoomDoneA:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0137L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_040_98Lam', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0179", false, false);
    End();
AfterCaptureCommunications:
    Log("Once Sam gets his gear back after the interrogation.");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_11_KokuboSosho_Communications", "Speech_0191L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0090L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0091L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0094L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0095L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_04Fis', 0, 0, , 0, false);
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "Note_0194L");
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0173", false, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0096L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0097L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_06Fis', 0, 0, , 0, false);
    CheckVariables(V11_KokuboSosho(Level.VarObject).WarRoomIsDone, PEDOT_Equal, 1, 'AfterCaptureBCommunications');
    Jump('AfterCaptureACommunications');
    End();
AfterCaptureACommunications:
    Log("Continues last conversation before heading to war room.");
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0118L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_07Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0119L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_13Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
AfterCaptureBCommunications:
    Log("Continues last conversation after heading to war room.");
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0120L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_08Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0121L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_13Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummAfterCapture:
    Log("summary of above comms");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0152L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_090_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
HeadingDownCommunications:
    Log("Comm when Sam is heading down to the command center.");
    SendPatternEvent('Alarm', 'ThEnd');
    SendPatternEvent('Sec', 'ElevSecurity');
    SendPatternEvent('GSDF', 'SearchLightThis');
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).NonLethal, 0, PEDVMT_SetTo);
    AttacksNeverKill(true);
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'SummHeadingDown');
    CheckAlertLevel(3, 'SummHeadingDown');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0052L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_050_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0053L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_050_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0054L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_050_03Lam', 1, 0, , 0, false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0169", false, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0055L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_050_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0056L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_050_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummHeadingDown:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0138L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_050_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0180", false, false);
    End();
LaunchSoonCommunications:
    Log("Sam arrives at ISDF, Lambert urging him.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0103L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0104L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0105L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_03Lam', 1, 0, , 0, false);
    SendPatternEvent('Alarm', 'ISDFflickerLoop');
    SendPatternEvent('Sec', 'RadarBeepSec');
    SendPatternEvent('WallMine', 'MilestoneWallminers');
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0106L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_09Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0107L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_10Lam', 1, 0, , 0, false);
    EndConversation(false);
    SendPatternEvent('Mis', 'TimerMissile');
    SendPatternEvent('War', 'HiddenTimerUse');
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0182", false, false);
    End();
OneMinuteLeftComm:
    Log("Lambert urging Sam");
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0170", false, false);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0142L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_07Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
ThirtySecLeftComm:
    Log("Lambert urging Sam again");
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0171", false, false);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0165L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_10Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
ServersOutCommunications:
    Log("Comm when Sam takes out the ISDF servers.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'SummServersOut');
    CheckAlertLevel(3, 'SummServersOut');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_11_KokuboSosho_Communications", "Speech_0192L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_97Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0063L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_11Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0064L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_12Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0065L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_13Lam', 1, 0, , 0, false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0172", false, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0066L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_14Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummServersOut:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0144L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_97Lam', 1, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0181", false, false);
    End();
ServersFailedCommunications:
    Log("Comm when Sam fails to stop the launch.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0102L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_060_15Lam', 1, 0, , 0, false);
    EndConversation(false);
    EndMission(false, 0);
    End();
BonusGotCommunications:
    Log("Comm received when Sam gets the hidden obj");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0153L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_100_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0154L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_100_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0155L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_100_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
HaraKiriCommunications:
    Log("When Sam sees Otomo doing HaraKiri.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'SummHaraKiri');
    CheckAlertLevel(3, 'SummHaraKiri');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0067L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_070_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0068L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_070_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0069L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_070_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummHaraKiri:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0145L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_070_98Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
OtomoSavedCommunications:
    Log("Comm when Sam saves Otomo");
    SendUnrealEvent('OtomoHatchSecurity', 'Toggle');
    Sleep(7);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0070L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_070_04Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0098L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_070_05Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0099L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_070_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0100L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_070_07Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummOtomoSaved:
    Log("summary of above comm");


    Sleep(7);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0146L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_070_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AlarmOneCommunications:
    Log("Comm after first alarm");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BeenCaptured, PEDOT_Equal, 1, 'TheEnd');
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0174", false, false);
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0147L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AlarmTwoCommunications:
    Log("Comm after second alarm.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BeenCaptured, PEDOT_Equal, 1, 'TheEnd');
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0175", false, false);
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "Note_0195L");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0148L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_02Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AlarmThreeCommunications:
    Log("Comm after third alarm");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BeenCaptured, PEDOT_Equal, 1, 'TheEnd');
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0176", false, false);
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "Note_0196L");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0149L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummAlarms:
    Log("summary of above comms");
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0158L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_98Lam', 1, 0, , 0, false);
    End();
BaseAlertCommunications:
    Log("When Sam puts the base on alert.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BeenCaptured, PEDOT_Equal, 1, 'TheEnd');
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "POPUPMESSAGE_0177", false, false);
    AddNote("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_Communications", "Note_0197L");
    BeginConversation(TR_HEADQUARTER, 3, Localize("P_11_KokuboSosho_Communications", "Speech_0193L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0080L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_04Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0081L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_05Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0082L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_06Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummBase:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0151L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
OtomoMurdererCommunications:
    Log("Comm received if Otomo dies.");
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).FailFlag, 1, PEDVMT_SetTo);
    DisableMessages(true, true);
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0122L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_12Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0123L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_13Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0124L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_14Lam', 1, 0, , 0, false);
    EndMission(false, 0);
    EndConversation(false);
    End();
USbothKOCommunications:
    Log("When Sam knocks out both officers before talking to them.");
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).FailFlag, 1, PEDVMT_SetTo);
    DisableMessages(true, true);
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0125L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_11Lam', 1, 0, , 0, false);
    EndMission(false, 0);
    EndConversation(false);
    End();
USMurdererCommunications:
    Log("When Sam kills a US offier, comm received.");
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).FailFlag, 1, PEDVMT_SetTo);
    DisableMessages(true, true);
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0113L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_10Lam', 1, 0, , 0, false);
    EndMission(false, 0);
    EndConversation(false);
    End();
MurdererCommunications:
    Log("When Sam kills when he shouldn't, comm received.");
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).FailFlag, 1, PEDVMT_SetTo);
    DisableMessages(true, true);
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0073L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_07Lam', 1, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0074L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_08Fis', 0, 0, , 0, false);
    Speech(Localize("P_11_KokuboSosho_Communications", "Speech_0075L", "Localization\\P_11_KokuboSosho"), Sound'SCX_Voice_11KokuboSosho.Play_COM_11_080_09Lam', 1, 0, , 0, false);
    EndMission(false, 0);
    EndConversation(false);
    End();
TheEnd:
    Log("Jumps to end here.");
    End();
PEDEnd:
    End();
}

