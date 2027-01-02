//=============================================================================
// P_04_Penthouse_CamerasRestantes
//=============================================================================
class P_04_Penthouse_CamerasRestantes extends EPattern;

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
        if (P.name == 'EAIGenericNPC29')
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
    Log("Ce pattern s'occupe des messages donnees a chaque fois qu'une camera a ete hackee.");
    Log("A chaque fois qu'une camera est hackee, le meme pattern event est lance.");
CompteARebours:
    Log("********************************* Le decompte commence *************************");
    CheckVariables(V04_Penthouse(Level.VarObject).PluKe5, PEDOT_Equal, 1, '4');
5:
    Log("************************ plus que 5 cameras a hacker ! ***************************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).PluKe5, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , false, false);
    Speech(Localize("P_04_Penthouse_CamerasRestantes", "Speech_0001L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_01Red', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_CamerasRestantes", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_02Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Fivetogo_S:
    Log("*************** 5 to go summary ***************");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_CamerasRestantes", "Speech_0005L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
4:
    CheckVariables(V04_Penthouse(Level.VarObject).PluKe4, PEDOT_Equal, 1, '3');
    Log("*************************** Plus que 4 cameras a hacker ! **************************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).PluKe4, 1, PEDVMT_SetTo);
    End();
3:
    CheckVariables(V04_Penthouse(Level.VarObject).PluKe3, PEDOT_Equal, 1, '2');
    Log("************************ Plus que 3 cameras a hacker ! **************************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).PluKe3, 1, PEDVMT_SetTo);
    End();
2:
    CheckVariables(V04_Penthouse(Level.VarObject).PluKe2, PEDOT_Equal, 1, '1');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).PluKe2, 1, PEDVMT_SetTo);
    Log("*************************** Plus que 2 cameras a hacker ! ***************************");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_CamerasRestantes", "Speech_0003L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_03Red', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_CamerasRestantes", "Speech_0004L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_COM_04_210_04Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
1:
    CheckVariables(V04_Penthouse(Level.VarObject).PluK1, PEDOT_Equal, 1, '0');
    Log("***************************** Plus qu'une camera a hacker ! *************************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).PluK1, 1, PEDVMT_SetTo);
    End();
0:
    Log("******************************** toutes les cameras ont ete hackees ********************************");
    Sleep(2);
    End();
PEDEnd:
    End();
}

