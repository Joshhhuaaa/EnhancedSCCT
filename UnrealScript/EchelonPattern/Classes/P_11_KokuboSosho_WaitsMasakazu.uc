//=============================================================================
// P_11_KokuboSosho_WaitsMasakazu
//=============================================================================
class P_11_KokuboSosho_WaitsMasakazu extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int MasakazuPatrols;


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

    strOutput = strOutput @ "MasakazuPatrols =" @ MasakazuPatrols $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EJapaneseSDFSoldier7')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    MasakazuPatrols = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles all Idle anims for Masakazu");
MasakazuPatrols:
    Log("MasakazuPatrols");
    ChangeVariableValue(MasakazuPatrols, 1, PEDVMT_SetTo);
    End();
WaitsMasakazuMilestone:
    Log("Forces a restart of the anim loop");
restart:
    Log("");
    Sleep(2);
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'TheEnd');
    SendPatternEvent('WaitsRaidon', 'WaitsRaidonMilestone');
    CheckVariables(MasakazuPatrols, PEDOT_Equal, 1, 'TheEnd');
    CheckNPCState(1, 'TheEnd', NPCState_Dead);
    CheckNPCState(1, 'TheEnd', NPCState_Unconscious);
    CheckNPCState(1, 'TheEnd', NPCState_Grabbed);
    CheckNPCState(1, 'TheEnd', NPCState_InAttack);
    CheckNPCState(1, 'TheEnd', NPCState_InSearch);
    CheckNPCState(1, 'restart', NPCState_Moving);
    JumpRandom('SickySicky', 0.25, 'Normal', 0.50, 'Sleepy', 0.75, 'Look', 1.00, ,);
    End();
SickySicky:
    Log("Waiting Anims where NPC acts sick.");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('Cough', 0.13, 'CoughTwice', 0.26, 'Sneeze', 0.48, 'RubEyes', 0.70, 'restart', 1.00);
Cough:
    Goal_Set(1, GOAL_Anim, 'Cough', 1, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Cough');
    Jump('SickySicky');
CoughTwice:
    Goal_Set(1, GOAL_Anim, 'CoughTwice', 2, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'CoughTwice1', 1, , , , , 'WaitStNmFd2_cough', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'CoughTwice1');
    Jump('SickySicky');
Sneeze:
    Goal_Set(1, GOAL_Anim, 'Sneeze', 1, , , , , 'WaitStNrFd2_sneeze', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Sneeze');
    Jump('SickySicky');
RubEyes:
    Goal_Set(1, GOAL_Anim, 'RubEyes', 1, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'RubEyes');
    Jump('SickySicky');
    End();
Normal:
    Log("Misc. Waiting Anims");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('WipeForehead', 0.25, 'Scratch', 0.50, 'Shift', 0.75, 'restart', 1.00, ,);
WipeForehead:
    Goal_Set(1, GOAL_Anim, 'WipeForehead', 1, , , , , 'WaitStNmFd2_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'WipeForehead');
    Jump('Normal');
Scratch:
    Goal_Set(1, GOAL_Anim, 'Scratch', 1, , , , , 'WaitStNmFd2_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Scratch');
    Jump('Normal');
    End();
Shift:
    Goal_Set(1, GOAL_Anim, 'Shift', 3, , , , , 'WaitStNmLt2_Transition', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'ShiftWait', 2, , , , , 'WaitStNmLt2_Pose', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Sleep(3 + FRand() * (7 - 3));
    ResetGoals(1, 'ShiftWait');
    Goal_Set(1, GOAL_Anim, 'ShiftBack', 1, , , , , 'WaitStNmLt2_Transition', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Jump('Normal');
    End();
Sleepy:
    Log("Waiting Anims where NPC dozes off.");
    Sleep(5 + FRand() * (15 - 5));
    JumpRandom('Sleep', 0.20, 'Sleep2', 0.40, 'RubEyes', 0.60, 'ScratchHead', 0.80, 'Restart', 1.00);
Sleep:
    Goal_Set(1, GOAL_Anim, 'Sleep', 1, , , , , 'WaitStNrFd2_sleep', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Sleep');
    Jump('Sleepy');
Sleep2:
    Goal_Set(1, GOAL_Anim, 'Sleep2', 1, , , , , 'WaitStNrFd2_sleep02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Sleep2');
    Jump('Sleepy');
RubEyes2:
    Goal_Set(1, GOAL_Anim, 'RubEyes2', 1, , , , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'RubEyes2');
    Jump('Sleepy');
ScratchHead:
    Goal_Set(1, GOAL_Anim, 'ScratchHead', 1, , , , , 'WhatStNmNt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'ScratchHead');
    Jump('Sleepy');
    End();
Look:
    Log("Various Lookaround anims.");
    Sleep(1 + FRand() * (3 - 1));
    JumpRandom('LookLeft', 0.20, 'LookRight', 0.40, 'LookDown', 0.60, 'LookFar', 0.80, 'LookNear', 1.00);
LookLeft:
    Goal_Set(1, GOAL_Anim, 'LookLeft', 1, , , , , 'LookStNmLt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookLeft');
    Jump('restart');
    End();
LookRight:
    Goal_Set(1, GOAL_Anim, 'LookRight', 1, , , , , 'LookStNmRt2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookRight');
    Jump('restart');
    End();
LookDown:
    Goal_Set(1, GOAL_Anim, 'LookDown', 1, , , , , 'LookStNmDn2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookDown');
    Jump('restart');
    End();
LookFar:
    Goal_Set(1, GOAL_Anim, 'LookFar', 1, , , , , 'LookStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookFar');
    Jump('restart');
    End();
LookNear:
    Goal_Set(1, GOAL_Anim, 'LookNear', 1, , , , , 'LookStNmFB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookNear');
    Jump('restart');
    End();
ZoneTheEnd:
    Log("ZoneEndsPattern");
    SendPatternEvent('WaitsRaidon', 'ZoneTheEnd');
    End();
TheEnd:
    Log("Ends pattern");
    End();
PEDEnd:
    End();
}

