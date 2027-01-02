//=============================================================================
// P_11_KokuboSosho_USOfficers
//=============================================================================
class P_11_KokuboSosho_USOfficers extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[2])
                EventJump('KObUSOfficers');
            else if (TriggerActor == Members[1])
                EventJump('KOaUSOfficers');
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
        if (P.name == 'EUSNavalOfficer1')
            Members[1] = P.controller;
        if (P.name == 'EUSNavalOfficer0')
            Members[2] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier6')
            Members[3] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier7')
            Members[4] = P.controller;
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
    Log("This pattern controls the conversation between Sam and the officers.");
StateCheckUSOfficers:
    Log("Checks if nearby guard is out.");
    CheckNPCState(3, 'StateCheckOtherUSOfficers', NPCState_Unconscious);
    Jump('MilestoneWhisperUSOfficers');
    End();
StateCheckOtherUSOfficers:
    Log("Checks if other nearby guard is out.");
    CheckNPCState(4, 'MilestoneNormalUSOfficers', NPCState_Unconscious);
    Jump('MilestoneWhisperUSOfficers');
    End();
MilestoneWhisperUSOfficers:
    Log("Start of the friendly conversation, whispering.");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_01Fis', 0, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_02Jas', 1, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_03Fis', 0, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_04Jas', 1, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_05Fis', 0, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_06Jas', 1, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_07Fis', 0, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_08Jas', 1, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_09Fis', 0, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_10Jas', 1, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_11Fis', 0, , , 0, true);
    EndConversation(true);
    CheckNPCState(1, 'JumpKOaUSOfficers', NPCState_Unconscious);
    CheckNPCState(2, 'JumpKObUSOfficers', NPCState_Unconscious);
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).OfficersMet, 1, PEDVMT_SetTo);
    SendPatternEvent('Obj', 'ContactObjectives');
    End();
MilestoneNormalUSOfficers:
    Log("Start of the friendly conversation, normal.");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_12Fis', 0, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_13Jas', 1, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_14Fis', 0, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_15Jas', 1, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_16Fis', 0, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_17Jas', 1, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_18Fis', 0, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_19Jas', 1, , , 0, true);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_020_20Fis', 0, , , 0, true);
    EndConversation(true);
    CheckNPCState(1, 'JumpKOaUSOfficers', NPCState_Unconscious);
    CheckNPCState(2, 'JumpKObUSOfficers', NPCState_Unconscious);
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).OfficersMet, 1, PEDVMT_SetTo);
    SendPatternEvent('Obj', 'ContactObjectives');
    End();
JumpKOaUSOfficers:
    Log("Jump Officer a gets KOed.");
    CheckNPCState(2, 'KOallUSOfficers', NPCState_Unconscious);
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).OfficersMet, 1, PEDVMT_SetTo);
    SendPatternEvent('Obj', 'ContactObjectives');
    End();
JumpKObUSOfficers:
    Log("Jump Officer b gets KOed.");
    CheckNPCState(1, 'KOallUSOfficers', NPCState_Unconscious);
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).OfficersMet, 1, PEDVMT_SetTo);
    SendPatternEvent('Obj', 'ContactObjectives');
    End();
KOaUSOfficers:
    Log("Officer a gets KOed.");
    CheckNPCState(2, 'KOallUSOfficers', NPCState_Unconscious);
    End();
KObUSOfficers:
    Log("Officer b gets KOed.");
    CheckNPCState(1, 'KOallUSOfficers', NPCState_Unconscious);
    End();
KOallUSOfficers:
    Log("Both officers gets KOed.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).OfficersMet, PEDOT_Equal, 1, 'TheEndUSOfficers');
    SendPatternEvent('Comm', 'USbothKOCommunications');
    End();
TheEndUSOfficers:
    Log("Officer pattern jump to end.");
    End();
PEDEnd:
    End();
}

