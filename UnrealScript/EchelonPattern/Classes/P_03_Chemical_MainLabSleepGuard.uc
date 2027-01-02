//=============================================================================
// P_03_Chemical_MainLabSleepGuard
//=============================================================================
class P_03_Chemical_MainLabSleepGuard extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicInexperience.uax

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
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier6')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ENorthKoreanSoldier6')
            SoundActors[0] = A;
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
StartMainLabSleepGuard:
    Log("This pattern handles the behaviour of the guard sleeping in the security room in the main lab.");
    Goal_Set(1, GOAL_Wait, 'NKS03_Wait01', 9, Vect(-2276.000000, -543.000000, -1383.000000), , 'EChair_MainLab_Chair04', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'NKS03_Wait01');
    Goal_Set(1, GOAL_Wait, 'NKS03_Wait02', 9, Vect(-2276.000000, -543.000000, -1383.000000), , 'EChair_MainLab_Chair04', , 'SittSpNmBB', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    SendUnrealEvent('MainLab_NKS03', 'GoToSleep');
StartSleeping:
	SoundActors[0].PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Sno', SLOT_Voice);
    End();
StopSleeping:
	SoundActors[0].PlaySound(Sound'SCX_Barks_OrganicInexperience.Stop_random_INU_Org_Sno', SLOT_Voice);
    End();
StopMainLabSleepGuard:
    Log("");
    End();
PEDEnd:
    End();
}

