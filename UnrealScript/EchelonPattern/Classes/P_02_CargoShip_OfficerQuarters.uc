//=============================================================================
// P_02_CargoShip_OfficerQuarters
//=============================================================================
class P_02_CargoShip_OfficerQuarters extends EPattern;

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
        if (P.name == 'ECargoShipSailor4')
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
FirstRandomAnim:
    Log("P_OfficerQuarters************************(Label)*****FirstRandomAnim");
    ResetGoals(1, 'TapAnim');
    CheckNPCState(1, 'DoNothingOfficerInSearchOrInAttack', NPCState_InSearch);
    CheckNPCState(1, 'DoNothingOfficerInSearchOrInAttack', NPCState_InAttack);
    Goal_Set(1, GOAL_Anim, '', 9, , , , , 'SittABNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Wait1', 1, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(20 + FRand() * (40 - 20));
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'SittBBNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'SittBCNmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitAlonger', 2, , , , , 'SittCCNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    End();
FootTap:
    Log("P_OfficerQuarters************************(Label)*****FootTap");
    ResetGoals(1, 'Wait1');
    ResetGoals(1, 'WaitAlonger');
    CheckNPCState(1, 'DoNothingOfficerInSearchOrInAttack', NPCState_InSearch);
    CheckNPCState(1, 'DoNothingOfficerInSearchOrInAttack', NPCState_InAttack);
    Goal_Set(1, GOAL_Anim, 'TapAnim', 5, , , , , 'MusiSiGGNt2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    End();
DoNothingOfficerInSearchOrInAttack:
    Log("P_OfficerQuarters************************(Label)*****Do Nothing Officer In Search Or In Attack");
    End();
PEDEnd:
    End();
}

