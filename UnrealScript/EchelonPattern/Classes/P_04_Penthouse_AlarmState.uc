//=============================================================================
// P_04_Penthouse_AlarmState
//=============================================================================
class P_04_Penthouse_AlarmState extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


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
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with the alarm state of the level");
CheckAlertLevel_1:
    CheckAlertLevel(0, 'Alert_Level_1');
    Log("********* check alarm state 1 **********");
    Sleep(3);
    Jump('CheckAlertLevel_1');
CheckAlertLevel_2:
    CheckAlertLevel(1, 'Alert_Level_2');
    Log("*************** Check alarm state 2 **************");
    Sleep(3);
    Jump('CheckAlertLevel_2');
CheckAlertLevel_3:
    CheckAlertLevel(2, 'Alert_Level_3');
    Log("**************** Check alarm state 3 **************");
    Sleep(3);
    Jump('CheckAlertLevel_3');
CheckAlertBase:
    CheckAlertLevel(3, 'Base_Alert');
    Sleep(3);
    Jump('CheckAlertBase');
Alert_Level_1:
    Log("************** Speech from Lambert for Alarm Level 1 ******************* ");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_AlarmState", "POPUPMESSAGE_0006", false, false);
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_AlarmState", "Speech_0001L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_050_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    Jump('CheckAlertLevel_2');
    End();
Alert_Level_2:
    Log("************ Speech from Lambert for Alarm Level 2 ****************");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_AlarmState", "POPUPMESSAGE_0007", false, false);
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_AlarmState", "Note_0010L");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_AlarmState", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_050_02Lam', 1, 0, , 0, false);
    EndConversation(false);
    Jump('CheckAlertLevel_3');
    End();
Alert_Level_3:
    Log("**************** Speech from Lambert for Alert Level 3 ************");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_AlarmState", "POPUPMESSAGE_0008", false, false);
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_AlarmState", "Note_0011L");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_AlarmState", "Speech_0003L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_050_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    Jump('CheckAlertBase');
    End();
Base_Alert:
    Log("************* Speech from Lambert in Base Alert *****************");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_AlarmState", "POPUPMESSAGE_0009", false, false);
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_AlarmState", "Note_0012L");
    SendPatternEvent('obj', 'BA_ON');
    SendUnrealEvent('CameraA', 'Interaction_DeActivate');
    SendUnrealEvent('CameraB', 'Interaction_DeActivate');
    SendUnrealEvent('CameraC', 'Interaction_DeActivate');
    SendUnrealEvent('CameraD', 'Interaction_DeActivate');
    SendUnrealEvent('CameraE', 'Interaction_DeActivate');
    SendUnrealEvent('CameraF', 'Interaction_DeActivate');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).BaseAlert, 1, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).Primaries_done, PEDOT_Equal, 1, 'Base_Alert_Extraction');
Base_Alert_Complete:
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_AlarmState", "Speech_0004L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_050_04Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Base_Alert_Extraction:
    Log("******************* Sam is on his way to extraction but has raised an alarm ***********************");
    BeginConversation(TR_HEADQUARTER, 3, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_AlarmState", "Speech_0005L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_050_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

