//=============================================================================
// P_04_Penthouse_DvorakPuzzleLose
//=============================================================================
class P_04_Penthouse_DvorakPuzzleLose extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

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
        if (P.name == 'EDvorakTechnicianGnome0')
            Members[1] = P.controller;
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
    Log("This pattern is launched when a tube over heated");
Lose:
    Log("******************** A tube over heated ***************");
    SendUnrealEvent('Interac_MainServer', 'Interaction_Activate');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Sam_Loses, 1, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_seer, PEDOT_Equal, 1, 'Fail_Grim');
    CheckVariables(V04_Penthouse(Level.VarObject).Gnome_killed, PEDOT_Equal, 1, 'Fail_Grim');
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_rude, PEDOT_Equal, 1, 'Fail_Grim');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 1, 'Fail_Gnome');
AskForHelp:
    Log("*************** Sam must ask for Gnome's help *****************");
    SendPatternEvent('G_L', 'Gnome_Bypassed');
    End();
Fail_Gnome:
    Log("**************** Gnome message failure *****************");
Fail:
    Log("********************* time-out on a tube *************************");
    BeginConversation(TR_GNOME, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_44Gno', 1, , , 0, false);
    EndConversation(false);
    End();
Fail_Grim:
    Log("******************** Grim message failure *********************");
    SendPatternEvent('G_L', 'Gnome_useless');
End:
    End();
PEDEnd:
    End();
}

