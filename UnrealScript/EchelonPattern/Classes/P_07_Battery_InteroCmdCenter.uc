//=============================================================================
// P_07_Battery_InteroCmdCenter
//=============================================================================
class P_07_Battery_InteroCmdCenter extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeCmdCenter;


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

    strOutput = strOutput @ "AlreadySpokeCmdCenter =" @ AlreadySpokeCmdCenter $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanTechnician7')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeCmdCenter = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroCmdCenter:
    Log("This pattern controls the interogation of the senior technician in the command center.");
    CheckVariables(AlreadySpokeCmdCenter, PEDOT_Equal, 1, 'RandomBarkCmdCenter');
    ChangeVariableValue(AlreadySpokeCmdCenter, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_130_02She', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_130_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_130_04She', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_130_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_130_06She', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_130_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarkCmdCenter:
    JumpRandom('FirstRandomBarkCmdCenter', 0.50, 'SecondRandomBarkCmdCenter', 1.00, , , , , ,);
    End();
FirstRandomBarkCmdCenter:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_130_08She', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomBarkCmdCenter:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_130_09She', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

