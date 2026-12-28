//=============================================================================
// P_03_Bank_Communications
//=============================================================================
class P_03_Bank_Communications extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int BaseAlertSpokeOfInVault;
var int NoExtractTold;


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

    strOutput = strOutput @ "BaseAlertSpokeOfInVault =" @ BaseAlertSpokeOfInVault $ "LINE_BREAK";
    strOutput = strOutput @ "NoExtractTold =" @ NoExtractTold $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EAIGenericNPC20')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    BaseAlertSpokeOfInVault = 0;
    NoExtractTold = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles all HQ communications for the bank.");
BriefingsCommunications:
    Log("Briefings before mission.");
    Speech(Localize("P_03_Bank_Communications", "Speech_0207L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_BRF_03_000_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0208L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_BRF_03_000_02Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0209L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_BRF_03_000_03Red', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0210L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_BRF_03_000_04Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0211L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_BRF_03_000_05Par', 1, 0, , 0, false);
    End();
TVCommunications:
    Log("tv comms");
    Speech(Localize("P_03_Bank_Communications", "Speech_0252L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_SPC_03_010_01ODe', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0253L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_SPC_03_010_03ODe', 1, 0, , 0, false);
    End();
AlarmOneCommunications:
    Log("Alarm one comm");
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Communications", "POPUPMESSAGE_0265", false, false);
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0224L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_070_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AlarmTwoCommunications:
    Log("Alarm two comm");
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Communications", "POPUPMESSAGE_0266", false, false);
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0225L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_070_02Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AlarmThreeCommunications:
    Log("Alarm three comm");
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Communications", "POPUPMESSAGE_0267", false, false);
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0226L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_070_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
IntroGardenCommunications:
    Log("Comm at start of mission.");
    Sleep(45 + FRand() * (50 - 45));
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0272L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_100_99Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0027L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_100_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0028L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_100_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0029L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_100_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0030L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_100_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0031L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_100_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0032L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_100_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0033L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_100_07Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0034L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_100_08Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummIntroGarden:
    Log("summary of above comm");
    Speech(Localize("P_03_Bank_Communications", "Speech_0228L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_100_99Gri', 1, 0, , 0, false);
    End();
RoofWindowsCommunications:
    Log("When Sam is informed about the roof windows being locked.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummRoofWindows');
    CheckAlertLevel(3, 'SummRoofWindows');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0273L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_98Fis', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0111L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0114L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummRoofWindows:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0229L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_98Fis', 1, 0, , 0, false);
    EndConversation(false);
    End();
LockDoneCommunications:
    Log("When Sam has turned off the breaker on the rrof.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummLockDone');
    CheckAlertLevel(3, 'SummLockDone');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0274L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_99Gri', 1, 1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0115L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_03Gri', 1, 1, , 0, false);
    AddNote("Localization\\P_03_Bank", "P_03_Bank_Communications", "Note_0254L");
    Speech(Localize("P_03_Bank_Communications", "Speech_0118L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0119L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0120L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0121L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_07Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummLockDone:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0230L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_110_99Gri', 1, 1, , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_03_Bank", "P_03_Bank_Communications", "Note_0259L");
    End();
RoofBriefCommunications:
    Log("Comm when Sam reaches the roof, or the main lobby through the main doors.");
    RemoveObjectiveFromMission("EnterIt", PSOS_Completed);
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummAfterSerial');
    CheckAlertLevel(3, 'SummAfterSerial');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0275L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_300_98Tur', 1, 2, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0050L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_300_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0053L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_300_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0054L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_300_03Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0057L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_300_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0060L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_300_05Tur', 1, 2, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0256L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_300_10Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0257L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_300_11Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0258L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_300_12Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummAfterSerial:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0238L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_300_98Tur', 1, 2, , 0, false);
    EndConversation(false);
    End();
ReceptionGridCommunications:
    Log("When Sam reaches the stairs leading to the second floor.");
    AddNote("Localization\\P_03_Bank", "P_03_Bank_Communications", "Note_0260L");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummReceptionGrid');
    CheckAlertLevel(3, 'SummReceptionGrid');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0276L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_120_99Gri', 1, 1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0122L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_120_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0123L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_120_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0124L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_120_03Gri', 1, 1, , 0, false);
    EndConversation(false);
    End();
SummReceptionGrid:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0231L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_120_99Gri', 1, 1, , 0, false);
    EndConversation(false);
    End();
PresHackDoneCommunications:
    Log("When Sam first accesse the president's cpu.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0074L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_01Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
VPHackDoneCommunications:
    Log("When Sam first accesse the vice-president's cpu.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0075L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_02Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
SecHackDoneCommunications:
    Log("When Sam first accesse the security's cpu.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0076L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_03Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
TwoHackDonePresCommunications:
    Log("When Sam has done two hacks, the president cpu left.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0077L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_04Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
TwoHackDoneVPCommunications:
    Log("When Sam has done two hacks, the vice-president cpu left.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0078L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_05Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
TwoHackDoneSecCommunications:
    Log("When Sam has done two hacks, the security cpu left.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0079L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_06Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
ThreeHacksDoneCommunications:
    Log("When Sam has done all three hacks, granting access to the vault area.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummThreeHacksDone');
    CheckAlertLevel(3, 'SummThreeHacksDone');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0277L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_99Tur', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0080L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_07Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0081L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_08Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0083L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_09Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0084L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummThreeHacksDone:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0239L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_310_99Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
DepositBoxCommunications:
    Log("When Sam enters the small vault.");
    SendPatternEvent('Obj', 'RemindBumpObjective');
    SendUnrealEvent('BoxInVault', 'Toggle');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummDepositBox');
    CheckAlertLevel(3, 'SummDepositBox');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0278L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_200_97Red', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0085L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_200_01Red', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0086L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_200_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0087L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_200_03Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummDepositBox:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0234L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_200_97Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
DepositBoxGotCommunications:
    Log("When Sam has opened the deposit box.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummDepositBoxGot');
    CheckAlertLevel(3, 'SummDepositBoxGot');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0279L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_320_99Tur', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0088L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_320_01Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0089L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_320_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0090L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_320_03Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0091L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_320_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0092L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_320_05Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummDepositBoxGot:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0240L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_320_99Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
InFrontOfVaultCommunications:
    Log("When Sam is in front of the main vault door after having picked up the package.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'InFrontOfVault');
    CheckAlertLevel(3, 'InFrontOfVault');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0280L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_99Tur', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0095L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_01Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0096L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0097L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_03Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0098L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
InFrontOfVault:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0241L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_99Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
HowToDualLockCommunications:
    Log("When Sam is dual lockpicking.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummHowToDualLock');
    CheckAlertLevel(3, 'SummHowToDualLock');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0281L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_98Tur', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0249L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_05Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0250L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummHowToDualLock:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0251L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_98Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
DualLockDone:
    Log("Once Sam has managed to do the dual lockpicking.");
    SendUnrealEvent('EC4InteractionEMP');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummDualLockDone');
    CheckAlertLevel(3, 'SummDualLockDone');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0282L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_97Tur', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0103L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_07Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummDualLockDone:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0242L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_97Tur', 1, 0, , 0, false);
    EndConversation(false);
    End();
VaultOpeningCommunications:
    Log("When the main vault door is opening.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummVaultOpening');
    CheckAlertLevel(3, 'SummVaultOpening');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0283L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_96Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0106L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_08Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0107L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_09Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0108L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_10Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummVaultOpening:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0243L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_330_96Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
OpportunityFirstCommunications:
    Log("When Sam plants the first e-mail.");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0284L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_97Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0002L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0003L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0004L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0005L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0082L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummOpportunityFirst:
    Log("Summary of above");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0212L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_97Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
OpportunityFourthCommunications:
    Log("When Sam plants the fourth e-mail.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0006L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0007L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0008L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_08Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
OpportunitySeventhCommunications:
    Log("When Sam plants the before last e-mail.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0009L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_09Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0010L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
OpportunityLastCommunications:
    Log("When Sam plants the last e-mail.");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0285L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_98Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0011L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_11Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0012L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_12Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0013L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_13Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0014L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_14Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummOpportunityLast:
    Log("Summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0213L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_98Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
OppComputerDestroyed:
    Log("If Sam destroys a computer before planting an e-mail on it.");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0286L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0017L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_15Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0018L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_16Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0019L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_17Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummOppComputerDestroyed:
    Log("Summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0214L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_010_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
MoneyGottenCommunications:
    Log("Comm when Sam grabs the money.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummMoneyGotten');
    CheckAlertLevel(3, 'SummMoneyGotten');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0287L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_020_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0023L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_020_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0024L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_020_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0025L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_020_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0026L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_020_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummMoneyGotten:
    Log("Summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0215L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_020_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
InfoGottenCommunications:
    Log("Comm when Sam accesses the main vault server.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummInfoGotten');
    CheckAlertLevel(3, 'SummInfoGotten');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0288L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_99Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0036L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0043L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0044L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0045L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0046L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_05Gri', 1, 0, , 0, false);
    CheckVariables(V03_Bank(Level.VarObject).SecondaryDone, PEDOT_Equal, 1, 'InfoGottenJumpCommunications');
    Speech(Localize("P_03_Bank_Communications", "Speech_0047L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0048L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_07Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummInfoGotten:
    Log("summary of above comm");
    CheckVariables(V03_Bank(Level.VarObject).SecondaryDone, PEDOT_Equal, 1, 'SummInfoGottenJump');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0232L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
InfoGottenJumpCommunications:
    Log("Where pattern jump to give different dialog when getting the info in the vault, if secondary done.");
    Speech(Localize("P_03_Bank_Communications", "Speech_0167L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_08Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0168L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_09Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummInfoGottenJump:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0233L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_130_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
NoExtractCommunications:
    Log("When Sam tries to extract from the garden before doing his primary objectives.");
    CheckVariables(NoExtractTold, PEDOT_Equal, 1, 'TheEndCommunications');
    ChangeVariableValue(NoExtractTold, 1, PEDVMT_SetTo);
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummNoExtract');
    CheckAlertLevel(3, 'SummNoExtract');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0289L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_200_98Red', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0205L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_200_04Red', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0206L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_200_05Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummNoExtract:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0235L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_200_98Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
BaseAlertACommunication:
    Log("When the base is put on alert before primaries done, Lambert talking to Sam.");
    CheckVariables(V03_Bank(Level.VarObject).CamVaultSaw, PEDOT_Equal, 1, 'TheEndCommunications');
    CheckVariables(V03_Bank(Level.VarObject).LasersVaultTripped, PEDOT_Equal, 1, 'TheEndCommunications');
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Communications", "POPUPMESSAGE_0268", false, false);
    BeginConversation(TR_HEADQUARTER, 3, Localize("P_03_Bank_Communications", "Speech_0290L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_98Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0169L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0170L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummBaseAlertA:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0221L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_98Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
BaseAlertBCommunication:
    Log("When the base is put on alert after primaries done, Lambert talking to Sam.");
    CheckVariables(V03_Bank(Level.VarObject).CamVaultSaw, PEDOT_Equal, 1, 'TheEndCommunications');
    CheckVariables(V03_Bank(Level.VarObject).LasersVaultTripped, PEDOT_Equal, 1, 'TheEndCommunications');
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Communications", "POPUPMESSAGE_0269", false, false);
    BeginConversation(TR_HEADQUARTER, 3, Localize("P_03_Bank_Communications", "Speech_0291L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0171L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_07Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0172L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_08Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummBaseAlertB:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0222L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
GoToExtractCommunications:
    Log("When Sam is on his way out.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'GoToExtractBCommunication');
    CheckAlertLevel(3, 'GoToExtractBCommunication');
    Jump('GoToExtractACommunication');
    End();
GoToExtractACommunication:
    Log("When Sam is on his way out after he accomplishes his primaries while base was not on alert.");
    BeginConversation(TR_HEADQUARTER, 2, Localize("P_03_Bank_Communications", "Speech_0292L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_97Lam', 1, 2, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0176L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_01Lam', 1, 2, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0177L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0178L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0179L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummGoToExtractA:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0219L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_97Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
GoToExtractBCommunication:
    Log("When Sam is on his way out after he accomplishes his primaries while base was on alert.");
    BeginConversation(TR_HEADQUARTER, 2, Localize("P_03_Bank_Communications", "Speech_0293L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_96Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0180L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_09Lam', 1, 2, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0181L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummGoToExtractB:
    Log("summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0220L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_050_96Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SecondaryDoneACommunications:
    Log("When Sam finds the file, completing his sec goal before his primary.");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0294L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_030_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0150L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_030_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0153L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_030_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0154L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_030_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0155L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_030_07Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummSecondaryDoneA:
    Log("Summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0216L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_030_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
BustedByLaserCommunications:
    Log("Launched when Sam trips the lasers inside the main vault door.");
    CheckVariables(V03_Bank(Level.VarObject).CamVaultSaw, PEDOT_Equal, 1, 'TheEndCommunications');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 0, 'BustedByLaserJumpCommunications');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0295L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0182L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_01Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0183L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_02Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0187L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0189L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_04Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0190L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0191L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
BustedByLaserJumpCommunications:
    Log("Where laser pattern jumps for different dialog if base wasn't on alert.");
    ChangeVariableValue(BaseAlertSpokeOfInVault, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0296L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_98Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0261L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_01Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0262L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_02Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0192L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_07Gri', 1, 0, , 0, false);
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Communications", "POPUPMESSAGE_0270", false, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0194L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_08Tur', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0195L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_09Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0196L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
BustedByCamCommunications:
    Log("Launched when Sam gets spotted by the camera inside the main vault.");
    CheckVariables(V03_Bank(Level.VarObject).LasersVaultTripped, PEDOT_Equal, 1, 'TheEndCommunications');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 0, 'BustedByCamJumpCommunications');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0297L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0197L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_11Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0198L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_12Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0199L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_13Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0200L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_14Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
BustedByCamJumpCommunications:
    Log("Where camera pattern jumps for different dialog if base wasn't on alert.");
    ChangeVariableValue(BaseAlertSpokeOfInVault, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0298L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_98Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0263L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_11Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0264L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_12Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0201L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_15Gri', 1, 0, , 0, false);
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_Communications", "POPUPMESSAGE_0271", false, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0203L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_16Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0204L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_17Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummBustedInVault:
    Log("summary of the above comms");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0244L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
SummReBustedInVault:
    Log("summary of the above comms");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0245L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_340_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
SmallVaultC4TalkCommunications:
    Log("When Sam nears the small vault, Redding talking to him before the C4 is placed.");
SummSmallVaultC4Talk:
    Log("summary of above comm");
    End();
BumpedDoneCommunications:
    Log("When Sam completes his bumped primary objective.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'SummBumpedDone');
    CheckAlertLevel(3, 'SummBumpedDone');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_03_Bank_Communications", "Speech_0299L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_040_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0144L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_040_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0145L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_040_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0146L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_040_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0147L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_040_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0148L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_040_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0149L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_040_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
SummBumpedDone:
    Log("Summary of above comm");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0218L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_040_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
BonusDoneCommunications:
    Log("When Sam does the bonus objective.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Bank_Communications", "Speech_0223L", "Localization\\P_03_Bank"), Sound'SCX_Voice_03Bank.Play_COM_03_060_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
TheEndCommunications:
    Log("Where patterns are sent to end.");
    End();
PEDEnd:
    End();
}

