//=============================================================================
// P_09_SeoulTwo_Plane_Logic
//=============================================================================
class P_09_SeoulTwo_Plane_Logic extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int EEVopen;
var int firstplane_played;
var int Pilot_last_played;
var int pilot_remarkdeadA;
var int pilot_remarkdeadB;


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

    strOutput = strOutput @ "EEVopen =" @ EEVopen $ "LINE_BREAK";
    strOutput = strOutput @ "firstplane_played =" @ firstplane_played $ "LINE_BREAK";
    strOutput = strOutput @ "Pilot_last_played =" @ Pilot_last_played $ "LINE_BREAK";
    strOutput = strOutput @ "pilot_remarkdeadA =" @ pilot_remarkdeadA $ "LINE_BREAK";
    strOutput = strOutput @ "pilot_remarkdeadB =" @ pilot_remarkdeadB $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanElite1')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite2')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier14')
            Members[3] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    EEVopen = 0;
    firstplane_played = 0;
    Pilot_last_played = 0;
    pilot_remarkdeadA = 0;
    pilot_remarkdeadB = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("this controls all the events around the plane");
Plane:
    Log("first speech from lambert on plane crash");
    SendPatternEvent('E6_fight', 'StationTwo');
    SendPatternEvent('Objectives', 'Add_designation');
    CheckVariables(V09_SeoulTwo(Level.VarObject).pilots_dead, PEDOT_Equal, 1, 'Plane_NoPilots');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).first_plane_played, 1, PEDVMT_SetTo);
    SendPatternEvent('Laser', 'plane');
    End();
Plane_NoPilots:
    Log("if pilots are dead");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).first_plane_played, 1, PEDVMT_SetTo);
    SendPatternEvent('Laser', 'plane_nopilots');
    End();
Return_Plane:
    Log("if sam comes back to plane");
    CheckVariables(V09_SeoulTwo(Level.VarObject).first_plane_played, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).planereturn_played, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).sam_advance, PEDOT_Equal, 0, 'TheEndObjectives');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).planereturn_played, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotAsafe, PEDOT_Equal, 0, 'Return_Plane_Check2');
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotBsafe, PEDOT_Equal, 0, 'Return_Plane_OnePilot');
    Jump('Return_Plane_Getback');
    End();
Return_Plane_Check2:
    Log("if sam returns to plane");
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotBsafe, PEDOT_Equal, 0, 'Return_Plane_Getback');
    Jump('Return_Plane_OnePilot');
    End();
Return_Plane_OnePilot:
    Log("if sam returns to plane with one pilot saved");
    SendPatternEvent('HQcom', 'plane_return_onepilot');
    SendPatternEvent('E6_fight', 'StationThree');
    End();
Return_Plane_Getback:
    Log("if both pilots are safe or both not safe");
    SendPatternEvent('HQcom', 'plane_retrun_onepilot');
    End();
Premature:
    Log("if Sam goes to designation point before plane");
    CheckVariables(V09_SeoulTwo(Level.VarObject).plane_premature_played, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).first_plane_played, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).plane_premature_played, 1, PEDVMT_SetTo);
    SendPatternEvent('HQcom', 'premature');
    End();
Pilot_RemarkA:
    Log("triggers lambert comment on pilots");
    CheckVariables(V09_SeoulTwo(Level.VarObject).pilot_remark_played, PEDOT_Equal, 1, 'PilotA_Last');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).pilot_remark_played, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotA_dead, PEDOT_Equal, 1, 'Pilot_RemarkDead');
    SendPatternEvent('HQcom', 'Pilots_RemarkA');
    End();
Pilot_RemarkB:
    Log("triggers lambert comment on pilots");
    CheckVariables(V09_SeoulTwo(Level.VarObject).pilot_remark_played, PEDOT_Equal, 1, 'PilotB_Last');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).pilot_remark_played, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotB_dead, PEDOT_Equal, 1, 'Pilot_RemarkDead');
    SendPatternEvent('HQcom', 'Pilots_RemarkA');
    End();
Pilot_RemarkDead:
    Log("triggers lambert comment if pilot dead");
    SendPatternEvent('HQcom', 'Pilots_remark_dead');
    End();
Pilot_RemarkDeadA:
    Log("triggers lambert comment if pilot dead");
    CheckVariables(pilot_remarkdeadA, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(pilot_remarkdeadA, 1, PEDVMT_SetTo);
    SendPatternEvent('HQcom', 'Pilots_remark_dead');
    End();
Pilot_RemarkDeadB:
    Log("triggers lambert comment if pilot dead");
    CheckVariables(pilot_remarkdeadB, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(pilot_remarkdeadB, 1, PEDVMT_SetTo);
    SendPatternEvent('HQcom', 'Pilots_remark_dead');
    End();
PilotA_Last:
    Log("triggers lambert comment pilots B is already safe");
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotA_dead, PEDOT_Equal, 1, 'Pilot_RemarkDeadA');
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotBsafe, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(Pilot_last_played, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(Pilot_last_played, 1, PEDVMT_SetTo);
    SendPatternEvent('HQcom', 'Pilot_Last');
    End();
PilotB_Last:
    Log("triggers lambert comment pilots a is already safe");
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotB_dead, PEDOT_Equal, 1, 'Pilot_RemarkDeadB');
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotAsafe, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(Pilot_last_played, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(Pilot_last_played, 1, PEDVMT_SetTo);
    SendPatternEvent('HQcom', 'Pilot_Last');
    End();
    Log("controls the gate for the eev object on the plane");
EEVopen:
    Log("removes block on plane");
    CheckVariables(V09_SeoulTwo(Level.VarObject).first_plane_played, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(EEVopen, PEDOT_Equal, 1, 'block');
    PopUpMessage("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Plane_Logic", "POPUPMESSAGE_0001", false, false);
    ChangeVariableValue(EEVopen, 1, PEDVMT_SetTo);
    Goal_Default(1, GOAL_Wait, 'chil_away', 2, Vect(5605.474121, 1065.430664, 551.000000), 'nk_stare', 'YoungChil_GuardPoint', , , , , MOVE_StandWalkSearch, , MOVE_StandWalkSearch, 0.2);
    Goal_Default(2, GOAL_Wait, 'gil_away', 2, Vect(5760.211426, 1116.134155, 548.000000), 'nk_stare', 'GilPointA', , , , , MOVE_StandWalkSearch, , MOVE_StandWalkSearch, 0.2);
    CheckVariables(V09_SeoulTwo(Level.VarObject).Esix_NK_out, PEDOT_Equal, 0, 'block');
    Goal_Default(3, GOAL_Wait, 'pol_away', 2, Vect(6640.639160, 2749.045654, 564.000000), 'nk_stare', 'nk_tp', , , , , MOVE_StandWalkSearch, , MOVE_StandWalkSearch, 0.2);
    End();
EEVclose:
    Log("adds block on plane");
    CheckVariables(V09_SeoulTwo(Level.VarObject).first_plane_played, PEDOT_Equal, 0, 'TheEndObjectives');
    End();
TheEndObjectives:
    Log("where plane logic objectives come to end");
    End();
PEDEnd:
    End();
}

