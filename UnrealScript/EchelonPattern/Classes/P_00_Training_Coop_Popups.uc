//=============================================================================
// P_00_Training_Coop_Popups
//=============================================================================
class P_00_Training_Coop_Popups extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ComputerPopupDone;
var int DeathPopup_Done;
var int TomoeNagePopup_Done;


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

    strOutput = strOutput @ "ComputerPopupDone =" @ ComputerPopupDone $ "LINE_BREAK";
    strOutput = strOutput @ "DeathPopup_Done =" @ DeathPopup_Done $ "LINE_BREAK";
    strOutput = strOutput @ "TomoeNagePopup_Done =" @ TomoeNagePopup_Done $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    if (!bInit)
    {
		bInit = true;
    ComputerPopupDone = 0;
    DeathPopup_Done = 0;
    TomoeNagePopup_Done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles all the popups in the training map");
MTR_00_000_02:
    Log("Co-op Moves are always Initiated by one Agent, Completed by the other, and then Performed.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0001", true, false);
    End();
MTR_00_000_03:
    Log("When a move has been Initiated, the Co-op Move Icon will appear on the screen to inform you there is an action to be Completed. To cancel a Co-op Move, simply press the Black Button again.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0008", true, false);
    End();
MTR_00_000_10:
    Log("To Initiate a Short Scale, one Agent must Crouch (B) and position himself facing away from a wall, under a ledge or under a pipe and press the Black Button.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0003", true, false);
    End();
MTR_00_000_11:
    Log("To Complete a Short Scale, the other Agent must approach the first and press the Black Button. This will Perform the move.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0010", true, false);
    Jump('MTR_00_000_03');
    End();
MTR_00_000_04:
    Log("To Initiate the Share Equipment move, stand next to the other Agent and Interact (A).");
    Log("To Complete the Share Equipment move, the other Agent must Interact (A). This will Perform the move and transfer the selected inventory item. Only inventory items marked with a dot can be shared.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0011", true, false);
    End();
MTR_00_000_037:
    Log("To temporarily deactivate electronic devices, equip your secondary weapon and Pull and Hold the Left Trigger. The device will stay disabled while you are targeting it, until the charge of the Jammer runs out, or until you move.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0023", true, false);
    End();
MTR_00_000_06:
    Log("To Initiate the Tomoe Nage move and throw the other Agent, face the other agent in a standing position and press the Black Button. Once in position, move the Right Thumbstick to position the target.");
    CheckVariables(V00_Training_COOP(Level.VarObject).TomoeNageLasers_Failed, PEDOT_Equal, 0, 'StopPattern');
TomoeNageShortCut:
    Log("for the first tomoe nage, we never remove the popup");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0012", true, false);
    End();
MTR_00_000_07:
    Log("To Complete the Tome Nage, the other Agent must approach the first and press the Black Button. If you throw your partner into an enemy, the enemy will be knocked unconscious.");
    Log("Already Set in map");
    CheckVariables(V00_Training_COOP(Level.VarObject).TomoeNageLasers_Failed, PEDOT_Equal, 0, 'StopPattern');
    CheckVariables(TomoeNagePopup_Done, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(TomoeNagePopup_Done, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0013", true, false);
    End();
MTR_00_000_12:
    Log("While hanging from a ledge or a pipe, the Agent can press the Black Button to Initiate the Climb on Teammate move. The other agent can Complete the Climb on Teammate move by standing beneath him and pressing the Black Button. This will Perform the move.");
    Log("Already Set in map.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0015", true, false);
    End();
MTR_00_000_17:
    Log("To Initiate an Inverted Descent, the first Agent has to position himself near the hole and Interact (A).");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0004", true, false);
    End();
MTR_00_000_18:
    Log("To Complete an Inverted Descent, the other Agent has to position himself facing the first and Interact (A).");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0016", true, false);
    End();
MTR_00_000_19:
    Log("While in an Inverted Descent, the top Agent can raise or lower his partner by pulling the Triggers. The agent on the rope can get cover by pulling the Left Trigger.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0017", true, false);
    Jump('MTR_00_000_20');
    End();
MTR_00_000_20:
    Log("While hanging in an Inverted Descent, you can perform different actions using Interact (A) you can access computers, grab guards and also use your secondary weapon.");
    Log("Already Set in map");
    Sleep(2);
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0018", true, false);
    End();
MTR_00_000_25:
    Log("To pass through a door locked with two retinal scanners, each Agent must simultaneously use a guard on one of the retinal scanners.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0005", true, false);
    Jump('MTR_00_000_26');
    End();
MTR_00_000_26:
    Log("If either one of the Agents is unable to find a guard, then one (or both) of the scanners will need to be hacked. This is dangerous.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0019", true, false);
    End();
MTR_00_000_33:
    Log("To Initiate a Dual Rappel, one Agent must Interact (A) while in the Dual Rappelling zone.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0006", true, false);
    End();
MTR_00_000_34:
    Log("To Complete a Dual Rappel, approach the rope or the other Agent and Interact (A). This will Perform the move.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0020", true, false);
    End();
MTR_00_000_35:
    Log("The Agent at the top can move from side to side by pulling the Left or Right Trigger.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0021", true, false);
    Jump('MTR_00_000_36');
    End();
MTR_00_000_36:
    Log("The Agent on the rope can move Up or Down and use his weapon normally.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0022", true, false);
    End();
MTR_00_000_43:
    Log("Using the headset in the coop mode can have a direct impact in your session. If you speak loud, you will be detected by the guards around you.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0051", true, false);
    Jump('MTR_00_000_44');
    End();
MTR_00_000_44:
    Log("If you don't use the headset, an automatic communication system will be launched. While in specific moves, Click and Hold the Left Thumbstick and move it in the appropriate direction to send the communication to your partner.");
    Log("Already Set in map");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0052", true, false);
    End();
MTR_00_000_50:
    Log("If one Agent goes down, the other can get close to him and Heal him by Pressing Interact (A). each Agent carries one Adrenaline Boost, so the Revive move can only be performed twice per mission.");
    Log("Already Set in map");
    CheckVariables(DeathPopup_Done, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(DeathPopup_Done, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0058", true, false);
    End();
    Log("SWITCHES POPUPS");
SWITCH_01:
    Log("Co-op moves are always Initiated by one Agent, Completed by the other, and then Performed.");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_01_Done');
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0024", true, false);
    Log("When a move has been Initiated, the Co-op Move Icon will appear on the screen to inform you there is an action to be Completed. To cancel a coop move, simply press the black button again.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0025", true, false);
    Log("To Initiate a Short Scale, one Agent must Crouch (B) and position himself below a wall, ledge or pipe and press the Black Button.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0026", true, false);
    Log("To Complete a Short Scale, the other Agent must approach the first and press the Black Button. This will Perform the move.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0027", true, false);
    End();
SWITCH_02:
    Log("To Initiate the Share Equipment move, stand next to the other Agent and Interact (A). To Complete the Share Equipment move, the other Agent must Interact (A). This will Perform the move and transfer the selected inventory item.");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_01_Done');
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0028", true, false);
    End();
SWITCH_03:
    Log("To temporarily deactivate electronic devices, equip your secondary weapon and pull and Hold the Left Trigger. The device will stay disabled while you are targeting it, until the charge of the Jammer runs out, or until you move.");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_01_Done');
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0029", true, false);
    End();
SWITCH_04:
    Log("To Initiate the Tome Nage move and throw the other Agent, face the other agent in a standing position then press the Black Button. Once in position, move the right thumbstick to move the target in the desired position.");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_01_Done');
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0030", true, false);
    Log("To Complete the Tome Nage, the other Agent must approach the first and press the Black Button. If you throw your partner into an enemy, the enemy will be knocked unconscious.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0031", true, false);
    End();
SWITCH_05:
    Log("While hanging from a ledge or a pipe, the Agent can press the Black Button to Initiate the Climb on Teammate move. The other agent can complete the Climb on Teammate move by standing beneath him and pressing the Black Button. This will Perform the move.");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_01_Done');
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0032", true, false);
    End();
SWITCH_06:
    Log("To Initiate an Inverted Descent, the first agent has to position himself near the hole and Interact (A).");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_01_Done');
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0033", true, false);
    Log("To Complete an Inverted Descent, the other agent has to position himself facing his partner and Interact (A).");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0034", true, false);
    Log("To Complete an Inverted Descent, position yourself facing your partner and Interact (A).");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0035", true, false);
    Log("While hanging in an Inverted Descent, you can perform different actions using interact (A) you can access computers, grab on a guard and also use your secondary weapon.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0036", true, false);
    End();
SWITCH_07:
    Log("To unlock dual retinal scanners, each Agent will need to have a guard to use on the retinal Scanner, and they will need to force the guards onto the scanners at the same time.");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_01_Done');
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0037", true, false);
    Log("If either one of the Agents is unable to find a guard, then one (or both) of the scanners will need to be hacked. This is dangerous.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0038", true, false);
    End();
SWITCH_08:
    Log("To Initiate a Dual Rappel, one Agent must Interact (A) while in the Dual Rappelling zone.");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_01_Done');
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0039", true, false);
    Log("To Complete a Dual Rappel, approach the rope or the other Agent and Interact (A). This will Perform the move.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0040", true, false);
    Log("The Agent at the top can move from side to side by pulling the Left or Right Trigger.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0041", true, false);
    Log("The Agent on the rope can move Up or Down and use his weapon normally.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0042", true, false);
SWITCH_09:
    Log("Using the headset in the coop mode can have a direct impact in your session. If you speak loud, you will be detected by the guards around you.");
    SendPatternEvent('GoalsActiv', 'OBJ_00_P_01_Done');
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0059", true, false);
    Log("If you don't use the headset, an automatic communication system will be launched. While in specific moves, Click and Hold the Left Thumbstick and move it in the appropriate direction to send the communication to your partner.");
    PopUpMessage("Localization\\P_00_Training_COOP", "P_00_Training_Coop_Popups", "POPUPMESSAGE_0060", true, false);
    End();
StopPattern:
    End();
PEDEnd:
    End();
}

