//=============================================================================
// P_04_Penthouse_InterroPatioGuard
//=============================================================================
class P_04_Penthouse_InterroPatioGuard extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Interro_About_Primary;
var int Interro_About_Secondary;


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

    strOutput = strOutput @ "Interro_About_Primary =" @ Interro_About_Primary $ "LINE_BREAK";
    strOutput = strOutput @ "Interro_About_Secondary =" @ Interro_About_Secondary $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier5')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Interro_About_Primary = 0;
    Interro_About_Secondary = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern is launched when Sam interrogates either of the two guards on the patio, Peter or Slava");
    CheckVariables(Interro_About_Primary, PEDOT_Equal, 1, 'Random_Primary');
    CheckVariables(Interro_About_Secondary, PEDOT_Equal, 1, 'Random_Secondary');
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'Interro_PrimaryObjective');
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'Interro_PrimaryObjective');
    CheckVariables(V04_Penthouse(Level.VarObject).SO1_ok, PEDOT_Equal, 1, 'Interro_PrimaryObjective');
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'Interro_SecondaryObjective');
    Log("");
Interro_PrimaryObjective:
    Log("******************** PO2 has not been completed, this guard won't talk about Nedish ****************");
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    ChangeVariableValue(Interro_About_Primary, 1, PEDVMT_SetTo);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_02Nic', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_04Nic', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_06Nic', 1, , , 0, false);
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
Interro_SecondaryObjective:
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    ChangeVariableValue(Interro_About_Secondary, 1, PEDVMT_SetTo);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_02Pet', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_03Fis', 0, , , 0, false);
    SendPatternEvent('obj', 'so1_ok');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_04Pet', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_06Pet', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_08Pet', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_09Fis', 0, , , 0, false);
    EndConversation(false);
    End();
Random_Secondary:
    Log("************************** The main interrogation is done : now random answers from patio guards ****************************");
    JumpRandom('RS1', 0.50, 'RS2', 1.00, , , , , ,);
RS1:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_10Pet', 1, , , 0, false);
    EndConversation(false);
    End();
RS2:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_000_11Pet', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

