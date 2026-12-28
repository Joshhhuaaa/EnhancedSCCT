//=============================================================================
// P_06_Hokkaido_Microphones
//=============================================================================
class P_06_Hokkaido_Microphones extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Sam.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FirstMic;
var int MicADone;
var int MicBDone;
var int MicCDone;
var int MicDDone;
var int MicEDone;
var int MicFDone;
var int SecondMic;
var int ThirdMic;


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

    strOutput = strOutput @ "FirstMic =" @ FirstMic $ "LINE_BREAK";
    strOutput = strOutput @ "MicADone =" @ MicADone $ "LINE_BREAK";
    strOutput = strOutput @ "MicBDone =" @ MicBDone $ "LINE_BREAK";
    strOutput = strOutput @ "MicCDone =" @ MicCDone $ "LINE_BREAK";
    strOutput = strOutput @ "MicDDone =" @ MicDDone $ "LINE_BREAK";
    strOutput = strOutput @ "MicEDone =" @ MicEDone $ "LINE_BREAK";
    strOutput = strOutput @ "MicFDone =" @ MicFDone $ "LINE_BREAK";
    strOutput = strOutput @ "SecondMic =" @ SecondMic $ "LINE_BREAK";
    strOutput = strOutput @ "ThirdMic =" @ ThirdMic $ "LINE_BREAK";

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
    FirstMic = 0;
    MicADone = 0;
    MicBDone = 0;
    MicCDone = 0;
    MicDDone = 0;
    MicEDone = 0;
    MicFDone = 0;
    SecondMic = 0;
    ThirdMic = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern sets a flag for every microphones Sam is retreiving and when they've been all retreive, it completes the objective");
MicA:
    Log("First microphone has been retreived");
    SetFlags(MicADone, true);
    Jump('MicTracking');
    End();
MicB:
    Log("Second microphone has been retreived");
    SetFlags(MicBDone, true);
    Jump('MicTracking');
    End();
MicC:
    Log("Third microphone has been retreived");
    SetFlags(MicCDone, true);
    Jump('MicTracking');
    End();
MicD:
    Log("Fourth microphone has been retreived");
    SetFlags(MicDDone, true);
    Jump('MicTracking');
    End();
MicE:
    Log("Fifth microphone has been retreived");
    SetFlags(MicEDone, true);
    Jump('MicTracking');
    End();
MicF:
    Log("Sixth microphone has been retreived");
    SetFlags(MicFDone, true);
    Jump('MicTracking');
    End();
MicTracking:
    Log("Checks if 1 of the microphones have been retreived and launch the according comm");
    CheckVariables(ThirdMic, PEDOT_Equal, 1, 'CheckIfMicObjDone');
    CheckVariables(FirstMic, PEDOT_Equal, 1, 'CheckSecondMic');
    SetFlags(FirstMic, true);
    SendPatternEvent('Comms', 'FirstMicDone');
    End();
CheckSecondMic:
    Log("Checks if half the microphones have been retreived");
    CheckVariables(SecondMic, PEDOT_Equal, 1, 'HalfMic');
    SetFlags(SecondMic, true);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, true);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    End();
HalfMic:
    Log("If half of the mics have been retreived");
    SetFlags(ThirdMic, true);
    SendPatternEvent('Comms', 'HalfMicDone');
    End();
CheckIfMicObjDone:
    Log("Checks if all the microphones have been retreived, if not, stop the pattern, else, objective completed");
    CheckFlags(MicADone, false, 'NotCompleted');
    CheckFlags(MicBDone, false, 'NotCompleted');
    CheckFlags(MicCDone, false, 'NotCompleted');
    CheckFlags(MicDDone, false, 'NotCompleted');
    CheckFlags(MicEDone, false, 'NotCompleted');
    CheckFlags(MicFDone, false, 'NotCompleted');
    SendPatternEvent('Obj', 'MicCompleted');
    End();
NotCompleted:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, true);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

