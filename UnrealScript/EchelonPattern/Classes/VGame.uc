//=============================================================================
// VGame
//=============================================================================
class VGame extends EVariable;

var int BankSecondaryObjDone;
var int BathhouseSecondaryObjDone;
var int CargoShipSecondaryObjDone;
var int g00VisitA;
var int g00VisitB;
var int g00VisitC;
var int g01SndObjDone;
var int g02SndObjDone;
var int g03SndObjDone;
var int g04SndObjDone;
var int g05SndObjDone;
var int g06SndObjDone;
var int g07SndObjDone;
var int g08OppObjDone;
var int g08SndObjDone;
var int g09SndObjDone;
var int g10SndObjDone;
var int GameVar1;
var int GameVar2;
var int GameVar3;
var int GameVar4;
var int SecondaryObjBumped;


// GetGameVariableValueStrings
function String GetGameVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "BankSecondaryObjDone =" @ BankSecondaryObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "BathhouseSecondaryObjDone =" @ BathhouseSecondaryObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "CargoShipSecondaryObjDone =" @ CargoShipSecondaryObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g00VisitA =" @ g00VisitA $ "LINE_BREAK";
    strOutput = strOutput @ "g00VisitB =" @ g00VisitB $ "LINE_BREAK";
    strOutput = strOutput @ "g00VisitC =" @ g00VisitC $ "LINE_BREAK";
    strOutput = strOutput @ "g01SndObjDone =" @ g01SndObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g02SndObjDone =" @ g02SndObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g03SndObjDone =" @ g03SndObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g04SndObjDone =" @ g04SndObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g05SndObjDone =" @ g05SndObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g06SndObjDone =" @ g06SndObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g07SndObjDone =" @ g07SndObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g08OppObjDone =" @ g08OppObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g08SndObjDone =" @ g08SndObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g09SndObjDone =" @ g09SndObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "g10SndObjDone =" @ g10SndObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "GameVar1 =" @ GameVar1 $ "LINE_BREAK";
    strOutput = strOutput @ "GameVar2 =" @ GameVar2 $ "LINE_BREAK";
    strOutput = strOutput @ "GameVar3 =" @ GameVar3 $ "LINE_BREAK";
    strOutput = strOutput @ "GameVar4 =" @ GameVar4 $ "LINE_BREAK";
    strOutput = strOutput @ "SecondaryObjBumped =" @ SecondaryObjBumped $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    BankSecondaryObjDone = 0;
    BathhouseSecondaryObjDone = 0;
    CargoShipSecondaryObjDone = 0;
    g00VisitA = 0;
    g00VisitB = 0;
    g00VisitC = 0;
    g01SndObjDone = 0;
    g02SndObjDone = 0;
    g03SndObjDone = 0;
    g04SndObjDone = 0;
    g05SndObjDone = 0;
    g06SndObjDone = 0;
    g07SndObjDone = 0;
    g08OppObjDone = 0;
    g08SndObjDone = 0;
    g09SndObjDone = 0;
    g10SndObjDone = 0;
    GameVar1 = 0;
    GameVar2 = 0;
    GameVar3 = 0;
    GameVar4 = 0;
    SecondaryObjBumped = 0;
}

