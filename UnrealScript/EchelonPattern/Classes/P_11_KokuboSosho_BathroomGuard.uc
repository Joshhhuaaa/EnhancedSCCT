//=============================================================================
// P_11_KokuboSosho_BathroomGuard
//=============================================================================
class P_11_KokuboSosho_BathroomGuard extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_NpcFoley.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int GotOut;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_ALARM:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_CHANGED_BROKEN_OBJECT:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_CHANGED_DEAD:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_CHANGED_DOOR_BROKEN:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_CHANGED_FLYING_OBJECT:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_CHANGED_GRENADE:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_CHANGED_LIGHT_OUT:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_CHANGED_LIGHT_SWITCHED:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_CHANGED_MALFUNCTIONING:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_CHANGED_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_CHANGED_WALLMINE:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_GRABBED:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_ALARM:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_BIG_SHATTER:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_DISFUNCTION:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_DOOR:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_EXPLOSION:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_GAZ:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_GRENADE:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_GUN_RELOAD:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_GUNFIRE:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_HEAVY_FOOTSTEP:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_OBJECT:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_QUIET_FOOTSTEP:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_RICOCHET:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_SCREAM:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_SMALL_SHATTER:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_VOICE:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_HEAR_WHISPER:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_SEE_ENEMY_ALERT:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_SEE_ENEMY_BARELY:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_SEE_ENEMY_MOSTLY:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_SEE_ENEMY_PARTIALLY:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_SEE_ENEMY_SURPRISED:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_SHOT_JUST_MISSED:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_STRESSLEVEL_CHANGED:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_TAKE_DAMAGE:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('StopPissHere');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "GotOut =" @ GotOut $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EJapaneseSDFSoldier2')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EJapaneseSDFSoldier2')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    GotOut = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern controls the guard in the bathroom starting his patrol.");
MilestoneBathroomGuard:
    Log("Start of the pattern giving the bathroom guard his patrol.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BaseAlertActive, PEDOT_Equal, 1, 'TheEndBathroomGuard');
    CheckVariables(GotOut, PEDOT_Equal, 1, 'TheEndBathroomGuard');
    ChangeVariableValue(GotOut, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Play_Fol_NPC_Pee', SLOT_SFX);
    Sleep(6 + FRand() * (8 - 6));
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.StopNGo_NPC_Pee', SLOT_SFX);
    Goal_Set(1, GOAL_Anim, '1', 1, , , , , 'PissStNmEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '1');
    Goal_Set(1, GOAL_MoveTo, '2', 1, Vect(7502.886230, -8743.054688, -2140.000000), 'lookherenotyafoot', 'WashPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '2');
    Goal_Set(1, GOAL_Anim, '3', 1, , , , , 'Wash_StNmFd2_Debut', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Goal_Set(1, GOAL_Anim, '4', 1, , , , , 'Wash_StNmFd2_Cycle', false, , , , , false, true, , false, , , , None, 5, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '4');
    Goal_Set(1, GOAL_Anim, '5', 1, , , , , 'Wash_StNmFd2_Fin', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '5');
    Goal_Set(1, GOAL_Wait, '6', 3, Vect(6521.574707, -8972.663086, -2133.000000), , 'StudPoint', , 'LookStNmFB2', , 6, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Default(1, GOAL_Patrol, '7', 4, , , , 'LobbyRecPApatrolB');
    End();
StopPissHere:
    Log("StopPissHere");
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Stop_Fol_NPC_Pee', SLOT_SFX);
    End();
TheEndBathroomGuard:
    Log("Ends pattern");
    End();
PEDEnd:
    End();
}

