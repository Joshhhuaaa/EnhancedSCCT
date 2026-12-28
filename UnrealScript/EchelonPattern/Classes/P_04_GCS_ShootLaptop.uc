//=============================================================================
// P_04_GCS_ShootLaptop
//=============================================================================
class P_04_GCS_ShootLaptop extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int LaptopDestroyed;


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

    strOutput = strOutput @ "LaptopDestroyed =" @ LaptopDestroyed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier3')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    LaptopDestroyed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
ShootTheLaptop:
    Log("A Npc Shoots the Laptop in the train Reparation area.");
    CheckVariables(LaptopDestroyed, PEDOT_Equal, 0, 'ShootTheLaptop');
    CheckVariables(LaptopDestroyed, PEDOT_Equal, 1, 'LaptopAlreadyDestroyed');
KillTheLaptop:
    Goal_Set(1, GOAL_Shoot, '223', 1, , , , , , , 3, MOVE_StandJog, , , , , , , true);
    WaitForGoal(GOAL_Shoot, 1, 'LaptopAlreadyDestroyed', '223');
    End();
LaptopAlreadyDestroyed:
    End();
LaptopBoom:
    Log("laptop is destroyed");
    ChangeVariableValue(LaptopDestroyed, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

