//=============================================================================
// P_02_Seoulthree_tankcompound
//=============================================================================
class P_02_Seoulthree_tankcompound extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier11')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier12')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier14')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier16')
            Members[4] = P.controller;
        if (P.name == 'ENorthKoreanSoldier15')
            Members[5] = P.controller;
        if (P.name == 'ENorthKoreanSoldier36')
            Members[6] = P.controller;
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
firsttank:
    Log("When we destroy the first tank");
    ChangeVariableValue(V02_seoulthree(Level.VarObject).tanksdestroyed, 1, PEDVMT_IncreaseBy);
    CheckVariables(V02_seoulthree(Level.VarObject).tanksdestroyed, PEDOT_Equal, 4, 'bothtanksdestroyed');
    Goal_Default(4, GOAL_Wait, '656', 1, Vect(4700.919922, 7818.968262, -746.000000), , 'bu_4', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(5, GOAL_Wait, '777', 1, Vect(3350.000000, 9077.000000, -892.000000), , 'sadam_tankdestroy', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(6, GOAL_Wait, '888', 1, Vect(4012.519287, 9634.283203, -891.000000), , 'guard_tankdestroy', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    End();
secondtank:
    Log("when we destroy the second tank");
    ChangeVariableValue(V02_seoulthree(Level.VarObject).tanksdestroyed, 1, PEDVMT_IncreaseBy);
    CheckVariables(V02_seoulthree(Level.VarObject).tanksdestroyed, PEDOT_Equal, 4, 'bothtanksdestroyed');
    Goal_Default(1, GOAL_Wait, '333', 1, Vect(3109.850586, 5185.237305, -888.000000), , 'post_attack_tank_mecano', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(3689.653564, 6281.586914, -769.000000), , 'guard_backup_front', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    End();
bothtanksdestroyed:
    Log("When we know both tanks have been destroyed.");
    SendUnrealEvent('detect_jong_extraction');
    SendPatternEvent('hotel', 'timer_tanks_over');
    SendPatternEvent('LambertComms', 'bothtanksdestroyed');
    End();
shake_cam:
    Log("we shake the cam for 2 players");
    CheckVariables(V02_seoulthree(Level.VarObject).plane_gone_by, PEDOT_Equal, 1, 'already_too_late_for_plane');
    Sleep(6);
    ShakeCamera(500, 10000, 250);
already_too_late_for_plane:
    End();
PEDEnd:
    End();
}

