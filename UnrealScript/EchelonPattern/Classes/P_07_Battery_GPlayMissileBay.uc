//=============================================================================
// P_07_Battery_GPlayMissileBay
//=============================================================================
class P_07_Battery_GPlayMissileBay extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ConvoAlreadyPlayed;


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

    strOutput = strOutput @ "ConvoAlreadyPlayed =" @ ConvoAlreadyPlayed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier8')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier9')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    ConvoAlreadyPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
FixMissileEastBay:
    Log("This pattern controls the technician working on the missile in the EAST BAY.");
    SendPatternEvent('GPlayMissileCtrl', 'InventoryCheck');
KneelStraight:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'FixxCrNmAA0', false, , , , , false, true, , false, , , , None, 10, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    JumpRandom('HandOverFace', 0.20, 'ScratchBackOfHead', 0.40, 'PinchChin', 0.60, 'Screwdrive', 0.80, 'Flashlight', 1.00);
    Log("GESTURES");
HandOverFace:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'FixxCrNmDi0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('KneelStraight');
ScratchBackOfHead:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'FixxCrNmSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('KneelStraight');
PinchChin:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'FixxCrNmSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('KneelStraight');
    Log("SCREWDRIVE");
Screwdrive:
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'FixxCrTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'FixxCrSdTk0', false, , , , , false, true, , false, , , , None, 1, 'Tag_Screwdriver_NPC', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'FixxCrSdCy0', false, , , , , false, true, , false, , , , None, 3, 'Tag_Screwdriver_NPC', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'FixxCrSdTk0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'screw', 5, , , , , 'FixxCrTkTb0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'screw');
    Jump('KneelStraight');
    Log("FLASHLIGHT");
Flashlight:
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'FixxCrTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'FixxCrFlTk0', false, , , , , false, true, , false, , , , None, 1, 'DummyAttach', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'FixxCrFlCy0', false, , , , , false, true, , false, , , , None, 3, 'DummyAttach', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'FixxCrFlTk0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'flash', 5, , , , , 'FixxCrTkTb0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'flash');
    Jump('KneelStraight');
    End();
    Log("CONVO");
ConvoMissileBay:
    Log("This conversation controls dialogue between the two soliders in the missile bay control room.");
    CheckVariables(ConvoAlreadyPlayed, PEDOT_Equal, 1, 'EndOfThisPattern');
    ChangeVariableValue(ConvoAlreadyPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'FixxStTrCr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '666', 8, Vect(0.000000, 0.000000, 0.000000), , , , 'TalkStNmFd1_TkCm04', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_010_01Coo', 1, , , 0, false);
    ResetGoals(1, '');
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'FixxCrFlTk0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'FixxCrTkTb0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'FixxStTrCr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_PlaceWallMine, 2, , '666');
    Goal_Set(2, GOAL_Wait, '666', 6, Vect(0.000000, 0.000000, 0.000000), , , , 'TalkStNmFd1_TkYe', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , 'GoingForCoffee', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_010_02Buc', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, 'MoveToPoint', 1, Vect(2422.979492, -8986.371094, -374.000000), 'MissileBay_04', 'GoingForCoffee', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_03', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_010_03Buc', 2, , , 0, false);
    WaitForGoal(GOAL_Wait, 1, , 'MoveToPoint');
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_04', , , 'TalkStNmFd1_TkEg04', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_03', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_010_04Coo', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_04', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_03', , , 'TalkStNmFd1_TkEg03', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_010_05Buc', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_04', , , 'TalkStNmFd1_TkEg04', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_03', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_010_06Coo', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_04', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_03', , , 'TalkStNmFd1_TkCm04', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_010_07Buc', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_04', , , 'TalkStNmFd1_TkEg01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_03', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_010_08Coo', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_04', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_03', , , 'TalkStNmFd1_TkYe', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_010_09Buc', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_04', , , 'TalkStNmFd1_TkEg04', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'MissileBay_03', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_010_10Coo', 1, , , 0, false);
JumpToRedAlert:
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Wait, '9999', 1, Vect(-425.996704, -9509.001953, -254.999969), , 'MissileCtrlSitHere_01', , , , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '9999', 1, Vect(1447.997192, -9518.002930, -255.000000), , 'MissileCtrlSitHere', , , , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_GPlayMissileBay", "Note_0011L");
    EndConversation(false);
EndOfThisPattern:
    End();
PEDEnd:
    End();
}

