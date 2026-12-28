//=============================================================================
// P_04_GCS_BatroomSoldier
//=============================================================================
class P_04_GCS_BatroomSoldier extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int DeadBarfBoy;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('InfectedSoldierDies');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "DeadBarfBoy =" @ DeadBarfBoy $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EAIGenericNPC24')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    DeadBarfBoy = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This Pattern Concern the actions that the Infected Soldier performs.");
InfectedSoldierDies:
    Log("Infected Soldier is dead.");
    SendPatternEvent('P_04_GCS_Communications', 'StopTrainComm');
    SendUnrealEvent('VirusDamageVolume');
    End();
StartPuking:
    Goal_Set(1, GOAL_MoveTo, 'start', 9, Vect(12143.447266, -15048.186523, 1132.000000), , 'ToiletBarf', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    SendPatternEvent('P_04_GCS_Communications', 'NoAntiVirus');
    WaitForGoal(GOAL_MoveTo, 1, , 'start');
Randomize:
    JumpRandom('Puke', 0.50, 'Breath', 1.00, , , , , ,);
    End();
Puke:
    Log("Puking");
    Goal_Set(1, GOAL_Anim, 'puke', 1, , , , , 'CoopLc04CrInXX0_Vomit', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'puke');
    Jump('Randomize');
    End();
Breath:
    Log("Breath");
    Goal_Set(1, GOAL_Anim, 'breath', 1, , , , , 'CoopLc04CrNtXX0_Vomit', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Sleep(1 + FRand() * (3 - 1));
    Jump('Randomize');
StopAll:
    End();
PEDEnd:
    End();
}

