//=============================================================================
// P_01_Lighthouse_Communications
//=============================================================================
class P_01_Lighthouse_Communications extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ComputerFoundLongPlayed;
var int DataObjSet;
var int HighTechGunPremature;
var int LambertMorgenholtSpeechInterrupted;
var int LambertTemporaryPause;
var int MorgenholtInteractShot;
var int ScratchLacerdaIntServ;
var int SkipNote;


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

    strOutput = strOutput @ "ComputerFoundLongPlayed =" @ ComputerFoundLongPlayed $ "LINE_BREAK";
    strOutput = strOutput @ "DataObjSet =" @ DataObjSet $ "LINE_BREAK";
    strOutput = strOutput @ "HighTechGunPremature =" @ HighTechGunPremature $ "LINE_BREAK";
    strOutput = strOutput @ "LambertMorgenholtSpeechInterrupted =" @ LambertMorgenholtSpeechInterrupted $ "LINE_BREAK";
    strOutput = strOutput @ "LambertTemporaryPause =" @ LambertTemporaryPause $ "LINE_BREAK";
    strOutput = strOutput @ "MorgenholtInteractShot =" @ MorgenholtInteractShot $ "LINE_BREAK";
    strOutput = strOutput @ "ScratchLacerdaIntServ =" @ ScratchLacerdaIntServ $ "LINE_BREAK";
    strOutput = strOutput @ "SkipNote =" @ SkipNote $ "LINE_BREAK";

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
        if (P.name == 'EPeoplesVoiceTechnician1')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger30')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    ComputerFoundLongPlayed = 0;
    DataObjSet = 0;
    HighTechGunPremature = 0;
    LambertMorgenholtSpeechInterrupted = 0;
    LambertTemporaryPause = 0;
    MorgenholtInteractShot = 0;
    ScratchLacerdaIntServ = 0;
    SkipNote = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
Start:
    Log("This pattern controls all the in ear communication Sam will recieve during the Lighthouse Level.");
    End();
    Log("Lambert's High Tech Gun Communications");
GunShotComm:
    Log("Lambert reacts to gunshots in the distance");
    SendPatternEvent('IntHighTechGun', 'GunLoop');
    Sleep(6 + FRand() * (8 - 6));
    SendPatternEvent('Objectives', 'AddEquipmentObjective');
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Communications", "Note_0139L");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_01_Lighthouse_Communications", "Speech_0127L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0007L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0008L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0011L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0012L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0013L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("Replace label HighTechGuns speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0102L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_99Lam', 1, 0, , 0, false);
HighTechGunsPremature:
    Log("Sam has scanned the crates before Lambert could give the objective.");
    ChangeVariableValue(HighTechGunPremature, 1, PEDVMT_SetTo);
HighTechGuns:
    Log("Lambert comments that the gun the guard is carrying is pretty high tech.  Tells Sam to scan the bar codes on the crates to trace them.");
    SendPatternEvent('Objectives', 'AddScanObjective');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_01_Lighthouse_Communications", "Speech_0128L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_98Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0001L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0002L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_07Fis', 0, 0, , 0, false);
    CheckVariables(HighTechGunPremature, PEDOT_Equal, 1, 'FirstBarcodePremature');
    SendPatternEvent('Objectives', 'ScanCrateObjectivePopup');
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0003L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_08Lam', 1, 0, , 0, false);
    SendPatternEvent('Objectives', 'EEVPopupHint');
    EndConversation(false);
HighTechSkip:
    End();
    Log("Replace label HighTechGuns speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0103L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_98Lam', 1, 0, , 0, false);
    Log("Lambert's Barcode Communications");
FirstBarcodePremature:
    EndConversation(false);
FirstBarcode:
    Log("Triggered when Sam scans the first barcode");
    SendPatternEvent('God', 'HighTechCommTriggered');
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0014L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_09Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0015L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    Log("conversation ended");
    End();
SecondToLastBarcode:
    Log("Triggered when Sam scans the second to last barcode");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0016L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_11Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
LastBarcode:
    Log("Sam scans the last barcode.");
    BeginConversation(TR_HEADQUARTER, 2, Localize("P_01_Lighthouse_Communications", "Speech_0129L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_97Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0018L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_12Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0019L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_13Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0020L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_14Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0021L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_15Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("Replace label LastBarcode speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0104L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_000_97Lam', 1, 0, , 0, false);
    Log("Lambert's Morgenholt Communications");
MorgenholtRoom:
    Log("Triggered as Sam enters the Morgenholt room");
    SendPatternEvent('Objectives', 'NoMorgenholtObjective');
    ChangeVariableValue(LambertMorgenholtSpeechInterrupted, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_01_Lighthouse_Communications", "Speech_0130L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0022L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0023L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0024L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0025L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0026L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    ChangeVariableValue(LambertMorgenholtSpeechInterrupted, 0, PEDVMT_SetTo);
    End();
    Log("Replace label MorgenholtRoom speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0105L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_99Lam', 1, 0, , 0, false);
MorgenholtInteraction:
    Log("Triggered if Sam interacts with Morgenholt's corpse");
    CheckVariables(MorgenholtInteractShot, PEDOT_Equal, 1, 'SkipMorgenholtShoot');
    CheckVariables(LambertMorgenholtSpeechInterrupted, PEDOT_Equal, 1, 'SkipMorgenholtShoot');
    ChangeVariableValue(MorgenholtInteractShot, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 4, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0027L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0028L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0029L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_08Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0030L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_09Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
MorgenholtShoot:
    Log("Triggered if Sam shoots Morgeholt's corpse.");
    CheckVariables(MorgenholtInteractShot, PEDOT_Equal, 1, 'SkipMorgenholtShoot');
    SendPatternEvent('NPCControl2', 'MorgenholtShotReact');
    ChangeVariableValue(MorgenholtInteractShot, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 4, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0031L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_10Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0032L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_11Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0033L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_12Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0034L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_010_13Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SkipMorgenholtShoot:
    Log("Skipping Dignity or Morgenholt shot comm");
    ChangeVariableValue(LambertMorgenholtSpeechInterrupted, 0, PEDVMT_SetTo);
    End();
    Log("Lambert's Lacerda Communications");
ScratchLacerda:
    Log("Lambert scratches the Lacerda objective.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gLacerdaObjectiveComplete, PEDOT_Equal, 1, 'SkipScratchLacerda');
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Communications", "Note_0121L");
    SendPatternEvent('Objectives', 'ScratchLacerda');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_01_Lighthouse_Communications", "Speech_0131L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_020_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0035L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_020_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0040L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_020_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0041L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_020_03Lam', 1, 0, , 0, false);
    EndConversation(false);
SkipScratchLacerda:
    End();
ScratchLacerdaShortPause:
    Log("Plays the short Scratch Lacerda speech, with a pause before.");
    ChangeVariableValue(SkipNote, 1, PEDVMT_SetTo);
ScratchLacerdaShort:
    Log("Shorter Scratch Lacerda Speech");
    CheckVariables(V01_Lighthouse(Level.VarObject).gLacerdaObjectiveComplete, PEDOT_Equal, 1, 'SkipScratchLacerda');
    CheckVariables(SkipNote, PEDOT_Equal, 1, 'ScratchTheObjectiveHere');
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Communications", "Note_0126L");
ScratchTheObjectiveHere:
    SendPatternEvent('Objectives', 'ScratchLacerda');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0106L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_020_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("Labert's Alarm Related Communications");
LambertInfoTemporary:
    Log("Informs Sam of no alarms on this map.");
    Log("Check to see if Grim has given the data objective.  ");
    CheckVariables(DataObjSet, PEDOT_Equal, 0, 'LambertTemporaryPause');
    CheckVariables(V01_Lighthouse(Level.VarObject).gCaptainGrabbed, PEDOT_Equal, 1, 'LambertTemporaryPauseForCaptain');
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Communications", "Note_0140L");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0042L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_030_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0107L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_030_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
LambertTemporaryPause:
    Log("Grim hasn't given her data objective.  Chill out for a sec and let her speak.");
    ChangeVariableValue(LambertTemporaryPause, 1, PEDVMT_SetTo);
    Jump('GrimDataObj');
LambertTemporaryPauseForCaptain:
    Log("The Captain is grabbed at the moment.  Wait to give the info about the temporary setup...");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gCaptainGrabbed, 2, PEDVMT_SetTo);
    End();
LambertPrimariesComplete:
    Log("Lambert tells Sam to finish his objectives");
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Communications", "Note_0141L");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0045L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_040_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0108L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_040_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("Grimsdottir's Morgenholt Communications");
GrimDataObj:
    CheckVariables(DataObjSet, PEDOT_Equal, 1, 'SkipGrimDataObj');
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtObjectiveComplete, PEDOT_Equal, 1, 'ContinueGrimData');
    Log("Lambert's comm about Morgenholt has been skipped somehow.  Complete the objective anyway.");
    SendPatternEvent('Objectives', 'NoMorgenholtObjective');
ContinueGrimData:
    Log("Start the captain's waiting animations in the Front Courtyard");
    SendPatternEvent('IntCaptain', 'Anim_Segundo');
    ChangeVariableValue(DataObjSet, 1, PEDVMT_SetTo);
    Log("Grim gets Sam to erase the data recovered from Morgenholt");
    Log("Using LAMBERT pawn instead of Grimsdottir, because Grim pawn doesn't exist.");
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Communications", "Note_0142L");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_01_Lighthouse_Communications", "Speech_0132L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_99Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0046L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0047L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_02Fis', 0, 0, , 0, false);
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtTechTakenOut, PEDOT_Equal, 1, 'TechDead');
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0048L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_03Gri', 1, 0, , 0, false);
    Jump('GoOn');
TechDead:
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0049L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_04Gri', 1, 0, , 0, false);
GoOn:
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0050L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_05Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0051L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_06Gri', 1, 0, , 0, false);
    EndConversation(false);
    CheckVariables(LambertTemporaryPause, PEDOT_Equal, 1, 'LambertInfoTemporary');
SkipGrimDataObj:
    End();
    Log("Replace label GrimDataObj speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0109L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_99Gri', 1, 0, , 0, false);
GrimComputerFoundLong:
    Log("Sam returns to the SW tower from the lookout, and hasn't accessed the server yet.");
    Log("Disabled until it can be fixed properly like.");
SkipGrimComputerFound:
    End();
GrimComputerFound:
    Log("Short version - Sam is near the tech's computer.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gServerObjectiveComplete, PEDOT_Equal, 1, 'SkipGrimComputerFound');
    CheckVariables(ComputerFoundLongPlayed, PEDOT_Equal, 1, 'SkipGrimComputerFound');
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0110L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
GrimComputerHack:
    Log("Triggered when Sam wipes the computer.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gServerObjectiveComplete, PEDOT_Equal, 1, 'SkipGrimComputerHack');
    Log("Completes Primary Objective OBJ_01_P_10");
    SendPatternEvent('Objectives', 'DataDestroyed');
    BeginConversation(TR_HEADQUARTER, 2, Localize("P_01_Lighthouse_Communications", "Speech_0133L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_97Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0063L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_10Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0064L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_11Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0065L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_12Gri', 1, 0, , 0, false);
    EndConversation(false);
SkipGrimComputerHack:
    End();
    Log("Replace label GimComputerHack speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0111L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_100_97Gri', 1, 0, , 0, false);
GrimRadioHeardLongDelay:
    Log("Plays Grim's radio heard speech after longer delay.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, PEDOT_Equal, 1, 'GrimRadioSkip');
GrimRadioHeardDelay:
    Log("Plays Grim's radio heard speech after a delay.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, PEDOT_Equal, 1, 'GrimRadioSkip');
GrimRadioHeard:
    Log("Triggered if Sam hears the radio conversation");
    CheckVariables(V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, PEDOT_Equal, 1, 'GrimRadioSkip');
    SendPatternEvent('Objectives', 'EquipmentSourceFound');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_01_Lighthouse_Communications", "Speech_0134L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_99Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0066L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0067L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0068L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0069L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0070L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0071L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0072L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_07Gri', 1, 0, , 0, false);
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_Communications", "Note_0124L");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0073L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_08Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0074L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_09Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0075L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    Log("Completes Primary Objective OBJ_01_P_30");
GrimRadioSkip:
    End();
    Log("Replace label GrimRadioHeard speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0112L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_99Gri', 1, 0, , 0, false);
GrimRadioDestroyNoConv:
    Log("Triggered if Sam destroys the radio before the technician has a conversation");
    SendUnrealEvent('MariaNarcissaFileCabinet', 'INTERACTION_Activate');
    BeginConversation(TR_HEADQUARTER, 2, Localize("P_01_Lighthouse_Communications", "Speech_0135L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_98Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0076L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_11Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0077L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_12Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0078L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_13Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0081L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_14Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("Replace label GrimRadioDestroyNoConv speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0113L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_98Gri', 1, 0, , 0, false);
GrimKillOperatorNoConv:
    Log("Triggered if Sam kills the radio operator before the technician has a conversation");
    CheckVariables(V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, PEDOT_Equal, 1, 'GrimRadioSkip');
    SendUnrealEvent('MariaNarcissaFileCabinet', 'INTERACTION_Activate');
    BeginConversation(TR_HEADQUARTER, 2, Localize("P_01_Lighthouse_Communications", "Speech_0136L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_97Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0082L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_15Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0083L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_16Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0084L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_17Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0085L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_18Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("Replace label GrimKillOperatorNoConv speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0114L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_97Gri', 1, 0, , 0, false);
GrimRadioDestroy:
    Log("Triggered if Sam destroys the radio after the technician has the conversation");
    BeginConversation(TR_HEADQUARTER, 3, Localize("P_01_Lighthouse_Communications", "Speech_0137L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_96Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0086L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_19Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0087L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_20Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0088L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_21Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0089L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_22Fis', 0, 0, , 0, false);
    EndConversation(false);
    MultipleCheck(1, 2, 0, 0, 2, 1, 0, 0, 0, V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, 0, 0, 0, 0, 0, 0, 'GrimRadioHeardDelay');
    MultipleCheck(1, 2, 0, 0, 2, 1, 0, 0, 2, V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, 0, 0, 0, 0, 0, 0, 'GrimRadioHeardDelay');
    End();
    Log("Replace label GrimRadioDestroy speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0115L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_96Gri', 1, 0, , 0, false);
GrimRadioDestroyKillBeforeConv:
    Log("Triggered if Sam kills the radioman and destroys the radio at the same time, but before the operator finishes his conversation.");
    SendUnrealEvent('MariaNarcissaFileCabinet', 'INTERACTION_Activate');
    BeginConversation(TR_HEADQUARTER, 2, Localize("P_01_Lighthouse_Communications", "Speech_0138L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_95Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0090L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_23Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0091L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_24Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0092L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_25Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0093L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_26Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0094L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_27Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0095L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_28Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0096L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_29Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0097L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_30Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("Replace label GrimRadioDestroyKillBeforeConv speeches with below if needed");
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0116L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_95Gri', 1, 0, , 0, false);
GrimRadioDestroyKillAfterConv:
    Log("Triggered if Sam kills the radioman and destroys the radio at the same time after the operator finishes his conversation.");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0098L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_31Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0099L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_32Fis', 0, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0100L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_33Gri', 1, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0101L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_34Fis', 0, 0, , 0, false);
    EndConversation(false);
    CheckVariables(V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, PEDOT_Equal, 0, 'GrimRadioHeardDelay');
    End();
GrimFileAccess:
    Log("The player has accessed the file cabinet.  Route accordingly.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, PEDOT_Equal, 1, 'GrimRadioSkip');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioGuyDead, PEDOT_Equal, 1, 'GrimRadioHeardDelay');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioDestroyed, PEDOT_Equal, 1, 'GrimRadioHeard');
    CheckVariables(V01_Lighthouse(Level.VarObject).gGrimMariaNarcissaNoted, PEDOT_Equal, 1, 'GrimRadioHeard');
    Jump('GrimPrematureFileAccess');
GrimPrematureFileAccess:
    Log("Triggered if Sam tries to access a file cabinet prematurely.");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Communications", "Speech_0117L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_COM_01_110_35Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

