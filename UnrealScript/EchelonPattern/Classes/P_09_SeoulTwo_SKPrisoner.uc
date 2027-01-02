//=============================================================================
// P_09_SeoulTwo_SKPrisoner
//=============================================================================
class P_09_SeoulTwo_SKPrisoner extends EPattern;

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
        if (P.name == 'ESouthKoreanSoldier5')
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
    Log("controls the SK prisoner");
Play:
    Log("plays sk animation");
    Goal_Default(1, GOAL_Wait, '888', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'LC09_CrNm_host01', , 99999, MOVE_NotSpecified, , MOVE_NotSpecified);
    End();
NoGuard:
    Log("when guard is out");
    CheckVariables(V09_SeoulTwo(Level.VarObject).NoGuard, PEDOT_Equal, 1, 'THeEndObjectives');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).NoGuard, 1, PEDVMT_SetTo);
    SendPatternEvent('Imprison', 'SetEnemy_All');
    Sleep(4);
    Goal_Set(1, GOAL_Anim, '222', 1, , , , , 'LC09_CrNm_host02', false, , , , , false, true, , false, , , , None, 1, , 0.2);
goal:
    Goal_Default(1, GOAL_Wait, '132', 1, Vect(4252.995605, 4095.135254, 554.097412), , 'Prison', , , , 10, MOVE_StandWalkSearchStressed, , MOVE_NotSpecified);
    CheckVariables(V09_SeoulTwo(Level.VarObject).seung_yeung_out, PEDOT_Equal, 1, 'Chen_Run2');
    End();
Chen_Run2:
    Log("the event if all nk are dead before OR after sk fight");
    ChangeNavigationMesh(1, 'Market2_Navmesh', 'Sub_G1',);
    Goal_Default(1, GOAL_Wait, '333', 1, Vect(4678.346680, 3628.200195, 548.000000), , 'EChair', , 'MicrSiNmPs0', , 9999, MOVE_StandWalkSearchStressed, , MOVE_NotSpecified);
    End();
THeEndObjectives:
    Log("where patterns come to die. ");
    End();
PEDEnd:
    End();
}

