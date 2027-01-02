//=============================================================================
// P_04_Penthouse_Gnome_Upset
//=============================================================================
class P_04_Penthouse_Gnome_Upset extends EPattern;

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
        if (P.name == 'EDvorakTechnicianGnome0')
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
Gnome_Upset:
    Log("*********************Gnome does his upset animation**********");
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, 'talk', 2, , 'ESam', , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    SendPatternEvent('G_H', 'Rude');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Sam_Is_rude, 1, PEDVMT_SetTo);
    WaitForGoal(GOAL_Anim, 1, , 'talk');
    SendPatternEvent('G_A', 'Wait01');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 0, 'SetFlag2');
    CheckVariables(V04_Penthouse(Level.VarObject).ProgramON, PEDOT_Equal, 0, 'SetFlag2');
    SendPatternEvent('DPM', 'Gnome_out');
SetFlag2:
    ChangeVariableValue(V04_Penthouse(Level.VarObject).gnome_help_1, 0, PEDVMT_SetTo);
    Jump('Loop_killing');
    End();
PEDEnd:
    End();
}

