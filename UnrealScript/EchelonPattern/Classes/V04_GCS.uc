//=============================================================================
// V04_GCS
//=============================================================================
class V04_GCS extends EVariable;

var int AgentInjectedAntidote;
var int AllBombsDisarmed;
var int BombADisarmed;
var int BombBDisarmed;
var int BombCDisarmed;
var int CheckChemical;
var int ChuHangedUpPhone;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "AgentInjectedAntidote =" @ AgentInjectedAntidote $ "LINE_BREAK";
    strOutput = strOutput @ "AllBombsDisarmed =" @ AllBombsDisarmed $ "LINE_BREAK";
    strOutput = strOutput @ "BombADisarmed =" @ BombADisarmed $ "LINE_BREAK";
    strOutput = strOutput @ "BombBDisarmed =" @ BombBDisarmed $ "LINE_BREAK";
    strOutput = strOutput @ "BombCDisarmed =" @ BombCDisarmed $ "LINE_BREAK";
    strOutput = strOutput @ "CheckChemical =" @ CheckChemical $ "LINE_BREAK";
    strOutput = strOutput @ "ChuHangedUpPhone =" @ ChuHangedUpPhone $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    AgentInjectedAntidote = 0;
    AllBombsDisarmed = 0;
    BombADisarmed = 0;
    BombBDisarmed = 0;
    BombCDisarmed = 0;
    CheckChemical = 0;
    ChuHangedUpPhone = 0;
}

