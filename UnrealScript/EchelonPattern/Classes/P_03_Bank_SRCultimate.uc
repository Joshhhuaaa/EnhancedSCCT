//=============================================================================
// P_03_Bank_SRCultimate
//=============================================================================
class P_03_Bank_SRCultimate extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Played;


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

    strOutput = strOutput @ "Played =" @ Played $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPanamianSoldier1')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier2')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern controls the ultimate side routine conversation in the bank mission.");
GoTalkSRCc:
    Log("Start of the garden SRC");
    CheckNPCState(2, 'TheEnd', NPCState_InSearch);
    CheckVariables(Played, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(Played, 1, PEDVMT_SetTo);
    CheckVariables(V03_Bank(Level.VarObject).SpinklerIsOn, PEDOT_Equal, 1, 'GoTalkSRCcOptionB');
    CheckVariables(V03_Bank(Level.VarObject).RamonSearched, PEDOT_Equal, 1, 'GoTalkSRCcOptionB');
    Goal_Set(1, GOAL_MoveTo, '1', 1, Vect(3333.128906, 6030.238281, -229.000000), , 'SRCpointGardenA', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '1');
    Goal_Set(1, GOAL_Wait, '2', 1, Vect(3333.128906, 6030.238281, -229.000000), 'Ramon', 'SRCpointGardenA', , , , 200, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Jump('MilestoneSRCultimate');
    End();
GoTalkSRCcOptionB:
    Log("If guard had moved, SRC other place");
    Goal_Set(1, GOAL_MoveTo, '3', 1, Vect(1821.075073, 7022.362305, -229.000000), , 'SRCpointGardenB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '3');
    Goal_Set(1, GOAL_Wait, '4', 1, Vect(1821.075073, 7022.362305, -229.000000), 'Ramon', 'SRCpointGardenB', , , , 200, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Jump('MilestoneSRCultimate');
    End();
MilestoneSRCultimate:
    Log("Start of the last SRC pattern.");
    ChangeVariableValue(V03_Bank(Level.VarObject).SRCdUnderway, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, '11', 1, , 'Ramon', , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_020_01Ner', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_020_02Emi', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_020_03Ner', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_020_04Emi', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '13', 1, , 'Ramon', , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_020_05Ner', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_020_06Emi', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '14', 1, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_020_07Ner', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_020_08Emi', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_020_09Ner', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V03_Bank(Level.VarObject).SRCdUnderway, 0, PEDVMT_SetTo);
    ResetGoals(1, '');
    CheckVariables(V03_Bank(Level.VarObject).SpinklerIsOn, PEDOT_Equal, 1, 'NowMakeGuyMove');
    End();
NowMakeGuyMove:
    Log("Jumps to other pattern to make guard go to his new position if sprinkler turned on during conv.");
    SendPatternEvent('GrndSprink', 'MilestoneAfterSprinkler');
    End();
TheEnd:
    Log("Ens pattern");
    End();
PEDEnd:
    End();
}

