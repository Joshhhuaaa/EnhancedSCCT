//=============================================================================
// P_05_Displace01_ExecPreSearch
//=============================================================================
class P_05_Displace01_ExecPreSearch extends EPattern;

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
        if (P.name == 'EDisplaceExecutive0')
            Members[1] = P.controller;
        if (P.name == 'EPolitician0')
            Members[2] = P.controller;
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
    Log("This pattern will manage the pre-search behavior of the office executive.");
DropLaptop:
    Log("Before going into search, the executive puts his briefcase-laptop down");
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_GreaterThenOrEqual, 50, 'NoPolitician');
    FollowerLeader(true, 2, 1);
NoPolitician:
    CheckVariables(V05_Displace01(Level.VarObject).LaptopInHand, PEDOT_Equal, 0, 'LaptopOnFloor');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_GreaterThenOrEqual, 99, 'LaptopOnFloor');
    Goal_Set(1, GOAL_Anim, 'IDTransition', 1, , , 'EExecLaptop', , 'LtopStNmPd0', false, , , , , false, false, , true, , , , None, 1, , 0.2, , , false);
LaptopOnFloor:
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 0, PEDVMT_SetTo);
    End();
AttackDropLaptop:
    Log("Before going into attack, the executive drops his briefcase-laptop");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 99, PEDVMT_SetTo);
    CheckVariables(V05_Displace01(Level.VarObject).LaptopInHand, PEDOT_Equal, 0, 'Alarm');
    AttachObjectToBone(1, 'EExecLaptop', '', true);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 0, PEDVMT_SetTo);
Alarm:
    SendPatternEvent('ExecPolAlarm', 'OfficeExecPolAlarm');
    End();
PEDEnd:
    End();
}

