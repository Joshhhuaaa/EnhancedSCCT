//=============================================================================
// P_05_Displace01_BGuardConvo
//=============================================================================
class P_05_Displace01_BGuardConvo extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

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
        if (P.name == 'EDisplaceSoldier0')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier7')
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
    Log("This pattern manages the conversation taking place in the bodyguard training rooms.");
BGuardConvo:
    Log("The security guard from the lobby comes and talks to the BGuard on the treadmill.");
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-4335.000000, -3744.000488, -955.000000), , 'LockerRoomChair', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(2, GOAL_Wait, 'GOTOTM', 9, Vect(-4199.084473, -3944.830566, -1012.000000), , 'LockerPoint', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 2, , 'GOTOTM');
    Goal_Default(2, GOAL_Wait, 'GOTOTM', 1, Vect(0.000000, 0.000000, 0.000000), , 'LockerPoint', , , , 0.1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    SendPatternEvent('BGuardEvents', 'GoRun');
SRC_05_020_01:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_020_01Sla', 2, , , 0, false);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-4544.931641, -2958.315186, -1014.000000), , 'TreadmillConvoPoint', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
SRC_05_020_02:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_020_02Pet', 1, , , 0, false);
SRC_05_020_03:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_020_03Sla', 2, , , 0, false);
SRC_05_020_04:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_020_04Pet', 1, , , 0, false);
SRC_05_020_05:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_020_05Sla', 2, , , 0, false);
SRC_05_020_06:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_020_06Pet', 1, , , 0, false);
SRC_05_020_07:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_020_07Sla', 2, , , 0, false);
SRC_05_020_08:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_020_08Pet', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V05_Displace01(Level.VarObject).LockerConvo, 0, PEDVMT_SetTo);
    ResetGoals(1, '');
    SendPatternEvent('BGuardEvents', 'Running');
    SendPatternEvent('LobbySecGuard', 'BeginUsingComputer');
    End();
PEDEnd:
    End();
}

