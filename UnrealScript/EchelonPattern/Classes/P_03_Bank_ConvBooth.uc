//=============================================================================
// P_03_Bank_ConvBooth
//=============================================================================
class P_03_Bank_ConvBooth extends EPattern;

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
        if (P.name == 'EPanamianSoldier8')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier7')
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
    Log("This pattern handles the conversation between the 2 guards in the security booth.");
MilestoneConvBooth:
    Log("Start of the conversation near the security booth.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndConvBooth');
    Sleep(12 + FRand() * (14 - 12));
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, 1, , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_020_01Taj', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_020_02Col', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_020_03Taj', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_020_04Col', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_020_05Taj', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_020_06Col', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_020_07Taj', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_020_08Col', 1, , , 0, false);
    EndConversation(false);
    End();
TheEndConvBooth:
    Log("Ends pattern.");
    End();
PEDEnd:
    End();
}

