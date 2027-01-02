//=============================================================================
// P_11_KokuboSosho_CapturedDialog
//=============================================================================
class P_11_KokuboSosho_CapturedDialog extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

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
        if (P.name == 'EJapaneseSDFColonel0')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier12')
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
    Log("This pattern controls the dialog of the capture event.");
MilestoneCapturedDialog:
    Log("Start of the dialog for the captured event.");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_01Xim', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_02Fuj', 1, , , 0, false);
    EndConversation(false);
    SendPatternEvent('Captured', 'MilestoneBCaptured');
    End();
MilestoneBCapturedDialog:
    Log("Second part of the dialog for the captured event.");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_03Xim', 2, , , 0, false);
    SendUnrealEvent('ESam', 'Sam_Slap');
    Goal_Set(2, GOAL_Anim, '1', 1, , , , , 'Lc11StCPFr0_Slap', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '1');
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_04Fuj', 1, , , 0, false);
    SendUnrealEvent('ESam', 'Sam_Grab');
    SendPatternEvent('SamGen', 'SamGenericsBeatUp');
    Goal_Set(2, GOAL_Anim, '2', 1, , , , , 'Lc11StCPFr0_Choke', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '2');
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_04Xim', 2, , , 0, false);
    EndConversation(false);
    SendPatternEvent('Captured', 'MilestoneCCaptured');
    End();
MilestoneCCapturedDialog:
    Log("Third part of the dialog for the captured event.");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_05Fuj', 1, , , 0, false);
    SendUnrealEvent('ESam', 'Sam_Slap');
    Goal_Set(2, GOAL_Anim, '3', 1, , , , , 'Lc11StCPFr0_Slap', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '3');
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_06Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_07Xim', 2, , , 0, false);
    SendUnrealEvent('ESam', 'Sam_Grab');
    SendPatternEvent('SamGen', 'SamGenericsBeatUp');
    Goal_Set(2, GOAL_Anim, '4', 1, , , , , 'Lc11StCPFr0_Choke', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '4');
    Sleep(1);
    SendUnrealEvent('ESam', 'Sam_Slap');
    Goal_Set(2, GOAL_Anim, '5', 1, , , , , 'Lc11StCPFr0_Slap', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '5');
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_08Xim', 2, , , 0, false);
    SendUnrealEvent('ESam', 'Sam_Grab');
    SendPatternEvent('SamGen', 'SamGenericsBeatUp');
    Goal_Set(2, GOAL_Anim, '6', 1, , , , , 'Lc11StCPFr0_Choke', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '6');
    Sleep(1);
    SendUnrealEvent('ESam', 'Sam_Grab');
    SendPatternEvent('SamGen', 'SamGenericsBeatUp');
    Goal_Set(2, GOAL_Anim, '7', 1, , , , , 'Lc11StCPFr0_Choke', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '7');
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_09Xim', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_10Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_11Xim', 2, , , 0, false);
    EndConversation(false);
    SendPatternEvent('Captured', 'MilestoneDCaptured');
    End();
MilestoneDCapturedDialog:
    Log("Last looping part of the dialog for the captured event.");
    Sleep(8 + FRand() * (12 - 8));
    JumpRandom('LoopACapturedDialog', 0.34, 'LoopBCapturedDialog', 0.67, 'LoopCCapturedDialog', 1.00, , , ,);
    End();
LoopACapturedDialog:
    Log("Loop A of colonel");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_12Fuj', 1, , , 0, false);
    EndConversation(false);
    Jump('MilestoneDCapturedDialog');
    End();
LoopBCapturedDialog:
    Log("Loop B of colonel");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_13Fuj', 1, , , 0, false);
    EndConversation(false);
    Jump('MilestoneDCapturedDialog');
    End();
LoopCCapturedDialog:
    Log("Loop C of colonel");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_030_14Fuj', 1, , , 0, false);
    EndConversation(false);
    Jump('MilestoneDCapturedDialog');
    End();
CapturedDialogSafeVersion:
    Log("May have to replace other.");
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_01Xim', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_02Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_03Xim', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_04Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_05Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_06Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_07Xim', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_08Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_09Xim', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_10Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_11Xim', 2, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_12Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_13Fuj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_040_14Fuj', 1, , , 0, false);
    End();
PEDEnd:
    End();
}

