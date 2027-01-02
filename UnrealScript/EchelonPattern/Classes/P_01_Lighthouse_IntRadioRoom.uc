//=============================================================================
// P_01_Lighthouse_IntRadioRoom
//=============================================================================
class P_01_Lighthouse_IntRadioRoom extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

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
BeginRadioRoomInt:
    Log("Handles the interrogation of the technician in the radio room");
    CheckVariables(V01_Lighthouse(Level.VarObject).gIntRadioRoomPlayed, PEDOT_Equal, 1, 'RadioRoomIntLoop');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gIntRadioRoomPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_02Zom', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_04Zom', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_06Zom', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_08Zom', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_10Zom', 1, , , 0, false);
    EndConversation(false);
    End();
RadioRoomIntLoop:
    Log("Below are the loops.");
    JumpRandom('RadioRoomIntLoop1', 0.50, 'RadioRoomIntLoop2', 1.00, , , , , ,);
RadioRoomIntLoop1:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_11Zom', 1, , , 0, false);
    EndConversation(false);
    End();
RadioRoomIntLoop2:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_010_12Zom', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

