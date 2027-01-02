//=============================================================================
// P_05_Displace01_NoKill
//=============================================================================
class P_05_Displace01_NoKill extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            EventJump('NoKill');
            break;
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
        if (P.name == 'ELambert0')
            Members[1] = P.controller;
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
    Log("This pattern will run when Sam kills any NPC in the level");
NoKill:
    Log("Triggered when Sam kills");
    DisableMessages(true, true);
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , 1, , , , , true, false);
COM_05_010_04:
    Speech(Localize("P_05_Displace01_NoKill", "Speech_0001L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_COM_05_010_04Lam', 1, 0, , 0, true);
    EndConversation(false);
    EndMission(false, 0);
    End();
PEDEnd:
    End();
}

