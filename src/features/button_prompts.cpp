#include "stdafx.h"
#include "feature.hpp"
#include "scct_globals.hpp"
#include "sdl_controller.hpp"
#include "button_prompts.hpp"
#include "advanced_page.hpp"
#include "enhanced_graphics.hpp"
#include "enhanced_hdr.hpp"
#include "virtual_keyboard.hpp"
#include "menu_cursor.hpp"

#include <span>

// The Xbox button prompts, shown while the controller is in use. Each page has a panel (and some a panel_right)
// that cycles through up to four prompts. The game still fills them for the EEV, the optic cable and the
// interaction panel; the OPSAT, the computer and the sticky camera are filled here with what Xbox passes.
// The panels' contents are hidden in the .mgm and shown from each handler's per-frame tick, or the menus' tick for
// the front-end pages.

constexpr bool bButtonPrompts = true;

namespace
{
    enum Handler : size_t { Opsat, Computer, Camera, Eev, OpticCable, Hud, HandlerCount };

    constexpr ptrdiff_t Page_Id        = 0x14;
    constexpr ptrdiff_t Page_Focus     = 0x24;
    constexpr ptrdiff_t Page_Hovered   = 0x28;   // the child under the cursor
    constexpr size_t    Element_MouseLeave = 0x3C / sizeof(void*);   // thiscall(element, child)
    constexpr ptrdiff_t Child_Id       = 0x04;
    constexpr ptrdiff_t Context_Pages  = 0x04;   // begin, end; 8-byte entries, the page first
    constexpr ptrdiff_t Area_Children  = 0x08;   // vector of children: begin, end
    constexpr ptrdiff_t Child_Element  = 0x08;
    constexpr ptrdiff_t Child_Flags    = 0x18;   // bit 0 visible
    constexpr ptrdiff_t Child_State    = 0x4C;   // interactive children only
    constexpr uint8_t   Child_Enabled  = 0x02;
    constexpr ptrdiff_t Instance_Area  = 0x1C;
    constexpr ptrdiff_t Instance_Frame = 0x04;   // current frame, read on every draw
    constexpr ptrdiff_t Frame_Place    = 0x08;   // int16 x, y
    constexpr ptrdiff_t Image_Material = 0x2C;
    constexpr ptrdiff_t List_Flags     = 0xB4;   // bit 0 wraps around
    constexpr ptrdiff_t List_Rows      = 0x6C;   // begin, end
    constexpr ptrdiff_t List_RowSize   = 0x3C;
    constexpr ptrdiff_t List_Current   = 0xA8;   // int16, -1 for none
    constexpr ptrdiff_t Movies_Page    = 0x30;   // from the start handler's this
    constexpr ptrdiff_t Movies_Teaser  = 0x5C;   // 0 = the credits
    constexpr ptrdiff_t Movies_Playing = 0x60;   // byte
    constexpr ptrdiff_t Camera_State   = 0x58;
    constexpr int       Camera_NoFeed  = 1;
    constexpr ptrdiff_t Controller_Interaction = 0x4AD;   // byte, the interaction view the player is in, 0 for none

    // Where each listener keeps the menus; the HUD's listener sits 8 bytes into its handler
    constexpr ptrdiff_t Opsat_Menus    = 0x10;
    constexpr ptrdiff_t Computer_Menus = 0x10;
    constexpr ptrdiff_t Camera_Menus   = 0x08;
    constexpr ptrdiff_t Hud_Listener   = 0x08;
    constexpr ptrdiff_t Hud_Menus      = 0x1C;
    constexpr ptrdiff_t Hud_PanelPage  = 0x2C;
    constexpr ptrdiff_t Hud_PanelPlace = 0x17C;  // int16 x, y: where the page itself puts the panel
    constexpr ptrdiff_t Hud_EndPage    = 0x148;
    constexpr ptrdiff_t Review_Listener = 0x08;
    constexpr ptrdiff_t Review_MsgBoxListener = 0x10;
    constexpr ptrdiff_t Review_Menus   = 0x14;
    constexpr int       MsgBox_Quit    = 0x38;   // the review's own message handler quits to the main menu on it
    constexpr int       MsgBox_YesNo   = 8;
    constexpr uint8_t   Interaction_Hacking = 1;
    constexpr int16_t   HackingPlace[2] = { 390, 259 };   // beside the device, as on Xbox

    // Magma names every element by the CRC-32 of its name in the .mgm
    constexpr uint32_t Crc32(std::string_view text)
    {
        uint32_t crc = 0xFFFFFFFF;
        for (char c : text)
        {
            crc ^= static_cast<uint8_t>(c);
            for (int bit = 0; bit < 8; ++bit)
                crc = (crc >> 1) ^ (0xEDB88320u & (0u - (crc & 1)));
        }
        return ~crc;
    }

    constexpr uint32_t Panels[]   = { Crc32("panel"), Crc32("panel_right") };
    constexpr uint32_t FirstImage = Crc32("0_Image");
    constexpr uint32_t P_Camera   = Crc32("P_Camera");
    constexpr uint32_t P_Opsat    = Crc32("P_Opsat");
    constexpr uint32_t Lst_Main_Menu = Crc32("Lst_Main_Menu");
    constexpr uint32_t P_hud      = Crc32("P_hud");
    constexpr uint32_t P_hudCoop  = Crc32("P_hudCoop");
    constexpr uint32_t P_endmission        = Crc32("P_endmission");
    constexpr uint32_t P_ObjectiveReview   = Crc32("P_ObjectiveReview");
    constexpr uint32_t P_MissionStatistics = Crc32("P_MissionStatistics");
    constexpr uint32_t L_Press        = Crc32("L_Press");
    constexpr uint32_t L_ContinuePad  = Crc32("L_ContinuePad");
    constexpr uint32_t B_Objectives   = Crc32("B_Objectives");
    constexpr uint32_t B_RetryMission = Crc32("B_RetryMission");
    constexpr uint32_t B_NextMission  = Crc32("B_NextMission");
    constexpr uint32_t B_Exit         = Crc32("B_Exit");
    constexpr uint32_t B_Back         = Crc32("B_Back");
    constexpr uint32_t P_MenuRoomCreateLan = Crc32("P_MenuRoomCreateLan");
    constexpr uint32_t P_Movies    = Crc32("P_Movies");
    constexpr uint32_t P_LobbyLan  = Crc32("P_LobbyLan");
    constexpr uint32_t P_ManageGame = Crc32("P_ManageGame");
    constexpr uint32_t P_CoopSaveGame = Crc32("P_CoopSaveGame");
    constexpr uint32_t P_MsgBox_Training = Crc32("P_MsgBox_Training"), P_MsgBox_Training2 = Crc32("P_MsgBox_Training2");
    constexpr uint32_t P_PauseOnline = Crc32("P_PauseOnline"), Lst_menu = Crc32("Lst_menu"), B_ResumeGame = Crc32("B_ResumeGame");
    constexpr uint32_t P_DisplayAdvanced = Crc32("P_DisplayAdvanced");
    constexpr uint32_t P_ShaderAdvanced  = Crc32("P_ShaderAdvanced");
    constexpr uint32_t P_MsgBox          = Crc32("P_MsgBox");
    constexpr uint32_t P_VirtualKeyboard = Crc32("P_VirtualKeyboard");
    constexpr uint32_t P_LoadingScreen   = Crc32("P_LoadingScreen");
    constexpr uint32_t T_PressKey        = Crc32("T_PressKey");
    constexpr ptrdiff_t LoadingScreen_Page = 0x04;
    constexpr ptrdiff_t LoadingScreen_Texts = 0x5C;     // BYTE, the screen's own test before it writes its texts

    // PC's own mouse and keyboard elements that lie where a panel goes
    constexpr uint32_t ComputerMouseOnly[] = { Crc32("B_Exit"), Crc32("green"), Crc32("green1"), Crc32("stroke2"), Crc32("stroke3") };
    constexpr uint32_t CameraMouseOnly[]   = { Crc32("A_Infos") };
    constexpr uint32_t OpsatMouseOnly[]    = { Crc32("B_BackToMain"), Crc32("B_BackToGame"), Crc32("green") };
    constexpr uint32_t OpsatMainMouseOnly[] = { Crc32("B_BackToGame"), Crc32("green"), Crc32("green1") };
    constexpr uint32_t MapMouseOnly[]      = { Crc32("B_BackToMain"), Crc32("B_BackToGame"), Crc32("green"),
                                               Crc32("stroke18"), Crc32("stroke19"), Crc32("stroke20"), Crc32("stroke21") };
    constexpr uint32_t EndMouseOnly[]      = { Crc32("L_Continue") };
    constexpr uint32_t ObjectivesMouseOnly[] = { Crc32("B_Statistics"), Crc32("green1"), Crc32("green2") };
    constexpr uint32_t StatisticsMouseOnly[] = { B_Objectives, B_RetryMission, B_NextMission, Crc32("stroke"), Crc32("stroke4"),
                                                 Crc32("green1"), Crc32("green2") };
    constexpr uint32_t MenuMouseOnly[]     = { B_Exit, B_Back };
    // A page's buttons the pad presses another way, with the bar drawn around them (its lines and fills)
    constexpr uint32_t LoadMouseOnly[]     = { B_Exit, B_Back, Crc32("B_Load"), Crc32("B_Delete"), Crc32("stroketop4"),
                                               Crc32("green5"), Crc32("green6"), Crc32("stroke9") };
    constexpr uint32_t SaveMouseOnly[]     = { B_Exit, B_Back, Crc32("B_Delete"), Crc32("stroketop4"), Crc32("green3"), Crc32("green4"),
                                               Crc32("E_SaveName"), Crc32("B_Create"), Crc32("back_black1"), Crc32("stroketop5"),
                                               Crc32("stroketop6") };
    constexpr uint32_t LoadLevelMouseOnly[] = { B_Exit, B_Back, Crc32("B_Load"), Crc32("stroketop4"), Crc32("green3"), Crc32("green4") };
    constexpr uint32_t DifficultyMouseOnly[] = { B_Exit, B_Back, Crc32("B_Select"), Crc32("stroke1"), Crc32("green1"), Crc32("green2"),
                                                 Crc32("stroke8"), Crc32("stroke9") };
    constexpr uint32_t MusicsMouseOnly[]   = { B_Exit, B_Back, Crc32("B_Play"), Crc32("stroke1"), Crc32("stroke8"), Crc32("stroke9"),
                                               Crc32("green1"), Crc32("green3") };


    // The buttons among them, which also leave the pad's focus order
    constexpr uint32_t MouseOnlyButtons[]  = { B_Exit, B_Back, Crc32("B_BackToMain"), Crc32("B_BackToGame"), Crc32("B_Statistics"),
                                               B_Objectives, B_RetryMission, B_NextMission };

    // Xbox's own prompt on the map, A between HIDE and SHOW; its button image has no name, only an id
    constexpr uint32_t MapPadOnly[]        = { 830821598, Crc32("L_hide"), Crc32("L_show") };
    constexpr uint32_t EndPadOnly[]        = { L_Press, Crc32("I_Button"), L_ContinuePad };

    // A pad key that presses one of the page's own buttons, and its prompt, shown while the press can happen. Button 0
    // is a prompt only, for a key the menus already handle.
    struct PadPress
    {
        int            key;
        uint32_t       button;
        const wchar_t* prompt;
        bool           needsRow;   // a row selected in the page's list
    };

    constexpr int IK_Joy1 = 0xC8, IK_Joy2 = 0xC9, IK_Joy3 = 0xCA, IK_Joy4 = 0xCB, IK_Joy5 = 0xCC, IK_Joy6 = 0xCD;   // A, B, X, Y, LB, RB
    constexpr int IK_Joy15 = 0xD6;   // RT
    constexpr uint32_t B_LoadMission = Crc32("B_LoadMission");
    constexpr uint32_t B_LoadSave    = Crc32("B_LoadSave");
    constexpr PadPress SavesPresses[]    = { { IK_Joy3, Crc32("B_Delete"), L"X,Profile_X", true }, { IK_Joy5, B_LoadMission },
                                             { IK_Joy6, B_LoadMission } };
    constexpr PadPress MissionsPresses[] = { { IK_Joy5, B_LoadSave }, { IK_Joy6, B_LoadSave } };
    // Save Game: A on a save overwrites it (the page's own confirm), Y names a new one on the wheel in place of the
    // name box and CREATE
    constexpr PadPress SavePresses[]     = { { IK_Joy1, 0, L"A,SaveGame_A", true }, { IK_Joy2, 0, L"B,SaveGame_B" },
                                             { IK_Joy3, Crc32("B_Delete"), L"X,Profile_X", true }, { IK_Joy4, 0, L"Y,Profile_Y" } };

    // Xbox's words on the load pages
    constexpr wchar_t LoadBack[] = L"A,LoadGame_A,B,LoadGame_B";

    // Co-op PROGRESS (Create Game): coop_saves.cpp hosts the save from LOAD, so A presses it
    constexpr PadPress CoopLoadPresses[] = { { IK_Joy1, Crc32("B_Load"), L"A,LoadGame_A", true }, { IK_Joy2, 0, L"B,LoadGame_B" },
                                             { IK_Joy3, Crc32("B_Delete"), L"X,Profile_X", true } };
    constexpr PadPress GamesListPresses[] = { { IK_Joy1, Crc32("B_Join"), L"A,MatchList_A", true }, { IK_Joy2, 0, L"B,MatchList_B" },
                                              { IK_Joy3, Crc32("B_Refresh"), L"X,MatchList_X" }, { IK_Joy4, Crc32("B_Create"), L"Y,MatchList_Y" },
                                              { IK_Joy15, Crc32("B_Filter") } };
    constexpr uint32_t GamesListMouseOnly[] = { B_Exit, B_Back, Crc32("B_Join"), Crc32("B_Refresh"), Crc32("B_Create"), Crc32("B_Filter"),
                                                Crc32("stroke4"), Crc32("stroke18"), Crc32("stroke_lists2"), Crc32("stroke_lists3"),
                                                Crc32("stroke_lists4") };
    constexpr PadPress ProfilesPresses[] = { { IK_Joy1, Crc32("B_Select"), L"A,Profile_A", true }, { IK_Joy2, 0, L"B,Profile_B" },
                                             { IK_Joy3, Crc32("B_Delete"), L"X,Profile_X", true }, { IK_Joy4, Crc32("B_Create"), L"Y,Profile_Y" } };
    constexpr uint32_t ProfilesMouseOnly[] = { B_Exit, B_Back, Crc32("B_Delete"), Crc32("B_Create"), Crc32("B_Select"),
                                               Crc32("stroke1"), Crc32("stroke8"), Crc32("stroke9") };

    // Settings: X saves, Y restores the defaults, LB / RB go to the previous / next tab
    constexpr uint32_t B_Display = Crc32("B_Display"), B_Controls = Crc32("B_Controls"), B_Sounds = Crc32("B_Sounds"),
                       B_Enhanced = Crc32("B_Enhanced");
    constexpr PadPress SettingsSave  = { IK_Joy3, Crc32("B_Save"), L"X,SaveGame_A" };
    constexpr PadPress SettingsReset = { IK_Joy4, Crc32("B_Reset"), L"Y,Settings_Y" };
    constexpr PadPress DisplayPresses[]  = { SettingsSave, SettingsReset, { IK_Joy5, B_Enhanced }, { IK_Joy6, B_Controls } };

    // Advanced is a sub-page of Display: B goes back to it through the DISPLAY tab, which is out of the pad's reach
    constexpr PadPress AdvancedPresses[] = { { IK_Joy2, B_Display, L"B,Common_B" }, SettingsSave, SettingsReset,
                                             { IK_Joy5, B_Enhanced }, { IK_Joy6, B_Controls } };
    // DISPLAY is grayed out in co-op; LB / RB pass over it to the next tab (the first press a key can make wins)
    constexpr PadPress ControlsPresses[] = { SettingsSave, SettingsReset, { IK_Joy5, B_Display }, { IK_Joy5, B_Enhanced },
                                             { IK_Joy6, B_Sounds } };
    // Joystick is a sub-page of Controls: B goes back to it through its CONTROLS tab
    constexpr PadPress JoystickPresses[] = { { IK_Joy2, B_Controls, L"B,Common_B" }, SettingsSave, SettingsReset,
                                             { IK_Joy5, B_Display }, { IK_Joy5, B_Enhanced }, { IK_Joy6, B_Sounds } };
    constexpr PadPress SoundsPresses[]   = { SettingsSave, SettingsReset, { IK_Joy5, B_Controls }, { IK_Joy6, B_Enhanced } };
    constexpr PadPress EnhancedPresses[] = { SettingsSave, SettingsReset, { IK_Joy5, B_Sounds }, { IK_Joy6, B_Display },
                                             { IK_Joy6, B_Controls } };
    constexpr uint32_t SettingsMouseOnly[] = { B_Exit, B_Back, Crc32("B_Save"), Crc32("B_Reset"), Crc32("stroke6"), Crc32("stroke7"),
                                               Crc32("stroke8"), Crc32("stroke9") };

    // Display and Controls keep one button in the bar: ADVANCED / JOYSTICK (or, on their own pages, the marker in its
    // place) comes down into the SAVE / DEFAULT row, with its own row's fills, copied 19 units lower in the .mgm
    constexpr uint32_t DisplayMouseOnly[]  = { B_Exit, B_Back, Crc32("B_Save"), Crc32("B_Reset"), Crc32("stroke7"), Crc32("stroke8"),
                                               Crc32("stroke9"), Crc32("stroke11"), Crc32("stroke12"), Crc32("stroke13") };
    constexpr uint32_t KeyboardMouseOnly[] = { B_Exit, B_Back, Crc32("B_Save"), Crc32("B_Reset"), Crc32("stroke7"), Crc32("stroke8"),
                                               Crc32("stroke9"), Crc32("stroke13"), Crc32("stroke15"), Crc32("stroke16") };
    constexpr uint32_t JoystickMouseOnly[] = { B_Exit, B_Back, Crc32("B_Save"), Crc32("B_Reset"), Crc32("stroke7"), Crc32("stroke8"),
                                               Crc32("stroke9"), Crc32("stroke13"), Crc32("stroke12"), Crc32("stroke16") };
    // The Enhanced Graphics and HDR pages' bar has two buttons, with a divider between them
    constexpr uint32_t EnhancedPagesMouseOnly[] = { B_Exit, B_Back, Crc32("B_Save"), Crc32("B_Reset"), Crc32("stroke7"), Crc32("stroke8"),
                                                    Crc32("stroke9"), Crc32("stroke11"), Crc32("stroke12"), Crc32("stroke13"),
                                                    Crc32("stroke_bar") };
    constexpr uint32_t PadFills[]          = { Crc32("padfill_left"), Crc32("padfill_right") };

    struct MovedRow
    {
        uint32_t page;
        uint32_t child;
        int16_t  x;       // where the .mgm puts it, checked before moving
        int16_t  y;
        int16_t  padY;
    };
    constexpr MovedRow MovedRows[] =
    {
        { Crc32("P_DisplaySettings"),   Crc32("B_Advanced"),    231, 401, 420 },
        { Crc32("P_DisplayAdvanced"),   Crc32("A_PressBouton"), 231, 401, 420 },
        { Crc32("P_Controls_keyboard"), Crc32("B_Joystick"),    231, 401, 420 },
        { Crc32("P_Controls_joystick"), Crc32("A_PressBouton"), 231, 401, 420 },
    };

    // With controller, the Games List's emptied button row is closed up. The list box ends at the list, and the bar and the
    // box under it move up into the row (the lower box with Match Name, Voice Only, and Difficulty grows by as much)
    struct MovedImage
    {
        uint32_t page;
        uint32_t child;
        int16_t  left;      // where the .mgm puts it, checked before moving
        int16_t  top;
        int16_t  bottom;
        int16_t  padTop;
        int16_t  padBottom;
    };
    constexpr uint32_t P_MenuRoomListLan = Crc32("P_MenuRoomListLan");
    constexpr MovedImage MovedImages[] =
    {
        { P_MenuRoomListLan, Crc32("stroke2"),     58,  65,  256,  65,  238 },
        { P_MenuRoomListLan, Crc32("stroke3"),     579, 65,  256,  65,  238 },
        { P_MenuRoomListLan, Crc32("back_black1"), 59,  81,  255,  81,  237 },
        { P_MenuRoomListLan, Crc32("bigstroke4"),  58,  257, 261,  239, 243 },
        { P_MenuRoomListLan, Crc32("bigstroke2"),  58,  265, 269,  247, 251 },
        { P_MenuRoomListLan, Crc32("stroke5"),     59,  270, 271,  252, 253 },
        { P_MenuRoomListLan, Crc32("stroke6"),     58,  270, 427,  252, 427 },
        { P_MenuRoomListLan, Crc32("stroke8"),     579, 270, 427,  252, 427 },
        { P_MenuRoomListLan, Crc32("back_black2"), 60,  272, 427,  254, 427 },
    };
    constexpr ptrdiff_t Frame_Rect = 0x08;   // image frame: int16 left, right, top, bottom

    // An open dropdown list and the button that opened it; the button closes it again
    struct Dropdown
    {
        uint32_t list;
        uint32_t button;
    };
    constexpr Dropdown Dropdowns[] =
    {
        { Crc32("Lst_Resolutions"), Crc32("B_Resolution") },   { Crc32("Lst_DisplayModes"), Crc32("B_DisplayMode") },
        { Crc32("Lst_FPSLimit"), Crc32("B_FPSLimit") },         { Crc32("Lst_Shader"), Crc32("B_Shader") },
        { Crc32("Lst_Antialiasing"), Crc32("B_Antialiasing") }, { Crc32("Lst_Filtering"), Crc32("B_TextureFiltering") },
        { Crc32("Lst_Shadow"), Crc32("B_ShadowResolution") },   { Crc32("Lst_ShadowDistance"), Crc32("B_ShadowDistance") },
        { Crc32("Lst_joysticks"), Crc32("B_CurrentJoystick") }, { Crc32("Lst_Microphone"), Crc32("B_Microphone") },
        { Crc32("Lst_PTUpscaler"), Crc32("B_PTUpscaler") },     { Crc32("Lst_PTQuality"), Crc32("B_PTQuality") },
        { Crc32("Lst_PTBounces"), Crc32("B_PTBounces") },       { Crc32("Lst_PTSharpness"), Crc32("B_PTSharpness") },
        { Crc32("Lst_HdrPeak"), Crc32("B_HdrPeak") },           { Crc32("Lst_HdrPaper"), Crc32("B_HdrPaper") },
        { Crc32("Lst_HdrUi"), Crc32("B_HdrUi") },               { Crc32("Lst_HdrHighlights"), Crc32("B_HdrHighlights") },
    };

    // A page's invisible fullscreen button, shown while one of its dropdowns is open; a click on it closes the dropdown
    constexpr uint32_t CatchAlls[] = { Crc32("B_EmptyCatchAllButton"), Crc32("B_VoiceCatchAll"), Crc32("B_PTCatchAll") };

    // Lists whose ends lead somewhere the pad still needs; every other menu list wraps around while the pad is in use
    constexpr uint32_t NoWrapPages[] = { P_MenuRoomCreateLan, P_ManageGame, Crc32("P_Controls_keyboard"), Crc32("P_Controls_joystick"),
                                         Crc32("P_Briefing"), Crc32("P_LoadOut") };

    // Briefing's characters end at LOADOUT, and Xbox goes on from LOADOUT to the first character
    constexpr uint32_t P_Briefing = Crc32("P_Briefing"), B_LoadOut = Crc32("B_LoadOut"), Lst_Perso = Crc32("Lst_Perso");

    // LAN lobby: the host has MODIFY and LAUNCH, a client READY where MODIFY would be. A is nothing there, with
    // the buttons hidden, it would press the hidden LAUNCH that has the focus.
    // The joiner's READY is the host's LAUNCH button, relabeled
    constexpr wchar_t LobbyLaunch[] = L"X,Lobby_Launch";
    constexpr wchar_t LobbyReady[]  = L"X,Lobby_X";
    constexpr ptrdiff_t Engine_SessionRole = 0xB0;
    constexpr int       RoleHost = 1;
    constexpr PadPress LobbyPresses[] = { { IK_Joy2, 0, L"B,Lobby_B" }, { IK_Joy3, Crc32("B_ReadyLaunch"), LobbyLaunch },
                                          { IK_Joy3, Crc32("B_Ready"), LobbyReady }, { IK_Joy4, Crc32("B_Manage"), L"Y,Lobby_Modify" } };
    constexpr uint32_t LobbyMouseOnly[] = { B_Exit, B_Back, Crc32("B_ReadyLaunch"), Crc32("B_Ready"), Crc32("B_Manage"), Crc32("B_Kick"),
                                            Crc32("stroke25"), Crc32("bigstroke11"), Crc32("bigstroke12"), Crc32("stroke_button") };

    // Shader and voice options popups: ACCEPT is a mouse button; B leaves through it, so the changes are kept
    constexpr PadPress AcceptPresses[] = { { IK_Joy2, Crc32("B_Accept") } };
    constexpr uint32_t AcceptMouseOnly[] = { Crc32("B_Accept"), Crc32("green6"), Crc32("green7"), Crc32("green8") };

    constexpr PadPress LoadOutPresses[] = { { IK_Joy1, Crc32("B_Continue"), L"A,LoadOut_A" }, { IK_Joy2, 0, L"B,LoadOut_B" } };
    constexpr uint32_t LoadOutMouseOnly[] = { B_Back, Crc32("B_Continue"), Crc32("stroke"), Crc32("green2"), Crc32("green3"),
                                              Crc32("green4") };

    constexpr size_t MaxMouseOnly = std::max({ std::size(MapMouseOnly), std::size(StatisticsMouseOnly), std::size(LobbyMouseOnly),
                                               std::size(SaveMouseOnly),
                                               std::size(DisplayMouseOnly), std::size(KeyboardMouseOnly), std::size(JoystickMouseOnly),
                                               std::size(EnhancedPagesMouseOnly) });

    // Online account pages: LB / RB go to the previous / next tab
    constexpr uint32_t B_LoginTab = Crc32("B_LoginTab"), B_CreateAccountTab = Crc32("B_CreateAccountTab"),
                       B_ManageAccountTab = Crc32("B_ManageAccountTab");
    constexpr PadPress LoginPresses[]  = { { IK_Joy5, B_ManageAccountTab }, { IK_Joy6, B_CreateAccountTab } };
    constexpr PadPress CreatePresses[] = { { IK_Joy5, B_LoginTab }, { IK_Joy6, B_ManageAccountTab } };
    constexpr PadPress ManagePresses[] = { { IK_Joy5, B_CreateAccountTab }, { IK_Joy6, B_LoginTab } };

    // Button and NAVIGATION key pairs, as the fill routine takes them
    struct Screen
    {
        uint32_t                  page;
        const wchar_t*            prompts[2];   // panel, panel_right
        std::span<const uint32_t> mouseOnly;
        std::span<const uint32_t> padOnly;
        uint32_t                  focus;        // what the pad selects on a page with nothing selected
        bool                      focusIsList;
        std::span<const PadPress> presses;

        constexpr Screen(std::string_view name, const wchar_t* left, const wchar_t* right = nullptr,
                         std::span<const uint32_t> mouseOnly = {}, std::span<const uint32_t> padOnly = {},
                         std::string_view focus = {}, std::span<const PadPress> presses = {})
            : page(Crc32(name)), prompts{ left, right }, mouseOnly(mouseOnly), padOnly(padOnly),
              focus(focus.empty() ? 0 : Crc32(focus)), focusIsList(focus.starts_with("Lst_")), presses(presses) {}
    };

    constexpr wchar_t BackOnly[] = L"B,Common_B";
    constexpr wchar_t SelectBack[] = L"A,Common_A,B,Common_B";

    // Screens from here on are the menus' own pages; no handler tick updates them, the menus' tick does
    constexpr size_t MenuScreensBegin = 11;

    constexpr Screen Screens[] =
    {
        { "P_Opsat",     L"A,OpsatMenu_A,B,OpsatMenu_B", nullptr, OpsatMainMouseOnly },
        { "P_Goals",     L"A,OpsatMenu_A,B,OpsatMenu_B", nullptr, OpsatMouseOnly },
        { "P_Notes",     L"A,OpsatMenu_A,B,OpsatMenu_B", nullptr, OpsatMouseOnly },
        { "P_Datas",     L"A,OpsatMenu_A,B,OpsatMenu_B", nullptr, OpsatMouseOnly },
        { "P_Map",       BackOnly, L"LT,OpsatMenuMap_LT,RT,OpsatMenuMap_RT,AL,OpsatMenuMap_AL,AR,OpsatMenuMap_AR", MapMouseOnly, MapPadOnly },
        { "P_Equipment", BackOnly, nullptr, OpsatMouseOnly },
        { "P_Computer",  L"A,Common_A,B,Common_B", nullptr, ComputerMouseOnly },
        { "P_Camera",    L"AL,StickyCamera_AL,B,StickyCamera_B,Y,StickyCamera_Y,X,StickyCamera_X",
                         L"DL,StickyCamera_DL,DR,StickyCamera_DR,LT,StickyCamera_LT,RT,StickyCamera_RT", CameraMouseOnly },
        { "P_endmission", nullptr, nullptr, EndMouseOnly, EndPadOnly },
        { "P_ObjectiveReview",   L"A,MissionReview_A", nullptr, ObjectivesMouseOnly },
        { "P_MissionStatistics", L"A,MissionReview_A,B,MissionReview_B,X,MissionReview_X,Y,MissionReview_Y", nullptr, StatisticsMouseOnly },

        { "P_MenuGameType",      L"A,Common_A", nullptr, MenuMouseOnly, {}, "Lst_menu" },
        { "P_MenuSolo",          SelectBack, nullptr, MenuMouseOnly, {}, "Lst_menu" },
        { "P_Profiles",          nullptr,    nullptr, ProfilesMouseOnly, {}, "Lst_Profiles", ProfilesPresses },
        { "P_CreateProfile",     SelectBack, nullptr, MenuMouseOnly, {}, "E_Input" },
        { "P_Extras",            SelectBack, nullptr, MenuMouseOnly, {}, "Lst_Menu" },
        { "P_MusicsBio",         SelectBack, nullptr, MenuMouseOnly, {}, "Slider_profile" },
        { "P_MusicsList",        SelectBack, nullptr, MusicsMouseOnly, {}, "Lst_Songs" },
        { "P_Movies",            BackOnly,   nullptr, MenuMouseOnly, {}, "B_CatchAll" },
        { "P_MenuLoadGame",      LoadBack,   nullptr, LoadMouseOnly, {}, "Lst_Saves", SavesPresses },
        { "P_MenuLoadLevel",     LoadBack,   nullptr, LoadLevelMouseOnly, {}, "Lst_Maps", MissionsPresses },
        { "P_CoopLoadGame",      nullptr,    nullptr, LoadMouseOnly, {}, "Lst_Saves", CoopLoadPresses },
        { "P_MenuSaveGame",      nullptr,    nullptr, SaveMouseOnly, {}, "Lst_Saves", SavePresses },
        { "P_CoopSaveGame",      nullptr,    nullptr, SaveMouseOnly, {}, "Lst_Saves", SavePresses },
        { "P_Pause",             SelectBack, nullptr, MenuMouseOnly, {}, "Lst_menu" },
        // Co-op's, host and joiner alike: in its net session only the prompts and the hidden X follow the pad
        { "P_PauseOnline",       SelectBack, nullptr, MenuMouseOnly, {}, "Lst_menu" },
        { "P_MenuGameOver",      L"A,Common_A", nullptr, MenuMouseOnly, {}, "Lst_menu" },
        { "P_TrainingVideoMain", SelectBack, nullptr, MenuMouseOnly, {}, "Lst_Video" },
        { "P_TrainingVideo",     BackOnly,   nullptr, MenuMouseOnly },
        { "P_Difficulty",        SelectBack, nullptr, DifficultyMouseOnly, {}, "Lst_Difficulty" },
        { "P_MenuCoop",          SelectBack, nullptr, MenuMouseOnly, {}, "Lst_menu" },
        { "P_OfflineOnline",     SelectBack, nullptr, MenuMouseOnly, {}, "Lst_menu" },
        { "P_MenuOnline",        SelectBack, nullptr, MenuMouseOnly, {}, "Lst_menu" },
        { "P_MenuRoomListLan",   nullptr,    L"RT,MatchList_RT", GamesListMouseOnly, {}, "Lst_Server", GamesListPresses },
        { "P_MenuRoomCreateLan", SelectBack, nullptr, MenuMouseOnly, {}, "Lst_RoomOptions" },
        { "P_ManageGame",        SelectBack, nullptr, MenuMouseOnly, {}, "Lst_RoomOptions" },
        { "P_DisplaySettings",   SelectBack, nullptr, DisplayMouseOnly, PadFills, "S_brightness", DisplayPresses },
        { "P_DisplayAdvanced",   L"A,Common_A", nullptr, DisplayMouseOnly, PadFills, "B_Shader", AdvancedPresses },
        { "P_SoundSettings",     SelectBack, nullptr, SettingsMouseOnly, {}, "B_OriginalVoices", SoundsPresses },
        { "P_EnhancedSettings",  SelectBack, nullptr, DisplayMouseOnly, PadFills, "B_SkipIntro", EnhancedPresses },
        { "P_Controls_keyboard", SelectBack, nullptr, KeyboardMouseOnly, PadFills, "Lst_ControlItemA", ControlsPresses },
        { "P_Controls_joystick", L"A,Common_A", nullptr, JoystickMouseOnly, PadFills, "Lst_JoystickBindings", JoystickPresses },
        { "P_LobbyLan",          nullptr,    nullptr, LobbyMouseOnly, {}, {}, LobbyPresses },
        { "P_ShaderAdvanced",    SelectBack, nullptr, AcceptMouseOnly, {}, "B_HDR_Rendering", AcceptPresses },
        { "P_VirtualKeyboard",   nullptr,    L"RT,VKeyboard_Space", {}, {}, "B_Accept" },
        { "P_VoiceOptions",      SelectBack, nullptr, AcceptMouseOnly, {}, "B_Microphone", AcceptPresses },
        { "P_EnhancedGraphics",  SelectBack, nullptr, EnhancedPagesMouseOnly, PadFills, "B_PathTracing", EnhancedPresses },
        { "P_EnhancedHdr",       SelectBack, nullptr, EnhancedPagesMouseOnly, PadFills, "B_HdrOutput", EnhancedPresses },
        { "P_Login",             SelectBack, nullptr, MenuMouseOnly, {}, "L_LoginEnter", LoginPresses },
        { "P_CreateAccount",     SelectBack, nullptr, MenuMouseOnly, {}, "L_LoginEnter", CreatePresses },
        { "P_ManageAccount",     SelectBack, nullptr, MenuMouseOnly, {}, "L_UserNameEnter", ManagePresses },
        { "P_Briefing",          L"A,Common_A", nullptr, MenuMouseOnly, {}, "Lst_Perso" },
        { "P_LoadOut",           nullptr,    nullptr, LoadOutMouseOnly, {}, "Lst_Menu", LoadOutPresses },
    };
    static_assert(Screens[MenuScreensBegin].page == Crc32("P_MenuGameType"));
    static_assert(std::all_of(std::begin(Screens), std::end(Screens), [](const Screen& s) { return s.mouseOnly.size() <= MaxMouseOnly; }));

    // What the fill routine reads of an FString; it copies the text
    struct Text
    {
        const wchar_t* data;
        int            count;   // with the terminator
        int            capacity;
    };


    using FindChild_t  = uint8_t*(__thiscall*)(void* area, uint32_t id);
    using Context_t    = void*(__thiscall*)(void* menus);
    using ShowPanel_t  = void(__thiscall*)(void* hud, bool show);
    using SetEnabled_t = void(__thiscall*)(void* button, bool enabled);
    using Activate_t   = char(__thiscall*)(void* listener, const void* button);
    using MsgBox_t     = char(__thiscall*)(void* menus, int id, const Text* title, const Text* message, int flags, int unknown,
                                           void* listener, const Text* accept, const Text* cancel, int, int, int);
    using SetLocalized_t = bool(__cdecl*)(void* page, uint32_t id, const wchar_t* section, const wchar_t* key,
                                          const wchar_t* package, bool caps);
    using Localize_t   = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                  const wchar_t* language, int unknown, int optional);
    using SetFocus_t   = void(__thiscall*)(void* page, void* child);
    using ListSelect_t = bool(__thiscall*)(void* list, int row, int force, int scroll);
    using GetPackage_t = void*(__thiscall*)(void* menus, const char* name);
    using KeyLabel_t   = int(__thiscall*)(void* menus, int key, Text* out);
    using SetText_t    = void(__thiscall*)(void* element, const wchar_t* text);
    using FindArea_t   = uint8_t*(__thiscall*)(void* package, uint32_t id);

    SafetyHookInline g_tick[HandlerCount]{};
    SafetyHookInline g_fill{};
    SafetyHookInline g_topPage{};
    SafetyHookInline g_showPage{};
    SafetyHookInline g_reviewShow{};
    SafetyHookInline g_hudDestroy{};
    SafetyHookInline g_loadingLocalize{};
    SafetyHookMid    g_menusTick{};
    FindChild_t  g_findChild = nullptr;
    Context_t    g_context = nullptr;
    ShowPanel_t  g_showPanel = nullptr;
    SetEnabled_t g_setEnabled = nullptr;
    Activate_t   g_activate = nullptr;
    MsgBox_t     g_msgBox = nullptr;
    SetLocalized_t g_setLocalized = nullptr;
    Localize_t   g_localize = nullptr;
    SetFocus_t   g_setFocus = nullptr;
    ListSelect_t g_listSelect = nullptr;
    FindArea_t   g_findArea = nullptr;
    KeyLabel_t   g_keyLabel = nullptr;
    SetText_t    g_setText = nullptr;
    uint8_t*     g_trainingFooter = nullptr;   // the training box's footer area as last set up
    bool         g_trainingLineHidden = false; // PC's own line, hidden here for the pad
    int          g_trainingLineKey = 0;        // the key PC's line was last given the name of, for this footer area
    // What each panel area was last filled with. Every page's panel links its package's one area, so a fill shows on
    // all of them; a co-op mission has two menus, each with its own.
    std::map<uint8_t*, std::wstring> g_filled;
    bool g_hiddenHere[std::size(Screens)][MaxMouseOnly]{};
    bool g_fillFailed = false;
    bool g_shown = false;
    uint64_t g_cameraOnTop = 0;
    uint8_t* g_hud = nullptr;           // the HUD handler, as of its last tick
    uint8_t* g_player = nullptr;
    uint8_t* g_panelPage = nullptr;     // the interaction panel's page while it is on the stack
    uint8_t* g_endPage = nullptr;       // the end-of-mission page whose pad texts are set
    uint8_t* g_review = nullptr;        // the mission review, as of its last page shown
    int  g_loggedInteraction = -1;
    bool g_padWasInUse = false;         // as of the menus' last tick
    uint8_t* g_selectedPage = nullptr;  // the menu page Select last saw, while the pad is in use
    uint8_t* g_screenMenus = nullptr;   // the menus whose top page was last one of Screens
    std::map<uint8_t*, uint32_t> g_lastFocus;   // each menu page's last visible focus, by child id
    std::map<uint8_t*, uint32_t> g_pauseFocus;  // each co-op pause page's focus as of the last tick
    std::pair<uint8_t*, uint8_t*> g_refocusAfter{};   // page and child to focus once the menus took a key sent for a pad key
    uint8_t* g_lastTop = nullptr;       // the top page at the menus' last tick
    uint32_t g_lastTopId = 0;
    bool g_moveFailed = false;
    uint8_t* g_covered = nullptr;       // the page another page went over, still on the stack under it
    std::vector<uint8_t*> g_wrapped;    // menu lists made to wrap here
    SafetyHookInline g_moviesStart{};
    uint8_t* g_movies = nullptr;        // the Movies page's handler, as its start handler sees it

    template <typename T>
    T& Field(uint8_t* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(object + offset);
    }

    void Show(uint8_t* child, bool visible)
    {
        uint8_t& flags = Field<uint8_t>(child, Child_Flags);
        flags = static_cast<uint8_t>((flags & ~1) | (visible ? 1 : 0));
    }

    // Both machines of a net session run every player's menus from the same keys, so there only what is drawn
    // may follow the local device
    bool IsNetSession()
    {
        constexpr ptrdiff_t Engine_bOnline = 0xA4, Engine_bMultiplayer = 0xA8, Engine_bRecordReplay = 0xB8;

        auto engine = static_cast<uint8_t*>(scct::GEngine);
        auto flag = [engine](ptrdiff_t offset) { return Field<int>(engine, offset) != 0; };
        return engine && ((flag(Engine_bMultiplayer) && flag(Engine_bOnline)) || flag(Engine_bRecordReplay));
    }

    // A page with nothing else to focus (an empty Notes or Data list) keeps its focused button: without a focus the
    // page passes every key to the game
    void ShowMouseOnlyElement(uint8_t* child, uint32_t id, bool visible, bool focused = false)
    {
        Show(child, visible);
        if (std::find(std::begin(MouseOnlyButtons), std::end(MouseOnlyButtons), id) != std::end(MouseOnlyButtons) &&
            !IsNetSession() && !focused)
            g_setEnabled(child, visible);
    }

    uint8_t* PanelArea(uint8_t* page, int side)
    {
        auto child = g_findChild(page, Panels[side]);
        auto instance = child ? Field<uint8_t*>(child, Child_Element) : nullptr;
        return instance ? Field<uint8_t*>(instance, Instance_Area) : nullptr;
    }

    bool IsFilled(uint8_t* area)
    {
        auto child = g_findChild(area, FirstImage);
        auto image = child ? Field<uint8_t*>(child, Child_Element) : nullptr;
        return image && Field<void*>(image, Image_Material);
    }

    bool IsOnStack(uint8_t* context, uint8_t* page)
    {
        auto begin = Field<uint8_t*>(context, Context_Pages);
        auto end   = Field<uint8_t*>(context, Context_Pages + 4);
        for (auto entry = begin; begin && entry < end; entry += 8)
            if (Field<uint8_t*>(entry, 0) == page)
                return true;
        return false;
    }

    uint8_t* TopPage(void* context)
    {
        return g_topPage.thiscall<uint8_t*>(context, 0);
    }

    bool IsTopPage(uint8_t* menus, uint8_t* page)
    {
        auto context = menus ? g_context(menus) : nullptr;
        return context && TopPage(context) == page;
    }

    // Every handler shows and hides its page by asking which page is on top. PC's handlers were written without
    // the interaction panel's page, so to them it is not there: the top page is the one under it, and it steps
    // aside before any other page goes on or comes off.
    uint8_t* __fastcall TopPage_Hook(uint8_t* context, void*, char withFocus)
    {
        auto top = g_topPage.thiscall<uint8_t*>(context, withFocus);
        if (!g_panelPage || top != g_panelPage)
            return top;

        auto begin = Field<uint8_t*>(context, Context_Pages);
        auto end   = Field<uint8_t*>(context, Context_Pages + 4);
        for (auto entry = end - 8; begin && entry >= begin; entry -= 8)
            if (Field<uint8_t*>(entry, 0) != g_panelPage)
                return Field<uint8_t*>(entry, 0);
        return nullptr;
    }

    bool __fastcall ShowPage_Hook(uint8_t* menus, void*, uint8_t* page, char show, char topLevel, char priority)
    {
        if (g_panelPage && page && page != g_panelPage && g_hud && IsTopPage(menus, g_panelPage))
        {
            g_showPanel(g_hud, false);
            g_panelPage = nullptr;
        }

        return g_showPage.thiscall<bool>(menus, page, show, topLevel, priority);
    }

    bool __stdcall Fill_Hook(uint8_t* page, const Text* prompts, int side)
    {
        const bool result = g_fill.stdcall<bool>(page, prompts, side);

        if (page && (side == 0 || side == 1))
            if (auto area = PanelArea(page, side))
                g_filled[area] = prompts && prompts->data ? prompts->data : L"";
        return result;
    }

    // A level load rebuilds every page, so a panel filled before can be empty again
    void Fill(uint8_t* page, uint8_t* area, int side, const wchar_t* prompts)
    {
        auto filled = g_filled.find(area);
        if (filled != g_filled.end() && filled->second == prompts && (g_fillFailed || IsFilled(area)))
            return;

        const int count = static_cast<int>(wcslen(prompts)) + 1;
        const Text text{ prompts, count, count };
        Fill_Hook(page, &text, side);

        if (!IsFilled(area) && !g_fillFailed)
        {
            g_fillFailed = true;
            spdlog::error("ButtonPrompts: page {:08X} panel {} has no button image after a fill; is a Button_ material missing from system_PC?",
                Field<uint32_t>(page, Page_Id), side);
        }
    }

    // Only what this hid comes back, so an element the game itself hides stays hidden
    void ShowMouseOnly(uint8_t* page, const Screen& screen, bool* hiddenHere, bool padInUse)
    {
        for (size_t i = 0; i < screen.mouseOnly.size(); ++i)
        {
            auto child = g_findChild(page, screen.mouseOnly[i]);
            if (!child)
                continue;

            const bool visible = Field<uint8_t>(child, Child_Flags) & 1;
            if (padInUse && visible)
            {
                ShowMouseOnlyElement(child, screen.mouseOnly[i], false, child == Field<uint8_t*>(page, Page_Focus));
                hiddenHere[i] = true;
            }
            else if (!padInUse && hiddenHere[i])
            {
                ShowMouseOnlyElement(child, screen.mouseOnly[i], true);
                hiddenHere[i] = false;
            }
        }
    }

    // menus is null for a page the game fills itself
    void Update(uint8_t* page, uint8_t* menus, bool cameraNoFeed, const wchar_t* left = nullptr, bool hidePanel = false)
    {
        if (!page)
            return;

        const bool show = SDLController_InUse();
        if (show != g_shown)
        {
            g_shown = show;
            spdlog::info("ButtonPrompts: {}", show ? "controller in use, prompts shown" : "keyboard or mouse in use, prompts hidden");
        }

        const uint32_t id = Field<uint32_t>(page, Page_Id);
        auto screen = std::find_if(std::begin(Screens), std::end(Screens), [id](const Screen& s) { return s.page == id; });
        const bool fills = screen != std::end(Screens) && IsTopPage(menus, page);

        if (screen != std::end(Screens))
        {
            ShowMouseOnly(page, *screen, g_hiddenHere[screen - std::begin(Screens)], show);
            for (uint32_t element : screen->padOnly)
                if (auto child = g_findChild(page, element))
                    Show(child, show);

            // PC's main list ends at the Exit button under it; without the button it wraps, as Xbox's does
            auto list = id == P_Opsat && !IsNetSession() ? g_findChild(page, Lst_Main_Menu) : nullptr;
            if (list && Field<uint8_t*>(list, Child_Element))
            {
                uint8_t& flags = Field<uint8_t>(Field<uint8_t*>(list, Child_Element), List_Flags);
                flags = static_cast<uint8_t>((flags & ~1) | (show ? 1 : 0));
            }
        }

        for (int side = 0; side < 2; ++side)
        {
            auto area = PanelArea(page, side);
            if (!area)
                continue;

            if (fills && (screen->prompts[side] || (side == 0 && left)))
            {
                const bool backOnly = id == P_Camera && side == 0 && cameraNoFeed;
                Fill(page, area, side, backOnly ? BackOnly : side == 0 && left ? left : screen->prompts[side]);
            }

            auto begin = Field<uint8_t**>(area, Area_Children);
            auto end   = Field<uint8_t**>(area, Area_Children + 4);
            for (auto child = begin; begin && child != end; ++child)
                Show(*child, show && !hidePanel);
        }
    }

    template <size_t Which>
    bool __fastcall Tick(uint8_t* self, void*, uint8_t* page, float delta)
    {
        const bool result = g_tick[Which].thiscall<bool>(self, page, delta);

        if (Which == Hud)
            g_hud = self - Hud_Listener;
        else if (Which == Opsat)
            Update(page, Field<uint8_t*>(self, Opsat_Menus), false);
        else if (Which == Computer)
            Update(page, Field<uint8_t*>(self, Computer_Menus), false);
        else if (Which == Camera)
        {
            if (page && IsTopPage(Field<uint8_t*>(self, Camera_Menus), page))
                g_cameraOnTop = GetTickCount64();
            Update(page, Field<uint8_t*>(self, Camera_Menus), Field<int>(self, Camera_State) == Camera_NoFeed);
        }
        else
            Update(page, nullptr, false);

        return result;
    }

    // The review has no per-frame tick, and is rebuilt with the menus
    uint32_t __fastcall ReviewShow_Hook(uint8_t* review, void*, uint8_t* page)
    {
        g_review = review;
        return g_reviewShow.thiscall<uint32_t>(review, page);
    }

    // Loading a level from in game rebuilds the menus, and with them the HUD handler, while the old controller
    // still updates input
    void __fastcall HudDestroy_Hook(uint8_t* hud, void*)
    {
        g_hud = nullptr;
        g_panelPage = nullptr;
        g_endPage = nullptr;
        g_review = nullptr;
        g_hudDestroy.thiscall(hud);
    }

    // What a click on one of the statistics page's buttons does; the review reads only the button's id
    void Activate(uint32_t id)
    {
        const uint32_t button[2] = { 0, id };
        g_activate(g_review + Review_Listener, button);
    }

    // PC still answers Xbox's quit box but lost the key that opened it. Accept and cancel are given, as the box
    // writes its own into empty ones.
    void QuitBox()
    {
        auto localize = [](const wchar_t* section, const wchar_t* key, const wchar_t* package)
        {
            auto text = g_localize(section, key, package, nullptr, 0, 1);
            return std::wstring(text ? text : L"");
        };
        auto view = [](const std::wstring& s) { const int count = static_cast<int>(s.size()) + 1; return Text{ s.c_str(), count, count }; };

        const std::wstring title   = localize(L"MenuPause", L"QuitMainTitle", L"Localization\\PreGame_PC");
        const std::wstring message = localize(L"MenuPause", L"QuitMainMsg", L"Localization\\PreGame_PC");
        const std::wstring accept  = localize(L"MESSAGEBOX", L"Yes", L"Localization\\System");
        const std::wstring cancel  = localize(L"MESSAGEBOX", L"No", L"Localization\\System");
        const Text texts[] = { view(title), view(message), view(accept), view(cancel) };

        g_msgBox(Field<uint8_t*>(g_review, Review_Menus), MsgBox_Quit, &texts[0], &texts[1], MsgBox_YesNo, 1,
            g_review + Review_MsgBoxListener, &texts[2], &texts[3], 0, 0, 0);
    }

    // The lobby's keys (and its Modify Game page's) are the player's own, a session or not, and so are co-op Save
    // Game's, which only the host opens and whose save goes to the joiner as its own message; in a mission's net
    // session the menus otherwise run from replayed keys
    bool LocalMenus(uint8_t* page)
    {
        const uint32_t id = page ? Field<uint32_t>(page, Page_Id) : 0;
        return !IsNetSession() || id == P_LobbyLan || id == P_ManageGame || id == P_CoopSaveGame;
    }

    const Screen* MenuScreen(uint8_t* page)
    {
        const uint32_t id = page ? Field<uint32_t>(page, Page_Id) : 0;
        auto screen = std::find_if(std::begin(Screens) + MenuScreensBegin, std::end(Screens), [id](const Screen& s) { return s.page == id; });
        return screen != std::end(Screens) ? &*screen : nullptr;
    }

    bool IsPressed(const Screen& screen, uint8_t* child)
    {
        const uint32_t id = Field<uint32_t>(child, Child_Id);
        return std::any_of(screen.presses.begin(), screen.presses.end(), [id](const PadPress& p) { return p.button == id; });
    }

    // The page's list has a row selected
    bool HasSelection(uint8_t* page, const Screen& screen)
    {
        auto child = screen.focusIsList ? g_findChild(page, screen.focus) : nullptr;
        auto list = child ? Field<uint8_t*>(child, Child_Element) : nullptr;
        return list && Field<int16_t>(list, List_Current) != -1;
    }

    // The game's own say on the button (it disables DELETE with nothing to delete), and the selection its prompt needs
    // Visible, or hidden only for the pad
    bool ShownByGame(uint8_t* child, const Screen& screen)
    {
        if (Field<uint8_t>(child, Child_Flags) & 1)
            return true;
        auto at = std::find(screen.mouseOnly.begin(), screen.mouseOnly.end(), Field<uint32_t>(child, Child_Id));
        return at != screen.mouseOnly.end() && g_hiddenHere[&screen - std::begin(Screens)][at - screen.mouseOnly.begin()];
    }

    uint8_t* PressableButton(uint8_t* page, const Screen& screen, const PadPress& press)
    {
        auto button = g_findChild(page, press.button);
        if (!button || !(Field<uint8_t>(button, Child_State) & Child_Enabled) || !ShownByGame(button, screen))
            return nullptr;
        return !press.needsRow || HasSelection(page, screen) ? button : nullptr;
    }

    // A menu list opens on no row, and the mouse leaves it on none after hovering off it. The pad needs a selection:
    // the page's default item when nothing visible has focus, and the first row it can take when that list has none.
    // A button a pad key presses is out of the pad's reach otherwise, so focus that lands on it goes back too.
    bool Select(uint8_t* page, const Screen& screen)
    {
        bool changed = false;
        auto focus = Field<uint8_t*>(page, Page_Focus);
        if (!focus || !(Field<uint8_t>(focus, Child_Flags) & 1) || IsPressed(screen, focus))
        {
            // Back from a popup, the page may have lost its focus; the place it had beats the page's default
            auto remembered = g_lastFocus.find(page);
            auto wanted = remembered != g_lastFocus.end() ? g_findChild(page, remembered->second) : nullptr;
            if (!wanted || !(Field<uint8_t>(wanted, Child_Flags) & 1) || IsPressed(screen, wanted))
                wanted = g_findChild(page, screen.focus);
            if (!wanted)
                return false;
            if (wanted != focus)
            {
                g_setFocus(page, wanted);
                changed = true;
            }
            focus = wanted;
        }

        auto list = screen.focusIsList && Field<uint32_t>(focus, Child_Id) == screen.focus ? Field<uint8_t*>(focus, Child_Element) : nullptr;

        // A page can open with its list on a row drawn before the list had focus, so unhighlighted; once per visit the
        // row is set again with force, which redraws it
        if (page != g_selectedPage)
        {
            g_selectedPage = page;
            const ptrdiff_t rows = list ? (Field<uint8_t*>(list, List_Rows + 4) - Field<uint8_t*>(list, List_Rows)) / List_RowSize : 0;
            spdlog::info("ButtonPrompts: page {:08X} opened with focus {:08X}, row {} of {}, list flags {:02X}", screen.page,
                Field<uint32_t>(focus, Child_Id), list ? Field<int16_t>(list, List_Current) : -2, rows, list ? Field<uint8_t>(list, List_Flags) : 0);
            if (list && Field<int16_t>(list, List_Current) != -1)
                g_listSelect(list, Field<int16_t>(list, List_Current), 1, 0);
        }

        if (list && Field<int16_t>(list, List_Current) == -1)
        {
            const ptrdiff_t rows = (Field<uint8_t*>(list, List_Rows + 4) - Field<uint8_t*>(list, List_Rows)) / List_RowSize;
            for (int row = 0; row < rows; ++row)
            {
                if (g_listSelect(list, row, 0, 0))
                {
                    changed = true;
                    break;
                }
            }
        }
        return changed;
    }

    // Xbox menu lists wrap around, PC usually ends at buttons the pad has hidden. Only a list this wrapped is unwrapped.
    void Wrap(uint8_t* page, const Screen& screen, bool pad)
    {
        auto child = screen.focusIsList && std::find(std::begin(NoWrapPages), std::end(NoWrapPages), screen.page) == std::end(NoWrapPages)
            ? g_findChild(page, screen.focus) : nullptr;
        auto list = child ? Field<uint8_t*>(child, Child_Element) : nullptr;
        if (!list)
            return;

        uint8_t& flags = Field<uint8_t>(list, List_Flags);
        auto wrapped = std::find(g_wrapped.begin(), g_wrapped.end(), list);
        if (pad && !(flags & 1))
        {
            flags |= 1;
            g_wrapped.push_back(list);
        }
        else if (!pad && wrapped != g_wrapped.end())
        {
            flags &= ~1;
            g_wrapped.erase(wrapped);
        }
    }

    // The key the training box closes on: the one bound to Interaction, or Enter (the menus' own) when none is
    int TrainingKey()
    {
        constexpr ptrdiff_t Engine_Client = 0x44, Client_Viewports = 0x2C;
        constexpr int IK_Enter = 0x0D;

        auto engine = static_cast<uint8_t*>(scct::GEngine);
        auto client = engine ? Field<uint8_t*>(engine, Engine_Client) : nullptr;
        auto viewports = client ? Field<uint8_t**>(client, Client_Viewports) : nullptr;
        const int bound = viewports && viewports[0] ? SDLController_BoundKey(viewports[0], L"Interaction") : 0;
        return bound ? bound : IK_Enter;
    }

    // "PRESS <key> TO CONTINUE", the key named as the Controls page names it; empty when the name cannot be had
    std::wstring TrainingKeyLine(uint8_t* menus, int key)
    {
        static Text label{};   // the game's FString, kept so its buffer is reused
        if (!g_keyLabel || !g_localize || !g_keyLabel(menus, key, &label) || !label.data || !*label.data)
            return {};

        std::wstring name = label.data;
        CharUpperBuffW(name.data(), static_cast<DWORD>(name.size()));
        const wchar_t* press = g_localize(L"TRAINING", L"Press", L"Localization\\InGameMenus", nullptr, 0, 1);
        const wchar_t* next  = g_localize(L"TRAINING", L"Continue", L"Localization\\InGameMenus", nullptr, 0, 1);
        return std::wstring(press ? press : L"") + L" " + name + L" " + (next ? next : L"");
    }

    // The training message box's footer (its list's footer area, so one per menus): Xbox's PRESS (A) TO CONTINUE with
    // the pad, PC's own line otherwise. Only what is drawn follows the pad, so a net session is no different.
    void TrainingFooter(uint8_t* menus, bool pad)
    {
        constexpr size_t   Menus_GetPackage = 0x34 / sizeof(void*);
        constexpr uint32_t A_footer_training = Crc32("A_footer_training"), L_Continue = Crc32("L_Continue");
        constexpr uint32_t PadOnly[] = { L_Press, Crc32("I_Button"), L_ContinuePad };

        auto getPackage = (*reinterpret_cast<GetPackage_t**>(menus))[Menus_GetPackage];
        auto package = g_findArea ? getPackage(menus, "system_PC") : nullptr;
        auto area = package ? g_findArea(package, A_footer_training) : nullptr;
        auto line = area ? g_findChild(area, L_Continue) : nullptr;
        if (!line)
            return;

        if (area != g_trainingFooter)
        {
            g_trainingFooter = area;
            g_trainingLineHidden = false;
            g_trainingLineKey = 0;
            if (g_setLocalized)
            {
                g_setLocalized(area, L_Press, L"TRAINING", L"Press", L"Localization\\InGameMenus", true);
                g_setLocalized(area, L_ContinuePad, L"TRAINING", L"Continue", L"Localization\\InGameMenus", true);
            }
        }

        // The game hides its line while the box waits for the teammate (WAITING); the pad's follows it
        const bool shown = (Field<uint8_t>(line, Child_Flags) & 1) || g_trainingLineHidden;
        const bool padLine = pad && shown;
        if (padLine && (Field<uint8_t>(line, Child_Flags) & 1))
        {
            Show(line, false);
            g_trainingLineHidden = true;
        }
        else if (!padLine && g_trainingLineHidden)
        {
            Show(line, true);
            g_trainingLineHidden = false;
        }
        for (uint32_t id : PadOnly)
            if (auto child = g_findChild(area, id))
                Show(child, padLine);

        // PC's line names Space, but the box takes the Interaction binding: it names that key, in the pad's words, and
        // follows a rebind
        auto element = Field<uint8_t*>(line, Child_Element);
        const int key = !padLine && element && g_setText ? TrainingKey() : 0;
        if (key && key != g_trainingLineKey)
        {
            g_trainingLineKey = key;
            const std::wstring text = TrainingKeyLine(menus, key);
            if (!text.empty())
                g_setText(element, text.c_str());

            static std::wstring logged = L"-";
            if (text != logged)
            {
                logged = text;
                spdlog::info("ButtonPrompts: training box line \"{}\" (area {})", std::string(text.begin(), text.end()),
                    static_cast<void*>(area));
            }
        }
    }

    // Co-op pause: the list shows its row only while it has the focus, and is entered at its top from the ready box
    // above it, at its bottom from RESUME GAME below. Only the page's own focus decides, so both machines agree.
    void PauseListFollowsFocus(uint8_t* page)
    {
        auto child = g_findChild(page, Lst_menu);
        auto list = child ? Field<uint8_t*>(child, Child_Element) : nullptr;
        auto focus = Field<uint8_t*>(page, Page_Focus);
        if (!list || !focus)
            return;

        uint32_t& last = g_pauseFocus[page];
        const int16_t row = Field<int16_t>(list, List_Current);
        if (focus != child && row != -1)
            g_listSelect(list, -1, 1, 0);
        else if (focus == child && row == -1)
        {
            const ptrdiff_t rows = (Field<uint8_t*>(list, List_Rows + 4) - Field<uint8_t*>(list, List_Rows)) / List_RowSize;
            if (rows > 0)
                g_listSelect(list, last == B_ResumeGame ? static_cast<int>(rows - 1) : 0, 1, 1);
        }
        last = Field<uint32_t>(focus, Child_Id);
    }

    // The Movies page plays the credits or the teaser, Xbox shows a prompt over the credits only
    bool TeaserPlaying(uint8_t* page)
    {
        return g_movies && Field<uint32_t>(page, Page_Id) == P_Movies && Field<uint8_t*>(g_movies, Movies_Page) == page &&
               Field<int>(g_movies, Movies_Teaser) != 0 && Field<uint8_t>(g_movies, Movies_Playing);
    }

    // The Movies page's start handler, as the page is shown
    char __fastcall MoviesStart_Hook(uint8_t* self, void*, uint8_t* page)
    {
        g_movies = self;
        return g_moviesStart.thiscall<char>(self, page);
    }

    // The loading screen writes its texts as it comes up; with the pad last in use it asks for a button
    void __fastcall LoadingLocalize_Hook(uint8_t* screen, void*)
    {
        g_loadingLocalize.thiscall<void>(screen);
        if (Field<uint8_t>(screen, LoadingScreen_Texts) && g_setLocalized && SDLController_InUse())
            g_setLocalized(Field<void*>(screen, LoadingScreen_Page), T_PressKey, L"Loading", L"PressButton",
                L"Localization\\PreGame_PC", true);
    }

    // With the pad, a page's one remaining bar button sits in the bar's lower row; the mouse has it where the .mgm does
    void MoveRows(uint8_t* page, bool pad)
    {
        const uint32_t id = Field<uint32_t>(page, Page_Id);
        for (const MovedRow& row : MovedRows)
        {
            auto child = row.page == id ? g_findChild(page, row.child) : nullptr;
            auto instance = child ? Field<uint8_t*>(child, Child_Element) : nullptr;
            auto frame = instance ? Field<uint8_t*>(instance, Instance_Frame) : nullptr;
            if (!frame)
                continue;

            if (Field<int16_t>(frame, Frame_Place) != row.x)
            {
                if (!g_moveFailed)
                    spdlog::error("ButtonPrompts: {:08X} on page {:08X} is not at x {}, not moved", row.child, id, row.x);
                g_moveFailed = true;
                continue;
            }
            Field<int16_t>(frame, Frame_Place + 2) = pad ? row.padY : row.y;
        }

        for (const MovedImage& image : MovedImages)
        {
            auto child = image.page == id ? g_findChild(page, image.child) : nullptr;
            auto element = child ? Field<uint8_t*>(child, Child_Element) : nullptr;
            auto frame = element ? Field<uint8_t*>(element, Instance_Frame) : nullptr;
            if (!frame)
                continue;

            const int16_t top = Field<int16_t>(frame, Frame_Rect + 4);
            if (Field<int16_t>(frame, Frame_Rect) != image.left || (top != image.top && top != image.padTop))
            {
                if (!g_moveFailed)
                    spdlog::error("ButtonPrompts: {:08X} on page {:08X} is not at {}, {}, not moved", image.child, id, image.left, image.top);
                g_moveFailed = true;
                continue;
            }
            Field<int16_t>(frame, Frame_Rect + 4) = pad ? image.padTop : image.top;
            Field<int16_t>(frame, Frame_Rect + 6) = pad ? image.padBottom : image.bottom;
        }
    }

    // The interaction's tick, after the menus' input context has ticked; ESI is the menus, front-end and in-game alike
    void MenusTick(SafetyHookContext& ctx)
    {
        auto menus = reinterpret_cast<uint8_t*>(ctx.esi);
        auto context = g_context(menus);
        auto top = context ? TopPage(context) : nullptr;
        MenuCursor_Tick(menus);

        const uint32_t topPageId = top ? Field<uint32_t>(top, Page_Id) : 0;
        if (topPageId == P_ShaderAdvanced)
            AdvancedPage_ShaderOptionsShown(top);
        if (topPageId == EnhancedGraphics_PageId())
            EnhancedGraphics_Shown(top);
        if (topPageId == EnhancedHdr_PageId())
            EnhancedHdr_Shown(top);
        if (topPageId == P_MsgBox_Training || topPageId == P_MsgBox_Training2)
            TrainingFooter(menus, SDLController_InUse());

        // A co-op mission keeps the HUD's menus ticking under the pause menus; only the menus showing a menu page (or
        // the last that did) is followed
        if (MenuScreen(top))
            g_screenMenus = menus;
        else if (g_screenMenus && menus != g_screenMenus)
            return;

        VirtualKeyboard_Tick(menus, top);

        // The hidden cursor would keep whatever it was over highlighted; the next mouse move hovers it again
        auto hovered = top && SDLController_InUse() && LocalMenus(top) ? Field<uint8_t*>(top, Page_Hovered) : nullptr;
        if (hovered)
        {
            auto element = Field<uint8_t*>(hovered, Child_Element);
            using MouseLeave_t = void(__thiscall*)(void* element, void* child);
            if (element)
                (*reinterpret_cast<MouseLeave_t**>(element))[Element_MouseLeave](element, hovered);
            Field<uint8_t*>(top, Page_Hovered) = nullptr;
        }
        // Coming back to a page from one pushed over it (a popup, a sub-page), the page may focus its default again;
        // the pad returns to where it was
        bool returned = false;
        bool fresh = false;
        if (top != g_lastTop)
        {
            if (top && top == g_covered)
                returned = true;
            g_covered = g_lastTop && top && IsOnStack(static_cast<uint8_t*>(context), g_lastTop) ? g_lastTop : (returned ? nullptr : g_covered);

            // Advanced opens on its first row each time, except back from its own popup or a message box
            const uint32_t topId = top ? Field<uint32_t>(top, Page_Id) : 0;
            fresh = topId == P_DisplayAdvanced && g_lastTopId != P_ShaderAdvanced && g_lastTopId != P_MsgBox;
            g_lastTop = top;
            g_lastTopId = topId;
        }

        if (auto screen = MenuScreen(top))
        {
            if (fresh && SDLController_InUse() && LocalMenus(top))
            {
                g_lastFocus.erase(top);
                if (auto first = g_findChild(top, screen->focus))
                    g_setFocus(top, first);
            }

            auto remembered = returned && !fresh && SDLController_InUse() && LocalMenus(top) ? g_lastFocus.find(top) : g_lastFocus.end();
            auto back = remembered != g_lastFocus.end() ? g_findChild(top, remembered->second) : nullptr;
            if (back && back != Field<uint8_t*>(top, Page_Focus) && (Field<uint8_t>(back, Child_Flags) & 1) && !IsPressed(*screen, back))
                g_setFocus(top, back);

            auto focus = Field<uint8_t*>(top, Page_Focus);
            if (focus && (Field<uint8_t>(focus, Child_Flags) & 1) && !IsPressed(*screen, focus))
                g_lastFocus[top] = Field<uint32_t>(focus, Child_Id);

            const bool pad = SDLController_InUse() && LocalMenus(top);
            if (pad)
                Select(top, *screen);
            else
                g_selectedPage = nullptr;

            Wrap(top, *screen, pad);
            if (Field<uint32_t>(top, Page_Id) == P_PauseOnline)
                PauseListFollowsFocus(top);

            std::wstring prompts = screen->prompts[0] ? screen->prompts[0] : L"";
            for (const PadPress& press : screen->presses)
                if (press.prompt && (press.button ? PressableButton(top, *screen, press) != nullptr
                                                  : !press.needsRow || HasSelection(top, *screen)))
                {
                    auto engine = static_cast<uint8_t*>(scct::GEngine);
                    const bool joiner = engine && Field<int>(engine, Engine_SessionRole) != RoleHost;
                    prompts.append(prompts.empty() ? L"" : L",").append(press.prompt == LobbyLaunch && joiner ? LobbyReady : press.prompt);
                }
            if (Field<uint32_t>(top, Page_Id) == P_VirtualKeyboard)
                prompts = VirtualKeyboard_Prompts();
            Update(top, menus, false, prompts.empty() ? nullptr : prompts.c_str(), TeaserPlaying(top));
            MoveRows(top, SDLController_InUse());
        }
        else
        {
            g_selectedPage = nullptr;
        }

        g_padWasInUse = SDLController_InUse();
    }

    // The first pad key after the mouse left nothing selected only selects, as the menus' tick would have
    bool Refocus(uint8_t* page, int key)
    {
        constexpr int IK_DPadUp = 0x97, IK_DPadRight = 0x9A, IK_AnalogUp = 0xC4, IK_Joy16 = 0xD7;

        const bool padKey = (key >= IK_DPadUp && key <= IK_DPadRight) || (key >= IK_AnalogUp && key <= IK_Joy16);
        auto screen = MenuScreen(page);
        if (!padKey || !screen || g_padWasInUse || !g_menusTick || !LocalMenus(page) || !Select(page, *screen))
            return false;

        spdlog::info("ButtonPrompts: pad selected {:08X} on page {:08X}", Field<uint32_t>(Field<uint8_t*>(page, Page_Focus), Child_Id),
            Field<uint32_t>(page, Page_Id));
        return true;
    }
}

bool ButtonPrompts_InNetSession()
{
    return IsNetSession();
}

void ButtonPrompts_AfterMenuKey(uint8_t* page)
{
    auto [refocusPage, child] = std::exchange(g_refocusAfter, {});
    if (child && refocusPage == page && g_setFocus)
        g_setFocus(page, child);
}

// Solo disables the hidden buttons and keeps the pad off those it presses another way (the tabs) through Select; a
// net session can do neither (both machines run the menus, and the device is each one's own), so there the pad would
// reach them. Only the replayed key and the page decide here.
void ButtonPrompts_AfterDirection(uint8_t* page, uint8_t* focusBefore, int key)
{
    constexpr int IK_DPadUp = 0x97, IK_DPadRight = 0x9A, IK_AnalogUp = 0xC4, IK_AnalogRight = 0xC7;

    const bool direction = (key >= IK_DPadUp && key <= IK_DPadRight) || (key >= IK_AnalogUp && key <= IK_AnalogRight);
    auto screen = direction && focusBefore && g_setFocus ? MenuScreen(page) : nullptr;
    auto focus = screen ? Field<uint8_t*>(page, Page_Focus) : nullptr;
    if (!focus || focus == focusBefore)
        return;

    const uint32_t id = Field<uint32_t>(focus, Child_Id);
    if (std::find(screen->mouseOnly.begin(), screen->mouseOnly.end(), id) != screen->mouseOnly.end() || IsPressed(*screen, focus))
        g_setFocus(page, focusBefore);
}

// The end mission page continues on any key, from the controller only A does. The loading screen continues on
// any button but not a direction: a held one repeats, and each repeat while the intro movie opens under the still
// visible page starts the movie over.
bool ButtonPrompts_IgnoresKey(uint8_t* page, int key)
{
    constexpr int IK_DPadUp = 0x97, IK_DPadRight = 0x9A, IK_AnalogUp = 0xC4, IK_AnalogRight = 0xC7, IK_Joy1 = 0xC8,
                  IK_Joy16 = 0xD7;

    const bool padKey = (key >= IK_DPadUp && key <= IK_DPadRight) || (key >= IK_AnalogUp && key <= IK_Joy16);
    if (padKey && page && Field<uint32_t>(page, Page_Id) == P_LoadingScreen)
        return (key >= IK_DPadUp && key <= IK_DPadRight) || (key >= IK_AnalogUp && key <= IK_AnalogRight);
    return padKey && key != IK_Joy1 && page && Field<uint32_t>(page, Page_Id) == P_endmission && !IsNetSession();
}

// Xbox's keys on the statistics page, where PC's buttons are hidden while the controller is in use, the first pad
// key on a menu page
bool ButtonPrompts_PadKey(uint8_t* page, int key)
{
    if (Refocus(page, key))
        return true;

    if (key == IK_Joy1 && page && Field<uint32_t>(page, Page_Id) == P_LobbyLan && SDLController_InUse())
        return true;

    constexpr int IK_DPadDown = 0x98, IK_AnalogDown = 0xC5;
    if ((key == IK_DPadDown || key == IK_AnalogDown) && page && Field<uint32_t>(page, Page_Id) == P_Briefing && SDLController_InUse())
    {
        auto focus = Field<uint8_t*>(page, Page_Focus);
        auto child = focus && Field<uint32_t>(focus, Child_Id) == B_LoadOut ? g_findChild(page, Lst_Perso) : nullptr;
        auto list = child ? Field<uint8_t*>(child, Child_Element) : nullptr;
        if (list)
        {
            g_setFocus(page, child);
            g_listSelect(list, 0, 1, 1);
            return true;
        }
    }

    if (!g_review || !page || Field<uint32_t>(page, Page_Id) != P_MissionStatistics || !SDLController_InUse() || IsNetSession())
        return false;

    switch (key)
    {
    case IK_Joy1: Activate(B_NextMission); break;
    case IK_Joy2: Activate(B_Objectives); break;
    case IK_Joy3: QuitBox(); break;
    case IK_Joy4: Activate(B_RetryMission); break;
    default: return false;
    }

    spdlog::info("ButtonPrompts: pad key {:02X} on the mission statistics", key);
    return true;
}

// A pad key that stands for one of a menu page's own buttons gives that button the focus and is sent on as Enter
int ButtonPrompts_MenuKey(uint8_t* page, int key)
{
    constexpr int IK_Enter = 0x0D, IK_Joy8 = 0xCF;

    // In a mission's net session both machines take the replayed key, so there only a press that depends on nothing
    // local goes: closing an open dropdown, a tab (LB / RB) or a page's own way back (B), never a button hidden for
    // this machine's pad
    const bool replayed = page && !LocalMenus(page);
    if (!page || !g_menusTick || (!replayed && !SDLController_InUse()))
        return 0;

    // B on an open dropdown closes it, as a click outside it does (or, on a page without that, a second click on its
    // button), instead of leaving the page with the list still open
    auto focus = Field<uint8_t*>(page, Page_Focus);
    if (key == IK_Joy2 || key == IK_Joy8)
    {
        for (uint32_t id : CatchAlls)
        {
            auto catchAll = g_findChild(page, id);
            if (catchAll && (Field<uint8_t>(catchAll, Child_Flags) & 1))
            {
                // The catch-all hides with the list and would keep the focus; it goes back to the list's button
                for (const Dropdown& dropdown : Dropdowns)
                {
                    auto list = g_findChild(page, dropdown.list);
                    if (list && (Field<uint8_t>(list, Child_Flags) & 1))
                        g_refocusAfter = { page, g_findChild(page, dropdown.button) };
                }
                g_setFocus(page, catchAll);
                spdlog::info("ButtonPrompts: pad key {:02X} closes the open dropdown through {:08X}", key, id);
                return IK_Enter;
            }
        }

        const uint32_t id = focus && (Field<uint8_t>(focus, Child_Flags) & 1) ? Field<uint32_t>(focus, Child_Id) : 0;
        auto dropdown = std::find_if(std::begin(Dropdowns), std::end(Dropdowns), [id](const Dropdown& d) { return d.list == id; });
        auto button = dropdown != std::end(Dropdowns) ? g_findChild(page, dropdown->button) : nullptr;
        if (button)
        {
            g_setFocus(page, button);
            spdlog::info("ButtonPrompts: pad key {:02X} closes dropdown {:08X}", key, id);
            return IK_Enter;
        }
    }

    auto screen = MenuScreen(page);
    if (!screen)
        return 0;

    for (const PadPress& press : screen->presses)
    {
        if (press.key != key)
            continue;
        if (replayed && ((key != IK_Joy2 && key != IK_Joy5 && key != IK_Joy6) ||
                         std::find(screen->mouseOnly.begin(), screen->mouseOnly.end(), press.button) != screen->mouseOnly.end()))
            continue;

        auto button = PressableButton(page, *screen, press);
        if (!button)
            continue;

        g_setFocus(page, button);
        spdlog::info("ButtonPrompts: pad key {:02X} presses {:08X} on page {:08X}", key, press.button, screen->page);
        return IK_Enter;
    }
    return 0;
}

bool ButtonPrompts_ShowPage(void* menus, void* page, bool show)
{
    return g_showPage && menus && page && g_showPage.thiscall<bool>(menus, page, show, 1, 0);
}

// PC never shows the interaction panel's page, and the HUD does not tick in an interaction view, so this runs from
// the input update. The game fills the panel when its page is pushed.
void ButtonPrompts_Update(void* localPlayer)
{
    // A new level has a new controller, and a new HUD handler once the HUD ticks
    auto controller = static_cast<uint8_t*>(localPlayer);
    if (controller != g_player)
    {
        g_player = controller;
        g_hud = nullptr;
        g_panelPage = nullptr;
        g_endPage = nullptr;
        g_review = nullptr;
    }

    // Co-op's review differs (no retry, NEXT MISSION quits to the lobby) and is left as PC has it
    if (g_review && !IsNetSession())
    {
        auto menus = Field<uint8_t*>(g_review, Review_Menus);
        auto context = menus ? g_context(menus) : nullptr;
        auto top = context ? TopPage(context) : nullptr;
        const uint32_t topId = top ? Field<uint32_t>(top, Page_Id) : 0;
        if (topId == P_ObjectiveReview || topId == P_MissionStatistics)
            Update(top, menus, false);
    }

    if (!g_showPanel || !g_hud || !controller)
        return;

    auto endPage = Field<uint8_t*>(g_hud, Hud_EndPage);
    if (endPage && g_setLocalized && Field<uint32_t>(endPage, Page_Id) == P_endmission)
    {
        if (endPage != g_endPage)
        {
            g_endPage = endPage;
            g_setLocalized(endPage, L_Press, L"TRAINING", L"Press", L"Localization\\InGameMenus", true);
            g_setLocalized(endPage, L_ContinuePad, L"TRAINING", L"Continue", L"Localization\\InGameMenus", true);
        }
        Update(endPage, nullptr, false);
    }

    const uint8_t interaction = Field<uint8_t>(controller, Controller_Interaction);
    if (interaction != g_loggedInteraction)
    {
        g_loggedInteraction = interaction;
        spdlog::info("ButtonPrompts: interaction view {}", interaction);
    }

    // Hacking, bomb, cryo tank, missile and crane: the views the game has prompts for
    const bool prompted = (interaction == 1 || (interaction >= 5 && interaction <= 8)) && !IsNetSession();
    if (!prompted && !g_panelPage)
        return;

    auto page = Field<uint8_t*>(g_hud, Hud_PanelPage);
    auto menus = Field<uint8_t*>(g_hud, Hud_Menus);
    auto context = page && menus ? static_cast<uint8_t*>(g_context(menus)) : nullptr;
    if (!context)
        return;

    // The page hides every page under it, and only the top page can be taken off. It goes on once the game has
    // taken the HUD off for the view.
    auto top = TopPage(context);
    const uint32_t topId = top ? Field<uint32_t>(top, Page_Id) : 0;
    const bool wanted = prompted && SDLController_InUse();
    const bool pushed = IsOnStack(context, page);

    if (wanted && !pushed && topId != P_hud && topId != P_hudCoop)
        g_showPanel(g_hud, true);
    else if (!wanted && pushed && top == page)
        g_showPanel(g_hud, false);

    g_panelPage = IsOnStack(context, page) ? page : nullptr;
    Update(page, nullptr, false);

    // Hacking has the panel beside the device; the other views leave it where the page puts it
    auto child = g_findChild(page, Panels[0]);
    auto instance = child ? Field<uint8_t*>(child, Child_Element) : nullptr;
    auto frame = instance ? Field<uint8_t*>(instance, Instance_Frame) : nullptr;
    if (frame)
    {
        auto place = interaction == Interaction_Hacking ? HackingPlace : &Field<int16_t>(g_hud, Hud_PanelPlace);
        Field<int16_t>(frame, Frame_Place)     = place[0];
        Field<int16_t>(frame, Frame_Place + 2) = place[1];
    }
}

bool ButtonPrompts_OnStickyCamera()
{
    constexpr uint64_t TickGapMs = 250;
    return g_cameraOnTop && GetTickCount64() - g_cameraOnTop < TickGapMs;
}

FEATURE(PreInit, ButtonPrompts)
{
    if (!bButtonPrompts)
        return;

    auto fill      = hook::pattern("81 EC D4 00 00 00 A1 ? ? ? ? 55 56 8B B4 24 E0 00 00 00 33 ED 3B F5 89 84 24 D8 00 00 00 74 3A 8B 84 24 E8 00 00 00 2B C5 74 0F 48 75 2C 68");
    auto findChild = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 04");
    auto context   = hook::pattern("8B 41 0C 50 E8 ? ? ? ? 8B C8 E8 ? ? ? ? C3 CC CC CC CC CC CC CC");
    auto topPage   = hook::pattern("8B 51 04 85 D2 56 74 0E 8B 71 08 8B C6 2B C2 C1 F8 03 85 C0 75 06 33 C0 5E C2 04 00 8A 44 24 08");
    auto showPage  = hook::pattern("51 53 8B 5C 24 0C 85 DB C7 44 24 04 00 00 00 00 75 07 32 C0 5B 59 C2 10 00 8B 41 0C 56 50 E8");
    auto setEnabled = hook::pattern("8A 51 4C 8A 44 24 04 53 8A DA D0 EB 80 E3 01 3A D8 5B 74 22");
    auto showPanel = hook::pattern("56 8B F1 8B 46 2C 85 C0 0F 84 8E 00 00 00 53 8B 5C 24 0C E8 ? ? ? ? 84 DB 74 62 85 C0 75 7B 8B 46 1C 33 C9 8A 48 0C 51 8B 48 04 E8");
    auto hudDestroy = hook::pattern("56 8B F1 C7 06 ? ? ? ? C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? E8 ? ? ? ? 8B 8E F0 01 00 00 85 C9 74 06 8B 01 6A 01 FF 10");
    if (fill.size() != 1 || findChild.size() != 1 || context.size() != 1 || topPage.size() != 1 || showPanel.size() != 1 ||
        showPage.size() != 1 || setEnabled.size() != 1 || hudDestroy.size() != 1)
    {
        spdlog::error("ButtonPrompts: pattern not found, not installed");
        return;
    }

    hook::pattern ticks[HandlerCount] =
    {
        hook::pattern("56 8B F1 8B 4E 10 57 8D 46 3C 50 E8 ? ? ? ? 8B 4C 24 0C 8B 79 14 8D 54 24 0C 68 ? ? ? ? 52 E8 ? ? ? ? 8B 08 83 C4 08 3B F9 0F 85 60 01 00 00 8B 46 10 33 C9"),
        hook::pattern("51 56 57 8B 7C 24 10 68 ? ? ? ? 57 8B F1 C7 44 24 10 00 00 00 00 E8 ? ? ? ? 83 C4 08 85 C0 B2 02 74 09 84 57 20 0F 85 E1 00 00 00 8B 46 6C"),
        hook::pattern("8B 44 24 04 83 EC 0C 56 68 ? ? ? ? 50 8B F1 E8 ? ? ? ? 83 C4 08 85 C0 0F 84 00 04 00 00 8B 46 08 8B 48 04 53 33 DB 3B CB 55 57"),
        hook::pattern("8B 44 24 04 83 EC 08 56 68 ? ? ? ? 50 8B F1 E8 ? ? ? ? 83 C4 08 85 C0 0F 84 97 00 00 00 53 57 8B CE E8 ? ? ? ? 8D 4E 74 51 8B 4E 10 E8"),
        hook::pattern("56 57 8B 7C 24 0C 68 ? ? ? ? 57 8B F1 E8 ? ? ? ? 83 C4 08 85 C0 74 12 F6 47 20 02 74 0C 8B 4E 08 8D 46 18 50 E8"),
        hook::pattern("83 EC 10 8B 54 24 14 56 8B F1 8B 46 20 85 C0 57 C7 44 24 08 00 00 00 00 0F 84 FC 00 00 00 8B 4A 14 39 48 14 0F 85 F0 00 00 00 8A 86 F0 01 00 00"),
    };
    constexpr const char* names[HandlerCount] = { "OPSAT", "computer", "sticky camera", "EEV", "optic cable", "HUD" };
    void* const hooks[HandlerCount] =
    {
        reinterpret_cast<void*>(&Tick<Opsat>), reinterpret_cast<void*>(&Tick<Computer>), reinterpret_cast<void*>(&Tick<Camera>),
        reinterpret_cast<void*>(&Tick<Eev>), reinterpret_cast<void*>(&Tick<OpticCable>), reinterpret_cast<void*>(&Tick<Hud>),
    };

    g_findChild  = reinterpret_cast<FindChild_t>(findChild.get_first(0));
    g_context    = reinterpret_cast<Context_t>(context.get_first(0));
    g_showPanel  = reinterpret_cast<ShowPanel_t>(showPanel.get_first(0));
    g_setEnabled = reinterpret_cast<SetEnabled_t>(setEnabled.get_first(0));

    g_fill     = safetyhook::create_inline(fill.get_first(0), reinterpret_cast<void*>(&Fill_Hook));
    g_topPage  = safetyhook::create_inline(topPage.get_first(0), reinterpret_cast<void*>(&TopPage_Hook));
    g_showPage = safetyhook::create_inline(showPage.get_first(0), reinterpret_cast<void*>(&ShowPage_Hook));
    g_hudDestroy = safetyhook::create_inline(hudDestroy.get_first(0), reinterpret_cast<void*>(&HudDestroy_Hook));
    if (!g_fill || !g_topPage || !g_showPage || !g_hudDestroy)
    {
        spdlog::error("ButtonPrompts: a hook FAILED (fill {}, top page {}, show page {}, HUD destroy {}), not installed",
            static_cast<bool>(g_fill), static_cast<bool>(g_topPage), static_cast<bool>(g_showPage), static_cast<bool>(g_hudDestroy));
        g_fill = {};
        g_topPage = {};
        g_showPage = {};
        g_hudDestroy = {};
        return;
    }

    for (size_t i = 0; i < HandlerCount; ++i)
    {
        if (ticks[i].size() != 1)
        {
            spdlog::error("ButtonPrompts: {} tick pattern not found, no prompts there", names[i]);
            continue;
        }

        g_tick[i] = safetyhook::create_inline(ticks[i].get_first(0), hooks[i]);
        if (g_tick[i])
            spdlog::info("ButtonPrompts: {} tick hooked at {:08X}", names[i], reinterpret_cast<uintptr_t>(ticks[i].get_first(0)));
        else
            spdlog::error("ButtonPrompts: {} tick hook at {:08X} FAILED", names[i], reinterpret_cast<uintptr_t>(ticks[i].get_first(0)));
    }

    auto menusTick = hook::pattern("8B C8 E8 ? ? ? ? 8B 4C 24 08 8B 06 51 8B CE FF 50 20 5E C2 04 00");
    auto setFocus  = hook::pattern("56 57 8B F9 8B 4F 24 85 C9 74 05 8B 01");
    auto listSelect = hook::pattern("51 53 55 56 8B F1 8B 46 6C 57 66 8B BE A8 00 00 00");
    auto findArea   = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 14");
    if (menusTick.size() != 1 || setFocus.size() != 1 || listSelect.size() != 1 || findArea.size() != 1)
    {
        spdlog::error("ButtonPrompts: menus pattern not found (tick {}, set focus {}, list select {}, find area {}), no prompts in the menus",
            menusTick.size(), setFocus.size(), listSelect.size(), findArea.size());
    }
    else
    {
        g_setFocus   = reinterpret_cast<SetFocus_t>(setFocus.get_first(0));
        g_listSelect = reinterpret_cast<ListSelect_t>(listSelect.get_first(0));
        g_findArea   = reinterpret_cast<FindArea_t>(findArea.get_first(0));
        g_menusTick = safetyhook::create_mid(menusTick.get_first(7), MenusTick);
        spdlog::info("ButtonPrompts: menus tick hook at {:08X} {}", reinterpret_cast<uintptr_t>(menusTick.get_first(7)),
            g_menusTick ? "installed" : "FAILED");
    }

    auto keyLabel = hook::pattern("56 57 8B 7C 24 10 8B F1 68 ? ? ? ? 8B CF E8 ? ? ? ? 8B 4E 04 33 C0 8A 46 0C 50 E8");
    auto setText  = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 38");
    if (keyLabel.size() == 1 && setText.size() == 1)
    {
        g_keyLabel = reinterpret_cast<KeyLabel_t>(keyLabel.get_first(0));
        g_setText  = reinterpret_cast<SetText_t>(setText.get_first(0));
    }
    else
        spdlog::error("ButtonPrompts: key label pattern not found ({} / {}), the training box keeps PRESS SPACE", keyLabel.size(), setText.size());

    auto moviesStart = hook::pattern("83 EC 1C 56 8B F1 8B 46 30 8B 4C 24 24 8B 40 14 39 41 14 C7 44 24 04 00 00 00 00 0F 85 ? ? ? ? 8A 46 60 84 C0 0F 84 ? ? ? ? 57 8B 7E 0C 8B 4F 04 85 C9 74 55");
    if (moviesStart.size() == 1)
        g_moviesStart = safetyhook::create_inline(moviesStart.get_first(0), reinterpret_cast<void*>(&MoviesStart_Hook));
    if (!g_moviesStart)
        spdlog::error("ButtonPrompts: Movies page start handler not hooked ({} matches), the teaser shows the credits' prompt", moviesStart.size());

    auto reviewShow   = hook::pattern("56 8B F1 8B 46 14 8B 48 04 85 C9 57 74 07 E8 ? ? ? ? EB 02 33 C0 8B 88 A8 00 00 00");
    auto activate     = hook::pattern("83 EC 30 56 57 8B F1 8B 4E 0C 68 ? ? ? ? E8 ? ? ? ? 84 C0 74 6B 8B 46 0C C6 40 14 01");
    auto msgBox       = hook::pattern("8B 44 24 2C 8B 54 24 28 50 8B 44 24 28");
    auto setLocalized = hook::pattern("8B 4C 24 04 83 EC 48 85 C9 0F 84 ? ? ? ? 8B 44 24 50 50 E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? 56 8B 70 08 85 F6 0F 84 ? ? ? ? 8B 4C 24 60 8B 54 24 5C");
    auto localize     = hook::pattern("81 EC 04 02 00 00 A1 ? ? ? ? 89 84 24 00 02 00 00 A1 ? ? ? ? 56 8B F0 81 E6 FF 00 00 00");
    if (reviewShow.size() != 1 || activate.size() != 1 || msgBox.size() != 1 || setLocalized.size() != 1 || localize.size() != 1)
    {
        spdlog::error("ButtonPrompts: end-of-mission pattern not found (review {}, activate {}, message box {}, set text {}, localize {}), no prompts there",
            reviewShow.size(), activate.size(), msgBox.size(), setLocalized.size(), localize.size());
        return;
    }

    g_activate     = reinterpret_cast<Activate_t>(activate.get_first(0));
    g_msgBox       = reinterpret_cast<MsgBox_t>(msgBox.get_first(0));
    g_localize     = reinterpret_cast<Localize_t>(localize.get_first(0));
    g_setLocalized = reinterpret_cast<SetLocalized_t>(setLocalized.get_first(0));
    g_reviewShow   = safetyhook::create_inline(reviewShow.get_first(0), reinterpret_cast<void*>(&ReviewShow_Hook));
    spdlog::info("ButtonPrompts: mission review hook at {:08X} {}", reinterpret_cast<uintptr_t>(reviewShow.get_first(0)),
        g_reviewShow ? "installed" : "FAILED");

    auto loadingLocalize = hook::pattern("56 8B F1 8A 46 5C 84 C0 74 44 A1");
    if (loadingLocalize.size() == 1)
        g_loadingLocalize = safetyhook::create_inline(loadingLocalize.get_first(0), reinterpret_cast<void*>(&LoadingLocalize_Hook));
    if (!g_loadingLocalize)
        spdlog::error("ButtonPrompts: loading screen texts not hooked ({} matches), no PRESS ANY BUTTON for the controller", loadingLocalize.size());
}
