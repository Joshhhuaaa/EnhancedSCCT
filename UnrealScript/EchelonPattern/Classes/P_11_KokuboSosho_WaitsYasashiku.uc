//=============================================================================
// P_11_KokuboSosho_WaitsYasashiku
//=============================================================================
class P_11_KokuboSosho_WaitsYasashiku extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicExperience.uax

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
        if (P.name == 'EJapaneseSDFTechnician0')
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
CleanerDudeSings:
    Log("CleanerDudeSings");
    Sleep(12 + FRand() * (15 - 12));
    CheckNPCState(1, 'EndsCleanerSing', NPCState_Dead);
    CheckNPCState(1, 'EndsCleanerSing', NPCState_Unconscious);
    CheckNPCState(1, 'EndsCleanerSing', NPCState_Grabbed);
    CheckNPCState(1, 'EndsCleanerSing', NPCState_InAttack);
    CheckNPCState(1, 'EndsCleanerSing', NPCState_InSearch);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Sin', 1, , , 0, false);
    EndConversation(false);
    End();
EndsCleanerSing:
    Log("EndsCleanerSing");
    End();
PEDEnd:
    End();
}

