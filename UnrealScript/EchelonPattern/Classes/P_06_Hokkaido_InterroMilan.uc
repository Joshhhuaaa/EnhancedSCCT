//=============================================================================
// P_06_Hokkaido_InterroMilan
//=============================================================================
class P_06_Hokkaido_InterroMilan extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int InterroDone;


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

    strOutput = strOutput @ "InterroDone =" @ InterroDone $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EMilanNedich0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    InterroDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles the interrogation with Milan Nedish");
NedichInterroA:
    Log("This version is used if Fisher manages to get Nedich discreetly in the Central Palace");
    CheckVariables(InterroDone, PEDOT_Equal, 1, 'NedichInterroLoop');
    ChangeVariableValue(InterroDone, 1, PEDVMT_SetTo);
    CheckVariables(V06_Hokkaido(Level.VarObject).DetectedInPalace, PEDOT_Equal, 1, 'NedichInterroB');
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_02Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_04Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_06Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_08Ned', 1, , , 0, false);
    Jump('NedichInterroC');
    End();
NedichInterroB:
    Log("This version is used if Fisher gets Nedich after being detected in the Central Palace");
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_10Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_11Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_12Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_13Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_14Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_15Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_16Ned', 1, , , 0, false);
    Jump('NedichInterroC');
    End();
NedichInterroC:
    Log("Both of the above versions jump to here.");
    CheckVariables(V06_Hokkaido(Level.VarObject).NedichAtHelipad, PEDOT_Equal, 1, 'NedichInterroD');
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_17Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_18Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_19Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_20Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_21Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_22Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_23Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_24Ned', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).B_InterroMilan_Done, 1, PEDVMT_SetTo);
    End();
NedichInterroD:
    Log("This version is used if Fisher gets Nedich at the helicopter");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_25Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_26Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_27Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_28Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_29Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_30Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_31Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_32Ned', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_33Fis', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).B_InterroMilan_Done, 1, PEDVMT_SetTo);
    End();
NedichInterroLoop:
    Log("These lines randomly loop at the end of the interrogation if continued");
    JumpRandom('NedichRandomA', 0.50, 'NedichRandomB', 1.00, , , , , ,);
NedichRandomA:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_34Ned', 1, , , 0, false);
    EndConversation(false);
    End();
NedichRandomB:
    Log("");
    Talk(Sound'SCX_Voice_06Hokkaido.Play_INT_06_000_35Ned', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

