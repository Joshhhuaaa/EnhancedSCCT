//=============================================================================
// P_03_Bank_SRCfirst
//=============================================================================
class P_03_Bank_SRCfirst extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Counter;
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

    strOutput = strOutput @ "Counter =" @ Counter $ "LINE_BREAK";
    strOutput = strOutput @ "Played =" @ Played $ "LINE_BREAK";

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
    }

    if (!bInit)
    {
		bInit = true;
    Counter = 0;
    Played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern controls the first side routine conversation in the bank mission.");
MilestoneSRCfirst:
    Log("Start of the first SRC pattern.");
    CheckVariables(Counter, PEDOT_Equal, 0, 'TheEnd');
    CheckVariables(Played, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(Played, 1, PEDVMT_SetTo);
    DisableMessages(false, true);
    Goal_Set(1, GOAL_Wait, '1', 1, Vect(-3213.688965, 6495.642090, 300.000000), 'Raoul', 'SRCpointConvAA', , , , 200, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '2', 1, Vect(-2876.505615, 6745.863281, 300.000000), 'Eduardo', 'SecConvB', , , , 200, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Sleep(5 + FRand() * (7 - 5));
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_000_01Mon', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_000_02Sal', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '1', 1, , 'Raoul', , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_000_03Mon', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_000_04Sal', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_000_05Mon', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '2', 1, , 'Eduardo', , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_000_06Sal', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_000_07Mon', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_000_08Sal', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '3', 1, , , , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_000_09Mon', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    Sleep(4.50);
    ResetGoals(2, '');
    End();
TheEnd:
    Log("Ends pattern");
    ChangeVariableValue(Counter, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

