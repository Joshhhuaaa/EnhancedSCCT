//=============================================================================
// P_08_SeoulOne_HQcom
//=============================================================================
class P_08_SeoulOne_HQcom extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int First_Street_played;
var int In_server_room_played;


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

    strOutput = strOutput @ "First_Street_played =" @ First_Street_played $ "LINE_BREAK";
    strOutput = strOutput @ "In_server_room_played =" @ In_server_room_played $ "LINE_BREAK";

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
    First_Street_played = 0;
    In_server_room_played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This is all HQ communications for Seoul One");
    Log("==============  LAMBERT PART  ==============");
    Log("===== LAMBERT Comms come in the 000 range =====");
Lambert_Start:
    Log("");
    Log("Triggered when the map launches. // Trigger once only");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0001L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0002L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0003L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_03Lam', 1, 0, , 0, false);
    SendPatternEvent('P_08_SeoulOne_Player_Notes', 'Note01');
    SendPatternEvent('P_08_SeoulOne_PopUp', 'POP_NDTDrives');
    SendPatternEvent('P_08_SeoulOne_Radio', 'ListenMusic');
    EndConversation(false);
    End();
First_Street:
    Log("");
First_Speaker_Anticipate:
    Log("");
    Log("Triggered if Sam takes out first speaker before triggering previous comm // Trigger once only");
    Log("Replaced by Summary COM_08_000_99 // Adds OBJ_08_O_10");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0007L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0008L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_07Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
First_Speaker:
    Log("");
    Log("Triggered if Sam takes out first speaker // Trigger once only");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0045L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_08Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Third_Speaker:
    Log("");
    Log("Triggered if Sam takes out the second last speaker // Trigger once only");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0046L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_09Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Last_Speaker:
    Log("");
    Log("Triggered if Sam takes out the last speaker // Trigger once only // Replaced by Summary COM_08_000_98 // Completes OBJ_08_O_10");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_08_SeoulOne_HQcom", "Speech_0127L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_98Lam', 0, -1, , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0047L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_10Lam', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0048L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_11Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Jong_location_required:
    Log("");
    Log("LAMBERT tells Sam to interrogate a special ops guy for the MP mission");
    Log("Triggered when Sam gets close the special ops guys. // Adds OBJ_08_P_30 // Trigger once only // Replaced by Summary COM_08_010_99");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_08_SeoulOne_HQcom", "Speech_0128L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_99Lam', 0, -1, , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0015L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0016L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0051L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0052L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0053L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0054L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0055L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_07Lam', 1, 0, , 0, false);
    SendPatternEvent('P_08_SeoulOne_PopUp', 'POP_EliteInterrogation');
    EndConversation(false);
    End();
Jong_location_retrieved:
    Log("");
    Log("Triggered if Sam completes SPC_08_030 securely // Trigger once only");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0056L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_08Fis', 0, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0017L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_09Lam', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0057L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_10Fis', 0, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0058L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_11Lam', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0059L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_12Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Jong_location_failed:
    Log("");
    Log("Triggered if Sam kills or KO's all special forces // Trigger once only");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0060L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_13Lam', 1, 0, , 0, false);
    EndMission(false, 0);
    EndConversation(false);
    Log("GAME OVER");
    End();
NDT_Elevator_blocked:
    Log("");
    Log("LAMBERT tells Sam to retrieve the drives before going to the roof");
    Log("Triggered when Sam tries to use the elevator early // Trigger once only // Replaced by Summary COM_08_020_99");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_08_SeoulOne_HQcom", "Speech_0129L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_020_99Lam', 0, -1, , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0021L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_020_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Mission_completed:
    Log("");
    Log("Triggered once Sam is in the elevator on the way up // Trigger once only");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0061L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_020_02Lam', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0062L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_020_03Fis', 0, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0063L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_020_04Lam', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0064L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_020_05Fis', 0, 0, , 0, false);
    EndConversation(false);
    Log("MISSION COMPLETED");
    EndMission(true, 0);
    Log("Cinematic - <Fade to black and start cinematic>");
    End();
    Log("==============  GRIMSDOTTIR PART  ==============");
    Log("=====   GRIMSDOTTIR Comms come in the 100 range  =====");
    Log("GRIMSDOTTIR tell FISHER about MCCs");
MCC_01_seen:
    Log("");
    Log("Triggered when Sam overlooks the garden // Trigger once only // Adds OBJ_08_S_10 // Replaced by Summary COM_08_100_99");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0065L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_100_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0066L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_100_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0126L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_100_03Gri', 1, 0, , 0, false);
    SendPatternEvent('P_08_SeoulOne_PopUp', 'POP_TapMCC');
    EndConversation(false);
    End();
MCC_01_tapped:
    Log("");
    Log("Triggered when Sam taps an MCC // Trigger once only // Completes OBJ_08_S_10 // Replaced by Summary COM_08_100_98");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_08_SeoulOne_HQcom", "Speech_0130L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_100_98Gri', 0, -1, , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0068L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_100_04Gri', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0069L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_100_05Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("GRIMSDOTTIR tells FISHER about the drives from the NDT");
In_server_room:
    Log("");
    Log("Triggered when Sam gets into the NDT server room. // Trigger once only");
    Log("[HQcom] => Did Sam already use the main entrance ? If so, no comm.");
    SendPatternEvent('P_08_SeoulOne_PopUp', 'POP_NDTDrives');
    CheckVariables(In_server_room_played, PEDOT_Equal, 1, 'THE_END_HQCom');
    CheckVariables(V08_SeoulOne(Level.VarObject).C4_explode, PEDOT_Equal, 1, 'THE_END_HQCom');
    CheckVariables(V08_SeoulOne(Level.VarObject).C4_door_opened, PEDOT_Equal, 1, 'THE_END_HQCom');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    ChangeVariableValue(In_server_room_played, 1, PEDVMT_SetTo);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0100L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_110_01Gri', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0101L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_110_02Fis', 0, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0102L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_110_03Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
Drives_taken:
    Log("");
    Log("Triggered when Sam takes the drive from the NDT server. // Trigger once only");
    Log("Completes OBJ_08_P_10 // Adds OBJ_08_P_20 // Adds OBJ_08_P_30 // Replace by Summary COM_08_110_99");
    SendPatternEvent('P_08_SeoulOne_Player_Notes', 'Note04');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_08_SeoulOne_HQcom", "Speech_0131L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_110_99Gri', 0, -1, , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0104L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_110_04Gri', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0105L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_110_05Fis', 0, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0106L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_110_06Gri', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0107L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_110_07Fis', 0, 0, , 0, false);
    SendPatternEvent('P_08_SeoulOne_PopUp', 'POP_GoToRooftop');
    EndConversation(false);
    End();
    Log("==============  REDDING PART  ==============");
    Log("=====   REDDING comms are in the 200 range  =====");
    Log("REDDING tells Sam to watch out for booby-traps");
Booby_traps:
    Log("");
    Log("Triggered when Sam nears the alley // Trigger once only // Replaced by Summary COM_08_200_99");
    SendPatternEvent('P_08_SeoulOne_Player_Notes', 'Note02');
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_08_SeoulOne_HQcom", "Speech_0132L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_200_99Red', 0, -1, , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0108L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_200_01Red', 1, 0, , 0, false);
    Speech(Localize("P_08_SeoulOne_HQcom", "Speech_0109L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_200_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
THE_END_HQCom:
    End();
PEDEnd:
    End();
}

