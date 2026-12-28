//=============================================================================
// P_02_Seoulthree_fake_Jong
//=============================================================================
class P_02_Seoulthree_fake_Jong extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int alreadychecked;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('deadjong');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('unconscious_jong');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "alreadychecked =" @ alreadychecked $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPolitician0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    alreadychecked = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
deadjong:
    Log("When we kill FAKE Jong");
    CheckVariables(V02_seoulthree(Level.VarObject).fakejdead_nomatter, PEDOT_Equal, 1, 'check_end');
    CheckVariables(alreadychecked, PEDOT_Equal, 1, 'check_end');
    ChangeVariableValue(alreadychecked, 1, PEDVMT_SetTo);
    CheckVariables(V02_seoulthree(Level.VarObject).interro_jong, PEDOT_Equal, 1, 'deadjongafterinterro');
    SendPatternEvent('LambertComms', 'jongdead');
    End();
unconscious_jong:
    Log("When we knock FAKE Jong");
    CheckVariables(V02_seoulthree(Level.VarObject).fakejdead_nomatter, PEDOT_Equal, 1, 'check_end');
    CheckVariables(alreadychecked, PEDOT_Equal, 1, 'check_end');
    ChangeVariableValue(alreadychecked, 1, PEDVMT_SetTo);
    CheckVariables(V02_seoulthree(Level.VarObject).interro_jong, PEDOT_Equal, 1, 'unconafterinterro');
    SendPatternEvent('LambertComms', 'jongdead');
    End();
deadjongafterinterro:
    Log("When we kill fake jong after the interrogation");
    SendPatternEvent('LambertComms', 'fakej_dead_interro');
    End();
unconafterinterro:
    Log("When we knock fake Jong after the interrogation");
    SendPatternEvent('LambertComms', 'fakej_uncon_interro');
    End();
check_end:
    Log("When we already know that this is not Jong.");
    End();
escape1:
    Log("Fake Jong moves to the second floor");
    ChangeNavigationMesh(1, 'hotel_back_NM', 'fakejong_bathroom', 'fake_esc_toilet');
    Goal_Default(1, GOAL_Wait, '120', 1, Vect(5632.135742, 2335.689209, -363.000000), , 'fake_esc_toilet', , , , , MOVE_StandJog, , MOVE_CrouchWalk, 0.2);
    End();
PEDEnd:
    End();
}

