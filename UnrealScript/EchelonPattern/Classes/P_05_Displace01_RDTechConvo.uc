//=============================================================================
// P_05_Displace01_RDTechConvo
//=============================================================================
class P_05_Displace01_RDTechConvo extends EPattern;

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
        if (P.name == 'EDisplaceTechnician2')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceTechnician1')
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
    Log("This pattern manages the convo that takes place between the 2 techs in the rd lab");
TechConvo:
    Log("Two guards have a chat about the coming long weekend");
    CheckNPCState(1, 'TechUnconcious', NPCState_Unconscious);
    CheckNPCState(2, 'TechUnconcious', NPCState_Unconscious);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-4401.239258, -6402.704102, -995.000000), , 'TechConvoDerek', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Wait, 'GOTOTalk', 9, Vect(-4335.172363, -6411.500977, -995.000000), , 'TechConvoVaclav', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'GOTOTalk');
    Goal_Default(1, GOAL_Wait, 'GOTOTalk', 1, Vect(-4335.172363, -6411.500977, -995.000000), , 'TechConvoVaclav', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
SRC_05_010_01:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_010_01Ale', 1, , , 0, false);
SRC_05_010_02:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_010_02Cas', 2, , , 0, false);
SRC_05_010_03:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_010_03Ale', 1, , , 0, false);
SRC_05_010_04:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_010_04Cas', 2, , , 0, false);
SRC_05_010_05:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_010_05Ale', 1, , , 0, false);
SRC_05_010_06:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_010_06Cas', 2, , , 0, false);
SRC_05_010_07:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_010_07Ale', 1, , , 0, false);
SRC_05_010_08:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_010_08Cas', 2, , , 0, false);
    EndConversation(false);
TechUnconcious:
    SendPatternEvent('RDVaclavRandom', 'RandomJump');
    SendPatternEvent('RDDerekRandom', 'InventoryCheck');
    End();
PEDEnd:
    End();
}

