cmake_minimum_required(VERSION 3.24)
project(dependabot_cmake_test LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
include(FetchContent)

# 更新される想定（vなしのタグ）
FetchContent_Declare(
  fmt
  GIT_REPOSITORY https://github.com/fmtlib/fmt.git
  GIT_TAG        10.2.1 # このコメントは残るはず
  GIT_SHALLOW    TRUE
)

# 変数を使っているため、更新されない想定
set(CXXOPTS_TAG v3.1.1)
FetchContent_Declare(
  cxxopts
  GIT_REPOSITORY https://github.com/jarro2783/cxxopts.git
  GIT_TAG        ${CXXOPTS_TAG}
  GIT_SHALLOW    TRUE
)

include(dependencies.cmake)

FetchContent_MakeAvailable(fmt cxxopts nlohmann_json)

add_executable(app src/main.cpp)
target_link_libraries(app PRIVATE fmt::fmt cxxopts::cxxopts nlohmann_json::nlohmann_json)
