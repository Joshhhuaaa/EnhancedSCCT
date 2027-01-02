//=============================================================================
// P_02_SeoulThree_check_mis_suc
//=============================================================================
class P_02_SeoulThree_check_mis_suc extends EPattern;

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
check_jong_tank:
    Log("This is called only when the tanks haven't been disabled but Jong is in the truck. We check this until we set a variable with the tanks");
    SendPatternEvent('GoalsActiv', 'complete_alljong_obj');
loop_tank_flag:
    Log("we loop in this pattern until the tanks are destroyed");
    CheckVariables(V02_seoulthree(Level.VarObject).tanksdestroyed, PEDOT_Equal, 4, 'send_missionsuccess');
    Sleep(0.5);
    Jump('loop_tank_flag');
    End();
send_missionsuccess:
    Log("We send the mission success to Lambert's pattern");
    SendPatternEvent('LambertComms', 'missioncomp');
    End();
PEDEnd:
    End();
}

