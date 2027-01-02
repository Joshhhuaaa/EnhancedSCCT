//=============================================================================
// P_03_Bank_SRCsecond
//=============================================================================
class P_03_Bank_SRCsecond extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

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
        if (P.name == 'EPanamianSoldier6')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier5')
            Members[2] = P.controller;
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
    Log("This pattern controls the second side routine conversation in the bank mission.");
MilestoneSRCsecond:
    Log("Start of the second SRC pattern.");
    Sleep(0.50 + FRand() * (1.50 - 0.50));
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_01Taj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_02Col', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_03Taj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_04Col', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_05Taj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_06Col', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_07Taj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_08Col', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_09Taj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_10Col', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_11Taj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_SRC_03_010_12Col', 2, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

