//=============================================================================
// P_08_SeoulOne_Check_Elite
//=============================================================================
class P_08_SeoulOne_Check_Elite extends EPattern;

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
        if (P.name == 'ENorthKoreanElite0')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite1')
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
    Log("(Check_Elite) => elite death");
Soo_near_bomb:
    Log("(Check_Elite) => Soo is not near the bomb");
    Log("(BackTh_Elite) => Elite_near_bomb = 0");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elite_near_bomb, 0, PEDVMT_SetTo);
Check:
    Log("(Check_Elite) => Check");
    Log("(Check_Elite) => Check for 1 dead or unconscious");
    CheckVariables(V08_SeoulOne(Level.VarObject).P30_completed, PEDOT_Equal, 1, 'The_End_Check_Elite');
    CheckVariables(V08_SeoulOne(Level.VarObject).One_dead, PEDOT_Equal, 1, 'Check2');
    MultipleCheck(1, 1, 2, 0, 1, 2, 1, 0, 0, 1, V08_SeoulOne(Level.VarObject).P30_completed, 0, 0, 0, 0, 0, 'One_Elite_dead');
    MultipleCheck(1, 1, 2, 0, 1, 2, 1, 0, 2, 1, V08_SeoulOne(Level.VarObject).P30_completed, 0, 0, 0, 0, 0, 'One_Elite_dead');
    MultipleCheck(1, 1, 2, 0, 1, 2, 1, 0, 1, 0, V08_SeoulOne(Level.VarObject).P30_completed, 0, 0, 0, 0, 0, 'One_Elite_dead');
    MultipleCheck(1, 1, 2, 0, 1, 2, 1, 0, 1, 2, V08_SeoulOne(Level.VarObject).P30_completed, 0, 0, 0, 0, 0, 'One_Elite_dead');
    Log("(Check_Elite) => Check for 2 dead or unconscious");
Check2:
    Log("(Check_Elite) => Check for 2 dead");
    MultipleCheck(1, 1, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Two_Elite_dead');
    MultipleCheck(1, 1, 0, 0, 1, 2, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 'Two_Elite_dead');
    MultipleCheck(1, 1, 0, 0, 1, 2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 'Two_Elite_dead');
    MultipleCheck(1, 1, 0, 0, 1, 2, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Two_Elite_dead');
    Sleep(1);
    Jump('Check');
One_Elite_dead:
    Log("(Check_Elite) => One Elite dead (or unconscious)");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).One_Dead, 1, PEDVMT_SetTo);
    CheckNPCState(1, 'Check', NPCState_Grabbed);
    CheckNPCState(2, 'Check', NPCState_Grabbed);
    SendPatternEvent('P_08_SeoulOne_HQCom_Summaries', 'Jong_Location');
    Jump('Check');
Two_Elite_dead:
    Log("(Check_Elite) => Two Elite dead (or unconscious)");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).One_Dead, 2, PEDVMT_SetTo);
    CheckVariables(V08_SeoulOne(Level.VarObject).P30_completed, PEDOT_Equal, 1, 'The_End_Check_Elite');
    SendPatternEvent('P_08_SeoulOne_Objectives', 'P30_Failed');
    End();
Check_P30_completed:
    Log("(Check_Elite) => Check P30 completed");
    CheckVariables(V08_SeoulOne(Level.VarObject).P30_completed, PEDOT_Equal, 1, 'The_End_Check_Elite');
    SendPatternEvent('P_08_SeoulOne_BackTh_Elite_Explo', 'StartExplo');
    Sleep(3);
    EndMission(false, 0);
    End();
The_End_Check_Elite:
    Log("(Check_Elite) => The End");
    End();
PEDEnd:
    End();
}

