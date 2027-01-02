//=============================================================================
// P_10_Bathhouse_ServantSleepBed
//=============================================================================
class P_10_Bathhouse_ServantSleepBed extends EPattern;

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
        if (P.name == 'EJapaneseServant2')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceBodyguard3')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EJapaneseServant2')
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
StartServantSleepBedPattern:
    Log("This pattern handles the servant that goes to sleep in a bed in the private rooms area.");
    SendUnrealEvent('EAIVolume_PrivateRooms_Servant_Bed_FromReception');
    SendUnrealEvent('EAIVolume_PrivateRooms_Servant_Bed_FromMainEntrance');
    CheckNPCState(1, 'StopServantSleepBedPattern', NPCState_Dead);
    CheckNPCState(1, 'StopServantSleepBedPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopServantSleepBedPattern', NPCState_Grabbed);
    Goal_Set(1, GOAL_Wait, 'LookWindow', 9, Vect(2096.000000, 1168.000000, 138.000000), , 'EInfoPoint_PrivateRooms_WindowLookPoint01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'LookWindow');
    Goal_Set(1, GOAL_Anim, 'AnimLookWindow', 8, , , , , 'LookStNmFB1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimLookWindow', 7, , , , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Default(1, GOAL_Wait, 'Servant_Wait_Bed', 7, Vect(1819.000122, 1454.999878, 144.000000), , 'EBed_PrivateRooms_Bed', , , , 2, MOVE_NotSpecified, , MOVE_StandWalkSlow, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'Servant_Wait_Bed');
    Sleep(10);
    CheckNPCState(1, 'StartSleeping', NPCState_InBed);
    Jump('StopServantSleepBedPattern');
StartSleeping:
	SoundActors[0].PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Sno', SLOT_SFX);
    End();
StopSleeping:
	SoundActors[0].PlaySound(Sound'SCX_Barks_OrganicInexperience.Stop_random_INU_Org_Sno', SLOT_SFX);
    End();
StopServantSleepBedPattern:
    Log("");
    End();
PEDEnd:
    End();
}

