//=============================================================================
// P_02_Seoulthree_Jong
//=============================================================================
class P_02_Seoulthree_Jong extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int escapes;
var int talkedalready;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_HEAR_GUNFIRE:
            if (TriggerActor == Members[1])
                EventJump('escape');
            break;
        case AI_SEE_ENEMY_ALERT:
            if (TriggerActor == Members[1])
                EventJump('escape');
            break;
        case AI_SEE_ENEMY_MOSTLY:
            if (TriggerActor == Members[1])
                EventJump('escape');
            break;
        case AI_SEE_ENEMY_PARTIALLY:
            if (TriggerActor == Members[1])
                EventJump('escape');
            break;
        case AI_SEE_ENEMY_SURPRISED:
            if (TriggerActor == Members[1])
                EventJump('escape');
            break;
        case AI_TAKE_DAMAGE:
            if (TriggerActor == Members[1])
                EventJump('escape');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "escapes =" @ escapes $ "LINE_BREAK";
    strOutput = strOutput @ "talkedalready =" @ talkedalready $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPolitician1')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    escapes = 0;
    talkedalready = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
teleport_jong:
    Log("We teleport Jong in the cyber café");
    SendPatternEvent('Jongcheck', 'checkdeaduncon');
    Teleport(1, 'jongteleport', false, false,);
    Goal_Default(1, GOAL_Patrol, '100', 1, , , , 'cyber_jong');
    End();
escape:
    Log("When Jong detects the players, depending on where they are, we send a different behavior for the guards in the cyber cafe.");
    CheckVariables(V02_seoulthree(Level.VarObject).Jong_can_escape, PEDOT_Equal, 0, 'escapenotpossible');
    CheckVariables(escapes, PEDOT_Equal, 1, 'alreadyending');
    SendPatternEvent('Jong_crazy', 'end_random_speech');
    SendUnrealEvent('jong_noother_escape');
    SendPatternEvent('cybercafe', 'reaction');
    ChangeVariableValue(escapes, 1, PEDVMT_SetTo);
    CheckVariables(V02_seoulthree(Level.VarObject).Protect_jong, PEDOT_Equal, 0, 'runjongrun');
    CheckVariables(V02_seoulthree(Level.VarObject).Protect_jong, PEDOT_Equal, 1, 'ventway');
    End();
escapenotpossible:
    Log("When we aren't close enough to Jong, he doesn't escape( waiting for the variable to be ok( Jong_can_escape )");
    End();
alreadyending:
    Log("When Jong knows he has to escape.");
    End();
runjongrun:
    Log("When Jong gets in the stairs and the NPC are in front of him, he will start to run to the boat.");
    ChangeNavigationMesh(1, 'cybercafenavmesh', 'cyber_jong_to_boat', 'escapeboat');
    Goal_Default(1, GOAL_Wait, '105', 1, Vect(7097.000000, 9658.000000, -1365.000000), , 'escapeboat', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    End();
ventway:
    Log("When the players are on the ledge outside, Jong moves to the room in the middle and gets protected by the guards.");
    ChangeNavigationMesh(1, 'cybercafenavmesh', 'cyber_jong_vent', 'jongvent');
    Goal_Default(1, GOAL_Wait, '103', 1, Vect(7563.452637, 12057.000977, -602.000000), 'ESwingingDoor20', 'jongvent', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    End();
noescape:
    Log("When the players are inside, there is no other escape for Jong, he has to leave to his boat.( We check if both NPCs on the second floor are dead )");
    ChangeNavigationMesh(1, 'cybercafenavmesh', 'cyber_jong_to_boat', 'escapeboat');
    Goal_Default(1, GOAL_Wait, '104', 1, Vect(7097.000000, 9658.000000, -1365.000000), , 'escapeboat', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    End();
randomsit:
    Log("We make Jong sit randomly");
    JumpRandom('sit1', 0.30, 'sit2', 0.60, 'nosit', 1.00, , , ,);
    End();
sit1:
    Log("We make Jong sit during his patrol");
    Goal_Set(1, GOAL_Wait, '140', 9, Vect(7852.000000, 12699.000000, -537.000000), , 'EChair1', , , , 3.5, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    End();
sit2:
    Log("Jong sits on the couch in the right corner");
    Goal_Set(1, GOAL_Wait, '141', 9, Vect(7713.000000, 12372.000000, -560.000000), , 'EChair8', , , , 4, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    End();
nosit:
    Log("When Jong doesn't sit, we send the pattern here.");
    End();
jong_boat_turret:
    Log("When Jong gets close to the boat, we check if the boat has been disabled");
    CheckVariables(V02_seoulthree(Level.VarObject).jong_boat_disabled, PEDOT_Equal, 1, 'jong_boat_disabled');
jong_boat_ok:
    Log("When Jong's boat is ok, we get a game over when he reaches the boat.");
    End();
jong_boat_disabled:
    Log("When Jong's boat is disable, we check if the turret is up or not and make Jong reactivate it.");
    CheckVariables(V02_seoulthree(Level.VarObject).turret_disable, PEDOT_Equal, 1, 'jong_boatandturretdisabled');
turret_up:
    Log("When the turret is still functionnal, Jong hides behind it.");
    Goal_Default(1, GOAL_Wait, '169', 1, Vect(7108.236328, 9572.706055, -1341.000000), 'turret_reactive', 'guard2jongboat', , 'WaitCrAlNt0', , , MOVE_NotSpecified, , MOVE_CrouchWalk, 0.2);
    End();
jong_boatandturretdisabled:
    Log("When the turret is deactivated( and the boat also ),  Jong reactivates the turret");
    Sleep(0.5);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '190', 1, Vect(-785.066162, 7438.951660, -1345.000000), 'turret_reactive', 'escapeboat', , , , , MOVE_NotSpecified, , MOVE_CrouchWalk, 0.2);
    Goal_Set(1, GOAL_MoveTo, '191', 9, Vect(-656.506653, 7447.067871, -1341.000000), 'turret_reactive', 'guard2jongboat', , , , , MOVE_StandJog, , , , , , , , , 0.670000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, 'jong_boatandturretdisabled', '191');
retryturret:
    Log("Jong reactivates the turret and if he fails, he tries again");
    Goal_Set(1, GOAL_Anim, '192', 8, , 'turret_reactive', , , 'CoopLc02CrBgXX0ActivateTurret', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '193', 7, , 'turret_reactive', , , 'CoopLc02CrNtXX0ActivateTurret', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '194', 6, , 'turret_reactive', , , 'CoopLc02CrEdXX0ActivateTurret', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(0.5);
    WaitForGoal(GOAL_Anim, 1, 'retryturret', '192');
    WaitForGoal(GOAL_Anim, 1, 'retryturret', '193');
    WaitForGoal(GOAL_Anim, 1, 'retryturret', '194');
    SendUnrealEvent('ETurret1', 'Activate');
    ResetGoals(1, '');
failed:
    End();
jongdead:
    Log("Jong falls in the water, we kill him");
    KillNPC('Jong',);
    End();
PEDEnd:
    End();
}

