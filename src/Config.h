#pragma once
#include <Windows.h>
#include "Utils.h"
#include "tiny-json.h"
#include <tuple> 
#include <string>
#include <vector>

class Config
{
public:
    Config();
    ~Config();

    // Looks in szFolder first, then in the current directory
    bool LoadConfig(const char* szConfigFile, const char* szFolder = nullptr);
    // True if there was a config file but it could not be read, so none of its settings are used
    bool IsInvalid() const { return invalid; }
    // Full path for a name from the config file. Those are relative to the folder given to LoadConfig
    std::string GetPath(const char* szName);
    const char* GetValue(const char* szPropertyName);
    bool GetBool(const char* szPropertyName, bool defaultReturn = false);
    std::string GetFileMapping(const char* szSourceFile);

    std::vector<std::tuple<const char*, const char*>> fileMappings;

private:
    void freeJSON();
    std::string GetTarget(const std::string& target);
    std::vector<std::tuple<const char*, const char*>> GetFileMappings();

    char* buffer;
    json_t* jsonMemory;
    const json_t* jsonRoot;
    std::string folder;
    bool invalid;
};

int TestConfig();
