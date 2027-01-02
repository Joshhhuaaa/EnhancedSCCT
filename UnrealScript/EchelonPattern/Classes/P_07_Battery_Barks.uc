//=============================================================================
// P_07_Battery_Barks
//=============================================================================
class P_07_Battery_Barks extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_KoreanExperienced.uax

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
        if (P.name == 'ENorthKoreanSoldier1')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanTechnician3')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier7')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier13')
            Members[4] = P.controller;
        if (P.name == 'ENorthKoreanSoldier15')
            Members[5] = P.controller;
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
    Log("This pattern controls the bored barks from NPCs.");
FirstBoredNPC:
    JumpRandom('EndThisPattern', 0.90, 'PlayFirstBoredNPC', 1.00, , , , , ,);
PlayFirstBoredNPC:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Barks_KoreanExperienced.Play_random_EXK_SRA_Npc_Bor_S', 1, , , 0, false);
    EndConversation(false);
SecondBoredNPC:
    JumpRandom('EndThisPattern', 0.90, 'PlaySecondBoredNPC', 1.00, , , , , ,);
PlaySecondBoredNPC:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , true, false);
    Talk(Sound'SCX_Barks_KoreanExperienced.Play_random_EXK_SRA_Npc_Bor_S', 2, , , 0, false);
    EndConversation(false);
ThirdBoredNPC:
    JumpRandom('EndThisPattern', 0.90, 'PlayThirdBoredNPC', 1.00, , , , , ,);
PlayThirdBoredNPC:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 3, , , , , true, false);
    Talk(Sound'SCX_Barks_KoreanExperienced.Play_random_EXK_SRA_Npc_Bor_S', 3, , , 0, false);
    EndConversation(false);
FourthBoredNPC:
    JumpRandom('EndThisPattern', 0.90, 'PlayFourthBoredNPC', 1.00, , , , , ,);
PlayFourthBoredNPC:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 4, , , , , true, false);
    Talk(Sound'SCX_Barks_KoreanExperienced.Play_random_EXK_SRA_Npc_Bor_S', 4, , , 0, false);
    EndConversation(false);
FifthBoredNPC:
    JumpRandom('EndThisPattern', 0.90, 'PlayFifthBoredNPC', 1.00, , , , , ,);
PlayFifthBoredNPC:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 5, , , , , true, false);
    Talk(Sound'SCX_Barks_KoreanExperienced.Play_random_EXK_SRA_Npc_Bor_S', 5, , , 0, false);
    EndConversation(false);
EndThisPattern:
    End();
PEDEnd:
    End();
}

