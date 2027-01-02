//=============================================================================
// P_05_Displace01_ExecPostSearch
//=============================================================================
class P_05_Displace01_ExecPostSearch extends EPattern;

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
    Log("This pattern will manage the post-search behavior of the office executive.");
PostBehavior:
    Log("After searching/attacking, the exec goes to pick up his laptop");
    CheckNPCState(1, 'BaseAlert', NPCState_Stressed);
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 0, 'LaptopDefault');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 51, 'GotoComputer');
    ResetGoals(1, '');
    ResetGoals(2, '');
    FollowerLeader(true, 2, 1);
    Goal_Set(1, GOAL_Wait, 'GotoLaptop', 9, Vect(-450.000000, -5603.000000, -947.000000), , 'EExecLaptop', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.790000);
    WaitForGoal(GOAL_Wait, 1, , 'GotoLaptop');
    Goal_Set(1, GOAL_Anim, 'PickUpLap', 8, , , 'EExecLaptop', , 'LtopStNmPd0', false, , , , , true, true, , true, , , , None, 1, 'Mallette', 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'PickUpLap');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 1, PEDVMT_SetTo);
    Jump('CheckLaptop');
    End();
CheckLaptop:
    Log("This checks where the exec is in the laptop sequence and forwards to appropriate behaviour.");
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 99, 'BaseAlert');
    CheckNPCState(2, 'BaseAlert', NPCState_Unconscious);
    CheckNPCState(2, 'BaseAlert', NPCState_Grabbed);
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 0, 'LaptopDefault');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 1, 'GotoWindow');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 10, 'WindowPickUp');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 11, 'GotoMezz');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 15, 'GotoGF');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 20, 'MezzPickUp');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 21, 'GotoHallway');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 25, 'GFPickUp');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 30, 'ConfEvent');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 31, 'HallwayPickUp');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 32, 'GotoOps');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 40, 'ConfExecArrival');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 41, 'OpsPickUp');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 42, 'GotoLounge');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 50, 'GotoTable');
    CheckVariables(V05_Displace01(Level.VarObject).LaptopLocation, PEDOT_Equal, 51, 'GotoComputer');
    End();
BaseAlert:
    SendPatternEvent('ExecPolAlarm', 'OfficeExecPolAlarm');
    End();
LaptopDefault:
    SendPatternEvent('OfficeEvents', 'GotoMalette');
    End();
GotoWindow:
    SendPatternEvent('OfficeEvents', 'GotoWindow');
    End();
WindowPickUp:
    SendPatternEvent('LobbyEvent', 'LobbyExecPolMezzPause');
    End();
GotoMezz:
    SendPatternEvent('LobbyEvent', 'LobbyExecPolMezzPause');
    End();
GotoGF:
    SendPatternEvent('LobbyGFConvo', 'LobbyMezzExecPolConvo');
    End();
MezzPickUp:
    SendPatternEvent('LobbyMezzConvo', 'MezzPickUp');
    End();
GotoHallway:
    SendPatternEvent('LobbyMezzConvo', 'MezzPickUp');
    End();
GFPickUp:
    SendPatternEvent('LobbyMezzConvo', 'MezzPickUp');
    End();
ConfEvent:
    SendPatternEvent('LobbyMezzConvo', 'MezzPickUp');
    End();
HallwayPickUp:
    SendPatternEvent('OfficeOpsConvo', 'ConfExecArrival');
    End();
GotoOps:
    SendPatternEvent('OfficeOpsConvo', 'ConfExecArrival');
    End();
ConfExecArrival:
    SendPatternEvent('OfficeOpsConvo', 'ConfExecArrival');
    End();
OpsPickUp:
    SendPatternEvent('OfficeOpsConvo', 'Member3NonActiveConvo');
    End();
GotoLounge:
    SendPatternEvent('OfficeOpsConvo', 'GotoLounge');
    End();
GotoTable:
    SendPatternEvent('OfficeLoungeLoop', 'GotoTable');
    End();
GotoComputer:
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-801.883545, -2367.821533, -1367.900024), , 'ChairOpsPolPause', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('OfficeLoungeLoop', 'GotoComputer');
    End();
PEDEnd:
    End();
}

