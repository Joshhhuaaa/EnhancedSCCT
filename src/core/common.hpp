#pragma once

inline HMODULE baseModule = nullptr;
inline std::filesystem::path sExePath;
inline std::string sExeName;
inline std::filesystem::path sAsiPath;

void InitPaths();

// The SplinterCell3.ini the game loads: the one in its common AppData folder, not System\. Empty when the folder is
// not found.
std::filesystem::path GameIniPath();

namespace Memory
{
    void** FindIAT(HMODULE callerModule, const char* targetModule, const char* targetFunction);
    void*  ReadIAT(HMODULE callerModule, const char* targetModule, const char* targetFunction);
    bool   WriteIAT(HMODULE callerModule, const char* targetModule, const char* targetFunction, void* detour);
}
