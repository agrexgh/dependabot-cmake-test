# dependabot-cmake-test

DependabotのCMake対応（試作）が、GitHub上で更新PRを作れるかを確かめるためのリポジトリです。

- `CMakeLists.txt`、`dependencies.cmake`: わざと古いバージョンを指定した見本
- Actionsの **Dependabot CMake (試作)**: dependabot-coreに `tools/cmake-ecosystem.patch` を当てて実行し、更新PRを作ります
- Actionsの **CMake build**: 見本をビルドして実行します。更新PRのブランチでも動きます

本番のDependabotとは違い、`dependabot.yml` は使いません。PRの作成者は `github-actions[bot]` になります。
