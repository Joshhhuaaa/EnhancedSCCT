//=============================================================================
// P_09_SeoulTwo_HQcom
//=============================================================================
class P_09_SeoulTwo_HQcom extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int airstrike1;
var int firstpilot_com_played;
var int plane_return_played;
var int premature_played;
var int secondpilot_com_played;
var int UAV_played;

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

    strOutput = strOutput @ "airstrike1 =" @ airstrike1 $ "LINE_BREAK";
    strOutput = strOutput @ "firstpilot_com_played =" @ firstpilot_com_played $ "LINE_BREAK";
    strOutput = strOutput @ "plane_return_played =" @ plane_return_played $ "LINE_BREAK";
    strOutput = strOutput @ "premature_played =" @ premature_played $ "LINE_BREAK";
    strOutput = strOutput @ "secondpilot_com_played =" @ secondpilot_com_played $ "LINE_BREAK";
    strOutput = strOutput @ "UAV_played =" @ UAV_played $ "LINE_BREAK";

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
    airstrike1 = 0;
    firstpilot_com_played = 0;
    plane_return_played = 0;
    premature_played = 0;
    secondpilot_com_played = 0;
    UAV_played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("this is all HQ communications for seoul two. ");
Lambert_Start:
    Log("");
    Log("summary to replace where needed");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0047L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_000_99Lam', 1, 0, , 0, false);
    EndConversation(false);
Radar_Objective:
    Log("this tells sam about the radar objective");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0182L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_200_99Red', 1, 0, , 0, false);
    EndConversation(false);
UAV_Spot:
    Log("when sam spots first uav");
    CheckVariables(UAV_played, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(UAV_played, 1, PEDVMT_SetTo);
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).UAV_Obj_Played, 1, PEDVMT_SetTo);
    Sleep(2 + FRand() * (4 - 2));
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0183L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_220_99Red', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0184L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_220_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    ChangeVariableValue(UAV_played, 1, PEDVMT_SetTo);
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).UAV_Obj_Played, 1, PEDVMT_SetTo);
    End();
    Log("IFV dialog");
IFV_Ahead:
    Log("this tells sam about the if");
    AddNote("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_HQcom", "Note_0168L");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0073L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_210_01Red', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0074L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_210_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
IFV01_Destroyed:
    Log("sam destroys ifv one");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0162L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_210_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("summary to replace where needed");
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0081L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_210_99Red', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0163L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_210_03Red', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0164L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_210_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0165L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_210_05Red', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0166L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_210_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0167L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_210_07Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("radar dialog");
RadarA:
    Log("");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0017L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_200_04Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
RadarC:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0107L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_200_05Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
RadarD:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0109L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_200_06Red', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0110L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_200_07Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
RadarE:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0018L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_200_08Red', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0111L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_200_09Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Radar_Fail:
    Log("if sam fails his radar objective. ");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0114L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_200_10Red', 1, 0, , 0, false);
    EndConversation(false);
    CheckVariables(V09_SeoulTwo(Level.VarObject).UAV_Obj_Played, PEDOT_Equal, 1, 'TheEndObjectives');
    Jump('UAV_Spot');
    End();
    Log("summary to replace where needed");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0112L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_200_98Red', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0113L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_200_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("UAV dialogs");
UAV_Info:
    Log("when sam recvovers uav data");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0120L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_220_05Red', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0123L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_220_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0124L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_220_07Red', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0125L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_220_08Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
UAV_Info_Sum:
    Log("UAV summary");
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0126L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_220_99Red', 1, 0, , 0, false);
    End();
    Log("com events all around the e6");
plane_return_getback:
    Log("if both pilots are either safe of not");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0096L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_17Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
plane_return_onepilot:
    Log("if one pilot is safe");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0097L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_18Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0098L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_19Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
premature:
    Log("if Sam goes to the designation point before the plane.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0106L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_37Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Pilots_remarkA:
    Log("repremand from lambert about pilots");
    SendPatternEvent('MarketTwo', 'NK_Out');
    AddNote("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_HQcom", "Note_0161L");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0129L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_12Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0130L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_13Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Pilots_remark_dead:
    Log("comment if sam tries to save dead pilot");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0133L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_36Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
First_Pilot_Saved:
    Log("lambert speaks about saving one pilot");
    CheckVariables(firstpilot_com_played, PEDOT_Equal, 1, 'send1');
    ChangeVariableValue(firstpilot_com_played, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0134L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_16Lam', 1, 0, , 0, false);
    EndConversation(false);
send1:
    SendPatternEvent('Objectives', 'Save_Pilots');
    End();
Pilot_last:
    Log("Triggered if Sam crosses a certain threshold with the second pilot. Trigger once only");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0135L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_20Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0136L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_21Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Pilots_Saved:
    Log("");
    CheckVariables(secondpilot_com_played, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(secondpilot_com_played, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0137L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_22Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0138L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_23Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("MCC events");
MCC_ahead:
    Log("only if sam has mcc as bumped primary");
    CheckVariables(V09_SeoulTwo(Level.VarObject).mcc_ahead_played, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).bumped_objective, PEDOT_Equal, 0, 'TheEndObjectives');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).mcc_ahead_played, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_HQcom", "POPUPMESSAGE_0171", false, false);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0127L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_100_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0128L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_100_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
MCC_Tapped_notneed:
    Log("this plays if Sam taps the MCCbut didnt need to....");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0115L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_100_05Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
MCC_Tapped:
    Log("this plays if Sam taps the MCC before retrieving the data from the plane. ");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0011L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_100_03Gri', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0066L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_100_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
MCC_untapped:
    Log("com if sam has not disabled MCC at this point...");
    PopUpMessage("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_HQcom", "POPUPMESSAGE_0172", false, false);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0067L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_100_06Gri', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0068L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_100_07Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("summary");
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0069L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_100_98Gri', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0070L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_100_99Gri', 1, 0, , 0, false);
    End();
    Log("civilian events");
Civilian_One:
    Log("if sam kills a SK");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0175L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0176L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0177L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_08Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Civilian_Two:
    Log("if sam kills a SK");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0178L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_09Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0179L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_10Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Designation_spot:
    Log("tells sam about designation spot");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0180L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_14Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0181L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_15Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("airstrike dialogs");
Fin:
    Log("reach fin");
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotAsafe, PEDOT_Equal, 0, 'GodForgive');
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotBsafe, PEDOT_Equal, 0, 'GodForgive');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Jump('inbound');
GodForgive:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0185L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_35Fis', 0, 0, , 0, false);
inbound:
    Log("");
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0186L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_24Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0187L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_25Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0188L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_26Pil', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0189L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_27Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0147L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_32Pil', 1, 0, , 0, false);
    Sleep(6);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0148L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_33Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_HQcom", "Speech_0149L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_34Pil', 1, 0, , 0, false);
    Sleep(2);
    SendPatternEvent('Fin', 'Fin');
    EndConversation(false);
    End();
TheEndObjectives:
    Log("where patterns are sent to end");
    End();
PEDEnd:
    End();
}

