//=============================================================================
// P_11_KokuboSosho_WaitsYukata
//=============================================================================
class P_11_KokuboSosho_WaitsYukata extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicInexperience.uax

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
        if (P.name == 'EJapaneseSDFSoldier5')
            Members[1] = P.controller;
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
LobbyPatrolWhistles:
    Log("LobbyPatrolWhistles");
    Sleep(12 + FRand() * (15 - 12));
    CheckNPCState(1, 'EndsCleanerSing', NPCState_Dead);
    CheckNPCState(1, 'EndsCleanerSing', NPCState_Unconscious);
    CheckNPCState(1, 'EndsCleanerSing', NPCState_Grabbed);
    CheckNPCState(1, 'EndsCleanerSing', NPCState_InAttack);
    CheckNPCState(1, 'EndsCleanerSing', NPCState_InSearch);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Whi', 1, , , 0, false);
    EndConversation(false);
    End();
EndsCleanerSing:
    Log("EndsCleanerSing");
    End();
PEDEnd:
    End();
}

