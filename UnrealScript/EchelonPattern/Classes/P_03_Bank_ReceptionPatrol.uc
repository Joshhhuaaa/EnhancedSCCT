//=============================================================================
// P_03_Bank_ReceptionPatrol
//=============================================================================
class P_03_Bank_ReceptionPatrol extends EPattern;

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
        if (P.name == 'EPanamianSoldier14')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier13')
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
    Log("This pattern launches the reception guard patrol.");
MiletoneReceptionPatrol:
    Log("When Sam reaches the area going up the stairs.");
    SendUnrealEvent('AIvolRecpA');
    SendUnrealEvent('AIvolRecpB');
    CheckNPCState(1, 'TheEndReceptionPatrol', NPCState_Dead);
    CheckNPCState(1, 'TheEndReceptionPatrol', NPCState_Unconscious);
    CheckNPCState(1, 'TheEndReceptionPatrol', NPCState_InAttack);
    SendPatternEvent('Comm', 'ReceptionGridCommunications');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndReceptionPatrol');
    End();
MilestoneBReceptionPatrol:
    Log("When Sam reaches the area from the secure zone.");
    SendUnrealEvent('AIvolRecpA');
    SendUnrealEvent('AIvolRecpB');
    CheckNPCState(2, 'TheEndReceptionPatrol', NPCState_Dead);
    CheckNPCState(2, 'TheEndReceptionPatrol', NPCState_Unconscious);
    CheckNPCState(2, 'TheEndReceptionPatrol', NPCState_InAttack);
    SendPatternEvent('Comm', 'ReceptionGridCommunications');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndReceptionPatrol');
    End();
TheEndReceptionPatrol:
    Log("Ends pattern.");
    End();
PEDEnd:
    End();
}

