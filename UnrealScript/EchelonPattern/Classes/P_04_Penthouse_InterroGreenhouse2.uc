//=============================================================================
// P_04_Penthouse_InterroGreenhouse2
//=============================================================================
class P_04_Penthouse_InterroGreenhouse2 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Interro_Primary_Done;
var int Interro_Secondary_Done;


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

    strOutput = strOutput @ "Interro_Primary_Done =" @ Interro_Primary_Done $ "LINE_BREAK";
    strOutput = strOutput @ "Interro_Secondary_Done =" @ Interro_Secondary_Done $ "LINE_BREAK";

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
    Interro_Primary_Done = 0;
    Interro_Secondary_Done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This Pattern is used for the interrogation of the two guards in the greenhouse, Jordan or Lazlo");
    CheckVariables(Interro_Primary_Done, PEDOT_Equal, 1, 'Random_Primary');
    CheckVariables(Interro_Secondary_Done, PEDOT_Equal, 1, 'Random_Secondary');
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'Interro_Primary');
    CheckVariables(V04_Penthouse(Level.VarObject).SO1_ok, PEDOT_Equal, 1, 'Interro_Primary');
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'Interro_Secondary');
    Log("");
Interro_Primary:
    Log("**************** PO2 has not been completed, the guard won't talk about Nedish ********************");
    ChangeVariableValue(Interro_Primary_Done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_02Nic', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_04Nic', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_06Nic', 1, , , 0, false);
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_InterroGreenhouse2", "Note_0027L");
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End_Primary');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_07Fis', 0, , , 0, false);
    SendPatternEvent('obj', 'po2_ok');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_08Nic', 1, , , 0, false);
    EndConversation(false);
    End();
Random_Primary:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('RP1', 0.50, 'RP2', 1.00, , , , , ,);
RP1:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_09Nic', 1, , , 0, false);
    EndConversation(false);
    End();
RP2:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_10Nic', 1, , , 0, false);
End_Primary:
    EndConversation(false);
    End();
    Log("");
    Log("");
Interro_Secondary:
    Log("******************** Primary Objective 2 is complete, Interro for the Secondary objective is launched *********************");
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    ChangeVariableValue(Interro_Secondary_Done, 1, PEDVMT_SetTo);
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

