//=============================================================================
// P_03_Bank_SecurityPostB
//=============================================================================
class P_03_Bank_SecurityPostB extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_NpcFoley.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_ALARM:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_CHANGED_BROKEN_OBJECT:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_CHANGED_DEAD:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_CHANGED_DOOR_BROKEN:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_CHANGED_FLYING_OBJECT:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_CHANGED_GRENADE:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_CHANGED_LIGHT_OUT:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_CHANGED_LIGHT_SWITCHED:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_CHANGED_MALFUNCTIONING:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_CHANGED_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_CHANGED_WALLMINE:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_GRABBED:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_ALARM:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_BIG_SHATTER:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_DISFUNCTION:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_DOOR:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_EXPLOSION:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_GAZ:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_GRENADE:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_GUN_RELOAD:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_GUNFIRE:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_HEAVY_FOOTSTEP:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_OBJECT:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_QUIET_FOOTSTEP:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_RICOCHET:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_SCREAM:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_SMALL_SHATTER:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_VOICE:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_HEAR_WHISPER:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_SEE_ENEMY_ALERT:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_SEE_ENEMY_BARELY:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_SEE_ENEMY_MOSTLY:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_SEE_ENEMY_PARTIALLY:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_SEE_ENEMY_SURPRISED:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_SHOT_JUST_MISSED:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_STRESSLEVEL_CHANGED:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_TAKE_DAMAGE:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('StopPiss');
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
        if (P.name == 'EPanamianSoldier6')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier5')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EPanamianSoldier6')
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
    Log("This pattern deals with the events linked to the 2 guys standing in the security post B.");
MilestoneSecurityPostB:
    Log("When Sam approaches them, a conversation that can be heard by laser-mic, then one heads to the toilets.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndSecPostB');
    Sleep(3 + FRand() * (5 - 3));
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, 1, , , , true, false);
    Goal_Set(2, GOAL_Anim, '1', 1, , 'Fonda', , , 'TalkStNmFd2Talk02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_030_01Gas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_030_02Fon', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_030_03Gas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_030_04Fon', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_030_05Gas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_030_06Fon', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '3', 3, , 'Fonda', , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_030_07Gas', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_030_08Fon', 1, , , 0, false);
    EndConversation(false);
    Sleep(2 + FRand() * (4 - 2));
    Goal_Set(1, GOAL_MoveTo, '1', 1, Vect(-2256.945313, 6487.323730, -100.000000), , 'ToiletPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '1');
    Goal_Set(1, GOAL_Anim, '2', 1, , 'ToiletPointF', , , 'PissStNmBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '2');
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Play_Fol_NPC_Pee', SLOT_SFX);
    Goal_Set(1, GOAL_Wait, '3', 1, Vect(-2240.976563, 6265.906250, -100.000000), 'ToiletPointF', 'ToiletPoint', , 'PissStNmNt0', , 15, MOVE_StandWalk, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '3');
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.StopNGo_NPC_Pee', SLOT_SFX);
    Goal_Set(1, GOAL_Anim, '4', 1, , 'ToiletPointF', , , 'PissStNmEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '4');
    ResetGoals(1, '');
    SendUnrealEvent('SRCnpcVol', 'Toggle');
    End();
StopPiss:
    Log("StopPiss");
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Stop_Fol_NPC_Pee', SLOT_SFX);
    End();
TheEndSecPostB:
    Log("Ends pattern.");
    End();
PEDEnd:
    End();
}

