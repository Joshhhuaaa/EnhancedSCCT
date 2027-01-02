//=============================================================================
// P_04_Penthouse_Conversation_Power
//=============================================================================
class P_04_Penthouse_Conversation_Power extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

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
        if (P.name == 'EUSNationalGuardHelicopterPilot0')
            Members[1] = P.controller;
        if (P.name == 'EUSNationalGuardSoldier6')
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
    Log("This pattern deals with a conversation of two soldiers who talk about the fact that Zherkezhi has power.");
Dial_Power:
    Log("********************** Two soldiers talk about the fact that Zherkezhi has power. **********************");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_030_01Rob', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_030_02Mic', 2, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_030_03Rob', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_030_04Mic', 2, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_030_05Rob', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_030_06Mic', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Patrol, '666', 9, , , , 'Helipad5');
    Goal_Default(1, GOAL_Patrol, '666', 9, , , , 'Helipad_Pilote');
    End();
PEDEnd:
    End();
}

