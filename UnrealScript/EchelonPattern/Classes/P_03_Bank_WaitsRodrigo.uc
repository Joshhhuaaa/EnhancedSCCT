//=============================================================================
// P_03_Bank_WaitsRodrigo
//=============================================================================
class P_03_Bank_WaitsRodrigo extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicExperience.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_ALARM:
            EventJump('TheEnd');
            break;
        case AI_DEAD:
            EventJump('TheEnd');
            break;
        case AI_GRABBED:
            EventJump('TheEnd');
            break;
        case AI_HEAR_ALARM:
            EventJump('TheEnd');
            break;
        case AI_HEAR_BIG_SHATTER:
            EventJump('TheEnd');
            break;
        case AI_HEAR_DISFUNCTION:
            EventJump('TheEnd');
            break;
        case AI_HEAR_DOOR:
            EventJump('TheEnd');
            break;
        case AI_HEAR_EXPLOSION:
            EventJump('TheEnd');
            break;
        case AI_HEAR_GAZ:
            EventJump('TheEnd');
            break;
        case AI_HEAR_GRENADE:
            EventJump('TheEnd');
            break;
        case AI_HEAR_GUN_RELOAD:
            EventJump('TheEnd');
            break;
        case AI_HEAR_GUNFIRE:
            EventJump('TheEnd');
            break;
        case AI_HEAR_HEAVY_FOOTSTEP:
            EventJump('TheEnd');
            break;
        case AI_HEAR_OBJECT:
            EventJump('TheEnd');
            break;
        case AI_HEAR_QUIET_FOOTSTEP:
            EventJump('TheEnd');
            break;
        case AI_HEAR_RICOCHET:
            EventJump('TheEnd');
            break;
        case AI_HEAR_SCREAM:
            EventJump('TheEnd');
            break;
        case AI_HEAR_SMALL_SHATTER:
            EventJump('TheEnd');
            break;
        case AI_HEAR_VOICE:
            EventJump('TheEnd');
            break;
        case AI_HEAR_WHISPER:
            EventJump('TheEnd');
            break;
        case AI_STRESSLEVEL_CHANGED:
            EventJump('TheEnd');
            break;
        case AI_TAKE_DAMAGE:
            EventJump('TheEnd');
            break;
        case AI_UNCONSCIOUS:
            EventJump('TheEnd');
            break;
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
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPanamianSoldier4')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EChair1')
            SoundActors[0] = A;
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
    Log("Handles Rodrigo snoring or not");
MilestoneSnoreRodrigo:
    Log("Start of the snore pattern for Rodrigo.");
    Sleep(2);
    CheckNPCState(1, 'GoSnoreRodrigo', NPCState_InChair);
    Jump('MilestoneSnoreRodrigo');
    End();
GoSnoreRodrigo:
    Log("Rodrigo is snoring");
	SoundActors[0].PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Sno', SLOT_SFX);
    End();
TheEnd:
    Log("Ends pattern");
	SoundActors[0].PlaySound(Sound'SCX_Barks_OrganicExperience.Stop_random_EXU_Org_Sno', SLOT_SFX);
    End();
RodrigoSings:
    Log("RodrigoSings");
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

