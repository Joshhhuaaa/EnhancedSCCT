//=============================================================================
// P_04_Penthouse_Interro_Construction
//=============================================================================
class P_04_Penthouse_Interro_Construction extends EPattern;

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
    Log("This pattern deals with the interrogation of any Displace guard in the construction level");
    Log("********************** A guard in the construction level is being interrogated **********************");
    CheckVariables(V04_Penthouse(Level.VarObject).InterroConstruction_done, PEDOT_Equal, 1, 'Random');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).InterroConstruction_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_040_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_040_02Vas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_040_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_040_04Vas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_040_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_040_06Vas', 1, , , 0, false);
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_040_07Fis', 0, , , 0, false);
    SendPatternEvent('obj', 'po2_ok');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_040_08Vas', 1, , , 0, false);
End:
    EndConversation(false);
    End();
Random:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Random1', 0.50, 'Random2', 1.00, , , , , ,);
Random1:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_040_09Vas', 1, , , 0, false);
    EndConversation(false);
    End();
Random2:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_040_10Vas', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

