//=============================================================================
// P_11_KokuboSosho_BasementGuards
//=============================================================================
class P_11_KokuboSosho_BasementGuards extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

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
        if (P.name == 'EJapaneseSDFSoldier9')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier11')
            Members[2] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier10')
            Members[3] = P.controller;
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
    Log("This pattern controls the 3 basement guards conversatiom and default goals.");
MilestoneBasementGuards:
    Log("Nearing the escalators, basement guard going on their goals.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'TheEnd');
    Sleep(1 + FRand() * (2 - 1));
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 3, 2, 1, , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_01Hos', 3, , , 0, false);
    Goal_Set(2, GOAL_Anim, '1', 1, , 'Hoshi', , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_02Yas', 2, , , 0, false);
    Goal_Set(3, GOAL_Anim, '2', 1, , 'Yasuo', , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_03Hos', 3, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_04Yas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_05Hos', 3, , , 0, false);
    Goal_Set(2, GOAL_Anim, '3', 1, , 'Mamoru', , , 'TalkStNmFd2Talk04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_06Yas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_07Mam', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_08Hos', 3, , , 0, false);
    Goal_Set(2, GOAL_Anim, '4', 1, , 'Mamoru', , , 'TalkStNmFd2Talk03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_09Yas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_10Mam', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_11Hos', 3, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_030_12Mam', 1, , , 0, false);
    EndConversation(false);
    Goal_Default(1, GOAL_Wait, '1', 1, Vect(6742.536621, -8308.323242, -2125.000000), , 'EscalUpWaitPoint', , , , 100000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(0.75);
    Goal_Default(2, GOAL_Patrol, '3', 2, , , , 'BasementWest');
    Sleep(1.40);
    Goal_Default(3, GOAL_Patrol, '5', 2, , , , 'BasementEast');
    End();
TheEnd:
    Log("End of basement guards pattern.");
    End();
PEDEnd:
    End();
}

