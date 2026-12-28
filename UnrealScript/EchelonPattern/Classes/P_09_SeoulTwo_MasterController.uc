//=============================================================================
// P_09_SeoulTwo_MasterController
//=============================================================================
class P_09_SeoulTwo_MasterController extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax
#exec OBJ LOAD FILE=..\Sounds\SCx_DestroyableObject.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int designation_spot_played;
var int propo_start;
var int sam_advance_played;
var int set_enemy;
var int SK_Killed;
var int SK_KilledTwo;
var int SKAlleySent;
var int sound_fight_start;

// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[2])
                EventJump('PilotB_dead');
            else if (TriggerActor == Members[1])
                EventJump('PilotA_dead');
            else if (TriggerActor == Members[5])
                EventJump('SK_Killed');
            else if (TriggerActor == Members[6])
                EventJump('SK_Killed');
            else if (TriggerActor == Members[7])
                EventJump('SK_Killed');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "designation_spot_played =" @ designation_spot_played $ "LINE_BREAK";
    strOutput = strOutput @ "propo_start =" @ propo_start $ "LINE_BREAK";
    strOutput = strOutput @ "sam_advance_played =" @ sam_advance_played $ "LINE_BREAK";
    strOutput = strOutput @ "set_enemy =" @ set_enemy $ "LINE_BREAK";
    strOutput = strOutput @ "SK_Killed =" @ SK_Killed $ "LINE_BREAK";
    strOutput = strOutput @ "SK_KilledTwo =" @ SK_KilledTwo $ "LINE_BREAK";
    strOutput = strOutput @ "SKAlleySent =" @ SKAlleySent $ "LINE_BREAK";
    strOutput = strOutput @ "sound_fight_start =" @ sound_fight_start $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EUSEA6BPilot1')
            Members[1] = P.controller;
        if (P.name == 'EUSEA6BPilot0')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier10')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier5')
            Members[4] = P.controller;
        if (P.name == 'ESouthKoreanSoldier0')
            Members[5] = P.controller;
        if (P.name == 'ESouthKoreanSoldier4')
            Members[6] = P.controller;
        if (P.name == 'ESouthKoreanSoldier3')
            Members[7] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'Mover1')
            SoundActors[0] = A;
        if (A.name == 'EGameplayObject1')
            SoundActors[1] = A;
    }

    if (!bInit)
    {
		bInit = true;
    designation_spot_played = 0;
    propo_start = 0;
    sam_advance_played = 0;
    set_enemy = 0;
    SK_Killed = 0;
    SK_KilledTwo = 0;
    SKAlleySent = 0;
    sound_fight_start = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This guy is the mighty overseer for other patterns, and place for orphaned patterns");
Propaganda:
    Log("controls propoganda speech");
    CheckVariables(propo_start, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(propo_start, 1, PEDVMT_SetTo);
    SendPatternEvent('Mrkt2_com', 'Propaganda');
    End();
LaptopDead:
    Log("set flag if laptop in kitchen is destroyed");
    CheckVariables(V09_SeoulTwo(Level.VarObject).uav_done, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).laptop_dead, 1, PEDVMT_SetTo);
    RemoveObjectiveFromMission("OBJ_09_O_10", PSOS_Canceled);
    End();
Explode:
    Log("controls plane explosion sounds");
	SoundActors[0].AddSoundRequest(Sound'SCX_Vehicules.Play_Sfx_09Missile_1', SLOT_SFX, 20.0f, 119.9f, true);
	SoundActors[1].AddSoundRequest(Sound'SCx_DestroyableObject.Play_Sfx_09Plane_Explosion_1', SLOT_SFX, 23.0f, 119.9f, true);
    End();
ammo_found:
    Log("if sam already found the ammo");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).ammo_found, 1, PEDVMT_SetTo);
    End();
sit:
    Log("this controls the execution from pre-attack...");
    Goal_Set(3, GOAL_MoveTo, '333', 1, Vect(4636.022949, 3482.532715, 548.000000), , 'EChair', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    End();
PilotA_dead:
    Log("this sets level var if the pilot A is dead");

    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).PilotA_dead, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotB_dead, PEDOT_Equal, 1, 'Pilots_dead');
    End();
PilotB_dead:
    Log("this sets level var if pilot B is dead");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).PilotB_dead, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotA_dead, PEDOT_Equal, 1, 'Pilots_dead');
    End();
Pilots_dead:
    Log("this sets level var if both pilots dead");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).pilots_dead, 1, PEDVMT_SetTo);
    End();
Sam_Advance:
    Log("this sets flag for sams advance and retreat near the plane");
    CheckVariables(V09_SeoulTwo(Level.VarObject).first_plane_played, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(sam_advance_played, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(sam_advance_played, 1, PEDVMT_SetTo);
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).sam_advance, 1, PEDVMT_SetTo);
    End();
Sk_Alley:
    Log("this sends event to SK alley");
    CheckVariables(SKAlleySent, PEDOT_Equal, 1, 'Set_Enemy');
    AddNote("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_MasterController", "Note_0028L");
    ChangeVariableValue(SKAlleySent, 1, PEDVMT_SetTo);
    SendPatternEvent('SKAlley', 'SK_Alley_on');
    End();
SK_Door_Flag:
    Log("this sets the door flag for the SK to open it");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).SKDoor, 1, PEDVMT_SetTo);
    End();
Set_Enemy:
    Log("this sets enemies");
    CheckVariables(set_enemy, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).SKDoor, PEDOT_Equal, 0, 'TheEndObjectives');
    ChangeVariableValue(set_enemy, 1, PEDVMT_SetTo);
    SendPatternEvent('Bombdrop', 'SetEnemy');
    End();
SK_Killed:
    Log("controls comments from Lambert about killing SK");
    CheckVariables(V09_SeoulTwo(Level.VarObject).sam_market_nospawn, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(SK_Killed, PEDOT_Equal, 1, 'SK_Killed2');
    ChangeVariableValue(SK_Killed, 1, PEDVMT_SetTo);
    SendPatternEvent('HQcom', 'Civilian_One');
    End();
SK_Killed2:
    Log("controls comments from Lambert if two killed");
    End();
Designation_Spot:
    Log("triggers comment from HQ about designation spot");
    CheckVariables(V09_SeoulTwo(Level.VarObject).plane_convo_end, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).Laser_Start, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(designation_spot_played, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(designation_spot_played, 1, PEDVMT_SetTo);
    SendPatternEvent('HQcom', 'designation_spot');
    End();
start_soundfight2:
    Log("starts NK sound fight");
    CheckVariables(sound_fight_start, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(sound_fight_start, 1, PEDVMT_SetTo);
    SendPatternEvent('Laser', 'start_soundfight2');
    End();
SpawnNKOK:
    Log("safe to spawn NK");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).SpawnNKok, 1, PEDVMT_SetTo);
    End();
SpawnNKBAD:
    Log("not safe to spawn NK");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).SpawnNKok, 0, PEDVMT_SetTo);
    End();
    Log("this is where we store dialog to use later. ");
news:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0001L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SPC_09_000_01ODe', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0002L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SPC_09_000_03ODe', 1, 0, , 0, false);
    EndConversation(false);
    End();
SRC1:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0003L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_01Phu', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0004L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_02Wan', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0005L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_03Phu', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0006L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_04Wan', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0007L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_05Phu', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0008L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_06Wan', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0009L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_07Phu', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0010L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_08Wan', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0011L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_010_09Phu', 1, 0, , 0, false);
    EndConversation(false);
    End();
SRC2:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0013L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_01Bae', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0014L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_02Chi', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0015L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_03Bae', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0016L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_04Chi', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0017L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_05Bae', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0018L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_06Chi', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0019L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_07Bae', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0020L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SRC_09_020_08Chi', 1, 0, , 0, false);
    EndConversation(false);
    End();
Manchu:
    Log("drone comment");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0026L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_15Man', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_MasterController", "Speech_0027L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_16Man', 1, 0, , 0, false);
    EndConversation(false);
    End();
TheEndObjectives:
    Log("the end for MasterController");
    End();
PEDEnd:
    End();
}

