//=============================================================================
// P_01_PAnama_TalkingToSecurityChief
//=============================================================================
class P_01_PAnama_TalkingToSecurityChief extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_51Panama.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ChefOutVolum;
var int SpeechAlreadyDone;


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

    strOutput = strOutput @ "ChefOutVolum =" @ ChefOutVolum $ "LINE_BREAK";
    strOutput = strOutput @ "SpeechAlreadyDone =" @ SpeechAlreadyDone $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPanamianSoldier19')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier20')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    ChefOutVolum = 0;
    SpeechAlreadyDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
SartToTalkWithTheChief:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********SartToTalkWithTheChief");
    CheckVariables(V01_Panama(Level.VarObject).AlarmBaseAlert, PEDOT_Equal, 1, 'DoNothing');
    CheckVariables(ChefOutVolum, PEDOT_Equal, 1, 'TalkWithTheChiefIfheIsNotThere');
    JumpRandom('FirstRandomSentence', 0.34, 'SecondRandomSentence', 0.67, 'ThirdRandomSentence', 1.00, , , ,);
FirstRandomSentence:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********FirstRandomSentence");
    SendUnrealEvent('ChefAssistantVol');
    Goal_Set(1, GOAL_Anim, 'WaitHall1', 1, , 'EEliteForceChief', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(1.5);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'TrnOStNmLC1', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'ChefLisening', 1, , 'EEliteForceChiefAssistant', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'ConvStNmTA2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , 'EEliteForceChiefAssistant', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_010_01Isi', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, 'WaitHall1');
    Sleep(2);
    ResetGoals(2, 'ChefLisening');
    End();
SecondRandomSentence:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********SecondRandomSentence");
    SendUnrealEvent('ChefAssistantVol');
    Goal_Set(1, GOAL_Anim, 'WaitHall1', 1, , 'EEliteForceChief', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(1.5);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'TrnOStNmLC1', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'ChefLisening', 1, , 'EEliteForceChiefAssistant', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_010_02Isi', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, 'WaitHall1');
    Sleep(2);
    ResetGoals(2, 'ChefLisening');
    End();
ThirdRandomSentence:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********ThirdRandomSentence");
    SendUnrealEvent('ChefAssistantVol');
    Goal_Set(1, GOAL_Anim, 'WaitHall1', 1, , 'EEliteForceChief', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(1.5);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'TrnOStNmLC1', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'ChefLisening', 1, , 'EEliteForceChiefAssistant', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_010_03Isi', 1, , , 0, false);
    EndConversation(true);
    ResetGoals(1, 'WaitHall1');
    Sleep(2);
    ResetGoals(2, 'ChefLisening');
    End();
TalkWithTheChiefIfheIsNotThere:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********TalkWithTheChiefIfheIsNotThere");
    CheckVariables(SpeechAlreadyDone, PEDOT_Equal, 1, 'AlreadyDone');
    SendUnrealEvent('ChefAssistantVol');
    Goal_Set(1, GOAL_Wait, 'WaitAll2', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_010_04Isi', 1, , , 0, false);
    EndConversation(true);
    ChangeVariableValue(SpeechAlreadyDone, 1, PEDVMT_SetTo);
    ResetGoals(1, 'WaitAll2');
    End();
SoldierPatrolHallVolume:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********SoldierPatrolHallVolume");
    SendUnrealEvent('HallsoldierGoPatrolVolume');
SoldierPatrolHall:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********SoldierPatrolHall");
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'SecurityRoomPatrol');
    End();
SetTheVolumBack:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********SetTheVolumBack");
    SendUnrealEvent('ChefAssistantVol');
    End();
SetVariableChefOutVolTrue:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********SetVariableChefOutVolTrue");
    ChangeVariableValue(ChefOutVolum, 1, PEDVMT_SetTo);
    End();
SetBackVariableChefOutVolFalse:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********SetBackVariableChefOutVolFalse");
    ChangeVariableValue(ChefOutVolum, 0, PEDVMT_SetTo);
    End();
AlreadyDone:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********AlreadyDone");
    End();
DoNothing:
    Log("P_01_PAnama_TalkingToSecurityChief******************************(Label)*********DoNothing");
    End();
PEDEnd:
    End();
}

