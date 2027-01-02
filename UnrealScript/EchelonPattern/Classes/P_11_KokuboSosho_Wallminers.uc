//=============================================================================
// P_11_KokuboSosho_Wallminers
//=============================================================================
class P_11_KokuboSosho_Wallminers extends EPattern;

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
        if (P.name == 'EJapaneseSDFElite2')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFElite1')
            Members[2] = P.controller;
        if (P.name == 'EJapaneseSDFElite0')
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
    Log("This pattern handles the wallmine guys leaving to guard and patrol");
MilestoneWallminers:
    Log("Start of wallminers pattern");
    Sleep(10 + FRand() * (12 - 10));
    Goal_Default(2, GOAL_Patrol, '1', 1, , , , 'WallMinerPatrol');
    Sleep(0.2 + FRand() * (0.4 - 0.2));
    Goal_Default(1, GOAL_Wait, '2', 1, Vect(10527.781250, -7486.725098, -8302.000000), 'LookPointy', 'GoWallMguy', , , , 10000000, MOVE_StandWalkSearchStressed, , MOVE_StandWalkSearchStressed, 0.2);
    Sleep(0.2 + FRand() * (0.4 - 0.2));
    Goal_Default(3, GOAL_Wait, '3', 1, Vect(10094.299805, -7458.265137, -8309.900391), 'LookPointy', 'WallMineSecondGuard', , , , 100000, MOVE_StandWalkSearchStressed, , MOVE_StandWalkSearchStressed, 0.2);
    End();
PEDEnd:
    End();
}

