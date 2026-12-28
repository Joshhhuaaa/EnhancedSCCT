//=============================================================================
// P_07_Battery_InteroWarehouse_01
//=============================================================================
class P_07_Battery_InteroWarehouse_01 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeWarehouse_01;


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

    strOutput = strOutput @ "AlreadySpokeWarehouse_01 =" @ AlreadySpokeWarehouse_01 $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanTechnician3')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeWarehouse_01 = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroWarehouse_01:
    Log("This pattern handles the interogation of the guy doing inventory in the Warehouse.");
    CheckVariables(AlreadySpokeWarehouse_01, PEDOT_Equal, 1, 'RandomBarkWarehouse_01');
    ChangeVariableValue(AlreadySpokeWarehouse_01, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_100_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_100_02Don', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_100_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_100_04Don', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_100_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_100_06Don', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_100_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarkWarehouse_01:
    JumpRandom('FirstRandomBarkWarehouse_01', 0.50, 'SecondRandomBarkWarehouse_01', 1.00, , , , , ,);
    End();
FirstRandomBarkWarehouse_01:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_100_08Don', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomBarkWarehouse_01:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_100_09Don', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

