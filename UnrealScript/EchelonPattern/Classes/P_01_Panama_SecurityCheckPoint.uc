//=============================================================================
// P_01_Panama_SecurityCheckPoint
//=============================================================================
class P_01_Panama_SecurityCheckPoint extends EPattern;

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
        if (P.name == 'EPanamianSoldier7')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier5')
            Members[2] = P.controller;
        if (P.name == 'EPanamianSoldier4')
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
ArchiveRoomBackUp:
    Log("P_SecurityCheckPoint**************************************(Label)****ArchiveRoomBackUp***3 Guards come from the LockerR to the ArchiveR.The players will need to deactivates the cameras from the PC inside.");
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(5052.131348, -5576.619141, 1450.000000), , 'EInfoPointArchiveBackUp02', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_MoveTo, '666', 1, Vect(5077.351563, -5361.431641, 1450.000000), , 'EInfoPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    End();
PEDEnd:
    End();
}

