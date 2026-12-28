//=============================================================================
// P_04_Penthouse_InterroGreenhouse
//=============================================================================
class P_04_Penthouse_InterroGreenhouse extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int interro_PrimaryObjective_done;
var int interro_SecondaryObjective_done;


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

    strOutput = strOutput @ "interro_PrimaryObjective_done =" @ interro_PrimaryObjective_done $ "LINE_BREAK";
    strOutput = strOutput @ "interro_SecondaryObjective_done =" @ interro_SecondaryObjective_done $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    if (!bInit)
    {
		bInit = true;
    interro_PrimaryObjective_done = 0;
    interro_SecondaryObjective_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This Pattern is used for the interrogation of the two guards in the greenhouse, Jordan or Lazlo");
    CheckVariables(interro_PrimaryObjective_done, PEDOT_Equal, 1, 'Random_Primary');
    CheckVariables(interro_SecondaryObjective_done, PEDOT_Equal, 1, 'Random_Secondary');
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'Interro_Primary');
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'Interro_Primary');
    CheckVariables(V04_Penthouse(Level.VarObject).SO1_ok, PEDOT_Equal, 1, 'Interro_Primary');
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'Interro_Secondary');
    Log("");
Interro_Primary:
    Log("**************** PO2 has not been completed, the guard won't talk about Nedish ********************");
    ChangeVariableValue(interro_PrimaryObjective_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_02Cas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_04Cas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_06Cas', 1, , , 0, false);
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End_Primary');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_07Fis', 0, , , 0, false);
    SendPatternEvent('obj', 'po2_ok');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_08Cas', 1, , , 0, false);
    EndConversation(false);
    End();
Random_Primary:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('RP1', 0.50, 'RP2', 1.00, , , , , ,);
RP1:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_09Cas', 1, , , 0, false);
    EndConversation(false);
    End();
RP2:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_10Cas', 1, , , 0, false);
End_Primary:
    EndConversation(false);
    End();
    Log("");
    Log("");
Interro_Secondary:
    Log("******************** Primary Objective 2 is complete, Interro for the Secondary objective is launched *********************");
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    ChangeVariableValue(interro_SecondaryObjective_done, 1, PEDVMT_SetTo);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_010_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_010_02Jor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_010_03Fis', 0, , , 0, false);
    SendPatternEvent('obj', 'so1_ok');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_010_04Jor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_010_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_010_06Jor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_010_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_010_08Jor', 1, , , 0, false);
    EndConversation(false);
    End();
Random_Secondary:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('RS1', 0.50, 'RS2', 1.00, , , , , ,);
    End();
RS1:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_010_09Jor', 1, , , 0, false);
    EndConversation(false);
    End();
RS2:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_010_10Jor', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

