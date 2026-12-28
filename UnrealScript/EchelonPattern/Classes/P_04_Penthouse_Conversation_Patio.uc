//=============================================================================
// P_04_Penthouse_Conversation_Patio
//=============================================================================
class P_04_Penthouse_Conversation_Patio extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int dial_done;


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

    strOutput = strOutput @ "dial_done =" @ dial_done $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier5')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier13')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    dial_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with the conversation that takes place in the patio");
Dial_Patio:
    Log("********************* dialog between the 2 guards in the patio ****************");
    CheckVariables(dial_done, PEDOT_Equal, 1, 'End');
    Sleep(20 + FRand() * (30 - 20));
    ChangeNavigationMesh(1, 'NavMeshActor', ,);
    Goal_Set(1, GOAL_MoveTo, 'Patio', 1, Vect(3343.000000, -716.000000, 4748.000000), , 'Dial_Slava', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'Patio');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(3343.000000, -716.000000, 4748.000000), , 'Dial_Slava', , , , 1000000, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(3191.000000, -866.000000, 4748.000000), , 'Dial_Peter', , , , 100000, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_040_01Sla', 1, , , 0, false);
    SendPatternEvent('SamPosition', 'Check_Patio');
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_040_02Pet', 2, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_040_03Sla', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_040_04Pet', 2, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_040_05Sla', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_040_06Pet', 2, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_040_07Sla', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(dial_done, 1, PEDVMT_SetTo);
    ChangeNavigationMesh(1, 'NavMeshActor', 'MainFloor_4',);
    Goal_Set(1, GOAL_Patrol, '666', 1, , , , 'MAinfloor2_1');
    Goal_Set(2, GOAL_Patrol, '666', 1, , , , 'MainFloor1_2');
End:
    End();
PEDEnd:
    End();
}

