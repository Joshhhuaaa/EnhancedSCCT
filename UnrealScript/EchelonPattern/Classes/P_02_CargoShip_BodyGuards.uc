//=============================================================================
// P_02_CargoShip_BodyGuards
//=============================================================================
class P_02_CargoShip_BodyGuards extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('BodyGuardDeadSetFlagTrue');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('BodyGuardDeadSetFlagTrue');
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
        if (P.name == 'EDisplaceSoldier1')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier0')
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
AlmostEndTheMemorableM:
    Log("P_BodyGuards****************************(Label)******AlmostEndTheMemorableM");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_010_04Dam', 1, , , 0, false);
    EndConversation(false);
    SendPatternEvent('MemorableM', 'LacerdaEighthSpeech');
    End();
EndTheMemorableM:
    Log("P_BodyGuards****************************(Label)******EndTheMemorableM");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 2, , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_010_06Nor', 2, , , 0, false);
    EndConversation(false);
    SendPatternEvent('MemorableM', 'LacerdaTenthSpeech');
    End();
BodyGuardDeadSetFlagTrue:
    Log("P_BodyGuards****************************(Label)******BodyGuardDeadSetFlagTrue");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).BodyGuardDead, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

