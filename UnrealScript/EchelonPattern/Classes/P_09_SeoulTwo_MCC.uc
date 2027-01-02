//=============================================================================
// P_09_SeoulTwo_MCC
//=============================================================================
class P_09_SeoulTwo_MCC extends EPattern;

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
    Log("this is the MCC controller");
MCC_Tapped:
    Log("when sam taps mcc");
    CheckVariables(V09_SeoulTwo(Level.VarObject).MCC_Tapped, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).MCC_Tapped, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).bumped_objective, PEDOT_Equal, 1, 'MCC_Tapped_obj');
    SendPatternEvent('HQcom', 'MCC_Tapped_notneed');
    End();
MCC_Tapped_obj:
    Log("when sam taps mcc as objective");
    SendPatternEvent('Drone3', 'wall');
    RemoveObjectiveFromMission("OBJ_09_B_10 ", PSOS_Completed);
    ChangeObjectiveBeaconStatus("MCC", false, , "", false);
    Sleep(1);
    SendPatternEvent('HQcom', 'MCC_Tapped');
    End();
MCC:
    Log("checks if sam tapped mcc if he was supposed to. ");
    SendUnrealEvent('Smoke3');
    CheckVariables(V09_SeoulTwo(Level.VarObject).bumped_objective, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).MCC_Tapped, PEDOT_Equal, 1, 'TheEndObjectives');
    SendPatternEvent('HQcom', 'MCC_untapped');
    End();
TheEndObjectives:
    Log("where mcc patterns come to end");
    End();
PEDEnd:
    End();
}

