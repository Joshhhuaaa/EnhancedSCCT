//=============================================================================
// P_03_Bank_InterroKeypad
//=============================================================================
class P_03_Bank_InterroKeypad extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int KeypadTalkedOnce;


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

    strOutput = strOutput @ "KeypadTalkedOnce =" @ KeypadTalkedOnce $ "LINE_BREAK";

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
    KeypadTalkedOnce = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the interrogation of one of the technician repairing the keypad.");
MilestoneAInterroKeypad:
    Log("When Sam interrogates the tech repairing the keypad.");
    CheckVariables(V03_Bank(Level.VarObject).KeypadWorks, PEDOT_Equal, 1, 'MilestoneBInterroKeypad');
    CheckVariables(KeypadTalkedOnce, PEDOT_Equal, 1, 'RandomBarksAInterroKeypad');
    ChangeVariableValue(KeypadTalkedOnce, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_02Pac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_04Pac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_06Pac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarksAInterroKeypad:
    Log("Where patterns are sent to give random barks if normal interro done.");
    JumpRandom('RandomAAInterroKeypad', 0.50, 'RandomABInterroKeypad', 1.00, , , , , ,);
    End();
RandomAAInterroKeypad:
    Log("First random bark for interro A keypad tech.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_08Pac', 1, , , 0, false);
    EndConversation(false);
    End();
RandomABInterroKeypad:
    Log("Second random bark for interro A keypad tech.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_09Pac', 1, , , 0, false);
    EndConversation(false);
    End();
MilestoneBInterroKeypad:
    Log("When Sam interrogates the tech repairing the keypad, and his repairs are finished.");
    CheckVariables(KeypadTalkedOnce, PEDOT_Equal, 1, 'RandomBarksBInterroKeypad');
    ChangeVariableValue(KeypadTalkedOnce, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_10Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_11Pac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_12Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_13Pac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_14Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_15Pac', 1, , , 0, false);
    AddNote("Localization\\P_03_Bank", "P_03_Bank_InterroKeypad", "Note_0025L");
    SendUnrealEvent('BrokenKeypad', 'event_ShowCode');
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_16Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarksBInterroKeypad:
    Log("Where patterns are sent to give random barks if second interro done.");
    JumpRandom('RandomBAInterroKeypad', 0.50, 'RandomBBInterroKeypad', 1.00, , , , , ,);
    End();
RandomBAInterroKeypad:
    Log("First random bark for interro B keypad tech.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_17Pac', 1, , , 0, false);
    EndConversation(false);
    End();
RandomBBInterroKeypad:
    Log("Second random bark for interro B keypad tech.");
    Talk(Sound'SCX_Voice_03Bank.Play_INT_03_060_18Pac', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

