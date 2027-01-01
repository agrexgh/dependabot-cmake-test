# frozen_string_literal: true

# 本家のbin/dry-run.rbと同じ順に部品を呼び、最後に本家のPullRequestCreatorでPRを作る。
$LOAD_PATH.unshift("/home/dependabot/common/lib", "/home/dependabot/cmake/lib")
require "logger"
require "tmpdir"
require "dependabot/logger"
require "dependabot/credential"
require "dependabot/experiments"
require "dependabot/file_fetchers"
require "dependabot/file_parsers"
require "dependabot/update_checkers"
require "dependabot/file_updaters"
require "dependabot/pull_request_creator"
require "dependabot/cmake"

Dependabot.logger = Logger.new($stdout, level: Logger::INFO)
Dependabot::Experiments.register(:enable_beta_ecosystems, true)

credentials = [Dependabot::Credential.new(
  "type" => "git_source", "host" => "github.com",
  "username" => "x-access-token", "password" => ENV.fetch("GH_TOKEN")
)]
source = Dependabot::Source.new(
  provider: "github", repo: ENV.fetch("GITHUB_REPOSITORY"), directory: "/"
)
path = File.join(Dir.mktmpdir, "repo")
common = { credentials: credentials, repo_contents_path: path }

fetcher = Dependabot::FileFetchers.for_package_manager("cmake").new(source: source, **common)
fetcher.clone_repo_contents
files = fetcher.files
puts "files: #{files.map(&:name).join(', ')}"

deps = Dependabot::FileParsers.for_package_manager("cmake")
                              .new(dependency_files: files, source: source, **common).parse
puts "dependencies: #{deps.map { |d| "#{d.name} #{d.version}" }.join(', ')}"

deps.each do |dep|
  checker = Dependabot::UpdateCheckers.for_package_manager("cmake")
                                      .new(dependency: dep, dependency_files: files, **common)
  if checker.up_to_date? || !checker.can_update?(requirements_to_unlock: :own)
    puts "#{dep.name}: no update"
    next
  end

  updated = checker.updated_dependencies(requirements_to_unlock: :own)
  updated_files = Dependabot::FileUpdaters.for_package_manager("cmake")
                                          .new(dependencies: updated, dependency_files: files, **common)
                                          .updated_dependency_files
  pr = Dependabot::PullRequestCreator.new(
    source: source, base_commit: fetcher.commit, dependencies: updated,
    files: updated_files, credentials: credentials, label_language: true
  ).create
  puts "#{dep.name}: #{dep.version} -> #{updated.first.version} #{pr ? pr.html_url : '(作成なし)'}"
rescue Dependabot::PullRequestCreator::UnmergedPRExists => e
  puts "#{dep.name}: #{e.message}"
end
