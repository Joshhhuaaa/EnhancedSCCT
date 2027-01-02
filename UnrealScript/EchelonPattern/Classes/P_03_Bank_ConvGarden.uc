//=============================================================================
// P_03_Bank_ConvGarden
//=============================================================================
class P_03_Bank_ConvGarden extends EPattern;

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
        if (P.name == 'EPanamianSoldier1')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier0')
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
    Log("This pattern controls the conversation between the two guards in the garden.");
MilestoneConvGarden:
    Log("Start of the garden conversation.");
    Goal_Set(1, GOAL_Wait, '1', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , 55, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '2', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , 55, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Default(2, GOAL_Patrol, '3', 1, , , , 'GardenPatrol');
    Goal_Default(1, GOAL_Patrol, '4', 1, , , , 'GardenPatrolB');
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, 1, , , , true, false);
    Goal_Set(2, GOAL_Anim, '1', 1, , , , , 'ConvStNmTD2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_000_01Ner', 2, , , 0, false);
    AddNote("Localization\\P_03_Bank", "P_03_Bank_ConvGarden", "Note_0012L");
    Goal_Set(1, GOAL_Anim, '2', 1, , 'LightMotionFocus', , , 'ConvStNmTA2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_000_02Emi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_000_03Ner', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_000_04Emi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_000_05Ner', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '2', 1, , 'Rico', , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_000_06Emi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_000_07Ner', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_000_08Emi', 1, , , 0, false);
    EndConversation(false);
theend:
    Log("");
    ResetGoals(1, '');
    Sleep(0.20);
    ResetGoals(2, '');
    End();
PEDEnd:
    End();
}

