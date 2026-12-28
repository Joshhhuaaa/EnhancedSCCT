//=============================================================================
// P_08_SeoulOne_Interro_Elite_Li
//=============================================================================
class P_08_SeoulOne_Interro_Elite_Li extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Interro_end_played;
var int Interro_played;
var int Interro_take2_played;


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

    strOutput = strOutput @ "Interro_end_played =" @ Interro_end_played $ "LINE_BREAK";
    strOutput = strOutput @ "Interro_played =" @ Interro_played $ "LINE_BREAK";
    strOutput = strOutput @ "Interro_take2_played =" @ Interro_take2_played $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ELambert0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Interro_end_played = 0;
    Interro_played = 0;
    Interro_take2_played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Interrogation of elite agent Li");
    Log("This is treated as a Special Event because it's calling multiple speakers");
Interro_Elite:
    Log("Interrogation of the Special Forces Li");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Interro_Li, 1, PEDVMT_SetTo);
    CheckVariables(Interro_played, PEDOT_Equal, 1, 'Interro_Elite_Random');
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V08_SeoulOne(Level.VarObject).Interro_Soo, V08_SeoulOne(Level.VarObject).P30_completed, 0, 0, 1, 1, 0, 0, 'Interro_Elite_take3');
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V08_SeoulOne(Level.VarObject).Interro_Soo, V08_SeoulOne(Level.VarObject).P30_completed, 0, 0, 1, 0, 0, 0, 'Interro_Elite_take2');
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elite_Interro_ON_air, 1, PEDVMT_SetTo);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_02Soo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_04Lam', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_06Soo', 1, , , 0, false);
    Sleep(3);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_07Lam', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_08Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_09MP1', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_10Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_11Soo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_12Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_13MP1', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_14Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_15Soo', 1, , , 0, false);
    SendPatternEvent('P_08_SeoulOne_Objectives', 'Elite_interrogated');
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).P30_completed, 1, PEDVMT_SetTo);
    ChangeVariableValue(Interro_played, 1, PEDVMT_SetTo);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_16Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_17MP1', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_18Fis', 0, , , 0, false);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elite_Interro_ON_air, 0, PEDVMT_SetTo);
    EndConversation(false);
    End();
Interro_Elite_take2:
    Log("Interrogation of the Special Forces guy - take2, in case the first has already been played (but P30 not completed) with other elite");
    CheckVariables(Interro_take2_played, PEDOT_Equal, 1, 'Interro_Elite_Random');
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elite_Interro_ON_air, 1, PEDVMT_SetTo);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_07Lam', 1, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_10Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_15Soo', 1, , , 0, false);
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elite_Interro_ON_air, 0, PEDVMT_SetTo);
    EndConversation(false);
    SendPatternEvent('P_08_SeoulOne_Objectives', 'Elite_interrogated');
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).P30_completed, 1, PEDVMT_SetTo);
    ChangeVariableValue(Interro_take2_played, 1, PEDVMT_SetTo);
    End();
Interro_Elite_Random:
    JumpRandom('Interro_Elite_RND_01', 0.50, 'Interro_Elite_RND_02', 1.00, , , , , ,);
    Log("Random Barks");
    End();
Interro_Elite_RND_01:
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_19Soo', 1, , , 0, false);
    EndConversation(false);
    End();
Interro_Elite_RND_02:
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_20Soo', 1, , , 0, false);
    EndConversation(false);
    End();
    Log("Specific case: interro already done with other elite soldier");
Interro_Elite_take3:
    Log("Interrogation of the Special Forces guy - take3, in case the first has already been played and P30 completed");
    CheckVariables(Interro_end_played, PEDOT_Equal, 1, 'Interro_Elite_Random_2');
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_19Soo', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(Interro_end_played, 1, PEDVMT_SetTo);
    End();
Interro_Elite_Random_2:
    JumpRandom('Interro_Elite_RND_01_2', 0.50, 'Interro_Elite_RND_02_2', 1.00, , , , , ,);
    Log("Random Barks");
    End();
Interro_Elite_RND_01_2:
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_19Soo', 1, , , 0, false);
    EndConversation(false);
    End();
Interro_Elite_RND_02_2:
    Talk(Sound'SCX_Voice_08Seoul1.Play_SPC_08_030_20Soo', 1, , , 0, false);
    EndConversation(false);
    End();
THE_END_Interro_Elite:
    End();
PEDEnd:
    End();
}

