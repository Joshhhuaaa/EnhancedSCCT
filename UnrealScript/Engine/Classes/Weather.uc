class Weather extends Object
		editinlinenew
		hidecategories(Object)
		DontSortProp
		native;

/////////////////////////////////////////
// Weather Element Transition structures
/////////////////////////////////////////

// weather material
struct native WeatherMaterTransit
{
	var() EMaterialState    weatherMater;
	var() float             transitTime;
	var() float             startupTime;
};

// RainDropMaterial
struct native RainDropTransit
{
	var() float     rainDropFactor;
	var() float     transitTime;
	var() float     startupTime;
};

// RainVolumes
struct native RainVolumeTransit
{
	var() float     transitTime;
	var() float     startupTime;
};

// Rain accum object
struct native RainAccumObject
{
	var() Actor         actor;
	var() float         maxZDisplacement;
	var float           oriZ;
};

/////////////////////////////////
// Weather State script info
/////////////////////////////////
struct native WeatherInfo
{
	var()   name        weatherName;
	var()   float       duration;
	var()   Sound       sounds[4];
	//var()   Sound       stopSounds[4];   // temp till we get that stopandgo event
	var()   float       rainAccumFactor;    // rain accumulation progression ( = 1/seconds to reach maxZDisplacement )
	var()   float       humidFactor;        // 1/seconds to reach max/min humidity starting from 0 (neutral humidity)

	// unused
	//var     float       windFactor;
	//var     float       temperature;
	//var     float       cloudFactor;
	//var     float       thunderFactor;

	var() WeatherMaterTransit   weatherMaterTransit;
	var() RainDropTransit       rainDropTransit;
	var() RainVolumeTransit     rainVolumesTransit;

	// .. more to come
};

/////////////////////////////
// weather state
// (current weather)
/////////////////////////////
struct native WeatherState
{
	var name        prevWeatherName;
	var WeatherInfo info;

	// maybe we should keep the whole info data of the previous weather
	// but for now we just need the previous weather material state
	var EMaterialState  previousWeatherMater;

	var float       humidity;
	var float       windAmbient;
	var float       rainAccum;

	var float       elapsed;
};

// current weather iteration
var() int currentWeatherIdx;
// Will run the weather states sequence (if elapsed > duration -> next weather)
var() bool RunSequence;
// Will perform specified transition between weather states (if false, next weather will abruptly appear)
var() bool transitionOn;
// randomize each iteration
var() bool weatherSequenceRandom;
// global "dryoff" time value for pawns moving out of rain
var() float DynObjectsDryOffTime;

var() array<Actor>              weatherActors;      // actors like rainvolumes, windemitters, lightning, ...
var() array<Actor>              staticAffectees;    // will call TickWeather/ApplyWeather on staticAffectees
var() array<RainAccumObject>    rainAccumObjects;
var() bool affectAllRainDropShaders;                // should or not affect all raindrop shaders
var() array<RainDropShader>     rainDropShaders;    // Specific rain drop shaders whose RainDropCount should be change by this weather.

// the sequence of weather states to play
var() array<WeatherInfo>   weatherSequence;

////////////////////
// Not editable vars
////////////////////

// defaults to false; levelinfo's weather will be change to bGlobal in levelinfo's postEditChange
var bool bGlobal;

// cur weather state info
var WeatherState  curWeather;

// raindrop shaders
var transient array<RainDropShader> visibleRainDropShaders;

// runtime vars
var int           lastWeatherIdx;
var LevelInfo     m_levelInfo;
var float         curRainDropNum;
var LinInterpol   rainDropNumInterpol;
var LinInterpol   weatherMaterInterpol;
var array<Actor>  dynamicAffectees;               // will call ApplyWeather on dynamicAffectees

// when some actors owns this weather (sprinklers)
var Actor         Owner;

////////////////////
// Editor only stuff
////////////////////
// we backup some moveable objects to determine when they are added
// or removed to reposition them at their original location
var transient array<RainAccumObject>    ed_lastRainAccumObjects;


////////////////////
// functions
////////////////////

native(2901) final function SetWeatherFromIdx(int _i);
native(2902) final function SetWeatherFromName(name _name);

function NextWeather()
{
	if (currentWeatherIdx + 1 < weatherSequence.Length)
		SetWeatherFromIdx(currentWeatherIdx + 1);
	else
		SetWeatherFromIdx(0);
}

event PlayWeatherAmbiance()
{
	if (m_levelInfo != None)
	{
		// @removeme: weather sound ambience are now managed through zoneinfo::applyweather method
		//m_levelInfo.PlayOnFourSpeakers(curWeather.info.stopSounds[0], curWeather.info.stopSounds[1], curWeather.info.stopSounds[2], curWeather.info.stopSounds[3]);
		//m_levelInfo.PlayOnFourSpeakers(curWeather.info.sounds[0], curWeather.info.sounds[1], curWeather.info.sounds[2], curWeather.info.sounds[3]);
	}
}

defaultproperties
{
    currentWeatherIdx=-1
    RunSequence=True
    transitionOn=True
    DynObjectsDryOffTime=10.0000000
    affectAllRainDropShaders=True
    lastWeatherIdx=-1
}