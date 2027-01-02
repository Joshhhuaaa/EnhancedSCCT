//=============================================================================
// P_04_Penthouse_PopUp_Messages
//=============================================================================
class P_04_Penthouse_PopUp_Messages extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicInexperience.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('StopSleepSound');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('StopSleepSound');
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
        if (P.name == 'EDisplaceSoldier3')
            Members[1] = P.controller;
        if (P.name == 'EAIGenericNPC29')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EHelicopter0')
            SoundActors[0] = A;
        if (A.name == 'EDisplaceSoldier3')
            SoundActors[1] = A;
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
    Log("This pattern deals with all the pop ups launched during the game");
Start:
    Log("");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_PopUp_Messages", "POPUPMESSAGE_0009", false, false);
    End();
    Log("");
Helipad:
    Log("");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_PopUp_Messages", "POPUPMESSAGE_0011", false, false);
    End();
    Log("");
LowerFloor:
    Log("*************************** Lower Floor PoP Ups *****************");
    Log("************************ ON STOPPE L'HELICO ****************************");
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.StopAll_04Helico', SLOT_SFX);
    End();
StopSleepSound:
    Log("PoPUps******************************************(Label)****StopSleepSound");
	SoundActors[1].PlaySound(Sound'SCX_Barks_OrganicInexperience.Stop_random_INU_Org_Sno', SLOT_SFX);
    End();
    Log("");
MainFloor:
    Log("************************** Main Floor Pop-ups *********************");
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End');
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_PopUp_Messages", "POPUPMESSAGE_0004", false, false);
    End();
    Log("");
SecondFloor:
    Log("************************** Second Floor Pop-ups *********************");
    CheckVariables(V04_Penthouse(Level.VarObject).BP01, PEDOT_Equal, 0, 'SF_PO1');
    CheckVariables(V04_Penthouse(Level.VarObject).BP01_OK, PEDOT_Equal, 1, 'SF_PO1');
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_PopUp_Messages", "POPUPMESSAGE_0006", false, false);
    Sleep(4);
SF_PO1:
    CheckVariables(V04_Penthouse(Level.VarObject).PO1_done, PEDOT_Equal, 1, 'End');
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_PopUp_Messages", "POPUPMESSAGE_0007", false, false);
    End();
    Log("");
Patio:
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End');
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_PopUp_Messages", "POPUPMESSAGE_0012", false, false);
    End();
    Log("");
RoofTop:
    Log("****************** Roof Top pop ups ***********************");
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'RT_PO3');
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_PopUp_Messages", "POPUPMESSAGE_0014", false, false);
    Sleep(4);
RT_PO3:
    Log("");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_PopUp_Messages", "POPUPMESSAGE_0015", false, false);
    End();
    Log("");
ExtractionVolume:
    Log("POpUpMessage****************************ExtractionVolume**********************");
    SendUnrealEvent('ExtractionPopUpVolume1');
    SendUnrealEvent('ExtractionPopUpVolume2');
ExtractionPopUp:
    Log("****************** RoofTop_Exit  POPUP ***********************");
    PopUpMessage("Localization\\P_04_Penthouse", "P_04_Penthouse_PopUp_Messages", "POPUPMESSAGE_0016", false, false);
    End();
End:
    End();
PEDEnd:
    End();
}

