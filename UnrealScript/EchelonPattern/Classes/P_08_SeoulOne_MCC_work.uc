//=============================================================================
// P_08_SeoulOne_MCC_work
//=============================================================================
class P_08_SeoulOne_MCC_work extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AtPointA;
var int MCC_In;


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

    strOutput = strOutput @ "AtPointA =" @ AtPointA $ "LINE_BREAK";
    strOutput = strOutput @ "MCC_In =" @ MCC_In $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanTechnician0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AtPointA = 0;
    MCC_In = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Working inside and outside MCC");
    Log("|MCC_Work] => DO INVENTORY");
InventoryCheck:
    Log("|MCC_Work] => jump from a point to another");
    CheckNPCState(1, 'MCC_Work_The_End', NPCState_Dead);
    CheckNPCState(1, 'MCC_Work_The_End', NPCState_Unconscious);
    CheckVariables(AtPointA, PEDOT_Equal, 1, 'MoveToPointB');
MoveToPointA:
    Goal_Set(1, GOAL_Anim, 'A', 9, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ChangeVariableValue(AtPointA, 1, PEDVMT_SetTo);
    ChangeVariableValue(MCC_In, 0, PEDVMT_SetTo);
    Goal_Set(1, GOAL_MoveTo, 'B', 8, Vect(-14672.163086, -2497.748291, 59.931580), 'EInfoPoint_MCC1_inside', 'EInfoPoint_MCC', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'B');
    Goal_Set(1, GOAL_Anim, 'C', 7, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'C');
    Jump('ThinkStand');
    End();
MoveToPointB:
    Goal_Set(1, GOAL_Anim, 'C', 1, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ChangeVariableValue(AtPointA, 0, PEDVMT_SetTo);
    ChangeVariableValue(MCC_In, 1, PEDVMT_SetTo);
    WaitForGoal(GOAL_Anim, 1, , 'C');
    Goal_Set(1, GOAL_MoveTo, 'D', 2, Vect(-14594.134766, -2663.816162, -31.068420), 'EInfoPoint_boxes', 'EInfoPoint_MCC1_Ming_Work', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'D');
    Goal_Set(1, GOAL_Wait, '666', 3, Vect(-14587.791016, -2661.017090, -31.068420), , 'EInfoPoint_MCC1_Ming_Work', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , '666');
    Goal_Set(1, GOAL_Anim, 'E', 1, , , , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'E');
    Jump('ThinkStand');
    End();
    Log("|MCC_Work] => DECIDING FACTOR");
ThinkStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    CheckVariables(MCC_In, PEDOT_Equal, 1, 'Stay_Out');
    JumpRandom('Stay', 0.80, 'InventoryCheck', 1.00, , , , , ,);
Stay:
    JumpRandom('CheckMiddleStand', 0.20, 'CheckRightStand', 0.40, 'CheckLeftStand', 0.60, 'WriteStanding', 0.80, 'Standing', 1.00);
    End();
Stay_Out:
    Log("[MCC_work] => when techs is outside, only writing and middle check anims");
    JumpRandom('Stay_Out2', 0.80, 'InventoryCheck', 1.00, , , , , ,);
Stay_Out2:
    JumpRandom('Standing', 0.30, 'WriteStanding', 0.65, 'CheckLeftStand', 1.00, , , ,);
    End();
    Log("|MCC_Work] => STANDING ANIMATIONS");
CheckMiddleStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmMS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
CheckRightStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
CheckLeftStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmLS0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
WriteStanding:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmWr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
Standing:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 5, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
MCC_Work_The_End:
    Log("|MCC_Work] => The End");
    End();
PEDEnd:
    End();
}

