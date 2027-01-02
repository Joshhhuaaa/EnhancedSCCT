//=============================================================================
// P_08_SeoulOne_NK_Propaganda
//=============================================================================
class P_08_SeoulOne_NK_Propaganda extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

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
    Log("North Korean propaganda broadcasts");
Propaganda:
    Log("Propaganda: random silence duration");
    Sleep(5 + FRand() * (10 - 5));
Propaganda_Random:
    JumpRandom('Propaganda_01', 0.25, 'Propaganda_02', 0.50, 'Propaganda_03', 0.75, 'Propaganda_04', 1.00, ,);
    End();
Propaganda_01:
    Log("");
    Speech(Localize("P_08_SeoulOne_NK_Propaganda", "Speech_0001L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_SPC_08_010_01Voi', 0, 0, , 0, false);
    EndConversation(false);
    Jump('Propaganda');
Propaganda_02:
    Log("");
    Speech(Localize("P_08_SeoulOne_NK_Propaganda", "Speech_0002L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_SPC_08_010_02Voi', 0, 0, , 0, false);
    EndConversation(false);
    Jump('Propaganda');
Propaganda_03:
    Log("");
    Speech(Localize("P_08_SeoulOne_NK_Propaganda", "Speech_0003L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_SPC_08_010_03Voi', 0, 0, , 0, false);
    EndConversation(false);
    Jump('Propaganda');
Propaganda_04:
    Log("");
    Speech(Localize("P_08_SeoulOne_NK_Propaganda", "Speech_0004L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_SPC_08_010_04Voi', 0, 0, , 0, false);
    EndConversation(false);
    Jump('Propaganda');
THE_END_Propaganda:
    End();
PEDEnd:
    End();
}

