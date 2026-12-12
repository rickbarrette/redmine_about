#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

require File.expand_path('../test_helper', __dir__)

class RedmineAbout::BuildInfoTest < ActiveSupport::TestCase
  include RedmineAboutTestHelper

  def test_reads_build_json
    with_info_dir(build: sample_build) do
      info = RedmineAbout::BuildInfo.load
      assert info.present?
      assert_equal '2026.12.0', info.version
      assert_equal 'abc1234', info.revision
      assert_equal 'example/redmine:7.0.4-20261210-1405', info.image
      assert_equal '7.0.4-20261210-1405', info.image_tag
      assert_equal Time.utc(2026, 12, 10, 14, 5), info.built_at
      assert_equal '7.0.4', info.redmine_base
      refute info.development?
      plugin = info.plugins['redmine_about']
      assert_equal %w[2026.12.0 def5678], [plugin.version, plugin.revision]
    end
  end

  def test_missing_file_is_not_present
    with_info_dir do
      info = RedmineAbout::BuildInfo.load
      refute info.present?
      assert_nil info.version
      assert_empty info.plugins
    end
  end

  def test_broken_json_is_not_present
    with_info_dir(build: '{not json') do
      refute RedmineAbout::BuildInfo.load.present?
    end
  end

  def test_drops_non_http_links_and_bad_times
    info = RedmineAbout::BuildInfo.new(sample_build(revision_url: 'javascript:alert(1)', built_at: 'yesterday'))
    assert_nil info.revision_url
    assert_nil info.built_at
  end
end
