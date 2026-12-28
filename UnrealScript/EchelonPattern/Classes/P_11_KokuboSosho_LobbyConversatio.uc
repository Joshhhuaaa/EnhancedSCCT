//=============================================================================
// P_11_KokuboSosho_LobbyConversatio
//=============================================================================
class P_11_KokuboSosho_LobbyConversatio extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int LobbEnded;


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

    strOutput = strOutput @ "LobbEnded =" @ LobbEnded $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EJapaneseSDFSoldier5')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier4')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    LobbEnded = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the conversation between the guards in the lobby and their following action.");
MilestoneLobbyConversatio:
    Log("Start of the lobby actions by the 2 guards.");
    SendUnrealEvent('LobConVolA');
    SendUnrealEvent('LobConVolB');
    SendUnrealEvent('LobConVolC');
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'TheEndLobbyConv');
    CheckVariables(LobbEnded, PEDOT_Equal, 1, 'TheEndLobbyConv');
    Sleep(3 + FRand() * (5 - 3));
    CheckNPCState(2, 'TheEndLobbyConv', NPCState_InChair);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_000_01Yuk', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_000_02Yos', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '1', 1, , 'Shigekazu', , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_000_03Yuk', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_000_04Yos', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_000_05Yuk', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_000_06Yos', 2, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).LoobyConversationPlayed, 1, PEDVMT_SetTo);
    Goal_Default(2, GOAL_Wait, '1', 1, Vect(5161.000000, -7799.000000, -2136.000000), , 'ChairlobbyB', , , , 1000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_MoveTo, '3', 1, Vect(8123.970215, -8232.872070, -1256.000000), , 'TopPointPath', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Default(1, GOAL_Patrol, '2', 2, , , , 'LobbyZPatrol');
    End();
TheEndLobbyConv:
    Log("Ends pattern");
    ChangeVariableValue(LobbEnded, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

