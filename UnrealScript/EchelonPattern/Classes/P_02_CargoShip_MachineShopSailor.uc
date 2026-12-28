//=============================================================================
// P_02_CargoShip_MachineShopSailor
//=============================================================================
class P_02_CargoShip_MachineShopSailor extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_MaskingSound.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int EmitterActive;
var int NPCDeadOrKo;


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

    strOutput = strOutput @ "EmitterActive =" @ EmitterActive $ "LINE_BREAK";
    strOutput = strOutput @ "NPCDeadOrKo =" @ NPCDeadOrKo $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ECargoShipSailor9')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    EmitterActive = 0;
    NPCDeadOrKo = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartMachineShopSailorScript:
    Log("P_MachineShopSailor****************(Label)**StartMachineShopSailorScript");
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'LC02StNmFd_Grnd01', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
LoopDrilingAnim:
    Log("P_MachineShopSailor****************(Label)******LoopDrilingAnim");
    SendPatternEvent('Doctor', 'CheckMachineShopSailor');
    SendUnrealEvent('MashineShopEmitter');
    ChangeVariableValue(EmitterActive, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, 'SailorWait2', 9, , 'MachineShopFocus', , , 'LC02StNmFd_Grnd02', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , true);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Play_random_Sfx_Drill_Action', SLOT_SFX, 0.0f, FADE_LINEAR, 80.0f, true);
    Sleep(1.5);
    SendUnrealEvent('MashineShopEmitter');
    ChangeVariableValue(EmitterActive, 0, PEDVMT_SetTo);
    Sleep(0.4);
    SendUnrealEvent('MashineShopEmitter');
    ChangeVariableValue(EmitterActive, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Play_random_Sfx_Drill_Action', SLOT_SFX, 0.0f, FADE_LINEAR, 80.0f, true);
    Sleep(1.5);
    SendUnrealEvent('MashineShopEmitter');
    ChangeVariableValue(EmitterActive, 0, PEDVMT_SetTo);
    Sleep(0.4);
    SendUnrealEvent('MashineShopEmitter');
    ChangeVariableValue(EmitterActive, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Play_random_Sfx_Drill_Action', SLOT_SFX, 0.0f, FADE_LINEAR, 80.0f, true);
    Sleep(1.4);
    SendUnrealEvent('MashineShopEmitter');
    ChangeVariableValue(EmitterActive, 0, PEDVMT_SetTo);
    ResetGoals(1, 'SailorWait2');
    Goal_Set(1, GOAL_Anim, 'LoopAnim', 8, , 'MachineShopFocus', , , 'LC02StNmFd_Grnd03', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , true);
    WaitForGoal(GOAL_Anim, 1, 'LoopDrilingAnim', 'LoopAnim');
    Jump('LoopDrilingAnim');
    End();
StopDrilingGrab:
    Log("P_MachineShopSailor****************(Label)******StopDrilingGrab");
    ChangeVariableValue(NPCDeadOrKo, 1, PEDVMT_SetTo);
    CheckVariables(EmitterActive, PEDOT_Equal, 0, 'EmitterOff');
    Log("P_MachineShopSailor****************(Comment)*********TurnEmitterOff");
    SendUnrealEvent('MashineShopEmitter');
    ChangeVariableValue(EmitterActive, 0, PEDVMT_SetTo);
    End();
StopDrilingDeadOrKo:
    Log("P_MachineShopSailor****************(Label)******StopDrilingDeadOrKo");
    ChangeVariableValue(NPCDeadOrKo, 1, PEDVMT_SetTo);
    CheckVariables(EmitterActive, PEDOT_Equal, 0, 'EmitterOff');
    Log("P_MachineShopSailor****************(Comment)*********TurnEmitterOff");
    SendUnrealEvent('MashineShopEmitter');
    ChangeVariableValue(EmitterActive, 0, PEDVMT_SetTo);
    End();
StopDrilingDestract:
    Log("P_MachineShopSailor****************(Label)******StopDrilingDestract");
    CheckVariables(EmitterActive, PEDOT_Equal, 0, 'EmitterOff');
    Log("P_MachineShopSailor****************(Comment)*********TurnEmitterOff");
    SendUnrealEvent('MashineShopEmitter');
    ChangeVariableValue(EmitterActive, 0, PEDVMT_SetTo);
    End();
EmitterOff:
    Log("P_MachineShopSailor****************(Comment)**********EmitterOff");
    End();
PEDEnd:
    End();
}

