//=============================================================================
// P_04_Penthouse_Interro_Ruined
//=============================================================================
class P_04_Penthouse_Interro_Ruined extends EPattern;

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
    Log("This pattern deals with the interrogation of any guard in the ruined penthouse");
    Log("************************* A guard in the ruined penthouse is being interogated **********************");
    CheckVariables(V04_Penthouse(Level.VarObject).InterroRuined_done, PEDOT_Equal, 1, 'Random');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).InterroRuined_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_080_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_080_02Pat', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_080_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_080_04Pat', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_080_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_080_06Pat', 1, , , 0, false);
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_080_07Fis', 0, , , 0, false);
    SendPatternEvent('obj', 'po2_ok');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_080_08Pat', 1, , , 0, false);
End:
    EndConversation(false);
    End();
Random:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Random2', 0.50, 'Random3', 1.00, , , , , ,);
Random2:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_080_09Pat', 1, , , 0, false);
    EndConversation(false);
    End();
Random3:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_080_10Pat', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

