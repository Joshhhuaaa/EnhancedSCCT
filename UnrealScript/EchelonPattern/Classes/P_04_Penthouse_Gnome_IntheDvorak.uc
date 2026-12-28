//=============================================================================
// P_04_Penthouse_Gnome_IntheDvorak
//=============================================================================
class P_04_Penthouse_Gnome_IntheDvorak extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int dialog_launched;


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

    strOutput = strOutput @ "dialog_launched =" @ dialog_launched $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDvorakTechnicianGnome0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    dialog_launched = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with what is happening when Sam is in the Dvorak room");
    Log("");
Check_seer:
    Log("*********************** Check if Sam is a guesser ******************");
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'End');
    CheckVariables(V04_Penthouse(Level.VarObject).Grim_Helps, PEDOT_Equal, 1, 'End');
    CheckVariables(dialog_launched, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(dialog_launched, 1, PEDVMT_SetTo);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Sam_seer, 1, PEDVMT_SetTo);
    SendUnrealEvent('ESpeechDispatcher_Gnome', 'DeActivate');
    Log("************************* Sam solves the puzzle gameplay alone ************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).First_Try, 1, PEDVMT_SetTo);
    SendPatternEvent('G_L', 'Sam_Is_A_Seer');
End:
    End();
PEDEnd:
    End();
}

