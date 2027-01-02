//=============================================================================
// P_03_Bank_RepairKeypad
//=============================================================================
class P_03_Bank_RepairKeypad extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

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
        if (P.name == 'EPanamianTechnician0')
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
    Log("This pattern is responsible for the tech repairing the keypad to the VP office.");
MilestoneRepairKeypad:
    Log("Start of the repair pattern.");
    SendUnrealEvent('AIVolRepA');
    SendUnrealEvent('AIVolRepB');
    SendUnrealEvent('AIVolRepC');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndRepairKeypad');
    Goal_Set(1, GOAL_Wait, '1', 2, Vect(0.000000, 0.000000, 0.000000), , , , 'KpadStNmNt1', , 200, MOVE_StandWalk, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Default(1, GOAL_Wait, '2', 1, Vect(-3166.207275, 6085.532227, -96.000000), , 'JanitorRoomPoint', , , , 100000, MOVE_StandWalk, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('SecA', 'GoStandSecurityPostA');
    Sleep(38 + FRand() * (40 - 38));
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_010_02Pac', 1, , , 0, false);
    EndConversation(false);
    SendPatternEvent('LobSec', 'KeypadIsOnSecurity');
    AddNote("Localization\\P_03_Bank", "P_03_Bank_RepairKeypad", "Note_0007L");
    SendUnrealEvent('BrokenKeypad', 'event_ShowCode');
    ChangeVariableValue(V03_Bank(Level.VarObject).KeypadWorks, 1, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-3479.137939, 6001.104492, -96.000000), , 'JanitorRoomPoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , '666');
    SendPatternEvent('WaitsPaco', 'WaitsPacoMilestone');
    End();
TheEndRepairKeypad:
    Log("Ends pattern.");
    End();
PEDEnd:
    End();
}

