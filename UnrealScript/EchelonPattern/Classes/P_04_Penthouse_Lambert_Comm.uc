//=============================================================================
// P_04_Penthouse_Lambert_Comm
//=============================================================================
class P_04_Penthouse_Lambert_Comm extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int BP01_killer;
var int BP01_regular;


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

    strOutput = strOutput @ "BP01_killer =" @ BP01_killer $ "LINE_BREAK";
    strOutput = strOutput @ "BP01_regular =" @ BP01_regular $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EAIGenericNPC29')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    BP01_killer = 0;
    BP01_regular = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This Pattern deals with all the communications sent by Lambert during the mission");
    Log("These Labels deal with all the recommandations and objectives given by Lambert");
Intro:
    Log("this Label is Lambert's introduction of what will happen in this map");
    SendUnrealEvent('ExtractionPopUpVolume1');
    SendUnrealEvent('ExtractionPopUpVolume2');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0001L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0029L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0030L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0031L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0032L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Intro_S:
    Log("Summary of the intro");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0121L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Elevator:
    Log("************************** Label launched when Sam is in the corridor ****************");
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Lambert_Comm", "Note_0154L");
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Lambert_Comm", "Note_0155L");
    Sleep(2 + FRand() * (6 - 2));
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'Elevator_K');
Elevator_F:
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_04_Penthouse_Lambert_Comm", "Speech_0160L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_020_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0093L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_020_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0094L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_020_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0095L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_020_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Elevator_K:
    Log("******************** lambert communication if Sam is a killer **********************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0096L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_020_89Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Elevator_S:
    Log("************************** Summary of the elevator comm *************************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0097L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_020_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Mercs:
    Log("This label is launched when Sam reaches the penthouse");
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'Mercs_K');
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'Mercs_S');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_04_Penthouse_Lambert_Comm", "Speech_0161L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_98Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0003L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0037L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_08Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0038L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_09Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Mercs_K:
    Log("**************************** Mercs com if Sam is a killer ***********************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0098L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_89Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Mercs_S:
    Log("****************************** summary of the mercs comm ********************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0100L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_98Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Plans_S:
    Log("*************************** Summary of the comm about the plans *****************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0101L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
IRcams:
    Log("This Labels deals with the informations that Lambert gives to Sam about the IR cams");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_04_Penthouse_Lambert_Comm", "Speech_0162L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_200_99Red', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0006L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_200_01Red', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0007L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_200_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0008L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_200_03Red', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0070L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_200_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
IRcams_S:
    Log("************************** summary of the IRcams objective **********************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0112L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_200_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
RoofTop_Lasers:
    Log("This Label is launched when Sam is near the rooftop door");
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'end');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0013L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0054L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_02Fis', 0, 0, , 0, false);
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_PanicRoom, PEDOT_Equal, 1, 'MagDoor_PanicRoom');
    CheckVariables(V04_Penthouse(Level.VarObject).Help1, PEDOT_Equal, 1, 'MagDoor_Plans');
MagDoor:
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0055L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_03Gri', 1, 0, , 0, false);
    Jump('MAgDoor_end');
MagDoor_Plans:
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0119L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_04Gri', 1, 0, , 0, false);
    Jump('MAgDoor_end');
MagDoor_PanicRoom:
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0120L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_05Gri', 1, 0, , 0, false);
MAgDoor_end:
    EndConversation(false);
    End();
Magdoor_S_1:
    Log("********* first summary for the locked doors *********** ");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0127L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_97Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
MagDoor_S_2:
    Log("************* 2nd summary for the locked doors ************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0128L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
MagDoor_S_3:
    Log("*********** Third summary about the magdoor **************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0129L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("These labels are used when Sam has completed an objective ");
    Log("These labels deals with the success of all primary objectives");
WD_PO0:
    Log("Lamb***************************WD_PO0********************************");
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Lambert_Comm", "Note_0158L");
    Log("Lamb****************************WD_PO0 BeforeSend******************************");
    SendPatternEvent('Obj', 'PO0_OK');
    Log("Lamb***************************WD_PO0 AfterSend******************************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Fisher_in_penthouse, 1, PEDVMT_SetTo);
    SendPatternEvent('AS', 'CheckAlertLevel_1');
    AttacksNeverKill(true);
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'end');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_04_Penthouse_Lambert_Comm", "Speech_0163L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_99Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0014L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0033L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0034L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0035L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0036L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
WD_PO2:
    Log("");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 2, Localize("P_04_Penthouse_Lambert_Comm", "Speech_0164L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_96Lam', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0015L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_10Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0039L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_11Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0040L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_12Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0041L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_13Fis', 0, 0, , 0, false);
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'End_Conv_Po2');
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'End_Conv_Po2');
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0042L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_14Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0043L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_15Fis', 0, 0, , 0, false);
End_Conv_Po2:
    EndConversation(false);
    End();
WD_PO2_K:
    Log("************************ objectif 2 done if Sam is a killer **********************");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0102L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_97Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
WD_PO2_S:
    Log("*********************** Summary of the previous communication ******************");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0099L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_030_96Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
WD_PO2_Computer:
    Log("************************** Sam has completed this objective by finding the info on a computer **************************");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0106L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_120_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0107L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_120_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0108L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_120_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0109L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_120_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0110L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_120_05Gri', 1, 0, , 0, false);
    EndConversation(false);
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'end');
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'end');
    Jump('WD_PO2_S');
    End();
WD_PO1:
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'WD_PO1_K');
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'WD_PO1_S');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_04_Penthouse_Lambert_Comm", "Speech_0165L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_96Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0016L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_06Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0056L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0057L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_08Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0058L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_09Fis', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0059L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_10Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0060L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_11Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0061L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_12Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0062L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_13Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
WD_PO1_K:
    Log("************************* comm about Dvorak if Sam is a killer *******************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0104L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_89Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
WD_PO1_S:
    Log("************ Summary for Primary objective 1 ****************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0126L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_110_96Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
    End();
    Log("This label deals with the extraction messages");
Extraction:
    Log("*********************** Message received when Sam has the Stack **************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0139L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_46Fis', 0, 0, , 0, false);
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V04_Penthouse(Level.VarObject).Sam_seer, V04_Penthouse(Level.VarObject).BaseAlert, V04_Penthouse(Level.VarObject).Primaries_done, 0, 0, 0, 1, 0, 'Extract');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V04_Penthouse(Level.VarObject).Sam_seer, V04_Penthouse(Level.VarObject).BaseAlert, V04_Penthouse(Level.VarObject).Primaries_done, 0, 0, 0, 0, 0, 'CompleteAndExtract');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V04_Penthouse(Level.VarObject).Sam_seer, V04_Penthouse(Level.VarObject).BaseAlert, V04_Penthouse(Level.VarObject).Primaries_done, 0, 0, 1, 1, 0, 'Extract_BA');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V04_Penthouse(Level.VarObject).Sam_seer, V04_Penthouse(Level.VarObject).BaseAlert, V04_Penthouse(Level.VarObject).Primaries_done, 0, 0, 1, 0, 0, 'CompleteAndExtract_BA');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V04_Penthouse(Level.VarObject).Sam_seer, V04_Penthouse(Level.VarObject).BaseAlert, V04_Penthouse(Level.VarObject).Primaries_done, 0, 1, 1, 1, 0, 'Extract_BA');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V04_Penthouse(Level.VarObject).Sam_seer, V04_Penthouse(Level.VarObject).BaseAlert, V04_Penthouse(Level.VarObject).Primaries_done, 0, 1, 1, 0, 0, 'CompleteAndExtract_BA');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V04_Penthouse(Level.VarObject).Sam_seer, V04_Penthouse(Level.VarObject).BaseAlert, V04_Penthouse(Level.VarObject).Primaries_done, 0, 1, 0, 1, 0, 'Extract_Seer');
    MultipleCheck(2, 2, 2, 0, 1, 1, 1, 0, V04_Penthouse(Level.VarObject).Sam_seer, V04_Penthouse(Level.VarObject).BaseAlert, V04_Penthouse(Level.VarObject).Primaries_done, 0, 1, 0, 0, 0, 'CompleteAndExtract_Seer');
    End();
Extract:
    Log("****************** Sam has completed all the objectives  *****************");
    Sleep(1);
    SendPatternEvent('obj', 'PEorFO');
    SendUnrealEvent('ExtractionPopUpVolume1');
    SendUnrealEvent('ExtractionPopUpVolume2');
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0140L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_47Lam', 1, 0, , 0, false);
    SendPatternEvent('Popups', 'ExtractionPopUp');
    Jump('Extraction_end');
CompleteAndExtract:
    Log("****************** Sam must complete his primaries before extraction ******************");
    SendPatternEvent('obj', 'PEorFO');
    SendUnrealEvent('ExtractionPopUpVolume1');
    SendUnrealEvent('ExtractionPopUpVolume2');
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0141L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_49Lam', 1, 0, , 0, false);
    SendPatternEvent('Popups', 'ExtractionPopUp');
    Jump('Extraction_end');
Extract_BA:
    Log("***************** Sam has completed all the primaries but is on Base Alert *****************");
    SendPatternEvent('obj', 'PEorFO');
    SendUnrealEvent('ExtractionPopUpVolume1');
    SendUnrealEvent('ExtractionPopUpVolume2');
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0156L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_47Lam', 1, 0, , 0, false);
    SendPatternEvent('Popups', 'ExtractionPopUp');
    Jump('Extraction_end');
CompleteAndExtract_BA:
    Log("**************** Base Alert. Sam must complete his primaries before leaving ****************");
    SendPatternEvent('obj', 'PEorFO');
    SendUnrealEvent('ExtractionPopUpVolume1');
    SendUnrealEvent('ExtractionPopUpVolume2');
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0157L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_49Lam', 1, 0, , 0, false);
    SendPatternEvent('Popups', 'ExtractionPopUp');
    Jump('Extraction_end');
Extract_Seer:
    Log("****************** Sam is a seer and has to extract ***************");
    SendPatternEvent('obj', 'PEorFO');
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0145L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_35Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0146L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_36Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0147L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_37Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0148L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_38Fis', 0, 0, , 0, false);
    Jump('Extract');
CompleteAndExtract_Seer:
    Log("**************** Sam is a seer, he needs to complete objectives before leaving ****************");
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0149L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_35Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0150L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_36Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0151L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_37Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0152L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_38Fis', 0, 0, , 0, false);
    Jump('CompleteAndExtract');
Extraction_end:
    Log("****************** Fisher in on his way back *******************");
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0142L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_48Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("This label deals with the success of the secondary objective");
WD_SO1:
    Log("");
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'WD_SO1_S');
    BeginConversation(TR_HEADQUARTER, 2, Localize("P_04_Penthouse_Lambert_Comm", "Speech_0166L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_130_99Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0019L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_130_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0065L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_130_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0066L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_130_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0067L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_130_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0068L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_130_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0069L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_130_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
WD_SO1_S:
    Log("**************************** Summary of the comm coming after the success of the secondary objective ***************************** ");
    Sleep(1);
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0111L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_130_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("These labels deal with the success of all opportunity objectives");
WD_OP1:
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).PO1_done, PEDOT_Equal, 1, 'end');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_04_Penthouse_Lambert_Comm", "Speech_0167L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_100_99Gri', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0020L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_100_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0049L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_100_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0050L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_100_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0051L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_100_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0052L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_100_05Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0053L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_100_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
WD_OP1_S:
    Log("*********** Summary of opportunity objective 1 completed **************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0125L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_100_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
WD_OP2:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_04_Penthouse_Lambert_Comm", "Speech_0168L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_98Red', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0021L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_05Red', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0077L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_06Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
WD_OP2_S:
    Log("************************ Summary of the WD_OP2 comm **************************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0118L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_98Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("This Label deals with the success of The Bump primary objective");
WD_BP01_K:
    Log("");
    CheckVariables(BP01_killer, PEDOT_Equal, 1, 'end');
    ChangeVariableValue(BP01_killer, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0153L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_89Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
WD_BP01:
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'WD_BP01_K');
    CheckVariables(BP01_regular, PEDOT_Equal, 1, 'end');
    ChangeVariableValue(BP01_regular, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0022L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0044L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0045L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_03Lam', 1, 0, , 0, false);
    CheckVariables(V04_Penthouse(Level.VarObject).PO1_done, PEDOT_Equal, 0, 'WD_BP01_end');
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0046L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_04Fis', 0, 0, , 0, false);
    CheckVariables(V04_Penthouse(Level.VarObject).PO4, PEDOT_Equal, 1, 'BP_extract');
    CheckVariables(V04_Penthouse(Level.VarObject).retrieve_Outputs, PEDOT_Equal, 1, 'Sample');
Dvorak:
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0047L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_05Lam', 1, 0, , 0, false);
    Jump('WD_BP01_end');
Sample:
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0122L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_06Lam', 1, 0, , 0, false);
    Jump('WD_BP01_end');
BP_extract:
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0123L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_07Lam', 1, 0, , 0, false);
    Jump('WD_BP01_end');
WD_BP01_end:
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0048L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_08Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
WD_BP01_C:
    Log("************************* Sam has accomplished bump primary and has to extract ************************************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0103L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_98Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
WD_BP01_S:
    Log("***************************** summary of bump primary success communications *****************************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0105L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_98Lam', 1, 0, , 0, false);
    EndConversation(false);
WD_BP01_S_2:
    Log("************** summary of bump primary complete if Sam has not complete all the objectives **************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0124L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_040_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("These Labels deal with all the communications given when Sam has failed to do his duty.");
IRcams_failed:
    Log("******************************  Comms when Sam has destroyed a camera ************************");
    CheckAlertLevel(3, 'end');
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'end');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_04_Penthouse_Lambert_Comm", "Speech_0169L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_97Red', 1, -1, , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0113L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_07Red', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0114L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_08Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0115L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_09Red', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0116L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
IRcams_Failed_S:
    Log("*********************** Summary of the IRcams failed comm **********************");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Lambert_Comm", "Speech_0117L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_97Red', 1, 0, , 0, false);
    EndConversation(false);
end:
    End();
PEDEnd:
    End();
}

