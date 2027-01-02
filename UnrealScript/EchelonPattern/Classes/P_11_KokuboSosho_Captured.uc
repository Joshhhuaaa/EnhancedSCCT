//=============================================================================
// P_11_KokuboSosho_Captured
//=============================================================================
class P_11_KokuboSosho_Captured extends EPattern;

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
        if (P.name == 'EJapaneseSDFColonel0')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseSDFSoldier12')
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
    Log("This pattern handles the situation of Sam getting captured and interrogated.");
MilestoneCaptured:
    Log("Start of the capture event.");
    SendPatternEvent('Alarm', 'TheEndFromCapture');
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).BeenCaptured, 1, PEDVMT_SetTo);
    Sleep(2);
    FadeToBlack(false);
    SendUnrealEvent('Fujita', 'EyesClosed');
    SendUnrealEvent('kim', 'EyesClosed');
    SendUnrealEvent('Fujita', 'NoHearing');
    SendUnrealEvent('kim', 'NoHearing');
    Sleep(3);
    SendPatternEvent('Sec', 'GuardsLethal');
    SendUnrealEvent('ESam', 'Sam_Captured');
    SendUnrealEvent('ESam', 'Sam_Out');
    TriggerDynamicEvent('CaptureNavMeshMod');
    SendUnrealEvent('CaptureAIVolume');
    Teleport(1, 'ColonelA', false, false,);
    Teleport(2, 'SoldierA', false, false,);
    Goal_Default(1, GOAL_Wait, '1', 1, Vect(11031.132813, -5261.166992, -2911.000000), 'SamLookAt', 'ColonelA', , 'Lc11StCPFr0_CaptureAskZ', , 1000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '2', 1, Vect(11234.645508, -5375.054199, -2911.000000), 'SamLookAt', 'SoldierA', , , , 1000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(4);
    FadeToBlack(true);
    SendUnrealEvent('ESam', 'Sam_In');
    Sleep(1);
    SendPatternEvent('CapDia', 'MilestoneCapturedDialog');
    End();
MilestoneBCaptured:
    Log("Second part of captured pattern.");
    SendUnrealEvent('ESam', 'Sam_Out');
    FadeToBlack(false);
    Sleep(3);
    Teleport(1, 'ColonelB', false, false,);
    Teleport(2, 'SoldierB', false, false,);
    Goal_Default(1, GOAL_Wait, '3', 1, Vect(11074.253906, -5430.485352, -2911.000000), 'SamLookAt', 'ColonelB', , 'Lc11StCPFr0_CaptureAskZ', , 1000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '4', 1, Vect(11174.734375, -5391.104492, -2911.000000), , 'SoldierB', , 'Lc11StCPFr0_AskC', , 1000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(2);
    FadeToBlack(true);
    SendUnrealEvent('ESam', 'Sam_In');
    Sleep(1);
    SendPatternEvent('CapDia', 'MilestoneBCapturedDialog');
    End();
MilestoneCCaptured:
    Log("Third part of captured pattern.");
    SendUnrealEvent('ESam', 'Sam_Out');
    FadeToBlack(false);
    Sleep(3);
    FadeToBlack(true);
    SendUnrealEvent('ESam', 'Sam_In');
    Sleep(1);
    SendPatternEvent('CapDia', 'MilestoneCCapturedDialog');
    End();
MilestoneDCaptured:
    Log("Fourth part of captured pattern.");
    SendUnrealEvent('ESam', 'Sam_Out');
    FadeToBlack(false);
    Sleep(3);
    Teleport(1, 'ColonelC', false, false,);
    Teleport(2, 'SoldierC', false, false,);
    Goal_Default(1, GOAL_Wait, '5', 1, Vect(11056.208008, -5337.416016, -2911.000000), , 'ColonelC', , 'Lc11StCPFr0_MakeC', , 1000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '6', 1, Vect(10898.074219, -5250.834473, -2911.000000), , 'SoldierC', , , , 1000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Sleep(2);
    FadeToBlack(true);
    SendUnrealEvent('ESam', 'Sam_In');
    SendUnrealEvent('StockRoomDoor', 'Activate');
    SendUnrealEvent('StockRoomDoor', 'ToggleUse');
    SendUnrealEvent('SamGearBox', 'Toggle');
    Sleep(1);
    SendPatternEvent('CapDia', 'MilestoneDCapturedDialog');
    End();
SamFreesHimSelfCaptured:
    Log("Once Sam has lockpicked his cuffs and finished his free animation");
    SendUnrealEvent('Fujita', 'EyesOpened');
    SendUnrealEvent('kim', 'EyesOpened');
    SendUnrealEvent('Fujita', 'NormalHearing');
    SendUnrealEvent('kim', 'NormalHearing');
    SendUnrealEvent('Fujita', 'Stressable');
    SendUnrealEvent('kim', 'Stressable');
    SendUnrealEvent('FakeChairCollPops', 'Toggle');
    End();
GetGearCaptured:
    Log("When Sam picks up his gear back.");
    Sleep(1.50);
    FadeToBlack(false);
    Sleep(2);
    SendUnrealEvent('StockRoomDoor', 'ToggleUse');
    SendUnrealEvent('SamGearBox', 'Toggle');
    Sleep(3);
    FadeToBlack(true);
    Sleep(1);
    SendPatternEvent('Comm', 'AfterCaptureCommunications');
    End();
PEDEnd:
    End();
}

