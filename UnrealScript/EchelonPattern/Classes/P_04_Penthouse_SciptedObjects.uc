//=============================================================================
// P_04_Penthouse_SciptedObjects
//=============================================================================
class P_04_Penthouse_SciptedObjects extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Elevator_volume_disable;
var int helico_is_coming;
var int legumes;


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

    strOutput = strOutput @ "Elevator_volume_disable =" @ Elevator_volume_disable $ "LINE_BREAK";
    strOutput = strOutput @ "helico_is_coming =" @ helico_is_coming $ "LINE_BREAK";
    strOutput = strOutput @ "legumes =" @ legumes $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EUSNationalGuardTechnician0')
            Members[1] = P.controller;
        if (P.name == 'EUSNationalGuardSoldier6')
            Members[2] = P.controller;
        if (P.name == 'EUSNationalGuardHelicopterPilot0')
            Members[3] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EHelicopter0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    Elevator_volume_disable = 0;
    helico_is_coming = 0;
    legumes = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("HELICO");
Legumes:
    Log("****************** les mecs dans l'helico sont des legumes ***********************");
    Sleep(1);
    CheckVariables(legumes, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(legumes, 1, PEDVMT_SetTo);
    SendUnrealEvent('Rob', 'SetNotResponsive');
    SendUnrealEvent('mecano', 'SetNotResponsive');
    End();
Helico_is_Coming:
    Log("********************* Son de l'helico qui arrive ******************");
    CheckVariables(V04_Penthouse(Level.VarObject).Helico_sound_Stopped, PEDOT_Equal, 1, 'Helico_Sound_Back');
    CheckVariables(helico_is_coming, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(helico_is_coming, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.Play_Sfx_04Helico_Fly_1', SLOT_SFX, 0.0f, FADE_LINEAR, 80.0f, true);
    Sleep(7);
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.StopNGo_Sfx_04Helico_Fly_Idle', SLOT_SFX, 0.0f, FADE_LINEAR, 80.0f, true);
    End();
Helico_Sound_Back:
    Log("");
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.StopNGo_Sfx_04Helico_Idle', SLOT_SFX, 0.0f, FADE_LINEAR, 80.0f, true);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Helico_sound_Stopped, 0, PEDVMT_SetTo);
    End();
Helico_landing:
    Log("******************* the helicopter is landing *********************");
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.StopNGo_Sfx_04Helico_Landing', SLOT_SFX, 0.0f, FADE_LINEAR, 80.0f, true);
    SendUnrealEvent('ELC04_MemorableChopper', 'activate');
    SendPatternEvent('Wind', 'Helico');
    End();
Helico_has_landed:
    Log("*************** New behaviors after the helicopter has landed ******************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).helico_has_landed, 1, PEDVMT_SetTo);
    SendUnrealEvent('EAIVolume_TempHelico', 'DeActivate');
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.StopNGo_Sfx_04Helico_Idle', SLOT_SFX, 0.0f, FADE_LINEAR, 80.0f, true);
    Sleep(1);
    SendUnrealEvent('3');
    SendUnrealEvent('ESwitchObject_helico');
    Sleep(2.5);
    SendUnrealEvent('mecano', 'ResetNotResponsive');
    SendUnrealEvent('Rob', 'ResetNotResponsive');
    ChangeNavigationMesh(3, 'NavMeshActor', 'Helipad_2',);
    ChangeNavigationMesh(1, 'NavMeshActor', 'Helipad_2',);
    CheckVariables(V04_Penthouse(Level.VarObject).Helico_alert, PEDOT_Equal, 1, 'Alert');
    SendPatternEvent('repair2', 'Anim_Mecano');
Gameplay_Temp:
    Log("**************** Temporary gameplay has been launched *******************");
    Goal_Set(3, GOAL_MoveTo, '1', 7, Vect(8595.981445, 1639.773926, 5055.000000), , 'Dial_Pilote', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'Helipad5');
    Goal_Set(2, GOAL_MoveTo, '2', 7, Vect(8754.981445, 1640.773926, 5055.000000), , 'Dial_Guard', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , '2');
    Goal_Default(3, GOAL_Wait, '666', 8, Vect(8595.981445, 1639.773926, 5055.000000), , 'Dial_Pilote', , , , 100000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(2, GOAL_Wait, '666', 9, Vect(8754.981445, 1640.773926, 5055.000000), , 'Dial_Guard', , , , 10000, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    SendPatternEvent('C_Pw', 'Dial_Power');
    End();
Alert:
    Log("");
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'Helipad5');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'Helipad2');
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'Helipad_Pilote');
    SendAIEvent(1, AI_BACKUP_ATTACK, 'Michael');
    SendAIEvent(3, AI_BACKUP_ATTACK, 'Michael');
End:
    End();
PEDEnd:
    End();
}

