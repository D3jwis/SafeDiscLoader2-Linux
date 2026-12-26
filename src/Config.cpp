#define _CRT_SECURE_NO_WARNINGS
#include "config.h"
#include "Utils.h"
#include "NString.h"

Config::Config()
{
	buffer = nullptr;
	jsonMemory = nullptr;
	jsonRoot = nullptr;
	invalid = false;
}

Config::~Config()
{
    freeJSON();
}

void Config::freeJSON()
{
	if (buffer)
	{
		delete[] buffer;
		buffer = nullptr;
	}
	if (jsonMemory)
	{
		delete[] jsonMemory;
		jsonMemory = nullptr;
	}
	jsonRoot = nullptr;
}


bool Config::LoadConfig(const char* szConfigFile, const char* szFolder)
{
    bool bResult = false;

    // The game can be started from any directory, so do not rely on the current one
    folder = "";
    if (szFolder && GetFileAttributesA(szFolder) != INVALID_FILE_ATTRIBUTES)
        folder = szFolder;

    FILE* fp = fopen(GetPath(szConfigFile).c_str(), "rb");
    if (fp == nullptr)
        fp = fopen(szConfigFile, "rb");
    invalid = fp != nullptr;
    if (fp)
    {
        freeJSON();

        fseek(fp, 0, SEEK_END);
        long fileSize = ftell(fp);
        fseek(fp, 0, SEEK_SET);

        if (fileSize > 0)
        {
            buffer = new char[fileSize + 1];
            if (buffer)
            {
                size_t bytesRead = fread(buffer, sizeof(char), fileSize, fp);
                if (bytesRead == (size_t)fileSize)
                {
                    buffer[fileSize] = '\0'; // Ensure null-termination

                    // Some editors start the file with a byte order mark, which is not part of the JSON
                    char* text = buffer;
                    if (strncmp(text, "\xEF\xBB\xBF", 3) == 0)
                        text += 3;

                    // Every value takes up at least two characters, so this is always enough
                    unsigned int maxFields = fileSize / 2 + 8;
                    jsonMemory = new json_t[maxFields];

                    jsonRoot = json_create(text, jsonMemory, maxFields);
                    if (jsonRoot)
                    {
						fileMappings = GetFileMappings();
                        invalid = false;
                        bResult = true; // Successfully parsed JSON
                    }
                }
                else
                {
                    delete[] buffer;
                    buffer = nullptr;
                }
            }
        }
        fclose(fp);
    }

    return bResult;
}

std::string Config::GetPath(const char* szName)
{
    bool relative = szName[0] != '\\' && szName[0] != '/' && !(szName[0] && szName[1] == ':');
    if (relative && !folder.empty())
        return folder + "\\" + szName;
    return szName;
}

// Targets like .\Data\File.dat are files of the game. Find them even if the current directory is a different one
std::string Config::GetTarget(const std::string& target)
{
    if (target.empty() || target[0] != '.')
        return target;

    // The current directory always has a . in it, so for a search like .\Data\*.dat or a directory use the folder of the config
    size_t end = target.find_last_of("\\/") + 1;
    if (end == target.length() || target.find_first_of("*?") != std::string::npos)
    {
        std::string directory = GetPath(target.substr(0, end).c_str());
        return GetFileAttributesA(directory.c_str()) != INVALID_FILE_ATTRIBUTES ? GetPath(target.c_str()) : target;
    }

    std::string path = GetPath(target.c_str());
    if (GetFileAttributesA(target.c_str()) == INVALID_FILE_ATTRIBUTES && GetFileAttributesA(path.c_str()) != INVALID_FILE_ATTRIBUTES)
        return path;
    return target;
}

const char* Config::GetValue(const char* szPropertyName)
{
    if (jsonRoot)
        return json_getPropertyValue(jsonRoot, szPropertyName);
    return nullptr;
}

bool Config::GetBool(const char* szPropertyName, bool defaultReturn)
{
	bool bResult = defaultReturn;
    if (jsonRoot)
    {
        const char *value = json_getPropertyValue(jsonRoot, szPropertyName);
        if (value)
            bResult = (_stricmp(value, "true") == 0);
    }
    return bResult;
}

std::string Config::GetFileMapping(const char* szSourceFile)
{
    if (szSourceFile)
    {
        for (const auto& mapping : fileMappings)
        {
		    const char* source = std::get<0>(mapping);
            if (source[0] != 0 && source[strlen(source)-1] == '*')
            {
				// Wildcard source! more lengthy so do separately
				NString csSource(source);
                NString csTarget(std::get<1>(mapping));
				NString csFile(szSourceFile);

                csSource = csSource.Replace("*", "");
				csSource = csSource.ToLower();
				csFile = csFile.ToLower();
				if (csFile.StartsWith(csSource))
                {
                    csTarget = csTarget.Replace("*", "");
                    csFile = csFile.Replace(csSource, csTarget);
                    std::string target = GetTarget((LPCSTR)csFile);
                    logc(FOREGROUND_BLUE, "File Mapping match %s: %s -> %s\n", std::get<0>(mapping), szSourceFile, target.c_str());
					return target;
                }
            }
            else
            {
                if (_stricmp(source, szSourceFile) == 0)
                {
                    std::string target = GetTarget(std::get<1>(mapping));
			        logc(FOREGROUND_BLUE, "File Mapping match %s: %s -> %s\n", std::get<0>(mapping), szSourceFile, target.c_str());
                    return target;
                }
            }
        }
    }
    return szSourceFile;
}

std::vector<std::tuple<const char*, const char*>> Config::GetFileMappings()
{
    std::vector<std::tuple<const char*, const char*>> values;
    const json_t* fileMappings = json_getProperty(jsonRoot, "fileMappings");
    if (fileMappings && json_getType(fileMappings) == JSON_ARRAY)
    {
        for (const json_t* mapping = json_getChild(fileMappings); mapping != nullptr; mapping = json_getSibling(mapping))
        {
            if (json_getType(mapping) == JSON_OBJ)
            {
                const char* source = json_getPropertyValue(mapping, "source");
                const char* target = json_getPropertyValue(mapping, "target");
                if (source && target) {
                    values.push_back(std::make_tuple(source, target));
                }
            }
        }
    }

    return values;
}

int TestConfig()
{
    Config config;
	char szDir[MAX_PATH];
    GetCurrentDirectory(MAX_PATH, szDir);
	printf("Current Directory: %s\n", szDir);
    bool loaded = config.LoadConfig("version.json");
    if (loaded) 
    {
        const char *exeFile = config.GetValue("exeFile");
        if (exeFile)
            printf("Executable File: %s\n", exeFile);
        else
			printf("Executable File not found in configuration.\n");    

        const char *logging = config.GetValue("logging");
        if (logging)
            printf("logging: %s\n", logging);

		auto fileMappings = config.fileMappings;
        if (!fileMappings.empty())
        {
            printf("File Mappings:\n");
            for (const auto& mapping : fileMappings)
            {
                printf("Source: %s, Target: %s\n", std::get<0>(mapping), std::get<1>(mapping));
            }
        }
        else
			printf("No file mappings found in configuration.\n");
	}
    else
        printf("Failed to load configuration file.\n");

    return 0;
}