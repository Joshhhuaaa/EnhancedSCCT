//=============================================================================
// P_02_CargoShip_BowNavMesh
//=============================================================================
class P_02_CargoShip_BowNavMesh extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int BreakBowSoldierSubNavChanged;
var int ManOnChairSubNavChanged;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[3])
                EventJump('ChangeBreackBowSubNav');
            else if (TriggerActor == Members[1])
                EventJump('ChangeManOnChairAndBerakSubNav');
            else if (TriggerActor == Members[4])
                EventJump('ChangeManOnChairAndBerakSubNav');
            else if (TriggerActor == Members[2])
                EventJump('ChangeManOnChairAndBerakSubNav');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "BreakBowSoldierSubNavChanged =" @ BreakBowSoldierSubNavChanged $ "LINE_BREAK";
    strOutput = strOutput @ "ManOnChairSubNavChanged =" @ ManOnChairSubNavChanged $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceSoldier0')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier2')
            Members[2] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier1')
            Members[3] = P.controller;
        if (P.name == 'ECargoShipSailor10')
            Members[4] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    BreakBowSoldierSubNavChanged = 0;
    ManOnChairSubNavChanged = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
ChangeManOnChairAndBerakSubNav:
    Log("P_BowSoldiers************************(Label)*****ChangeManOnChairAndBerakSubNav");
    CheckNPCState(2, 'JumpChangeBowSailorSubNav', NPCState_Dead);
    CheckVariables(BreakBowSoldierSubNavChanged, PEDOT_Equal, 1, 'JumpChangeBowSailorSubNav');
    ChangeNavigationMesh(2, 'BowNavMesh', ,);
    ChangeVariableValue(BreakBowSoldierSubNavChanged, 1, PEDVMT_SetTo);
    CheckNPCState(3, 'ChangeBreackBowSubNav', NPCState_Dead);
    CheckVariables(ManOnChairSubNavChanged, PEDOT_Equal, 1, 'ChangeSailorBowSubNav');
    ChangeNavigationMesh(3, 'BowNavMesh', ,);
    ChangeVariableValue(ManOnChairSubNavChanged, 1, PEDVMT_SetTo);
    End();
ChangeBreackBowSubNav:
    Log("P_BowSoldiers************************(Label)*****ChangeBreackBowSubNav");
    CheckNPCState(2, 'JumpChangeBowSailorSubNav', NPCState_Dead);
    CheckVariables(BreakBowSoldierSubNavChanged, PEDOT_Equal, 1, 'JumpChangeBowSailorSubNav');
    ChangeNavigationMesh(2, 'BowNavMesh', ,);
    ChangeVariableValue(BreakBowSoldierSubNavChanged, 1, PEDVMT_SetTo);
    End();
JumpChangeBowSailorSubNav:
    Log("P_BowSoldiers************************(Label)*****JumpChangeBowSailorSubNav");
    ChangeNavigationMesh(4, 'BowNavMesh', ,);
    CheckVariables(ManOnChairSubNavChanged, PEDOT_Equal, 1, 'ChangeSailorBowSubNav');
    ChangeNavigationMesh(3, 'BowNavMesh', ,);
    ChangeVariableValue(ManOnChairSubNavChanged, 1, PEDVMT_SetTo);
    End();
ChangeSailorBowSubNav:
    Log("P_BowSoldiers************************(Label)*****ChangeSailorBowSubNav");
    ChangeNavigationMesh(4, 'BowNavMesh', ,);
    End();
PEDEnd:
    End();
}

