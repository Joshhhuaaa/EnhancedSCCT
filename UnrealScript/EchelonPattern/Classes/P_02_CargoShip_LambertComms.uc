//=============================================================================
// P_02_CargoShip_LambertComms
//=============================================================================
class P_02_CargoShip_LambertComms extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_MaskingSound.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Water.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Amb_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FisherEntersTheHold3A;
var int GetLacLocSpeechDone;
var int PumpActivat;
var int ShouldHaveInterDone;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[2])
                EventJump('FisherKillLacerda');
            else if (TriggerActor == Members[3])
                EventJump('CaptainIsDead');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[2])
                EventJump('LacerdaIsKo');
            else if (TriggerActor == Members[3])
                EventJump('CaptainIsKo');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "FisherEntersTheHold3A =" @ FisherEntersTheHold3A $ "LINE_BREAK";
    strOutput = strOutput @ "GetLacLocSpeechDone =" @ GetLacLocSpeechDone $ "LINE_BREAK";
    strOutput = strOutput @ "PumpActivat =" @ PumpActivat $ "LINE_BREAK";
    strOutput = strOutput @ "ShouldHaveInterDone =" @ ShouldHaveInterDone $ "LINE_BREAK";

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
        if (P.name == 'EHugoLacerda0')
            Members[2] = P.controller;
        if (P.name == 'ECargoShipCaptain0')
            Members[3] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger12')
            SoundActors[0] = A;
        if (A.name == 'ESoundTrigger23')
            SoundActors[1] = A;
        if (A.name == 'ESoundTrigger2')
            SoundActors[2] = A;
    }

    if (!bInit)
    {
		bInit = true;
    FisherEntersTheHold3A = 0;
    GetLacLocSpeechDone = 0;
    PumpActivat = 0;
    ShouldHaveInterDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
LambertsIntro:
    Log("P_LambertComms******************(Label)**LambertIntro*******************");
    SendUnrealEvent('TryToEnterFloodedComVol');
    SendPatternEvent('Obj', 'MapStartOBJ');
    SendUnrealEvent('GroundWaterEffect2', 'Hide');
    SendUnrealEvent('EExtractionObjectiveInteraction');
    SendPatternEvent('BowSoldiers', 'SitAndSleepOnChair');
    SendUnrealEvent('SoldiersCrossCoridorVol');
    SendUnrealEvent('TeleportActivVol1');
    SendUnrealEvent('TeleportActivVol2');
    SendUnrealEvent('TeleportActivVol3');
    SendUnrealEvent('MashineShopEmitter');
    SendUnrealEvent('EFireVolume1');
    SendUnrealEvent('EFireVolume2');
    SendUnrealEvent('EFireVolume3');
    SendUnrealEvent('ExtractionPopUpVolume');
    SendUnrealEvent('FindLacerdaPopUpVolume');
    SendUnrealEvent('FindLacPopUpComputerVolume');
    Log("P_LambertComms******************(Comment)**Disable All Volums how needs to be");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0001L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_010_01Lam', 1, 1, , 0, false);
    SendUnrealEvent('ERainVol1', 'hide');
    SendPatternEvent('obj', 'Note9');
    SendPatternEvent('AlarmManager', 'CheckAlertLevel1');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0012L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_010_02Fis', 0, 0, , 0, false);
    SendPatternEvent('BowSoldiers', 'MoveToAndStartConversation');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0010L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_010_03Lam', 1, 2, , 0, false);
    EndConversation(false);
    End();
ReddingTellsFisherAboutFloodedPart:
    Log("P_LambertComms********************(Label)**ReddingTellsFisherAboutFloodedPart");
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'BAReddingTellsFisherAboutFloodedPart');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    SendPatternEvent('obj', 'Note7');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0025L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_01Red', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0026L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0027L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_03Red', 1, 1, , 0, false);
    SendUnrealEvent('TryToEnterFloodedComVol');
    EndConversation(false);
    End();
BAReddingTellsFisherAboutFloodedPart:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    SendPatternEvent('obj', 'Note7');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0110L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
ReddingTellsFisherAboutOpportunityObj:
    Log("P_LambertComms********************(Label)**ReddingTellsFisherAboutOpportunityObj");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    SendPatternEvent('Obj', 'GivesOpportunityObj');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0033L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_01Red', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0034L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0035L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_03Red', 1, 2, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0036L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_04Fis', 0, 2, , 0, false);
    EndConversation(false);
    End();
ReddingTellsFisherAboutThePump:
    Log("P_LambertComms********************(Label)**ReddingTellsFisherAboutThePump");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0028L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_04Red', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0029L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_05Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
FisherTryToExitWithoutActivatThePump:
    Log("P_LambertComms********************(Label)**FisherTryToExitWithoutActivatThePump");
    CheckVariables(PumpActivat, PEDOT_Equal, 1, 'end');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0030L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_06Red', 1, 0, , 0, false);
    ChangeVariableValue(PumpActivat, 1, PEDVMT_SetTo);
    EndConversation(false);
end:
    End();
ReddingUnusedYetFloodedSentences:
    Log("P_LambertComms********************(Label)**ReddingUnusedYetFloodedSentences");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0037L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_98Red', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0038L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
PompAcctivated:
    Log("P_LambertComms********************(Label)**PompAcctivated");
	SoundActors[2].PlaySound(Sound'SCX_MaskingSound.Play_Amb_02_Vol_Pomp_4', SLOT_SFX, 0.0f, FADE_LINEAR, 80.0f, true);
	SoundActors[1].PlaySound(Sound'SCX_Water.Stop_Sfx_WaterTube_1', SLOT_SFX);
	SoundActors[0].PlaySound(Sound'SCX_Water.Stop_Shower_Idle', SLOT_SFX);
    SendUnrealEvent('ERainVol2', 'hide');
    SendUnrealEvent('PumpRoomSoundVol');
    SendUnrealEvent('ShowerSoundVol2');
    SendUnrealEvent('ShowerSoundVol1');
    SendUnrealEvent('DoorWaterEffect', 'hide');
    SendUnrealEvent('GroundWaterEffect', 'Hide');
    SendUnrealEvent('GroundWaterEffect2', 'Unhide');
    SendUnrealEvent('TryToEnterFloodedComVol');
    SendUnrealEvent('TryToExitPumpRoomVol');
    SendUnrealEvent('UpDoorFloodedEffect');
    SendUnrealEvent('DownFloodedEffectEnd');
    Sleep(0.6);
    SendUnrealEvent('DownFloodedEffect');
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'BAPompAcctivated');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0031L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_07Red', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0032L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_08Fis', 0, 0, , 0, false);
    Jump('FinishPumpSequence');
    End();
BAPompAcctivated:
    Log("BAPompAcctivated");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0111L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_200_98Red', 1, 0, , 0, false);
    Sleep(2);
FinishPumpSequence:
    Log("FinishPumpSequence");
    SendUnrealEvent('ERainVol3', 'hide');
    Sleep(0.5);
    SendUnrealEvent('LockFloodedPart1', 'ToggleUse');
    SendUnrealEvent('LockFloodedPart2', 'ToggleUse');
    Sleep(0.5);
    SendUnrealEvent('DownFloodedEffectEnd');
	SoundActors[2].PlaySound(Sound'SCX_Amb_02CargoShip.Stop_Amb_02_Vol_Pomp_1', SLOT_SFX);
    EndConversation(false);
    End();
FirstWeaponCrateFound:
    Log("P_LambertComms********************(Label)**FirstWeaponCrateFound");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0039L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_05Red', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0040L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
AlfOfWeaponCrateFound:
    Log("P_LambertComms********************(Label)**AlfOfWeaponCrateFound");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0041L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_07Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
FourthWeaponCrateFound:
    Log("P_LambertComms********************(Label)**FourthWeaponCrateFound");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0042L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_08Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
FifthWeaponCrateFound:
    Log("P_LambertComms********************(Label)**FifthWeaponCrateFound");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0043L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_09Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
ALLTheWeaponCrateFound:
    Log("P_LambertComms********************(Label)**ALLTheWeaponCrateFound");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0044L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_10Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
ReddingUnusedYetWCratesSentences:
    Log("P_LambertComms********************(Label)**ReddingUnusedYetWCratesSentences");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0045L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_98Red', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0046L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_210_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
UnstableRoom:
    Log("P_LambertComms*************(Label)**UnstableRoom---(Comment)---Grim Tells Fisher That the Room is unstable.");
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'BAUnstableRoom');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    SendPatternEvent('obj', 'Note4');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0006L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_120_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0007L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_120_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0017L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_120_03Gri', 1, 1, , 0, false);
    SendPatternEvent('EngineSoldiers', 'GetInPlace');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0018L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_120_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0019L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_120_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0020L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_120_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
BAUnstableRoom:
    Log("P_LambertComms*************(Label)**BAUnstableRoom---(Comment)---Grim Tells Fisher That the Room is unstable.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    SendPatternEvent('obj', 'Note4');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0105L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_120_99Gri', 1, 0, , 0, false);
    SendPatternEvent('EngineSoldiers', 'GetInPlace');
    Sleep(2);
    EndConversation(false);
    End();
UnusedYetGrimsSentence:
    Log("P_LambertComms*******************************(Label)**UnusedYetGrimsSentence");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0021L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_120_99Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0076L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_99Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0090L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
SamPassedTheFloodedPart:
    Log("P_LambertComms****************************(Label)**SamPassedTheFloodedPart");
    CheckVariables(FisherEntersTheHold3A, PEDOT_Equal, 1, 'end');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0054L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0055L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
ShowPopUpBoxBillOfLading:
    Log("P_LambertComms************************(Label)**ShowPopUpBoxBillOfLading");
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_LambertComms", "POPUPMESSAGE_0118", false, false);
    SendUnrealEvent('PopUpBillLadingVolume2');
    SendUnrealEvent('PopUpBillLadingVolume1');
    End();
SamEnterTheFloodedPart:
    Log("P_LambertComms************************(Label)**SamEnterTheFloodedPart");
    CheckVariables(FisherEntersTheHold3A, PEDOT_Equal, 1, 'end');
    ChangeVariableValue(FisherEntersTheHold3A, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    SendPatternEvent('obj', 'Note6');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0056L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_03Gri', 1, 1, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0057L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
FisherGetsTheBillOfLading:
    Log("P_LambertComms************************(Label)**FisherGetsTheBillOfLading");
    SendUnrealEvent('SoldiersCrossCoridorVol');
    SendUnrealEvent('TeleportActivVol1');
    SendUnrealEvent('TeleportActivVol2');
    SendUnrealEvent('TeleportActivVol3');
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'BAFisherGetsTheBillOfLading');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0058L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0059L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0060L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_07Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0061L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_08Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0062L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_09Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0063L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_10Fis', 0, 0, , 0, false);
    Jump('CheckOBJsAfterBillGets');
    End();
BAFisherGetsTheBillOfLading:
    Log("BAFisherGetsTheBillOfLading");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0106L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_99Gri', 1, 0, , 0, false);
CheckOBJsAfterBillGets:
    Log("CheckOBJsAfterBillGets");
    CheckVariables(V02_CargoShip(Level.VarObject).LedgerObjDone, PEDOT_Equal, 0, 'IfTheLedgerNotGetBeforeBill');
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 0, 'IfBillAndLedgerGets');
    CheckVariables(V02_CargoShip(Level.VarObject).KillLacerdaObjDone, PEDOT_Equal, 0, 'IfBillLedgerGetsandLacerdaLocated');
    Log("P_LambertComms************************(Comment)************ALL Primary Obj Completed EXTRACT NOW");
    SendPatternEvent('OBJ', 'GiveExtractionObjectives');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0077L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_17Gri', 1, 2, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0078L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_18Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
IfTheLedgerNotGetBeforeBill:
    Log("P_LambertComms****************************(Label)**IfTheLedgerNotGetBeforeBill");
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0079L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_11Gri', 1, 0, , 0, false);
    Sleep(2);
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_LambertComms", "POPUPMESSAGE_0101", false, false);
    EndConversation(false);
    End();
IfBillAndLedgerGets:
    Log("P_LambertComms*******************************(Label)**IfBillAndLedgerGets**(Comment)*****Fisher Get the LEDGER FIRST and he gets the BILL AFTER");
    SendPatternEvent('Obj', 'GiveFindLacerdaObj');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0080L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_12Gri', 1, 0, , 0, false);
    CheckVariables(V02_CargoShip(Level.VarObject).CaptainIsDead, PEDOT_Equal, 1, 'IfBillAndLedgerGetsCaptainIsDead');
    SendPatternEvent('obj', 'Note10');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0081L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_13Fis', 0, 1, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0082L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_14Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
IfBillAndLedgerGetsCaptainIsDead:
    Log("P_LambertComms*******************************(Label)**IfBillAndLedgerGetsCaptainIsDead**(Comment)*****Fisher Get the LEDGER FIRST and he gets the BILL AFTER And The Captain is Dead.");
    SendUnrealEvent('FindLacPopUpComputerVolume');
    SendPatternEvent('obj', 'Note11');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0135L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_03Lam', 1, 1, , 0, false);
    EndConversation(false);
    End();
IfBillLedgerGetsandLacerdaLocated:
    Log("P_LambertComms*******************************(Label)**IfBillLedgerGetsandLacerdaLocated");
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0083L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_15Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0084L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_100_16Fis', 0, 0, , 0, false);
    EndConversation(false);
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_LambertComms", "POPUPMESSAGE_0102", false, false);
    End();
FisherIsNearByTheOffice:
    Log("P_LambertComms*******************************(Label)**FisherIsNearByTheOffice");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0085L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0086L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0087L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_03Gri', 1, 0, , 0, false);
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_LambertComms", "POPUPMESSAGE_0119", false, false);
    EndConversation(false);
    End();
FisherGetsTheTransitLedger:
    Log("P_LambertComms*******************************(Label)**FisherGetsTheTransitLedger");
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'BAFisherGetsTheTransitLedger');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0011L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_04Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0064L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_05Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0065L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_06Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0066L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_07Fis', 0, 0, , 0, false);
    Jump('CheckOBJsAfterLedger');
    End();
BAFisherGetsTheTransitLedger:
    Log("BAFisherGetsTheTransitLedger");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0107L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_99Gri', 1, 0, , 0, false);
CheckOBJsAfterLedger:
    Log("CheckOBJsAfterLedger");
    CheckVariables(V02_CargoShip(Level.VarObject).BillObjDone, PEDOT_Equal, 0, 'IfTheBillNotGetBeforeLedger');
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 0, 'IfLedgerAndBillGets');
    CheckVariables(V02_CargoShip(Level.VarObject).KillLacerdaObjDone, PEDOT_Equal, 0, 'IfLacerdaLocatedLedgerAndBillGets');
    Log("P_LambertComms************************(Comment)************ALL Primary Obj Completed EXTRACT NOW");
    SendPatternEvent('OBJ', 'GiveExtractionObjectives');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0088L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_15Gri', 1, 2, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0089L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_16Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
IfTheBillNotGetBeforeLedger:
    Log("P_LambertComms****************************(Label)**IfTheBillNotGetBeforeLedger");
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0067L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_08Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0068L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_09Fis', 0, 0, , 0, false);
    EndConversation(false);
    Sleep(2);
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_LambertComms", "POPUPMESSAGE_0103", false, false);
    End();
IfLedgerAndBillGets:
    Log("P_LambertComms****************************(Label)**IfLedgerAndBillGets***********(Comment)*****Fisher Get the BILL FIRST and he gets the LEDGER AFTER");
    SendPatternEvent('Obj', 'GiveFindLacerdaObj');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0069L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_10Gri', 1, 0, , 0, false);
    CheckVariables(V02_CargoShip(Level.VarObject).CaptainIsDead, PEDOT_Equal, 1, 'IfLedgerAndBillGetsCaptainIsDead');
    SendPatternEvent('obj', 'Note10');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0070L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_11Fis', 0, 1, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0071L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_12Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
IfLedgerAndBillGetsCaptainIsDead:
    Log("P_LambertComms*******************************(Label)**IfLedgerAndBillGetsCaptainIsDead**(Comment)*****Fisher Get the BILL FIRST and he gets the LEDGER AFTER And The Captain is Dead.");
    SendUnrealEvent('FindLacPopUpComputerVolume');
    SendPatternEvent('obj', 'Note11');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0136L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_03Lam', 1, 1, , 0, false);
    EndConversation(false);
    End();
IfLacerdaLocatedLedgerAndBillGets:
    Log("P_LambertComms*************************(Label)**IfLacerdaLocatedLedgerAndBillGets");
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0072L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_13Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0073L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_110_14Fis', 0, 0, , 0, false);
    EndConversation(false);
    Sleep(2);
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_LambertComms", "POPUPMESSAGE_0104", false, false);
    End();
CaptainIsKo:
    Log("P_LambertComms******************(Label)**CaptainIsKo");
    KillNPC('CaptainDiego',);
CaptainIsDead:
    Log("P_LambertComms******************(Label)**CaptainIsDead");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).CaptainIsDead, 1, PEDVMT_SetTo);
    SendPatternEvent('Obj', 'CaptainIsDead');
    End();
ShouldHaveInterogTheCaptain:
    Log("P_LambertComms******************(Label)**ShouldHaveInterogTheCaptain");
    CheckVariables(ShouldHaveInterDone, PEDOT_Equal, 1, 'JumpGetLacLocAlreadyDone');
    ChangeVariableValue(ShouldHaveInterDone, 1, PEDVMT_SetTo);
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'BAShouldHaveInterogTheCaptain');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    ChangeObjectiveBeaconStatus("CaptainBeacon", false, , "", false);
    ChangeObjectiveBeaconStatus("ComputerBeacon", true, , "", false);
    SendPatternEvent('obj', 'Note11');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0022L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0023L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0024L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_03Lam', 1, 1, , 0, false);
    EndConversation(false);
    End();
BAShouldHaveInterogTheCaptain:
    Log("BAShouldHaveInterogTheCaptain");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    SendPatternEvent('obj', 'Note11');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0108L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_99Lam', 1, 1, , 0, false);
    EndConversation(false);
    End();
FisherGetsLacerdasLocalisation:
    Log("P_LambertComms******************(Label)**FisherGetsLacerdasLocalisation");
    CheckVariables(GetLacLocSpeechDone, PEDOT_Equal, 1, 'JumpGetLacLocAlreadyDone');
    SendPatternEvent('MemorableM', 'TelePortLacerda');
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 1, 'BAFisherGetsLacerdasLocalisation');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0091L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_04Lam', 1, 0, , 0, false);
    SendPatternEvent('obj', 'Note12');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0092L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_05Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0093L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_06Lam', 1, 1, , 0, false);
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_LambertComms", "POPUPMESSAGE_0120", false, false);
    ChangeVariableValue(GetLacLocSpeechDone, 1, PEDVMT_SetTo);
    EndConversation(false);
    End();
BAFisherGetsLacerdasLocalisation:
    Log("BAFisherGetsLacerdasLocalisation");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    SendPatternEvent('obj', 'Note12');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0109L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_98Lam', 1, 1, , 0, false);
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_LambertComms", "POPUPMESSAGE_0121", false, false);
    ChangeVariableValue(GetLacLocSpeechDone, 1, PEDVMT_SetTo);
    EndConversation(false);
    End();
SetFindLacerdaSpeechDoneEvenIfItsNot:
    Log("P_LambertComms******************(Label)**SetFindLacerdaSpeechDoneEvenIfItsNot");
    ChangeVariableValue(GetLacLocSpeechDone, 1, PEDVMT_SetTo);
    End();
JumpGetLacLocAlreadyDone:
    Log("P_LambertComms******************(Label)**JumpGetLacLocAlreadyDone");
    End();
LacerdaIsKo:
    Log("P_LambertComms******************(Label)**LacerdaIsKo***(Comment) Kill Lacerda");
    KillNPC('Lacerda',);
    End();
FisherKillLacerda:
    Log("P_LambertComms******************(Label)**FisherKillLacerda");
    SendPatternEvent('obj', 'LacerdaIsDaed');
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V02_CargoShip(Level.VarObject).BillObjDone, V02_CargoShip(Level.VarObject).LedgerObjDone, 0, 0, 1, 1, 0, 0, 'LambertGiveExtractionOBJ');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0094L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_030_01Lam', 1, 0, , 0, false);
    ChangeVariableValue(V02_CargoShip(Level.VarObject).KillLacerdaObjDone, 1, PEDVMT_SetTo);
    Sleep(2);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0099L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_220_01Red', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0100L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_220_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
LambertGiveExtractionOBJ:
    Log("P_LambertComms******************(Label)**LambertGiveExtractionOBJ*************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Sleep(1);
    SendPatternEvent('OBJ', 'GiveExtractionObjectives');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0003L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_030_02Lam', 1, 2, , 0, false);
    EndConversation(false);
    End();
LambertUnusedSentenes:
    Log("LambertUnusedSentenes");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0097L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_98Lam', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0098L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_020_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
FirstAlarmSpeech:
    Log("P_LambertComms******************(Label)**FirstAlarmSpeech");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0047L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_010_04Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SecondAndThirdAlarmSpeech:
    Log("P_LambertComms******************(Label)**SecondAndThirdAlarmSpeech");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0048L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_010_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
BaseAlertSpeech:
    Log("P_LambertComms******************(Label)**BaseAlertSpeech");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , 1, , , , , true, false);
    SendPatternEvent('Obj', 'ChekSecAndOpObjDoneBeforeBaseAlaert');
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0049L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_010_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0050L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_010_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0051L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_010_08Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
UnusedYetBaseAlertSpeech:
    Log("P_LambertComms******************(Label)**UnusedYetBaseAlertSpeech");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0052L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_010_98Lam', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0053L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_COM_02_010_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SpecialEventsTVRadio:
    Log("P_LambertComms******************(Label)**SpecialEventsTVRadio");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , 1, , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0112L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_SPC_02_000_01ODe', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0113L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_SPC_02_000_03ODe', 1, 0, , 0, false);
    EndConversation(false);
    End();
MapBriefings:
    Log("P_LambertComms******************(Label)**MapBriefings");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0114L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_BRF_02_000_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0115L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_BRF_02_000_02Gri', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0116L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_BRF_02_000_03Red', 1, 0, , 0, false);
    Speech(Localize("P_02_CargoShip_LambertComms", "Speech_0117L", "Localization\\P_02_CargoShip"), Sound'SCX_Voice_02CargoShip.Play_BRF_02_000_04Par', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

