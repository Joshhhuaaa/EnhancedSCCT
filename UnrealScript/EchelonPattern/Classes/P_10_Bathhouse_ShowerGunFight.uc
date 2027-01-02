//=============================================================================
// P_10_Bathhouse_ShowerGunFight
//=============================================================================
class P_10_Bathhouse_ShowerGunFight extends EPattern;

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
        if (P.name == 'EDisplaceElite3')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceElite2')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceElite1')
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
StartShowerGunFightPattern:
    Log("This pattern handles the fight sequence occuring in the private showers.");
    SendPatternEvent('P_10_Bathhouse_EventPlayerNotes', 'EliminateShetlandObjReminder');
    SendUnrealEvent('Showers_EDG_01', 'IgnoreSearchRequest');
    SendUnrealEvent('Showers_EDG_02', 'IgnoreSearchRequest');
    SendUnrealEvent('Showers_EDG_03', 'IgnoreSearchRequest');
    Goal_Default(1, GOAL_Wait, 'EDG01_Wait_P01', 9, Vect(7318.972656, 4249.578125, -437.899994), , 'EInfoPoint_PrivateBaths_DE_ShowerGuard_01', , 'BackStPkNL2', , , MOVE_CrouchJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, 'EDG02_Wait_P02', 9, Vect(7776.972656, 4143.578125, -437.899994), , 'EInfoPoint_PrivateBaths_DE_ShowerGuard_02', , 'BackStAlNR2', , , MOVE_CrouchJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(3, GOAL_Wait, 'EDG03_Wait_P03', 9, Vect(7318.993652, 4264.421387, -437.899994), , 'EInfoPoint_PrivateBaths_DE_ShowerGuard_03', , 'BackStPkNR2', , , MOVE_CrouchJog, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

