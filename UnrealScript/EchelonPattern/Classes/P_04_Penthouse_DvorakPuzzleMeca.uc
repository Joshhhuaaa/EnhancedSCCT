//=============================================================================
// P_04_Penthouse_DvorakPuzzleMeca
//=============================================================================
class P_04_Penthouse_DvorakPuzzleMeca extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Server1_glowing;
var int Server2_glowing;
var int Server3_glowing;
var int Server4_glowing;
var int Server5_glowing;
var int Server6_glowing;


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

    strOutput = strOutput @ "Server1_glowing =" @ Server1_glowing $ "LINE_BREAK";
    strOutput = strOutput @ "Server2_glowing =" @ Server2_glowing $ "LINE_BREAK";
    strOutput = strOutput @ "Server3_glowing =" @ Server3_glowing $ "LINE_BREAK";
    strOutput = strOutput @ "Server4_glowing =" @ Server4_glowing $ "LINE_BREAK";
    strOutput = strOutput @ "Server5_glowing =" @ Server5_glowing $ "LINE_BREAK";
    strOutput = strOutput @ "Server6_glowing =" @ Server6_glowing $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDvorakTechnicianGnome0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Server1_glowing = 0;
    Server2_glowing = 0;
    Server3_glowing = 0;
    Server4_glowing = 0;
    Server5_glowing = 0;
    Server6_glowing = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This Label deals with all the mecanisms of the server");
Gnome_out:
    Log("************************* Gnome has been killed or knocked during his help ************************");
    CheckVariables(Server1_glowing, PEDOT_Equal, 1, 'S1');
    CheckVariables(Server2_glowing, PEDOT_Equal, 1, 'crash1_4');
    CheckVariables(Server3_glowing, PEDOT_Equal, 1, 'S3');
    CheckVariables(Server4_glowing, PEDOT_Equal, 1, 'crash3_2');
    CheckVariables(Server5_glowing, PEDOT_Equal, 1, 'S5');
    CheckVariables(Server6_glowing, PEDOT_Equal, 1, 'crash5_0');
    End();
MainServer:
    Log("*************** Dvorak Programm has been launched ***************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).ProgramON, 1, PEDVMT_SetTo);
    SendUnrealEvent('serverlight_1');
    Log("*************** Server 1 is glowing ***************");
    SendPatternEvent('DMS', 'Server_Activation_1');
    ChangeVariableValue(Server1_glowing, 1, PEDVMT_SetTo);
    Sleep(15);
S1:
    Log("**************** Server 1 has crashed *********************");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Glow_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_2');
    Jump('Program_OFF');
    End();
Server1:
    Log("**************** Switch of the server 1 has been triggered ****************");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).ProgramON, PEDOT_Equal, 0, 'end');
    CheckVariables(Server1_glowing, PEDOT_Equal, 0, 'check_crash1');
    Log("***************** Server 1 activated *******************");
    ChangeVariableValue(Server2_glowing, 1, PEDVMT_SetTo);
    SendUnrealEvent('ServerLight_2');
    ChangeVariableValue(Server1_glowing, 0, PEDVMT_SetTo);
    Log("********************** Server 2 is glowing ****************");
    SendPatternEvent('DMS', 'Server_Activation_2');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 1, 'Server1_help');
    Sleep(15);
    Log("******************** Server 2 has crashed ****************");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Glow_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Jump('Program_OFF');
    End();
Server1_help:
    Log("********************* Gnome triggers Server 2 **********************");
    Goal_Set(1, GOAL_Wait, '1', 1, Vect(5181.061035, 1857.123291, 4748.000488), , 'Gnome_server2', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , '1');
    Jump('Server2');
    End();
check_crash1:
    Log("");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    CheckVariables(Server6_glowing, PEDOT_Equal, 1, 'crash1_4');
    CheckVariables(Server5_glowing, PEDOT_Equal, 1, 'crash1_1');
    CheckVariables(Server4_glowing, PEDOT_Equal, 1, 'crash1_2');
    CheckVariables(Server3_glowing, PEDOT_Equal, 1, 'crash1_3');
    CheckVariables(Server2_glowing, PEDOT_Equal, 1, 'crash1_4');
    End();
crash1_0:
    Log("********************** Servers 6, 5, 4, 3, 2, 1 crashed ****************");
    SendUnrealEvent('ServerLight_6');
    SendPatternEvent('DMS', 'Glow_Crash_6');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Server_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Jump('Program_OFF');
crash1_1:
    Log("**************** Servers 5, 4, 3, 2, 1 crashed **************  ");
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Glow_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Jump('Program_OFF');
crash1_2:
    Log("************** Servers 4, 3, 2, 1 crashed ******************");
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Glow_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Jump('Program_OFF');
crash1_3:
    Log("****************** Servers 3, 2, 1 crashed ******************* ");
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Glow_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Jump('Program_OFF');
crash1_4:
    Log("***************** Servers 2 and 1 crashed *************");
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Glow_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Jump('Program_OFF');
    End();
Server2:
    Log("*********************** Switch of the Server 2 has been triggered ****************");
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).ProgramON, PEDOT_Equal, 0, 'end');
    CheckVariables(Server2_glowing, PEDOT_Equal, 0, 'check_crash2');
    Log("*************** Server 2 activated ******************");
    ChangeVariableValue(Server2_glowing, 0, PEDVMT_SetTo);
    Log("******************** Server 3 is glowing ********************");
    SendPatternEvent('G_ITD', 'Check_seer');
    Log("******************* check est envoye *****************");
    SendPatternEvent('DMS', 'Server_Activation_3');
    ChangeVariableValue(Server3_glowing, 1, PEDVMT_SetTo);
    SendUnrealEvent('ServerLight_3');
    Sleep(15);
S3:
    Log("********************** Server 3 has crashed *********************");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Glow_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Jump('Program_OFF');
    End();
check_crash2:
    Log("");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    CheckVariables(Server6_glowing, PEDOT_Equal, 1, 'crash2_0');
    CheckVariables(Server5_glowing, PEDOT_Equal, 1, 'crash2_1');
    CheckVariables(Server4_glowing, PEDOT_Equal, 1, 'crash2_2');
    CheckVariables(Server3_glowing, PEDOT_Equal, 1, 'crashed2_3');
    CheckVariables(Server1_glowing, PEDOT_Equal, 1, 'crashed2_4');
    End();
crash2_0:
    Log("*************** Servers 6, 5, 4, 3, 2, 1 crashed *******************");
    SendUnrealEvent('ServerLight_6');
    SendPatternEvent('DMS', 'Glow_Crash_6');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Server_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Jump('Program_OFF');
crash2_1:
    Log("************* Servers 5, 4, 3, 2, 1 crashed *******************");
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Glow_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Jump('Program_OFF');
crash2_2:
    Log("***************** Servers 4, 3, 2, 1 crashed *********************");
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Glow_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Jump('Program_OFF');
crashed2_3:
    Log("******************* Servers 3, 2, 1 crashed ******************");
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Glow_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Jump('Program_OFF');
crashed2_4:
    Log("******************** Server  1 crashed ********************");
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Glow_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_2');
    Jump('Program_OFF');
    End();
Server3:
    Log("********************* Switch of server 3 has been triggered *********************");
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).ProgramON, PEDOT_Equal, 0, 'end');
    CheckVariables(Server3_glowing, PEDOT_Equal, 0, 'check_crash3');
    Log("********************** Server 3 activated ****************");
    ChangeVariableValue(Server3_glowing, 0, PEDVMT_SetTo);
    Log("****************** server 4 is glowing ******************");
    SendPatternEvent('DMS', 'Server_Activation_4');
    ChangeVariableValue(Server4_glowing, 1, PEDVMT_SetTo);
    SendUnrealEvent('ServerLight_4');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 1, 'Server3_help');
    Sleep(15);
    Log("******************* Server 4 crashed ******************");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Glow_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Jump('Program_OFF');
    End();
Server3_help:
    Log("********************* Gnome triggers Server 4 *********************");
    Goal_Set(1, GOAL_Wait, '2', 2, Vect(5330.653320, 2306.970459, 4748.000488), , 'Gnome_server4', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '2');
    Jump('Server4');
    End();
check_crash3:
    Log("");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    CheckVariables(Server6_glowing, PEDOT_Equal, 1, 'crash3_0');
    CheckVariables(Server5_glowing, PEDOT_Equal, 1, 'crash3_1');
    CheckVariables(Server4_glowing, PEDOT_Equal, 1, 'crash3_2');
    CheckVariables(Server2_glowing, PEDOT_Equal, 1, 'crash3_3');
    CheckVariables(Server1_glowing, PEDOT_Equal, 1, 'crash3_4');
    End();
crash3_0:
    Log("*********************** Servers 6, 5, 4, 3, 2, 1 crashed ***********************");
    SendUnrealEvent('ServerLight_6');
    SendPatternEvent('DMS', 'Glow_Crash_6');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Server_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Jump('Program_OFF');
crash3_1:
    Log("************************** Servers 5, 4, 3, 2, 1 crashed **********************");
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Glow_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Jump('Program_OFF');
crash3_2:
    Log("************************** Servers 4, 3, 2, 1 crashed *************************");
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Glow_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Jump('Program_OFF');
crash3_3:
    Log("********************* Servers 2, 1 crashed ********************");
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Glow_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Jump('Program_OFF');
crash3_4:
    Log("******************** Servers 1 crashed **********************");
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Glow_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_2');
    Jump('Program_OFF');
    End();
Server4:
    Log("******************* Switch of Server 4 has been triggered ********************");
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 0, 'server4_nohelp');
    Goal_Set(1, GOAL_Wait, '3', 9, Vect(4871.114746, 2400.595459, 4748.000488), , 'Gnome_server6', , , , 20, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
server4_nohelp:
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).ProgramON, PEDOT_Equal, 0, 'end');
    CheckVariables(Server4_glowing, PEDOT_Equal, 0, 'check_crash4');
    Log("******************** Server 4 activated *********************");
    ChangeVariableValue(Server5_glowing, 1, PEDVMT_SetTo);
    Log("*************** Server 5 is glowing *********************");
    SendPatternEvent('DMS', 'Server_Activation_5');
    SendUnrealEvent('ServerLight_5');
    ChangeVariableValue(Server4_glowing, 0, PEDVMT_SetTo);
    Sleep(15);
S5:
    Log("**************** Server 5 crashed ******************");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Glow_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Jump('Program_OFF');
    End();
check_crash4:
    Log("");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    CheckVariables(Server6_glowing, PEDOT_Equal, 1, 'crash4_0');
    CheckVariables(Server5_glowing, PEDOT_Equal, 1, 'crash4_1');
    CheckVariables(Server3_glowing, PEDOT_Equal, 1, 'crash4_2');
    CheckVariables(Server2_glowing, PEDOT_Equal, 1, 'crash4_3');
    CheckVariables(Server1_glowing, PEDOT_Equal, 1, 'crash4_4');
    End();
crash4_0:
    Log("***************** Servers 6, 5, 4, 3, 2, 1 crashed ***********************");
    SendUnrealEvent('ServerLight_6');
    SendPatternEvent('DMS', 'Glow_Crash_6');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Server_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Jump('Program_OFF');
crash4_1:
    Log("****************** Servers 5, 4, 3, 2, 1 crashed ********************");
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Glow_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Jump('Program_OFF');
crash4_2:
    Log("**************** Servers 3, 2, 1  crashed ********************");
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Glow_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Jump('Program_OFF');
crash4_3:
    Log("****************** Servers 2 and 1 crashed ******************");
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Glow_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Jump('Program_OFF');
crash4_4:
    Log("********************* Server 1 crashed ******************");
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Glow_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_2');
    Jump('Program_OFF');
    End();
Server5:
    Log("********************** Switch of server 5 has been triggered ******************");
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).ProgramON, PEDOT_Equal, 0, 'end');
    CheckVariables(Server5_glowing, PEDOT_Equal, 0, 'check_crash5');
    Log("**************** server 5 has been activated *******************");
    ChangeVariableValue(Server6_glowing, 1, PEDVMT_SetTo);
    Log("********************* Server 6 is glowing *********************");
    SendPatternEvent('DMS', 'Server_Activation_6');
    SendUnrealEvent('ServerLight_6');
    ChangeVariableValue(Server5_glowing, 0, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 1, 'Server5_help');
    Sleep(15);
    Log("********************** Server 6 crashed *******************");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    SendUnrealEvent('ServerLight_6');
    SendPatternEvent('DMS', 'Glow_Crash_6');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Server_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Jump('Program_OFF');
    End();
Server5_help:
    Log("*********************** Gnome triggers server 6 *****************");
    Goal_Set(1, GOAL_Wait, '3', 9, Vect(4871.114746, 2400.595459, 4748.000488), , 'Gnome_server6', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '3');
    Jump('Server6');
    End();
check_crash5:
    Log("");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    CheckVariables(Server6_glowing, PEDOT_Equal, 1, 'crash5_0');
    CheckVariables(Server4_glowing, PEDOT_Equal, 1, 'crash5_1');
    CheckVariables(Server3_glowing, PEDOT_Equal, 1, 'crash5_2');
    CheckVariables(Server2_glowing, PEDOT_Equal, 1, 'crash5_3');
    CheckVariables(Server1_glowing, PEDOT_Equal, 1, 'crash5_4');
    End();
crash5_0:
    Log("********************* Servers 6, 5, 4, 3, 2, 1 crashed ********************");
    SendUnrealEvent('ServerLight_6');
    SendPatternEvent('DMS', 'Glow_Crash_6');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Server_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Jump('Program_OFF');
crash5_1:
    Log("********************* Servers 4, 3, 2, 1 crashed *********************");
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Glow_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Jump('Program_OFF');
crash5_2:
    Log("**************** servers 3, 2, 1 crashed ********************");
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Glow_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Jump('Program_OFF');
crash5_3:
    Log("********************* servers 2 and 1 crashed ******************");
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Glow_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Jump('Program_OFF');
crash5_4:
    Log("************************* Server 1 crashed ***************");
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Glow_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_2');
    Jump('Program_OFF');
    End();
Server6:
    Log("********************* Switch of server 6 has been triggered ********************");
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    Sleep(1);
    CheckVariables(V04_Penthouse(Level.VarObject).ProgramON, PEDOT_Equal, 0, 'end');
    CheckVariables(Server6_glowing, PEDOT_Equal, 0, 'check_crash6');
    Log("****************** Server 6 has been activated *****************************");
    SendPatternEvent('DMS', 'Server6_Activated');
    SendPatternEvent('DPW', 'Win');
    Log("************************* Outputs ready ***********************");
    ResetGoals(1, '');
    SendPatternEvent('G_A', 'Wait01');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).ProgramON, 0, PEDVMT_SetTo);
    End();
check_crash6:
    Log("");
    SendUnrealEvent('switch1', 'Interaction_DeActivate');
    SendUnrealEvent('Switch2', 'Interaction_DeActivate');
    SendUnrealEvent('Switch3', 'Interaction_DeActivate');
    SendUnrealEvent('Switch4', 'Interaction_DeActivate');
    SendUnrealEvent('Switch5', 'Interaction_DeActivate');
    SendUnrealEvent('Switch6', 'Interaction_DeActivate');
    CheckVariables(Server5_glowing, PEDOT_Equal, 1, 'crash6_0');
    CheckVariables(Server4_glowing, PEDOT_Equal, 1, 'crash6_1');
    CheckVariables(Server3_glowing, PEDOT_Equal, 1, 'crash6_2');
    CheckVariables(Server2_glowing, PEDOT_Equal, 1, 'crash6_3');
    CheckVariables(Server1_glowing, PEDOT_Equal, 1, 'crash6_4');
    End();
crash6_0:
    Log("**************** Servers 5, 4, 3, 2, 1 crashed ********************");
    SendUnrealEvent('ServerLight_5');
    SendPatternEvent('DMS', 'Glow_Crash_5');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Server_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Jump('Program_OFF');
crash6_1:
    Log("******************** Servers 4, 3, 2, 1 crashed **********************");
    SendUnrealEvent('ServerLight_4');
    SendPatternEvent('DMS', 'Glow_Crash_4');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Server_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Jump('Program_OFF');
crash6_2:
    Log("*********************** Servers 3, 2, 1 crashed ********************");
    SendUnrealEvent('ServerLight_3');
    SendPatternEvent('DMS', 'Glow_Crash_3');
    Sleep(0.5);
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Server_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Jump('Program_OFF');
crash6_3:
    Log("********************** Servers 2and 1 crashed *******************");
    SendUnrealEvent('ServerLight_2');
    SendPatternEvent('DMS', 'Glow_Crash_2');
    Sleep(0.5);
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Server_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Jump('Program_OFF');
crash6_4:
    Log("****************** Server 1 crashed ********************");
    SendUnrealEvent('serverlight_1');
    SendPatternEvent('DMS', 'Glow_Crash_1');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_6');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_5');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_4');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_3');
    Sleep(0.5);
    SendPatternEvent('DMS', 'Server_Reset_2');
    Jump('Program_OFF');
    End();
Program_OFF:
    ChangeVariableValue(V04_Penthouse(Level.VarObject).ProgramON, 0, PEDVMT_SetTo);
    Sleep(1);
    SendPatternEvent('DPL', 'Lose');
    ChangeVariableValue(Server1_glowing, 0, PEDVMT_SetTo);
    ChangeVariableValue(Server2_glowing, 0, PEDVMT_SetTo);
    ChangeVariableValue(Server3_glowing, 0, PEDVMT_SetTo);
    ChangeVariableValue(Server4_glowing, 0, PEDVMT_SetTo);
    ChangeVariableValue(Server5_glowing, 0, PEDVMT_SetTo);
    ChangeVariableValue(Server6_glowing, 0, PEDVMT_SetTo);
end:
    End();
PEDEnd:
    End();
}

