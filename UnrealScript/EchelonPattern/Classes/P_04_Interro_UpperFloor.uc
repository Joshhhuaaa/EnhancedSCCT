//=============================================================================
// P_04_Interro_UpperFloor
//=============================================================================
class P_04_Interro_UpperFloor extends EPattern;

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
    Log("This pattern deals with the interrogation of any guard in the upperfloor ");
IUF_interro:
    Log("******************* A guard in the upper floor is being interogated *******************");
    CheckVariables(V04_Penthouse(Level.VarObject).InterroUpperFloor_done, PEDOT_Equal, 1, 'Random');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).InterroUpperFloor_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_02Cas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_04Cas', 1, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_06Cas', 1, , , 0, false);
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_07Fis', 0, , , 0, false);
    SendPatternEvent('obj', 'po2_ok');
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_08Cas', 1, , , 0, false);
End:
    EndConversation(false);
    End();
Random:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('Random1', 0.50, 'Random3', 1.00, , , , , ,);
Random1:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_09Cas', 1, , , 0, false);
    EndConversation(false);
    End();
Random3:
    Talk(Sound'SCX_Voice_04Penthouse.Play_INT_04_060_10Cas', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

