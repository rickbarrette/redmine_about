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

class RedmineAbout::ChangelogTest < ActiveSupport::TestCase
  include RedmineAboutTestHelper

  def changelog = RedmineAbout::Changelog.parse(SAMPLE_CHANGELOG)

  def test_splits_releases_at_level_two_headings_outside_code
    assert_equal %w[Unreleased 2026.12.1 2026.12.0], changelog.releases.map(&:version)
    first = changelog.releases.last
    assert_equal '2026-12-10', first.date
    assert_includes first.markdown, 'First **release**'
    assert_includes first.markdown, '## not a heading'
  end

  def test_release_for_a_production_version
    assert_equal '2026.12.1', changelog.release_for('2026.12.1').version
    assert_nil changelog.release_for('2026.11.9')
  end

  def test_dev_build_prefers_unreleased_notes
    assert changelog.release_for('2026.12.1-dev').unreleased?
    released_only = RedmineAbout::Changelog.parse("## 2026.12.1\n- Second\n")
    assert_equal '2026.12.1', released_only.release_for('2026.12.1-dev').version
  end

  def test_missing_file_is_empty
    with_info_dir { assert RedmineAbout::Changelog.load.empty? }
  end
end
