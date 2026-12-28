//=============================================================================
// P_10_Bathhouse_LightShutters
//=============================================================================
class P_10_Bathhouse_LightShutters extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Pattern_12;
var int Pattern_123;
var int Pattern_1234;
var int Pattern_23;
var int Pattern_234;
var int Pattern_34;
var int Pattern_341;
var int Pattern_41;
var int Pattern_412;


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

    strOutput = strOutput @ "Pattern_12 =" @ Pattern_12 $ "LINE_BREAK";
    strOutput = strOutput @ "Pattern_123 =" @ Pattern_123 $ "LINE_BREAK";
    strOutput = strOutput @ "Pattern_1234 =" @ Pattern_1234 $ "LINE_BREAK";
    strOutput = strOutput @ "Pattern_23 =" @ Pattern_23 $ "LINE_BREAK";
    strOutput = strOutput @ "Pattern_234 =" @ Pattern_234 $ "LINE_BREAK";
    strOutput = strOutput @ "Pattern_34 =" @ Pattern_34 $ "LINE_BREAK";
    strOutput = strOutput @ "Pattern_341 =" @ Pattern_341 $ "LINE_BREAK";
    strOutput = strOutput @ "Pattern_41 =" @ Pattern_41 $ "LINE_BREAK";
    strOutput = strOutput @ "Pattern_412 =" @ Pattern_412 $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceBodyguard1')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseServant0')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Pattern_12 = 0;
    Pattern_123 = 0;
    Pattern_1234 = 0;
    Pattern_23 = 0;
    Pattern_234 = 0;
    Pattern_34 = 0;
    Pattern_341 = 0;
    Pattern_41 = 0;
    Pattern_412 = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartLightShuttersPattern:
    Log("This patterns handles the shutters in the restaurant. The sequence is randomized and time based.");
ResetShutters:
    Log("Closes all the shutters.");
    CheckNPCState(1, 'StopLightShuttersPattern', NPCState_Dead);
    CheckNPCState(1, 'StopLightShuttersPattern', NPCState_Unconscious);
    CheckVariables(V10_Bathhouse(Level.VarObject).UpdateLightShuttersPattern, PEDOT_Equal, 0, 'StopLightShuttersPattern');
    SendUnrealEvent('X10_Shutters01', 'Deactivate');
    SendUnrealEvent('X10_Shutters02', 'Deactivate');
    SendUnrealEvent('X10_Shutters03', 'Deactivate');
    SendUnrealEvent('X10_Shutters04', 'Deactivate');
    SendUnrealEvent('StaticMeshActor_Restaurant_Shutters12', 'UnHide');
    SendUnrealEvent('StaticMeshActor_Restaurant_Shutters34', 'UnHide');
SelectShuttersPattern:
    Log("Random pick shutters state.");
    JumpRandom('SetShuttersPatternsTo_12', 0.50, 'SetShuttersPatternsTo_34', 1.00, , , , , ,);
SetShuttersPatternsTo_12:
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).LightShuttersPatternNumber, 12, PEDVMT_SetTo);
    Log("SHUTTERS 12!!!!!!!!!!");
    TriggerDynamicEvent('Restaurant_Lad_12');
    Teleport(2, 'EInfoPoint_Restaurant_Ladder_12_LookUp', false, false,);
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).LightShuttersPatternNumber, 12, PEDVMT_SetTo);
    SendPatternEvent('P_10_Bathhouse_LightShutters_Repair', 'StartLightShuttersRepairPattern');
    End();
SetShuttersPatternsTo_34:
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).LightShuttersPatternNumber, 34, PEDVMT_SetTo);
    Log("SHUTTERS 34!!!!!!!!!!");
    TriggerDynamicEvent('Restaurant_Lad_23');
    Teleport(2, 'EInfoPoint_Restaurant_Ladder_34_LookUp', false, false,);
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).LightShuttersPatternNumber, 34, PEDVMT_SetTo);
    SendPatternEvent('P_10_Bathhouse_LightShutters_Repair', 'StartLightShuttersRepairPattern');
StopLightShuttersPattern:
    End();
PEDEnd:
    End();
}

