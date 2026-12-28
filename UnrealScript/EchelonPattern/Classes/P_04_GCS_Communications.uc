//=============================================================================
// P_04_GCS_Communications
//=============================================================================
class P_04_GCS_Communications extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_54GSC.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AntiVirusCommDone;
var int BombACommDone;
var int BombBCommDone;
var int BombCCommDone;
var int ScareChuCommDone;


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

    strOutput = strOutput @ "AntiVirusCommDone =" @ AntiVirusCommDone $ "LINE_BREAK";
    strOutput = strOutput @ "BombACommDone =" @ BombACommDone $ "LINE_BREAK";
    strOutput = strOutput @ "BombBCommDone =" @ BombBCommDone $ "LINE_BREAK";
    strOutput = strOutput @ "BombCCommDone =" @ BombCCommDone $ "LINE_BREAK";
    strOutput = strOutput @ "ScareChuCommDone =" @ ScareChuCommDone $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ELambert1')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AntiVirusCommDone = 0;
    BombACommDone = 0;
    BombBCommDone = 0;
    BombCCommDone = 0;
    ScareChuCommDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("INSERTION");
IdentifyThreatComm:
    Log("Lambert gives the first objective of finding information about the threat to the players");
    SendPatternEvent('P_04_GCS_Objectives', 'IdentifyThreat');
    SendPatternEvent('P_04_GCS_AlarmCheck', 'NumberOneAlarmCheck');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0001L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_01Lam', 1, 2, , 0, false);
    EndConversation(false);
    End();
    Log("BOMBS ASSIGNMENT");
DisarmAllBombsComm:
    Log("Lambert tells the players to disarm all 3 bombs");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    SendPatternEvent('P_04_GCS_Objectives', 'DisarmBombs');
    Speech(Localize("P_04_GCS_Communications", "Speech_0002L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_02Lam', 1, 2, , 0, false);
    EndConversation(false);
    End();
LaptopInfoComm:
    Log("Lambert Congradulates the players for finding information about the bomb mecanics on a laptop. ");
    SendPatternEvent('P_04_GCS_Objectives', 'LaptopInfo');
    AddNote("Localization\\P_04_GCS", "P_04_GCS_Communications", "Note_0048L");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0003L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_03Lam', 1, 1, , 0, false);
    EndConversation(false);
    End();
    Log("BOMBS CODE");
FirstBombDoneComm:
    Log("Lambert congratulates the players for disarming the first bomb.");
    TriggerDynamicEvent('ActivateBombGEO');
    TriggerDynamicEvent('BombLaserOFF');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0004L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_04Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SecondBombDoneComm:
    Log("Lambert congradualates the agents after disarming the second bomb.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0017L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_06Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AllBombsDoneComm:
    Log("Lambert Congratulates players after disarming all bombs and assigns them the objective of bugging the GCS main Hall phone before Chu answers");
    SendPatternEvent('P_04_GCS_Objectives', 'AllBombsDone');
    SendPatternEvent('P_04_GCS_Timer', 'EndThisPattern');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0005L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_08Lam', 1, 2, , 0, false);
    EndConversation(false);
    End();
ThirdBombArmed:
    Log("Triggered when they pass the subway platform having left one or more bombs behind");
    CheckVariables(V04_GCS(Level.VarObject).BombCDisarmed, PEDOT_Equal, 1, 'EndPatternsHere');
    SendPatternEvent('P_04_GCS_Timer', 'TimerMetro');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0042L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_11Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
ReachTurbineRoom:
    Log("Triggered when they reach the turbine room");
    PopUpMessage("Localization\\P_04_GCS", "P_04_GCS_Communications", "POPUPMESSAGE_0046", false, false);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0043L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("CHU");
DonotScareChuComm:
    Log("Lambert warns players not to get detected while bugging the GCS Public Phone.");
    CheckVariables(ScareChuCommDone, PEDOT_Equal, 1, 'EndPatternsHere');
    ChangeVariableValue(ScareChuCommDone, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_04_GCS", "P_04_GCS_Communications", "POPUPMESSAGE_0047", false, false);
    SendPatternEvent('P_04_GCS_ChuBodyGuard', 'StartCheckGrabLeChu');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0006L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_12Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
DetectedByChuComm:
    Log("Lambert gives you a mission failed because Chu saw you before anserwing the public phone");
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0036L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_13Lam', 1, 0, , 0, false);
    SendPatternEvent('P_04_GCS_Objectives', 'FailChuDead');
    EndConversation(false);
    End();
PhoneBuggedComm:
    Log("Lambert gives some advise to the players after the phone has been bugged.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0011L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_14Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
PubPhoneConvEardedComm:
    Log("Lambert assigns the recover the eliminate the contaminated soldier and recover the chemical and warns them not kill Chu until they have the antidote.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    SendPatternEvent('P_04_GCS_Objectives', 'PubPhoneConvEared');
    SendPatternEvent('P_04_GCS_MainHallChu', 'ChuCanDieNow');
    Speech(Localize("P_04_GCS_Communications", "Speech_0007L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_16Lam', 1, 2, , 0, false);
    EndConversation(false);
    End();
InterroCHUDone:
    Log("Triggered if BOTH interrogate Chu for the locker key code");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0032L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_17Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
YouKilledChuComm:
    Log("Lambert gives a mission failed for killing Chu.");
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0038L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_15Lam', 1, 0, , 0, false);
    SendPatternEvent('P_04_GCS_Objectives', 'FailChuDead');
    EndConversation(false);
    End();
    Log("DYING SOLIDER");
NoAntiVirus:
    Log("Triggered at the bathroom door if they haven't taken the anti-virus");
    CheckVariables(V04_GCS(Level.VarObject).AgentInjectedAntidote, PEDOT_Equal, 1, 'EndPatternsHere');
    CheckVariables(AntiVirusCommDone, PEDOT_Equal, 1, 'EndPatternsHere');
    ChangeVariableValue(AntiVirusCommDone, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0033L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_18Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
GotAntiVirus:
    Log("Triggered when a player kills CHU");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0034L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_19Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
InfectedDead:
    Log("Players have secured the Toxin.");
    SendPatternEvent('P_04_GCS_Objectives', 'ToxinSecured');
    End();
    Log("CHASE THE METRO");
JumpTheMetroComm:
    Log("Lamberts tells the players to jump on the metro because they do not have time to stop it.");
    SendPatternEvent('P_04_GCS_Objective', 'StopTrain');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0010L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_22Lam', 1, 2, , 0, false);
    EndConversation(false);
    End();
StopTrainComm:
    Log("Lambert confirms the death of the infected soldier.");
    SendPatternEvent('P_04_GCS_Objectives', 'InfectedSoldierDead');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Communications", "Speech_0015L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_21Lam', 1, 2, , 0, false);
    EndConversation(false);
EndPatternsHere:
    End();
PEDEnd:
    End();
}

