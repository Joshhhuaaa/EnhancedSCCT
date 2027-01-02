//=============================================================================
// P_04_Penthouse_SamIsAKiller_2
//=============================================================================
class P_04_Penthouse_SamIsAKiller_2 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            EventJump('Kill');
            break;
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
        if (P.name == 'EUSNationalGuardSoldier5')
            Members[1] = P.controller;
        if (P.name == 'EUSNationalGuardSoldier6')
            Members[2] = P.controller;
        if (P.name == 'EUSNationalGuardTechnician0')
            Members[3] = P.controller;
        if (P.name == 'EUSNationalGuardHelicopterPilot0')
            Members[4] = P.controller;
        if (P.name == 'EAIGenericNPC29')
            Members[5] = P.controller;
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
    Log("This pattern is used each time Sam kills a National guard");
Loop:
    Log("********************* Check if Sam is a killer (BIS) ********************");
loop_nolog:
    Sleep(3);
    Jump('loop_nolog');
Kill:
    Log("P_04_SamIsAKiller ************************** Sam killed a National guard *************************");
    CheckVariables(V04_Penthouse(Level.VarObject).Fisher_in_penthouse, PEDOT_Equal, 1, 'end');
    CheckVariables(V04_Penthouse(Level.VarObject).First_kill, PEDOT_Equal, 0, 'First_kill');
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, PEDOT_Equal, 1, 'end');
    Jump('Hazard');
    End();
First_kill:
    Log("************************** This is Sam's first kill **************************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).First_kill, 1, PEDVMT_SetTo);
First_kill_F:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_SamIsAKiller_2", "Speech_0001L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_06Lam', 5, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SamIsAKiller_2", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SamIsAKiller_2", "Speech_0003L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_08Lam', 5, 0, , 0, false);
    EndConversation(false);
    End();
First_Kill_S:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_SamIsAKiller_2", "Speech_0004L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_98Lam', 5, 0, , 0, false);
    EndConversation(false);
    End();
Hazard:
    Log("************************** Sam has killed 2 National Guards **********************");
    SendUnrealEvent('CameraA', 'Interaction_DeActivate');
    SendUnrealEvent('CameraB', 'Interaction_DeActivate');
    SendUnrealEvent('CameraC', 'Interaction_DeActivate');
    SendUnrealEvent('CameraD', 'Interaction_DeActivate');
    SendUnrealEvent('CameraE', 'Interaction_DeActivate');
    SendUnrealEvent('CameraF', 'Interaction_DeActivate');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, 1, PEDVMT_SetTo);
    SendUnrealEvent('ELambert', 'ZeroStats');
Hazard_F:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_SamIsAKiller_2", "Speech_0005L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_09Lam', 5, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SamIsAKiller_2", "Speech_0006L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_10Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SamIsAKiller_2", "Speech_0007L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_11Lam', 5, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SamIsAKiller_2", "Speech_0008L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_12Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Hazard_S:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_SamIsAKiller_2", "Speech_0009L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_010_97Lam', 5, 0, , 0, false);
    EndConversation(false);
end:
    End();
PEDEnd:
    End();
}

