//=============================================================================
// P_06_Hokkaido_Communications
//=============================================================================
class P_06_Hokkaido_Communications extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Teahouse_Dial_Done;
var int TriggeredInterupt;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[2])
                EventJump('MMInterrupted');
            break;
        case AI_HEAR_EXPLOSION:
            if (TriggerActor == Members[2])
                EventJump('MMInterrupted');
            break;
        case AI_HEAR_GAZ:
            if (TriggerActor == Members[2])
                EventJump('MMInterrupted');
            break;
        case AI_HEAR_HEAVY_FOOTSTEP:
            if (TriggerActor == Members[2])
                EventJump('MMInterrupted');
            break;
        case AI_SEE_ENEMY_PARTIALLY:
            if (TriggerActor == Members[2])
                EventJump('MMInterrupted');
            break;
        case AI_STRESSLEVEL_CHANGED:
            if (TriggerActor == Members[2])
                EventJump('MMInterrupted');
            break;
        case AI_TAKE_DAMAGE:
            if (TriggerActor == Members[2])
                EventJump('MMInterrupted');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[2])
                EventJump('MMInterrupted');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "Teahouse_Dial_Done =" @ Teahouse_Dial_Done $ "LINE_BREAK";
    strOutput = strOutput @ "TriggeredInterupt =" @ TriggeredInterupt $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EAIGenericNPC15')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier20')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject52')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    Teahouse_Dial_Done = 0;
    TriggeredInterupt = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles all conversations with the HQ");
StarMapLambertComm:
    Log("The first communication from Lambert at the beginning of the mission");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0120L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_010_99LAM', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0001L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_010_01LAM', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0002L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_010_02FIS', 0, 0, , 0, false);
    SendUnrealEvent('Birds');
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0003L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_010_03LAM', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0006L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_010_04FIS', 0, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0007L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_010_05LAM', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0008L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_010_06FIS', 0, 0, , 0, false);
    EndConversation(false);
    End();
LicencePlateComm:
    Log("Redding tells Fisher how to ID Nedich. Triggered as Sam approaches the courtyard with the trucks.");
    Log("************ P_06_Hokkaido_Communications »» extraction interaction has been enabled ******************");
    SendUnrealEvent('MissionComplete', 'Activate');
    CheckVariables(V06_Hokkaido(Level.VarObject).B_LicencePlates_Given, PEDOT_Equal, 0, 'DoNothing');
    CheckVariables(V06_Hokkaido(Level.VarObject).KilledCivilian, PEDOT_Equal, 1, 'LicencePlateCommB');
    Sleep(1);
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Communications", "POPUPMESSAGE_0143", false, false);
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Communications", "Note_0145L");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0078L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_01Red', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0079L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_02Fis', 0, 0, , 0, false);
    EndConversation(false);
NoComm:
    End();
LicencePlateCommB:
    Log("Redding tells Fisher how to ID Nedich. These summaries is played if Sam has killed civilians");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0135L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_89Red', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0077L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_89Red', 1, 0, , 0, false);
    EndConversation(false);
    SendPatternEvent('JeepChat', 'JeepChat');
    End();
LicencePlateCommDone:
    Log("Triggered once Sam scans the two license plates");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0065L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_03Red', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0066L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0067L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_05Red', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0068L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0069L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_07Red', 1, 0, , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanExfiltrate, PEDOT_Equal, 1, 'AllPrimariesCompleted');
    End();
Civilians:
    Log("Triggered as Sam approaches the first area containing civilians");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0121L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_020_99Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0009L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_020_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0010L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_020_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0011L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_020_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0012L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_020_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
CiviliansWarningA:
    Log("Triggered if player kills a civilian");
    CheckVariables(V06_Hokkaido(Level.VarObject).KilledCivilian, PEDOT_Equal, 1, 'CiviliansWarningB');
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).KilledCivilian, 1, PEDVMT_SetTo);
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0122L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_030_99Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0013L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_030_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0014L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_030_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
CiviliansWarningB:
    Log("Triggered if player kills a second civilian");
    CheckVariables(V06_Hokkaido(Level.VarObject).KilledCivilian, PEDOT_Equal, 2, 'NoComm');
    SendPatternEvent('Obj', 'MissionDisaster');
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0123L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_030_98Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0015L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_030_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0016L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_030_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).KilledCivilian, 2, PEDVMT_SetTo);
    End();
NedishDied:
    Log("Triggered when Sam kills Nedich if either line CNV_06_000_05 or INT_06_000_30 has played");
    CheckVariables(V06_Hokkaido(Level.VarObject).NedichAtHelipad, PEDOT_Equal, 1, 'NedishDiedC');
    CheckVariables(V06_Hokkaido(Level.VarObject).MemorableMomentFinished, PEDOT_Equal, 1, 'NedishDiedC');
    CheckVariables(V06_Hokkaido(Level.VarObject).SamKnowsAboutShetland, PEDOT_Equal, 0, 'NedishDiedB');
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0131L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_99Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0029L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0030L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanExfiltrate, PEDOT_Equal, 1, 'AllPrimariesCompleted');
    End();
NedishDiedB:
    Log("Triggered when Sam kills Nedich if neither line CNV_06_000_05 or INT_06_000_30 has played");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0128L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_99Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0031L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0032L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0033L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0034L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0035L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_07Lam', 1, 0, , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanExfiltrate, PEDOT_Equal, 1, 'AllPrimariesCompleted');
    End();
NedishDiedC:
    Log("Triggered when Sam kills Nedich at the helipad.");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0129L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_98Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0040L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_08Lam', 1, 0, , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanExfiltrate, PEDOT_Equal, 1, 'AllPrimariesCompleted');
    End();
TeahouseApproach:
    Log("Lambert tells Sam he's close to the teahouse");
    CheckVariables(Teahouse_Dial_Done, PEDOT_Equal, 1, 'DoNothing');
    ChangeVariableValue(Teahouse_Dial_Done, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_Communications", "POPUPMESSAGE_0144", false, false);
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0132L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_080_99Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0115L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_080_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0116L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_080_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0117L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_080_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
ZherkezhiFalls:
    Log("Triggered once Zherkezhi is stabbed or shot by Shetland. Lambert tells Fisher to kill Shetland");
    CheckVariables(V06_Hokkaido(Level.VarObject).KilledCivilian, PEDOT_Equal, 1, 'ZherkezhiFallsB');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0125L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_050_99Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0017L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_050_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0020L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_050_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0021L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_050_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
ZherkezhiFallsB:
    Log("These summaries replace the above comms if Sam has killed civilians");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0126L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_050_89Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0022L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_050_89Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
FirstMicDone:
    Log("Grimsdottir tells Sam he got the first mic.");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0041L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0042L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
HalfMicDone:
    Log("Grimsdottir tells Sam he got half of the mics");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0043L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0044L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
AllMicDone:
    Log("Grimsdottir tells Sam he got all the mics.");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0134L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_99Gri', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0045L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0046L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0047L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_07Gri', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0048L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_08Fis', 0, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0049L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_09Gri', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0050L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
MMInterrupted:
    Log("If the memorable moment is interrupted by the player");
    CheckVariables(TriggeredInterupt, PEDOT_Equal, 1, 'DoNothing');
    ChangeVariableValue(TriggeredInterupt, 1, PEDVMT_SetTo);
    CheckVariables(V06_Hokkaido(Level.VarObject).MemorableMomentFinished, PEDOT_Equal, 1, 'DoNothing');
    SendPatternEvent('MemorableMoment', 'StopMemorable');
    SendPatternEvent('MemorableInterrupted', 'Interrupted');
    SendPatternEvent('Obj', 'CancelZherkezhi');
DoNothing:
    End();
Extract_NotCompleted:
    Log("Triggered if Sam tries to extract before completing his objectives");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0136L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_99Red', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0111L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_01Red', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0112L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
AllPrimariesCompleted:
    Log("Triggered once Sam completes his primaries");
    Sleep(5);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Communications", "Speech_0137L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_98Red', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0113L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_03Red', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Communications", "Speech_0114L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

