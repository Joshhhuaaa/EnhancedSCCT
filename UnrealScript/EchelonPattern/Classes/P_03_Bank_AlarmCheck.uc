//=============================================================================
// P_03_Bank_AlarmCheck
//=============================================================================
class P_03_Bank_AlarmCheck extends EPattern;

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
        if (P.name == 'EPanamianColonel1')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier7')
            Members[2] = P.controller;
        if (P.name == 'EPanamianSoldier8')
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
    Log("This pattern handles all alarm checking");
NumberOneAlarmCheck:
    Log("Checks if alarm one is sounded");
    Sleep(3);
    CheckAlertLevel(0, 'CommOneAlarmCheck');
    Jump('NumberOneAlarmCheck');
    End();
CommOneAlarmCheck:
    Log("Launches alarm comm one.");
    CheckVariables(V03_Bank(Level.VarObject).CamVaultSaw, PEDOT_Equal, 1, 'TheEnd');
    CheckVariables(V03_Bank(Level.VarObject).LasersVaultTripped, PEDOT_Equal, 1, 'TheEnd');
    SendPatternEvent('Comm', 'AlarmOneCommunications');
    Jump('NumberTwoAlarmCheck');
    End();
NumberTwoAlarmCheck:
    Log("Checks if alarm two is sounded");
    Sleep(3);
    CheckAlertLevel(1, 'CommTwoAlarmCheck');
    Jump('NumberTwoAlarmCheck');
    End();
CommTwoAlarmCheck:
    Log("Launches alarm comm two.");
    CheckVariables(V03_Bank(Level.VarObject).CamVaultSaw, PEDOT_Equal, 1, 'TheEnd');
    CheckVariables(V03_Bank(Level.VarObject).LasersVaultTripped, PEDOT_Equal, 1, 'TheEnd');
    SendPatternEvent('Comm', 'AlarmTwoCommunications');
    Jump('NumberThreeAlarmCheck');
    End();
NumberThreeAlarmCheck:
    Log("Checks if alarm three is sounded");
    Sleep(3);
    CheckAlertLevel(2, 'CommThreeAlarmCheck');
    Jump('NumberThreeAlarmCheck');
    End();
CommThreeAlarmCheck:
    Log("Launches alarm comm three.");
    CheckVariables(V03_Bank(Level.VarObject).CamVaultSaw, PEDOT_Equal, 1, 'TheEnd');
    CheckVariables(V03_Bank(Level.VarObject).LasersVaultTripped, PEDOT_Equal, 1, 'TheEnd');
    SendPatternEvent('Comm', 'AlarmThreeCommunications');
    Jump('NumberFourAlarmCheck');
    End();
NumberFourAlarmCheck:
    Log("Checks if alarm four is sounded");
    Sleep(3);
    CheckAlertLevel(3, 'CommFourAlarmCheck');
    Jump('NumberFourAlarmCheck');
    End();
CommFourAlarmCheck:
    Log("Launches alarm comm four.");
    CheckVariables(V03_Bank(Level.VarObject).CamVaultSaw, PEDOT_Equal, 1, 'TheEnd');
    CheckVariables(V03_Bank(Level.VarObject).LasersVaultTripped, PEDOT_Equal, 1, 'TheEnd');
    SendPatternEvent('Obj', 'BaseAlertFallbackObjectives');
    End();
AlarmReduced:
    Log("AlarmReduced");
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_AlarmCheck", "POPUPMESSAGE_0001", false, false);
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_AlarmCheck", "POPUPMESSAGE_0002", false, false);
    PopUpMessage("Localization\\P_03_Bank", "P_03_Bank_AlarmCheck", "POPUPMESSAGE_0003", false, false);
    End();
VaultRetreat:
    Log("If vault barricade in place and Sam charges it.");
    Sleep(1);
    CheckNPCState(1, 'VaultRetreatGo', NPCState_InAttack);
    CheckNPCState(2, 'VaultRetreatGo', NPCState_InAttack);
    CheckNPCState(3, 'VaultRetreatGo', NPCState_InAttack);
    CheckNPCState(1, 'VaultRetreatGo', NPCState_InSearch);
    CheckNPCState(2, 'VaultRetreatGo', NPCState_InSearch);
    CheckNPCState(3, 'VaultRetreatGo', NPCState_InSearch);
    CheckNPCState(1, 'VaultRetreatGo', NPCState_Stressed);
    CheckNPCState(2, 'VaultRetreatGo', NPCState_Stressed);
    CheckNPCState(3, 'VaultRetreatGo', NPCState_Stressed);
    Jump('VaultRetreat');
    End();
VaultRetreatGo:
    Log("If vault barricade in place and Sam charges it, others in attack.");
    ChangeNavigationMesh(3, 'VaultNav', 'VaultRetreat', 'RetreatVaultHelper');
    Goal_Default(3, GOAL_Wait, '1', 1, Vect(-753.023132, 6720.963867, -562.000000), , 'VRetreatA', , 'WaitCrGUFd2', , 10000000, MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    ChangeNavigationMesh(2, 'VaultNav', 'VaultRetreat', 'RetreatVaultHelper');
    Goal_Default(2, GOAL_Wait, '2', 1, Vect(-575.743042, 6295.936523, -562.000000), , 'VRetreatC', , 'WaitStGUFd2', , 10000000, MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    ChangeNavigationMesh(1, 'VaultNav', 'VaultRetreat', 'RetreatVaultHelper');
    Goal_Default(1, GOAL_Wait, '3', 1, Vect(-579.830261, 6679.236328, -562.000000), , 'VRetreatB', , 'WaitStGUFd1', , 10000000, MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    End();
TheEnd:
    Log("Ends pattern.");
    End();
PEDEnd:
    End();
}

