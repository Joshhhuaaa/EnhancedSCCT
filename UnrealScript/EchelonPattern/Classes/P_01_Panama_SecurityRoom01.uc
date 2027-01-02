//=============================================================================
// P_01_Panama_SecurityRoom01
//=============================================================================
class P_01_Panama_SecurityRoom01 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_51Panama.uax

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
        if (P.name == 'EPanamianSoldier24')
            Members[3] = P.controller;
        if (P.name == 'EPanamianSoldier17')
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
OpenSecurityDoor:
    Log("P_SecurityRoom01*****************************(Label)*******OpenSecurityDoor******This event open the door automatically at the beginning of the game.");
    End();
CloseSecurityDoor:
    Log("P_SecurityRoom01*****************************(Label)*******This event will close the Security Door at the entrance af the Exposition Room when the player will try to cross it without deactivate the system.");
    SendUnrealEvent('CageDoorB', 'Activate');
    Sleep(2);
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(-56.000000, -9847.000000, 20.000000), , 'ExpoGuard02', , , , , MOVE_StandWalkSearchStressed, , MOVE_StandWalkSearchStressed, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(134.542740, -9828.450195, 26.000000), , 'ExpoGuard01', , , , , MOVE_StandWalkSearchStressed, , MOVE_StandWalkSearchStressed, , , , , , , , , , , 0.2, , 0.0);
    End();
StartSecurityRoom1Conversation:
    Log("P_SecurityRoom01*****************************(Label)*******StartSecurityRoom1Conversation");
    CheckVariables(V01_Panama(Level.VarObject).AlarmBaseAlert, PEDOT_Equal, 1, 'DoNothing');
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_01Jul', 1, , , 0, false);
    JumpRandom('SecurityRoom1ConversationFirstVariant', 0.34, 'SecurityRoom1ConversationSecondVariant', 0.67, 'SecurityRoom1ConversationThirdVariant', 1.00, , , ,);
SecurityRoom1ConversationFirstVariant:
    Log("P_SecurityRoom01*****************************(Label)*******SecurityRoom1ConversationFirstVariant");
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_02Cas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_03Jul', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_04Cas', 2, , , 0, false);
    Goal_Default(2, GOAL_Patrol, '666', 9, , , , 'ServerRoomPatrol');
    EndConversation(true);
    End();
SecurityRoom1ConversationSecondVariant:
    Log("P_SecurityRoom01*****************************(Label)*******SecurityRoom1ConversationSecondVariant");
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_05Cas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_06Jul', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_07Cas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_08Jul', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_09Cas', 2, , , 0, false);
    Goal_Default(2, GOAL_Patrol, '666', 9, , , , 'ServerRoomPatrol');
    EndConversation(true);
    End();
SecurityRoom1ConversationThirdVariant:
    Log("P_SecurityRoom01*****************************(Label)*******SecurityRoom1ConversationThirdVariant");
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_10Cas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_11Jul', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_020_12Cas', 2, , , 0, false);
    Goal_Default(2, GOAL_Patrol, '666', 9, , , , 'ServerRoomPatrol');
    EndConversation(true);
    End();
ChangeExpoRoomSubNav:
    Log("P_SecurityRoom01*****************************(Label)*******ChangeExpoRoomSubNav");
    ChangeNavigationMesh(1, 'HallAndExpoNavMesh', 'ExpoAndServerSubNAv',);
    ChangeNavigationMesh(2, 'HallAndExpoNavMesh', 'ExpoAndServerSubNAv',);
    ChangeNavigationMesh(3, 'HallAndExpoNavMesh', 'ExpoAndServerSubNAv',);
    ChangeNavigationMesh(4, 'HallAndExpoNavMesh', 'ExpoAndServerSubNAv',);
    End();
DoNothing:
    Log("P_SecurityRoom01*****************************(Label)*******DoNothing");
    End();
PEDEnd:
    End();
}

