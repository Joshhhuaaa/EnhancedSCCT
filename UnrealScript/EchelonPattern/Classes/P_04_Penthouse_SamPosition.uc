//=============================================================================
// P_04_Penthouse_SamPosition
//=============================================================================
class P_04_Penthouse_SamPosition extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Greenhouse_ok;
var int Patio_ok;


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

    strOutput = strOutput @ "Greenhouse_ok =" @ Greenhouse_ok $ "LINE_BREAK";
    strOutput = strOutput @ "Patio_ok =" @ Patio_ok $ "LINE_BREAK";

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
    Greenhouse_ok = 0;
    Patio_ok = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with the position of Sam in relation with the Gnome in the Dvorak room.");
Position_1_1:
    Log("**************** Sam is in position 1_1 *****************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Position1_1, 1, PEDVMT_SetTo);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Position1_2, 0, PEDVMT_SetTo);
    End();
Position_1_2:
    Log("**************** Sam is in position 1_2 *****************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Position1_1, 0, PEDVMT_SetTo);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Position1_2, 1, PEDVMT_SetTo);
    End();
Position_2_1:
    Log("**************** Sam is in position 2_1 *****************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Position2_1, 1, PEDVMT_SetTo);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Position2_2, 0, PEDVMT_SetTo);
    End();
Position_2_2:
    Log("**************** Sam is in position 2_2 *****************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Position2_1, 0, PEDVMT_SetTo);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Position2_2, 1, PEDVMT_SetTo);
    End();
Position_3_1:
    Log("**************** Sam is in position 3_1 *****************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Position3_1, 1, PEDVMT_SetTo);
    End();
Position_3_2:
    Log("**************** Sam is in position 3_2 *****************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Position3_1, 0, PEDVMT_SetTo);
    End();
    Log("");
    Log("");
    Log("This Label deals with the position of Sam when he's supposed to hear a conversation");
    Log("This label deals with the greenhouse conversation");
SamIsListening_GH:
    Log("***************************** Sam can hear the conversation in the greenhouse *****************************");
    ChangeVariableValue(Greenhouse_ok, 1, PEDVMT_SetTo);
    End();
SamIsOutLimit_GH:
    Log("***************************** Sam cannot hear the conversation in the greenhouse *****************************");
    ChangeVariableValue(Greenhouse_ok, 0, PEDVMT_SetTo);
    End();
Check_GreenHouse:
    Log("*********************** Check if sam was here to hear the conversation **********************");
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End');
    CheckVariables(Greenhouse_ok, PEDOT_Equal, 0, 'End');
    Sleep(6);
    SendPatternEvent('obj', 'po2_ok');
    End();
    Log("This label deals with the patio conversation");
SamIsListening:
    Log("***************************** Sam can hear the conversation in the patio *****************************");
    ChangeVariableValue(Patio_ok, 1, PEDVMT_SetTo);
    End();
SamIsOutLimit:
    Log("***************************** Sam cannot hear the conversation in the patio *****************************");
    ChangeVariableValue(Patio_ok, 0, PEDVMT_SetTo);
    End();
Check_Patio:
    Log("*********************** Check if sam was here to hear the conversation **********************");
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End');
    CheckVariables(Patio_ok, PEDOT_Equal, 0, 'End');
    Sleep(6);
    SendPatternEvent('obj', 'po2_ok');
End:
    End();
PEDEnd:
    End();
}

