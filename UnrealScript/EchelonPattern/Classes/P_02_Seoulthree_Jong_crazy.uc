//=============================================================================
// P_02_Seoulthree_Jong_crazy
//=============================================================================
class P_02_Seoulthree_Jong_crazy extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_52Seoul3.uax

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
        if (P.name == 'EPolitician1')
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
jong_crazy:
    Log("When we get near the cyber cafe, we trigger Jong's random speeches.");
    JumpRandom('random1', 0.50, 'random2', 1.00, , , , , ,);
    End();
random1:
    Log("Since the jump random cannot have 6 values, it is cut in half. FIRST HALF.");
    JumpRandom('r_speech1', 0.33, 'r_speech2', 0.66, 'r_speech3', 0.99, 'end_random_speech', 1.00, ,);
    End();
random2:
    Log("Since the jump random cannot have 6 values, it is cut in half. SECOND HALF");
    JumpRandom('r_speech4', 0.33, 'r_speech5', 0.66, 'r_speech6', 0.99, 'end_random_speech', 1.00, ,);
    End();
r_speech1:
    Log("Random speech 1");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_040_01Jon', 1, , , 0, false);
    EndConversation(false);
    Sleep(3 + FRand() * (7.5 - 3));
    Jump('random2');
    End();
r_speech2:
    Log("Random speech 2");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_040_02Jon', 1, , , 0, false);
    EndConversation(false);
    Sleep(3 + FRand() * (7.5 - 3));
    Jump('random2');
    End();
r_speech3:
    Log("Random speech 3");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_040_03Jon', 1, , , 0, false);
    EndConversation(false);
    Sleep(3 + FRand() * (7.5 - 3));
    Jump('random2');
    End();
r_speech4:
    Log("Random speech 4");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_040_04Jon', 1, , , 0, false);
    EndConversation(false);
    Sleep(3 + FRand() * (7.5 - 3));
    Jump('random1');
    End();
r_speech5:
    Log("random speech 5");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_040_05Jon', 1, , , 0, false);
    EndConversation(false);
    Sleep(3 + FRand() * (7.5 - 3));
    Jump('random1');
    End();
r_speech6:
    Log("random speech 6");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_040_06Jon', 1, , , 0, false);
    EndConversation(false);
    Sleep(3 + FRand() * (7.5 - 3));
    Jump('random1');
    End();
end_random_speech:
    Log("When Jong gets triggered by the players, we stop the random speeches");
    End();
PEDEnd:
    End();
}

