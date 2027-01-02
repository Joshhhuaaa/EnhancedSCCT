//=============================================================================
// P_07_Battery_GPlayBedroom
//=============================================================================
class P_07_Battery_GPlayBedroom extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicExperience.uax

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
        if (P.name == 'ENorthKoreanSoldier3')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ENorthKoreanSoldier3')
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
    CheckNPCState(1, 'GoToSleep', NPCState_InChair);
GoToSleep:
	SoundActors[0].PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Sno', SLOT_SFX);
    SendUnrealEvent('Bedroom_01', 'GoToSleep');
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'SittSpNmCC', false, , , , , false, true, , false, , , , None, 10000000, , 0.2, , , false);
EndPatternHere:
    End();
PEDEnd:
    End();
}

