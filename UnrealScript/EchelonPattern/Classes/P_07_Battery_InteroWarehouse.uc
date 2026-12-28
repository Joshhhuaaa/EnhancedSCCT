//=============================================================================
// P_07_Battery_InteroWarehouse
//=============================================================================
class P_07_Battery_InteroWarehouse extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeWarehouse;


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

    strOutput = strOutput @ "AlreadySpokeWarehouse =" @ AlreadySpokeWarehouse $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier5')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeWarehouse = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroWarehouse:
    Log("This pattern handles the interogation of the guy dancing in the loading area of the Warehouse.");
    CheckVariables(AlreadySpokeWarehouse, PEDOT_Equal, 1, 'RandomBarkWarehouse');
    ChangeVariableValue(AlreadySpokeWarehouse, 1, PEDVMT_SetTo);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_InteroWarehouse", "Note_0014L");
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_040_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_040_02Pin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_040_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_040_04Pin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_040_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_040_06Pin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_040_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_040_08Pin', 1, , , 0, false);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_InteroWarehouse", "Note_0012L");
    EndConversation(false);
    End();
RandomBarkWarehouse:
    JumpRandom('FirstRandomBarkWarehouse', 0.70, 'SecondRandomBarkWarehouse', 0.70, 'ThirdRandomBarkWarehouse', 1.00, , , ,);
    End();
FirstRandomBarkWarehouse:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_040_09Pin', 1, , , 0, false);
    EndConversation(false);
    End();
ThirdRandomBarkWarehouse:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_040_10Pin', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

