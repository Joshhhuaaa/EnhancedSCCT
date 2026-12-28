//=============================================================================
// P_07_Battery_InteroGarage
//=============================================================================
class P_07_Battery_InteroGarage extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeGarage;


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

    strOutput = strOutput @ "AlreadySpokeGarage =" @ AlreadySpokeGarage $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanTechnician1')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeGarage = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroGarage:
    Log("This pattern handles the interogation of the guy in the tunnel talking on his cell.");
    CheckVariables(AlreadySpokeGarage, PEDOT_Equal, 1, 'RandomBarkGarage');
    ChangeVariableValue(AlreadySpokeGarage, 1, PEDVMT_SetTo);
    ChangeVariableValue(V07_Battery(Level.VarObject).DoorCodeInterogation, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_020_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_020_02Fen', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_020_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_020_04Fen', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_020_05Fis', 0, , , 0, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_InteroGarage", "Note_0009L");
    EndConversation(false);
    End();
RandomBarkGarage:
    JumpRandom('FirstRandomBarkGarage', 0.50, 'SecondRandomBarkGarage', 1.00, , , , , ,);
    End();
FirstRandomBarkGarage:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_020_06Fen', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomBarkGarage:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_020_07Fen', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

