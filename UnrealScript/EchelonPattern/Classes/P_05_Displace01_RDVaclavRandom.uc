//=============================================================================
// P_05_Displace01_RDVaclavRandom
//=============================================================================
class P_05_Displace01_RDVaclavRandom extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ConvoDone;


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

    strOutput = strOutput @ "ConvoDone =" @ ConvoDone $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceTechnician2')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    ConvoDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern manages the random behaviour of Vaclav in the RD lab");
RandomJump:
    Log("This decides what vaclav is going to do next.");
    ResetGoals(1, '');
    CheckVariables(ConvoDone, PEDOT_Equal, 1, 'RandomJumpWOConvo');
    JumpRandom('PCLoop', 0.60, 'BrowseDocs', 0.80, 'TechConvo', 1.00, , , ,);
RandomJumpWOConvo:
    Log("This loop goes if the convo has taken place");
    JumpRandom('PCLoop', 0.50, 'BrowseDocs', 1.00, , , , , ,);
    End();
TechConvo:
    Log("The 2 techs have a convo");
    ChangeVariableValue(ConvoDone, 1, PEDVMT_SetTo);
    SendPatternEvent('RDDerekRandom', 'CancelBehaviour');
    SendPatternEvent('RDTechConvo', 'TechConvo');
    End();
PCLoop:
    Log("Vaclav goes working on the pc");
BeginUsingComputer:
    Goal_Set(1, GOAL_Wait, '666', 9, Vect(-3945.000000, -5877.000000, -624.000000), , 'RDChair', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '666');
BrowsingComputer:
    JumpRandom('RandomJump', 0.12, 'HitOneKey', 0.34, 'LeanOnArm', 0.56, 'LeanOnLeg', 0.78, 'LeanIntoMonitor', 1.00);
CancelBehavior:
    End();
    Log("DIFFERENT TYPES OF ANIMATIONS");
HitOneKey:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTyAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '2');
    Jump('BrowsingComputer');
LeanOnArm:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTrAA0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsAA0', false, , , , , false, true, , false, , , , None, 15, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , , , , 'OrdiSiTrAA0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('BrowsingComputer');
LeanOnLeg:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTrBB0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsBB0', false, , , , , false, true, , false, , , , None, 20, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , , , , 'OrdiSiTrBB0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('BrowsingComputer');
LeanIntoMonitor:
    Goal_Set(1, GOAL_Anim, '1', 9, , , , , 'OrdiSiTrCC0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '2', 8, , , , , 'OrdiSiPsCC0', false, , , , , false, true, , false, , , , None, 15, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '3', 7, , , , , 'OrdiSiTrCC0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '3');
    Jump('BrowsingComputer');
    End();
BrowseDocs:
    Log("Vaclav goes to check some docs");
    Goal_Set(1, GOAL_Wait, 'GOTODoc', 9, Vect(-4304.851563, -6131.983887, -1013.900024), , 'DocPoint', , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'GOTODoc');
    Goal_Set(1, GOAL_Anim, 'LookDoc', 8, , , , , 'ReadStBgDL1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'LookDoc');
    Goal_Set(1, GOAL_Anim, 'ReadDoc', 7, , , , , 'ReadStNmDL1', false, , , , , false, true, , false, , , , None, 4, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'ReadDoc');
    Goal_Set(1, GOAL_Anim, 'StopDoc', 6, , , , , 'ReadStEdDL1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'StopDoc');
    Jump('RandomJump');
    End();
PEDEnd:
    End();
}

