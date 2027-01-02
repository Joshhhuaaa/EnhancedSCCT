//=============================================================================
// P_11_KokuboSosho_EliteLastRush
//=============================================================================
class P_11_KokuboSosho_EliteLastRush extends EPattern;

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
        if (P.name == 'EJapaneseSDFElite6')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFElite4')
            Members[2] = P.controller;
        if (P.name == 'EJapaneseSDFElite3')
            Members[3] = P.controller;
        if (P.name == 'EJapaneseSDFElite7')
            Members[4] = P.controller;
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
    Log("This pattern sends all remaining forces on ambush positions near the player.");
MilestoneEliteLastRush:
    Log("Start of the final rush pattern.");
    Goal_Default(4, GOAL_Wait, '1', 1, Vect(6434.922852, -8290.068359, -8309.000000), 'LookInAmbush', 'ElitePointD', , 'WaitStGUFd2', , 1000000, MOVE_StandJog, , MOVE_StandJog, 0.2);
    ChangeNavigationMesh(4, 'LastNav', 'CoverC', 'ScramblePoint');
    Goal_Default(1, GOAL_Wait, '2', 1, Vect(6803.386719, -8282.625977, -8309.000000), 'LookInAmbush', 'ElitePointC', , 'WaitStGUFd2', , 1000000, MOVE_StandJog, , MOVE_StandJog, 0.2);
    ChangeNavigationMesh(1, 'LastNav', 'CoverC', 'ScramblePoint');
    Goal_Default(2, GOAL_Wait, '4', 1, Vect(6689.729004, -9356.984375, -8315.000000), 'LookInAmbush', 'ElitePointDDD', , 'WaitCrGUFd2', , 1000000, MOVE_CrouchJog, , MOVE_CrouchJog, 0.2);
    ChangeNavigationMesh(2, 'LastNav', 'CoverA', 'ScramblePoint');
    Goal_Default(3, GOAL_Wait, '5', 1, Vect(6484.181641, -9029.740234, -8309.000000), 'LookInAmbush', 'ElitePointA', , 'WaitCrGUFd2', , 1000000, MOVE_CrouchJog, , MOVE_CrouchJog, 0.2);
    ChangeNavigationMesh(3, 'LastNav', 'CoverA', 'ScramblePoint');
    End();
PEDEnd:
    End();
}

