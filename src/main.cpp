#include <cstdint> // cxxopts v3.1.1は新しいGCCで<cstdint>が先に必要

#include <cxxopts.hpp>
#include <fmt/format.h>
#include <nlohmann/json.hpp>

int main(int argc, char** argv)
{
    cxxopts::Options options("app");
    options.add_options()("name", "name", cxxopts::value<std::string>()->default_value("CMake"));
    const auto args = options.parse(argc, argv);

    const nlohmann::json data = {{"name", args["name"].as<std::string>()}};
    fmt::print("hello {} / fmt {} / json {}.{}.{}\n", data["name"].get<std::string>(), FMT_VERSION,
               NLOHMANN_JSON_VERSION_MAJOR, NLOHMANN_JSON_VERSION_MINOR, NLOHMANN_JSON_VERSION_PATCH);
}
