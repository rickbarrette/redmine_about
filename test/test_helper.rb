#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

# Load the Redmine helper
require File.expand_path('../../../test/test_helper', __dir__)

module RedmineAboutTestHelper
  # A throwaway image_info folder, used through REDMINE_ABOUT_DIR
  def with_info_dir(build: nil, changelog: nil)
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'build.json'), build.is_a?(String) ? build : build.to_json) if build
      File.write(File.join(dir, 'CHANGELOG.md'), changelog) if changelog
      old = ENV['REDMINE_ABOUT_DIR']
      ENV['REDMINE_ABOUT_DIR'] = dir
      yield dir
    ensure
      ENV['REDMINE_ABOUT_DIR'] = old
    end
  end

  def sample_build(**overrides)
    {
      'version' => '2026.12.0', 'image' => 'example/redmine:7.0.4-20261210-1405',
      'image_url' => 'https://hub.docker.com/r/example/redmine/tags?name=7.0.4-20261210-1405',
      'revision' => 'abc1234',
      'revision_url' => 'https://git.example.com/osor/redmine_docker/commit/abc1234',
      'built_at' => '2026-12-10T14:05:00Z', 'channel' => 'latest', 'redmine_base' => '7.0.4',
      'plugins' => [{ 'name' => 'redmine_about', 'version' => '2026.12.0', 'revision' => 'def5678',
                      'url' => 'https://git.example.com/osor/redmine_about/commit/def5678' }]
    }.merge(overrides.transform_keys(&:to_s))
  end

  SAMPLE_CHANGELOG = <<~MD.freeze
    # Changelog

    ## Unreleased
    - Coming soon

    ## 2026.12.1 - 2026-12-20
    - Second release

    ## [2026.12.0] - 2026-12-10
    - First **release**

    ```
    ## not a heading
    ```
  MD
end
