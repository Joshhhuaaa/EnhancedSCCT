//=============================================================================
// P_09_SeoulTwo_IFV
//=============================================================================
class P_09_SeoulTwo_IFV extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier9')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite0')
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
    Log("this is the IFV controller");
IFV1_Destroyed:
    Log("ifv one destroyed");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).IFV1_destroyed, 1, PEDVMT_SetTo);
    Sleep(3);
    CheckNPCState(1, 'Sleep1', NPCState_Dead);
    KillNPC('Young_Kim',);
Sleep1:
    Sleep(3);
    SendUnrealEvent('IFVsmoke1');
    SendPatternEvent('SamGenerics', 'SamGenericsObjective');
    End();
IFV2_Destroyed:
    Log("ifv two destroyed");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).IFV2_destroyed, 1, PEDVMT_SetTo);
    Sleep(3);
    CheckNPCState(2, 'Sleep2', NPCState_Dead);
    KillNPC('Young_Sam',);
Sleep2:
    Sleep(3);
    SendUnrealEvent('IFVsmoke2');
    CheckVariables(V09_SeoulTwo(Level.VarObject).IFV1_destroyed, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).first_plane_played, PEDOT_Equal, 0, 'send');
    CheckVariables(V09_SeoulTwo(Level.VarObject).plane_convo_end, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).Laser_Start, PEDOT_Equal, 1, 'TheEndObjectives');
send:
    Log("sends hq com if not plane convo not even started");
    SendPatternEvent('HQcom', 'IFV01_Destroyed');
    End();
TheEndObjectives:
    Log("were ifv patterns come to end");
    End();
PEDEnd:
    End();
}

