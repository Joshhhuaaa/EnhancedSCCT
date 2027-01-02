//=============================================================================
// P_11_KokuboSosho_NoKill
//=============================================================================
class P_11_KokuboSosho_NoKill extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            EventJump('MilestoneNoKill');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[2])
                EventJump('BackDoorNoKill');
            else if (TriggerActor == Members[1])
                EventJump('BackDoorNoKill');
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
        if (P.name == 'EUSNavalOfficer1')
            Members[1] = P.controller;
        if (P.name == 'EUSNavalOfficer0')
            Members[2] = P.controller;
        if (P.name == 'EToshiroOtomo0')
            Members[3] = P.controller;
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
    Log("This pattern controls the non-lethal mission parameter.");
MilestoneNoKill:
    Log("Launches when an NPC gets taken out.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).NonLethal, PEDOT_Equal, 0, 'TheEndNoKill');
    CheckNPCState(1, 'MilestoneBNoKill', NPCState_Dead);
    CheckNPCState(2, 'MilestoneBNoKill', NPCState_Dead);
    SendPatternEvent('Comm', 'MurdererCommunications');
    End();
MilestoneBNoKill:
    Log("Jumps here when NPC taken out is US.");
    SendPatternEvent('Comm', 'USMurdererCommunications');
    End();
MilestoneCNoKill:
    Log("Jump here when NPC taken out is Otomo.");
    SendPatternEvent('Comm', 'OtomoMurdererCommunications');
    End();
TheEndNoKill:
    Log("Jumps here if non-lethal rule is removed.");
    End();
BackDoorNoKill:
    Log("BackDoorNoKill");
    MultipleCheck(1, 1, 0, 0, 1, 2, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 'BackDoorNoKillCont');
    End();
BackDoorNoKillCont:
    Log("BackDoorNoKillCont");
    SendPatternEvent('Comm', 'USbothKOCommunications');
    End();
PEDEnd:
    End();
}

