//=============================================================================
// P_03_Chemical_MonkeyTechnician
//=============================================================================
class P_03_Chemical_MonkeyTechnician extends EPattern;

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
        if (P.name == 'ENorthKoreanScientist0')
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
StartMonkeyTechnicianPattern:
    Log("This pattern handles the behaviour of the technician in the monkey room.");
    CheckVariables(V03_ChemBunker(Level.VarObject).MonkeyConversationPlayed, PEDOT_Equal, 0, 'StopMonkeyTechnicianPattern');
    CheckNPCState(1, 'StopMonkeyTechnicianPattern', NPCState_Dead);
    CheckNPCState(1, 'StopMonkeyTechnicianPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopMonkeyTechnicianPattern', NPCState_Grabbed);
Microscope:
    Goal_Set(1, GOAL_Wait, 'Tech01_Wait_01', 9, Vect(-2435.906738, -949.488159, -767.000000), , 'EInfoPoint_MiniLab_Tech01_Microscope', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Tech01_Wait_01');
    Goal_Set(1, GOAL_Anim, 'Tech01_Anim01', 8, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech01_Anim02', 7, , , , , 'MappStNrNt0', false, , , , , false, true, , false, , , , None, 4, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech01_Anim03', 6, , , , , 'MappStNrBg0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Tech01_Anim03');
    ResetGoals(1, '');
    JumpRandom('Computer', 0.70, 'Cage', 1.00, , , , , ,);
Computer:
    Goal_Set(1, GOAL_Wait, 'Tech01_Wait_02', 9, Vect(-2233.416992, -1000.643616, -764.000000), , 'EInfoPoint_MiniLab_Tech01_Computer', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'Tech01_Wait_02');
    Goal_Set(1, GOAL_Anim, 'Tech01_Anim01', 8, , , , , 'KbrdStBgFd1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech01_Anim02', 7, , , , , 'KbrdStNmFd1', false, , , , , false, true, , false, , , , None, 10, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech01_Anim03', 6, , , , , 'KbrdStBgFd1', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Tech01_Anim03');
    ResetGoals(1, '');
    JumpRandom('Microscope', 0.50, 'Cage', 1.00, , , , , ,);
Cage:
    Goal_Set(1, GOAL_Wait, 'Tech01_Wait_03', 9, Vect(-2779.096191, -1127.512451, -765.000000), , 'EInfoPoint_MiniLab_MiniLabChat01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'Tech01_Wait_03');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, 'Tech01_Anim01', 8, , , , , 'ScanStNmBg1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech01_Anim02', 7, , , , , 'ScanStNmNt1', false, , , , , false, true, , false, , , , None, 40, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Tech01_Anim03', 6, , , , , 'ScanStNmBg1', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Tech01_Anim03');
    ResetGoals(1, '');
    JumpRandom('Computer', 0.70, 'Microscope', 1.00, , , , , ,);
StopMonkeyTechnicianPattern:
    Log("");
    End();
PEDEnd:
    End();
}

