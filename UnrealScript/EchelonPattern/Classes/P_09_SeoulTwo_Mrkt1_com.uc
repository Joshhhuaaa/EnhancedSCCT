//=============================================================================
// P_09_SeoulTwo_Mrkt1_com
//=============================================================================
class P_09_SeoulTwo_Mrkt1_com extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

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
        if (P.name == 'ESouthKoreanSoldier3')
            Members[1] = P.controller;
        if (P.name == 'ESouthKoreanSoldier4')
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
    Log("controls communications in market 1");
under_fire:
    Log("under fire!");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_01Tsi', 2, , , 0, true);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_02Man', 1, , , 0, true);
    EndConversation(false);
    End();
under_fire2:
    Log("under fire 2!");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_03Man', 1, , , 0, true);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_04Chu', 2, , , 0, true);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_05Man', 1, , , 0, true);
    Sleep(4);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_06Man', 1, , , 0, true);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_07Tsi', 2, , , 0, true);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_08Man', 1, , , 0, true);
    EndConversation(false);
    End();
under_fire_sam:
    Log("under fire sam");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_08Man', 1, , , 0, true);
    Talk(Sound'SCX_Voice_09Seoul2.Play_SPC_09_010_10Tsi', 2, , , 0, true);
    EndConversation(false);
PEDEnd:
    End();
}

