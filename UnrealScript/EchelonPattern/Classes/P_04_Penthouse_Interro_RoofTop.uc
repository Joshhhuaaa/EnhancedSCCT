//=============================================================================
// P_04_Penthouse_Interro_RoofTop
//=============================================================================
class P_04_Penthouse_Interro_RoofTop extends EPattern;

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
    Log("This pattern deals with the interrogation of the rooftop guard");
    Log("************************* Rooftop Guard being interogated ***********************");
    CheckVariables(V04_Penthouse(Level.VarObject).InterroRoofTop_done, PEDOT_Equal, 1, 'Random');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).InterroRoofTop_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_02Car', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_04Car', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_06Car', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_08Car', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_10Car', 1, , , 0, false);
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_11Fis', 0, , , 0, false);
    SendPatternEvent('obj', 'po2_ok');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_12Car', 1, , , 0, false);
End:
    EndConversation(false);
    End();
Random:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Random1', 0.50, 'Random3', 1.00, , , , , ,);
Random1:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_13Car', 1, , , 0, false);
    EndConversation(false);
    End();
Random3:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_070_14Car', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

