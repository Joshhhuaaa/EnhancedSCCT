//=============================================================================
// P_05_Displace01_RDEvents
//=============================================================================
class P_05_Displace01_RDEvents extends EPattern;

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
        if (P.name == 'EDisplaceTechnician0')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceTechnician2')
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
    Log("This pattern manages events that take place in the RD lab");
InfraSoundConvo:
    Log("Triggered when Sam gets close to the RD lounge");
    SendUnrealEvent('RDLoungeConvoAltTrigg', 'Deactivate');
    SendUnrealEvent('RDLoungeConvoTrig', 'Deactivate');
    SendPatternEvent('RDDerekRandom', 'InventoryCheck');
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'EPawnRDTechLoungeVaclav', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'EPawnRDTechLoungePeter', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Anim, 'Cushy', 2, , 'EPawnRDTechLoungeVaclav', , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitCushy', 2, , 'EPawnRDTechLoungePeter', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
SRC_05_000_01:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_01Jor', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitBut', 3, , 'EPawnRDTechLoungeVaclav', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'But', 3, , 'EPawnRDTechLoungePeter', , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
SRC_05_000_02:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_02Laz', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Town', 4, , 'EPawnRDTechLoungeVaclav', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitTown', 4, , 'EPawnRDTechLoungePeter', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
SRC_05_000_03:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_03Jor', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitWhat', 5, , 'EPawnRDTechLoungeVaclav', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'What', 5, , 'EPawnRDTechLoungePeter', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
SRC_05_000_04:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_04Laz', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Yeah', 7, , 'EPawnRDTechLoungeVaclav', , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'YeahB', 6, , 'EPawnRDTechLoungeVaclav', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitYeah', 6, , 'EPawnRDTechLoungePeter', , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
SRC_05_000_05:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_05Jor', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitAwesome', 8, , 'EPawnRDTechLoungeVaclav', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Awesome', 7, , 'EPawnRDTechLoungePeter', , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
SRC_05_000_06:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_06Laz', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'GOY', 9, , 'EPawnRDTechLoungeVaclav', , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitGOY', 8, , 'EPawnRDTechLoungePeter', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
SRC_05_000_07:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_07Jor', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, 'Wait', 9, , 'EPawnRDTechLoungePeter', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
SRC_05_000_08:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_08Laz', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    SendPatternEvent('RDVaclavRandom', 'RandomJump');
PeterRead:
    Goal_Set(1, GOAL_Wait, 'MachineWait', 9, Vect(-4466.375000, -4791.274414, -997.000000), , 'RetreatRDSmokeLounge', , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MachineWait');
    Goal_Set(1, GOAL_Anim, 'Think', 7, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Think');
    Goal_Default(1, GOAL_Wait, 'MachineWait', 1, Vect(-4466.375000, -4791.274414, -997.000000), , 'RetreatRDSmokeLounge', , 'MappStNrNt0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

