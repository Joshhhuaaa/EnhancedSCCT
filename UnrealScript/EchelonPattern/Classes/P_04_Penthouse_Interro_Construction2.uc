//=============================================================================
// P_04_Penthouse_Interro_Construction2
//=============================================================================
class P_04_Penthouse_Interro_Construction2 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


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
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with another interrogation of any Displace Guard in the construction level");
Interro_construction2:
    Log("************************* A displace guard is being interrogated in the construction level 2 ****************************");
    CheckVariables(V04_Penthouse(Level.VarObject).InterroConstruction2_done, PEDOT_Equal, 1, 'Random');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).InterroConstruction2_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_02Nic', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_04Nic', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_06Nic', 1, , , 0, false);
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Interro_Construction2", "Note_0014L");
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_07Fis', 0, , , 0, false);
    SendPatternEvent('obj', 'po2_ok');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_08Nic', 1, , , 0, false);
End:
    EndConversation(false);
    End();
Random:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Random1', 0.50, 'Random3', 1.00, , , , , ,);
Random1:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_09Nic', 1, , , 0, false);
    EndConversation(false);
    End();
Random3:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_050_10Nic', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

