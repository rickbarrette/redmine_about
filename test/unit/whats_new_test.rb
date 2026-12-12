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

class WhatsNewUnitTest < ActiveSupport::TestCase
  include RedmineAboutTestHelper
  fixtures :users, :email_addresses, :user_preferences

  def setup
    Setting.plugin_redmine_about = { 'whats_new' => '1' }
  end

  def test_unseen_until_marked_seen
    user = User.find(2)
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do
      notes = RedmineAbout::WhatsNew.unseen_for(user)
      assert_equal '2026.12.0', notes.version
      assert_match %r{\A2026\.12\.0/\h{12}\z}, notes.key
      RedmineAbout::WhatsNew.mark_seen(user, notes)
      assert_nil RedmineAbout::WhatsNew.unseen_for(User.find(2))
    end
  end

  def test_dev_build_uses_unreleased_notes
    with_info_dir(build: sample_build(version: '2026.12.1-dev'), changelog: SAMPLE_CHANGELOG) do
      notes = RedmineAbout::WhatsNew.unseen_for(User.find(2))
      assert notes.release.unreleased?
    end
  end

  def test_nothing_for_anonymous_or_password_change_or_missing_info
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do
      assert_nil RedmineAbout::WhatsNew.unseen_for(User.anonymous)
      user = User.find(2)
      user.must_change_passwd = true
      assert_nil RedmineAbout::WhatsNew.unseen_for(user)
    end
    with_info_dir(changelog: SAMPLE_CHANGELOG) do
      assert_nil RedmineAbout::WhatsNew.unseen_for(User.find(2))
    end
  end
end
