//=============================================================================
// P_05_Displace01_InterroVIPExec
//=============================================================================
class P_05_Displace01_InterroVIPExec extends EPattern;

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
    Log("This pattern manages the interrogation of the executive in the VIP meeting room");
BeginInterroVIPMeetingExec:
    Log("Triggered if Sam interrogates the meeting room exec");
    CheckVariables(InterroComplete, PEDOT_Equal, 1, 'RandomLoop');
    ChangeVariableValue(InterroComplete, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
INT_05_020_01:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_01Fis', 0, , , 0, false);
INT_05_020_02:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_02Kar', 1, , , 0, false);
INT_05_020_03:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_03Fis', 0, , , 0, false);
INT_05_020_04:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_04Kar', 1, , , 0, false);
INT_05_020_05:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_05Fis', 0, , , 0, false);
INT_05_020_06:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_06Kar', 1, , , 0, false);
INT_05_020_07:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_07Fis', 0, , , 0, false);
INT_05_020_08:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_08Kar', 1, , , 0, false);
INT_05_020_09:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_09Fis', 0, , , 0, false);
INT_05_020_10:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_10Kar', 1, , , 0, false);
    EndConversation(false);
    SendUnrealEvent('EKeyPadCEOOffice', 'Event_ShowCode');
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_InterroVIPExec", "Note_0016L");
    End();
RandomLoop:
    Log("Triggered if Sam has already interrogated the meeting room exec");
    JumpRandom('Alt1', 0.50, 'Alt2', 1.00, , , , , ,);
    End();
Alt1:
    Log("Alternative line 2");
INT_05_020_11:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_11Kar', 1, , , 0, false);
    EndConversation(false);
    End();
Alt2:
    Log("Alternative line 3");
INT_05_020_12:
    Talk(Sound'SCX_Voice_05Displace.Play_INT_05_020_12Kar', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

