//=============================================================================
// P_05_Displace01_InterroOfficeExec
//=============================================================================
class P_05_Displace01_InterroOfficeExec extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int InterroComplete;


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

    strOutput = strOutput @ "InterroComplete =" @ InterroComplete $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    if (!bInit)
    {
		bInit = true;
    InterroComplete = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Interrogation of the office Executive that is on escort with politician");
ProgressCheck:
    Log("This will check where the executive and politician are in their escort and then forward to the proper interrogation");
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'RandomLoop');
    CheckVariables(V05_Displace01(Level.VarObject).MainServerAccessed, PEDOT_Equal, 1, 'InterroAfterMainServer');
    CheckVariables(V05_Displace01(Level.VarObject).ServAlgoRetrieved, PEDOT_Equal, 1, 'InterroWServAlgo');
    CheckVariables(V05_Displace01(Level.VarObject).OfficeExecProgress, PEDOT_Equal, 0, 'InterroBeforeLeavingOffice');
    CheckVariables(V05_Displace01(Level.VarObject).OfficeExecProgress, PEDOT_Equal, 1, 'InterroBetweenOfficeConf');
    CheckVariables(V05_Displace01(Level.VarObject).OfficeExecProgress, PEDOT_Equal, 2, 'InterroInConfMeetingWOServAlgo');
    End();
InterroBeforeLeavingOffice:
    Log("0 - Triggered if Sam grabs the exec before they exit the keypad door");
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_030_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_01Fis', 0, , , 0, false);
INT_05_030_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_02Jul', 1, , , 0, false);
INT_05_030_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_03Fis', 0, , , 0, false);
INT_05_030_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_04Jul', 1, , , 0, false);
INT_05_030_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_05Fis', 0, , , 0, false);
INT_05_030_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_06Jul', 1, , , 0, false);
INT_05_030_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_07Fis', 0, , , 0, false);
    EndConversation(false);
    SendUnrealEvent('EKeyPadOffice', 'event_ShowCode');
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_InterroOfficeExec", "Note_0049L");
    End();
InterroBetweenOfficeConf:
    Log("1 - Triggered if Sam grabs the exec between the keypad door and the conference room");
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_030_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_08Fis', 0, , , 0, false);
INT_05_030_09:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_09Jul', 1, , , 0, false);
INT_05_030_10:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_10Fis', 0, , , 0, false);
INT_05_030_11:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_11Jul', 1, , , 0, false);
INT_05_030_12:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_12Fis', 0, , , 0, false);
    EndConversation(false);
    End();
InterroInConfMeetingWOServAlgo:
    Log("2 - Triggered if Sam grabs the exec in the meeting room before getting the algorithm");
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_030_13:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_13Fis', 0, , , 0, false);
INT_05_030_14:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_14Jul', 1, , , 0, false);
INT_05_030_15:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_15Fis', 0, , , 0, false);
INT_05_030_16:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_16Jul', 1, , , 0, false);
INT_05_030_17:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_17Fis', 0, , , 0, false);
INT_05_030_18:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_18Jul', 1, , , 0, false);
INT_05_030_19:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_19Fis', 0, , , 0, false);
    EndConversation(false);
    End();
InterroWServAlgo:
    Log("Triggered if Sam grabs the exec after getting the algorithm");
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_030_20:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_20Fis', 0, , , 0, false);
INT_05_030_21:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_21Jul', 1, , , 0, false);
INT_05_030_22:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_22Fis', 0, , , 0, false);
    EndConversation(false);
    End();
InterroAfterMainServer:
    Log("Triggered if Sam grabs the exec after accessing the Main Server");
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_030_23:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_23Fis', 0, , , 0, false);
INT_05_030_24:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_24Jul', 1, , , 0, false);
INT_05_030_25:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_25Fis', 0, , , 0, false);
INT_05_030_26:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_26Jul', 1, , , 0, false);
INT_05_030_27:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_27Fis', 0, , , 0, false);
INT_05_030_28:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_28Jul', 1, , , 0, false);
INT_05_030_29:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_29Fis', 0, , , 0, false);
INT_05_030_30:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_30Jul', 1, , , 0, false);
INT_05_030_31:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_31Fis', 0, , , 0, false);
INT_05_030_32:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_32Jul', 1, , , 0, false);
INT_05_030_33:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_33Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
    End();
Alt1:
    Log("Alternative line 1");
INT_05_030_34:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_34Jul', 1, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternative line 2");
INT_05_030_35:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_030_35Jul', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

