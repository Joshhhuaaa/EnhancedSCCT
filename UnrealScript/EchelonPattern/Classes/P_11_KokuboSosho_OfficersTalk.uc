//=============================================================================
// P_11_KokuboSosho_OfficersTalk
//=============================================================================
class P_11_KokuboSosho_OfficersTalk extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int TalkedWithOfficers;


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

    strOutput = strOutput @ "TalkedWithOfficers =" @ TalkedWithOfficers $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EUSNavalOfficer1')
            Members[1] = P.controller;
        if (P.name == 'EUSNavalOfficer0')
            Members[2] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier6')
            Members[3] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier7')
            Members[4] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    TalkedWithOfficers = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern controls the behavior of the guards near the officers, talks to them.");
SoldierWarnsOfficersTalk:
    Log("Nearing the room, can hear the officers being spoken to.");
    SendPatternEvent('WaitsRaidon', 'TheEnd');
    SendUnrealEvent('OffVolD');
    SendUnrealEvent('OffVolC');
    SendUnrealEvent('OffVolB');
    SendUnrealEvent('OffVolA');
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'TheEndOfficersTalk');
    CheckVariables(TalkedWithOfficers, PEDOT_Equal, 1, 'TheEndOfficersTalk');
    ChangeVariableValue(TalkedWithOfficers, 1, PEDVMT_SetTo);
    Goal_Set(3, GOAL_MoveTo, '1', 1, Vect(7617.406738, -8867.692383, -1265.000000), , 'GoTalk', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 3, , '1');
    Goal_Set(3, GOAL_Wait, '9', 2, Vect(7617.406738, -8867.692383, -1265.000000), 'Sebastien', 'GoTalk', , , , 100, MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 3, 1, , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_010_01Rai', 3, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_010_02Jas', 1, , , 0, false);
    Goal_Set(3, GOAL_Anim, '1', 3, , 'Sebastien', , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_010_03Rai', 3, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_010_04Jas', 1, , , 0, false);
    Goal_Set(3, GOAL_Anim, '2', 3, , 'Sebastien', , , 'TalkStNmFd2Talk04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_010_05Rai', 3, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_010_06Jas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_010_07Rai', 3, , , 0, false);
    EndConversation(false);
    ResetGoals(3, '');
    Sleep(6);
    SendPatternEvent('WaitsRaidon', 'WaitsRaidonMilestone');
    End();
TheEndOfficersTalk:
    Log("Where patterns jump to end.");
    End();
PEDEnd:
    End();
}

